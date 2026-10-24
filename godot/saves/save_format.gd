class_name SaveFormat
extends RefCounted
## Formato del archivo de partida (principio 6): envoltorio versionado y migraciones.
##
## Estructura del archivo (JSON):
## [codeblock]
## {
##   "save_version": 1,                 # versión del FORMATO, no del juego
##   "game_version": "0.1.0",           # versión del juego que lo escribió (informativa)
##   "saved_at": "2026-10-24T18:30:00", # fecha y hora UTC
##   "data": { ... }                    # contenido de la partida
## }
## [/codeblock]
## Reglas:
## - Cuando cambie la estructura de "data", se sube [constant CURRENT_VERSION] y se añade en
##   [SaveMigrations] la función que convierte la versión anterior en la nueva.
## - Al cargar, un archivo antiguo se migra paso a paso hasta la versión actual.
## - Un archivo de una versión más nueva que la del juego no se carga.
## - JSON no distingue enteros de decimales: Godot lee todos los números como float.
##   Quien lea "data" tiene que convertir con [code]int()[/code] los valores enteros.

## Versión actual del formato.
const CURRENT_VERSION: int = 1

const KEY_VERSION: String = "save_version"
const KEY_GAME_VERSION: String = "game_version"
const KEY_SAVED_AT: String = "saved_at"
const KEY_DATA: String = "data"


## Envuelve los datos de una partida con su versión de formato.
static func wrap(data: Dictionary, game_version: String, saved_at: String) -> Dictionary:
	return {
		KEY_VERSION: CURRENT_VERSION,
		KEY_GAME_VERSION: game_version,
		KEY_SAVED_AT: saved_at,
		KEY_DATA: data,
	}


static func to_json(envelope: Dictionary) -> String:
	return JSON.stringify(envelope, "\t")


## Lee el texto de un archivo de partida y devuelve sus datos migrados a la versión actual.
static func parse(text: String) -> SaveLoadResult:
	return parse_with_migrations(text, SaveMigrations.all())


## Como [method parse], con una tabla de migraciones concreta (la usan las pruebas).
static func parse_with_migrations(text: String, migrations: Dictionary[int, Callable]) -> SaveLoadResult:
	var json := JSON.new()
	if json.parse(text) != OK:
		return SaveLoadResult.failure(
			ERR_PARSE_ERROR,
			"JSON no válido en la línea %d: %s" % [json.get_error_line() + 1, json.get_error_message()]
		)
	if typeof(json.data) != TYPE_DICTIONARY:
		return SaveLoadResult.failure(ERR_INVALID_DATA, "El archivo no contiene un objeto JSON.")
	var envelope: Dictionary = json.data
	var version_value: Variant = envelope.get(KEY_VERSION)
	if typeof(version_value) != TYPE_FLOAT and typeof(version_value) != TYPE_INT:
		return SaveLoadResult.failure(ERR_INVALID_DATA, "Falta el campo \"%s\" o no es un número." % KEY_VERSION)
	var version := int(version_value)
	if version < 1:
		return SaveLoadResult.failure(ERR_INVALID_DATA, "Versión de formato no válida: %d." % version)
	if version > CURRENT_VERSION:
		return SaveLoadResult.failure(
			ERR_FILE_UNRECOGNIZED,
			"La partida es de una versión más nueva del juego (formato %d; este juego usa el %d)."
					% [version, CURRENT_VERSION]
		)
	var data_value: Variant = envelope.get(KEY_DATA)
	if typeof(data_value) != TYPE_DICTIONARY:
		return SaveLoadResult.failure(ERR_INVALID_DATA, "Falta el campo \"%s\" o no es un objeto." % KEY_DATA)
	return migrate(data_value, version, CURRENT_VERSION, migrations)


## Aplica las migraciones necesarias para llevar [param data] de [param from_version]
## a [param to_version], una versión cada vez.
static func migrate(
		data: Dictionary,
		from_version: int,
		to_version: int,
		migrations: Dictionary[int, Callable]
) -> SaveLoadResult:
	var current: Dictionary = data
	for version: int in range(from_version, to_version):
		if not migrations.has(version):
			return SaveLoadResult.failure(
				ERR_UNAVAILABLE, "Falta la migración del formato %d al %d." % [version, version + 1]
			)
		var migrated: Variant = migrations[version].call(current.duplicate(true))
		if typeof(migrated) != TYPE_DICTIONARY:
			return SaveLoadResult.failure(
				ERR_INVALID_DATA,
				"La migración del formato %d al %d no devolvió un diccionario." % [version, version + 1]
			)
		current = migrated
	return SaveLoadResult.success(current, from_version)
