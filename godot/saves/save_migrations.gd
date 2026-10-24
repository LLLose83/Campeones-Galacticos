class_name SaveMigrations
extends RefCounted
## Migraciones del formato de partida: una función por cada salto de versión (principio 6).
##
## Para añadir una cuando [constant SaveFormat.CURRENT_VERSION] pase de N a N+1:
## 1. Escribir [code]static func _from_N(data: Dictionary) -> Dictionary[/code], que recibe los
##    datos en formato N y los devuelve en formato N+1 (añadir campos con su valor por defecto,
##    renombrar claves, etc.).
## 2. Registrarla en [method all] con la clave N.
## 3. Añadir una prueba con un archivo real de la versión N en res://tests/fixtures/saves/.
## Una migración nunca se borra: un jugador puede venir de cualquier versión anterior.


## Tabla de migraciones: versión de origen → función que la lleva a la siguiente.
## Vacía mientras el formato siga en la versión 1.
static func all() -> Dictionary[int, Callable]:
	var migrations: Dictionary[int, Callable] = {}
	return migrations
