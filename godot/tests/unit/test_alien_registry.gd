extends GutTest
## AlienRegistry: consultas por id, orden de las listas y validación al cargar. Las pruebas que
## cargan otras carpetas usan una instancia propia, no el autoload.

const AlienRegistryScript := preload("res://core/autoload/alien_registry.gd")
const FIXTURE_DIR: String = "user://test_registry"


func after_all() -> void:
	_remove_dir(FIXTURE_DIR)


static func _remove_dir(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for folder: String in DirAccess.get_directories_at(path):
		_remove_dir(path.path_join(folder))
	for file_name: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(path)


func _new_registry() -> Node:
	var registry: Node = AlienRegistryScript.new()
	autofree(registry)
	return registry


func test_finds_content_by_id() -> void:
	assert_eq(AlienRegistry.get_alien(&"Pyronite").id, &"Pyronite")
	assert_true(AlienRegistry.has_alien(&"Pyronite"))
	assert_eq(AlienRegistry.get_item(&"Elixir").id, &"Elixir")
	assert_true(AlienRegistry.has_item(&"Elixir"))
	assert_eq(AlienRegistry.get_effect(&"Poison").id, &"Poison")
	assert_eq(AlienRegistry.get_tournament(&"Tournament8").id, &"Tournament8")
	assert_eq(AlienRegistry.get_stage(&"background2").id, &"background2")
	assert_eq(AlienRegistry.get_badge(&"collect_all_aliens").id, &"collect_all_aliens")


func test_unknown_ids_return_null() -> void:
	assert_null(AlienRegistry.get_alien(&"Ditto"))
	assert_false(AlienRegistry.has_alien(&"Ditto"))
	assert_null(AlienRegistry.get_item(&"Nada"))
	assert_false(AlienRegistry.has_item(&"Nada"))
	assert_null(AlienRegistry.get_effect(&"Nada"))
	assert_null(AlienRegistry.get_tournament(&"Tournament9"))
	assert_null(AlienRegistry.get_stage(&"background4"))
	assert_null(AlienRegistry.get_badge(&"nada"))


func test_lists_follow_the_original_order() -> void:
	var items := AlienRegistry.get_items()
	assert_eq([items[0].id, items[23].id], [&"Heal_1", &"Doubleaction"])
	var effects := AlienRegistry.get_effects()
	assert_eq([effects[0].id, effects[23].id], [&"Heal", &"Doubleaction"])


func test_lists_are_copies() -> void:
	var aliens := AlienRegistry.get_aliens()
	aliens.clear()
	assert_eq(AlienRegistry.get_aliens().size(), 26)


func test_shared_resources_are_the_same_instance() -> void:
	# Las referencias entre archivos apuntan al mismo Resource que devuelve el registro.
	var poison := AlienRegistry.get_effect(&"Poison")
	var attack := AlienRegistry.get_alien(&"Insectoid").get_skill(&"Attack3")
	assert_same(attack.effects[0].effect, poison)
	assert_same(AlienRegistry.get_tournament(&"Tournament1").reward_alien, AlienRegistry.get_alien(&"Gourmand"))


func test_missing_data_folder_is_reported() -> void:
	var registry := _new_registry()
	GameLog.start_capture()
	assert_false(registry.call("load_content", "user://carpeta_que_no_existe"))
	var logged := GameLog.stop_capture()
	var errors: PackedStringArray = registry.call("get_load_errors")
	assert_eq(errors.size(), 12, "7 carpetas y 5 archivos")
	assert_eq(logged.size(), 1, "todos los errores en un solo mensaje")
	assert_eq(GameLog.count_entries(logged, GameLog.Level.ERROR, "errores al cargar user://carpeta_que_no_existe (12)"), 1)
	assert_null(registry.get("balance"))


func test_duplicate_ids_are_reported() -> void:
	_remove_dir(FIXTURE_DIR)
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, FIXTURE_DIR)
	assert_true(report.is_ok(), report.get_summary())
	DirAccess.copy_absolute(FIXTURE_DIR.path_join("aliens/insectoid.tres"), FIXTURE_DIR.path_join("aliens/insectoid_copia.tres"))
	var registry := _new_registry()
	GameLog.start_capture()
	assert_false(registry.call("load_content", FIXTURE_DIR))
	var logged := GameLog.stop_capture()
	var errors: PackedStringArray = registry.call("get_load_errors")
	assert_eq(errors.size(), 1)
	if errors.size() == 1:
		assert_string_contains(errors[0], "alien repetido: Insectoid")
	assert_eq(GameLog.count_entries(logged, GameLog.Level.ERROR, "alien repetido"), 1)
	var aliens: Array = registry.call("get_aliens")
	assert_eq(aliens.size(), 26, "se queda solo con el primero")


func test_watches_have_their_marker_art() -> void:
	assert_eq(AlienRegistry.get_watches().size(), 8)
	var watch := AlienRegistry.get_watch(&"Watch3")
	assert_not_null(watch)
	assert_eq(watch.name_key, &"Watch3Name")
	assert_true(watch.has_art(ArtRoles.HUD_MARKER))
	assert_true(ResourceLoader.exists(watch.get_art(ArtRoles.HUD_MARKER)))
	assert_null(AlienRegistry.get_watch(&"Watch9"))


func test_missing_art_is_reported_and_kept_on_reimport() -> void:
	_remove_dir(FIXTURE_DIR)
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, FIXTURE_DIR)
	assert_true(report.is_ok(), report.get_summary())
	var watch_path := FIXTURE_DIR.path_join("watches/watch_2.tres")
	var broken: Dictionary[StringName, String] = {ArtRoles.HUD_MARKER: "res://no_existe.tscn"}
	var text := AssetImporter.with_art(FileAccess.get_file_as_string(watch_path), broken)
	var file := FileAccess.open(watch_path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	var registry := _new_registry()
	GameLog.start_capture()
	assert_false(registry.call("load_content", FIXTURE_DIR))
	GameLog.stop_capture()
	var errors: PackedStringArray = registry.call("get_load_errors")
	assert_eq(errors.size(), 1)
	if errors.size() == 1:
		assert_string_contains(errors[0], "watch_2.tres indica un arte «hud_marker» que no existe")
	report = DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, FIXTURE_DIR, true)
	assert_true(report.is_ok(), report.get_summary())
	assert_string_contains(FileAccess.get_file_as_string(watch_path), "res://no_existe.tscn", "volver a importar los datos no quita los enlaces al arte")


func test_imported_folder_loads_without_errors() -> void:
	_remove_dir(FIXTURE_DIR)
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, FIXTURE_DIR)
	assert_true(report.is_ok(), report.get_summary())
	var registry := _new_registry()
	assert_true(registry.call("load_content", FIXTURE_DIR))
	assert_eq(registry.call("get_data_dir"), FIXTURE_DIR)
	var alien: AlienData = registry.call("get_alien", &"Vaxasauriano")
	assert_eq(alien.resource_path, FIXTURE_DIR.path_join("aliens/vaxasauriano.tres"))
