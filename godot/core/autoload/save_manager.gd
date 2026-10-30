extends Node
## Guarda y carga partidas en archivos JSON versionados (principio 6).
##
## Fase 1: una sola ranura con guardado automático (D-024). La Fase 2 añadirá varias ranuras,
## exportar e importar a un archivo elegido por el jugador y el menú de opciones.
## El formato y las migraciones están en res://saves/ ([SaveFormat], [SaveMigrations]).
## Los archivos van a user://saves/ (en Windows, %APPDATA%\CampeonesGalacticos\saves\).
##
## Protección ante cierres inesperados: se escribe un archivo temporal, se comprueba que se
## puede leer, la partida anterior pasa a ser la copia de seguridad (.bak) y el temporal ocupa
## su lugar. Si al cargar el archivo principal está dañado, se usa la copia.

const DEFAULT_SLOT: int = 1

## Carpeta de las partidas. Las pruebas la cambian para no tocar las partidas reales.
var save_dir: String = "user://saves"


func get_slot_path(slot: int) -> String:
	return save_dir.path_join("slot_%d.json" % slot)


## true si hay una partida (o su copia de seguridad) en la ranura.
func has_save(slot: int = DEFAULT_SLOT) -> bool:
	return FileAccess.file_exists(get_slot_path(slot)) or FileAccess.file_exists(_backup_path(slot))


## Guarda los datos de la partida en la ranura. Emite [signal EventBus.game_saved] o
## [signal EventBus.save_failed].
func save_game(data: Dictionary, slot: int = DEFAULT_SLOT) -> Error:
	var error := _write_slot(data, slot)
	if error == OK:
		EventBus.game_saved.emit(slot)
	else:
		var message := "No se pudo guardar la partida en la ranura %d: %s." % [slot, error_string(error)]
		GameLog.error("SaveManager: " + message)
		EventBus.save_failed.emit(slot, message)
	return error


## Carga la partida de la ranura, ya migrada a la versión actual del formato.
func load_game(slot: int = DEFAULT_SLOT) -> SaveLoadResult:
	var result := _read_file(get_slot_path(slot))
	if result.is_ok():
		return result
	var backup_path := _backup_path(slot)
	if FileAccess.file_exists(backup_path):
		var backup := _read_file(backup_path)
		if backup.is_ok():
			backup.from_backup = true
			GameLog.warning(
				"SaveManager: no se pudo leer la partida principal (%s); se cargó la copia de seguridad."
						% result.message
			)
			return backup
	return result


## Borra la partida de la ranura, su copia de seguridad y cualquier temporal.
func delete_save(slot: int = DEFAULT_SLOT) -> void:
	for path: String in [get_slot_path(slot), _backup_path(slot), _temp_path(slot)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _write_slot(data: Dictionary, slot: int) -> Error:
	var dir_error := DirAccess.make_dir_recursive_absolute(save_dir)
	if dir_error != OK:
		return dir_error
	var envelope := SaveFormat.wrap(data, _game_version(), Time.get_datetime_string_from_system(true))
	var temp_path := _temp_path(slot)
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_string(SaveFormat.to_json(envelope))
	file.close()
	# Antes de sustituir la partida anterior, comprobar que lo escrito se puede leer.
	if not written or not _read_file(temp_path).is_ok():
		DirAccess.remove_absolute(temp_path)
		return ERR_FILE_CANT_WRITE
	var main_path := get_slot_path(slot)
	if FileAccess.file_exists(main_path):
		var backup_path := _backup_path(slot)
		if FileAccess.file_exists(backup_path):
			var remove_error := DirAccess.remove_absolute(backup_path)
			if remove_error != OK:
				return remove_error
		var backup_error := DirAccess.rename_absolute(main_path, backup_path)
		if backup_error != OK:
			return backup_error
	return DirAccess.rename_absolute(temp_path, main_path)


func _read_file(path: String) -> SaveLoadResult:
	if not FileAccess.file_exists(path):
		return SaveLoadResult.failure(ERR_FILE_NOT_FOUND, "No existe %s." % path)
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return SaveLoadResult.failure(ERR_FILE_CORRUPT, "%s está vacío o no se puede leer." % path)
	return SaveFormat.parse(text)


func _backup_path(slot: int) -> String:
	return get_slot_path(slot) + ".bak"


func _temp_path(slot: int) -> String:
	return get_slot_path(slot) + ".tmp"


func _game_version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", ""))
