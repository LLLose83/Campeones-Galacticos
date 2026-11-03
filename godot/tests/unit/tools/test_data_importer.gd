extends GutTest
## DataImporter (D-011): importa los archivos del original a una carpeta temporal de user://.
## Nunca escribe en res://data.

const OUTPUT_DIR: String = "user://test_import"
const MISSING_OUTPUT_DIR: String = "user://test_import_missing"

var _report: DataImportReport


func before_all() -> void:
	_remove_dir(OUTPUT_DIR)
	_report = DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, OUTPUT_DIR)


func after_all() -> void:
	_remove_dir(OUTPUT_DIR)
	_remove_dir(MISSING_OUTPUT_DIR)


static func _remove_dir(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for folder: String in DirAccess.get_directories_at(path):
		_remove_dir(path.path_join(folder))
	for file_name: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file_name))
	DirAccess.remove_absolute(path)


## Contenido de todos los archivos de la carpeta, por ruta.
static func _read_all(path: String) -> Dictionary[String, String]:
	var files: Dictionary[String, String] = {}
	for folder: String in DirAccess.get_directories_at(path):
		files.merge(_read_all(path.path_join(folder)))
	for file_name: String in DirAccess.get_files_at(path):
		files[path.path_join(file_name)] = FileAccess.get_file_as_string(path.path_join(file_name))
	return files


func test_import_succeeds_without_warnings() -> void:
	assert_true(_report.is_ok(), _report.get_summary())
	assert_eq(_report.warnings, PackedStringArray(), "avisos")


func test_import_counts_match_design() -> void:
	var expected: Dictionary[StringName, int] = {
		&"effects": 24, &"stages": 3, &"items": 24, &"aliens": 26, &"tournaments": 8,
		&"shop": 1, &"balance": 1, &"new_game": 1, &"rules": 1, &"config": 1, &"badges": 6,
		&"watches": 8, &"texts": 251,
	}
	for kind: StringName in expected:
		assert_eq(_report.get_count(kind), expected[kind], str(kind))
	assert_eq(_report.written_files.size(), 105)


func test_written_files_exist() -> void:
	for path: String in _report.written_files:
		assert_true(FileAccess.file_exists(path), path)


func test_content_is_referenced_as_external_files() -> void:
	var text := FileAccess.get_file_as_string(OUTPUT_DIR.path_join("aliens/insectoid.tres"))
	assert_string_contains(text, "path=\"%s/effects/blind.tres\" id=\"effects_blind\"" % OUTPUT_DIR)
	assert_string_contains(text, "[sub_resource type=\"Resource\" id=\"skill_Attack2\"]")
	var tournament := FileAccess.get_file_as_string(OUTPUT_DIR.path_join("tournaments/tournament_1.tres"))
	assert_string_contains(tournament, "reward_alien = ExtResource(\"aliens_gourmand\")")


func test_imported_resources_load_with_their_values() -> void:
	var alien := ResourceLoader.load(OUTPUT_DIR.path_join("aliens/pyronite.tres"), "", ResourceLoader.CACHE_MODE_IGNORE) as AlienData
	assert_not_null(alien)
	if alien == null:
		return
	assert_eq(alien.id, &"Pyronite")
	assert_eq(alien.starting_xp, 583)
	assert_eq(alien.skills.size(), 7)
	var attack := alien.get_skill(&"Attack4")
	assert_eq([attack.effects[0].effect.id, attack.effects[1].effect.id], [&"Burn", &"Paralyze"])
	assert_eq(attack.effects[1].chance, 30)


func test_texts_csv() -> void:
	var text := FileAccess.get_file_as_string(OUTPUT_DIR.path_join(DataImporter.TEXTS_FILE))
	assert_true(text.begins_with("keys,es\n"), "cabecera")
	assert_string_contains(text, "game_title,\"GALACTIC\nCHAMPIONS\"\n")
	assert_string_contains(text, "Effect_Drain,Drenar\n")
	assert_string_contains(text, "SkillsDisplayerAttackLabel,ATAQUE\n")
	assert_false(text.contains("codes-"), "sin listas de códigos")
	assert_false(text.contains("ContextMenuItems"), "sin opciones de Flash")


func test_detects_imported_data() -> void:
	assert_true(DataImporter.has_imported_data(OUTPUT_DIR))
	assert_true(DataImporter.has_imported_data(DataImporter.DEFAULT_OUTPUT_DIR))
	assert_false(DataImporter.has_imported_data("user://carpeta_que_no_existe"))


func test_refuses_to_overwrite_without_permission() -> void:
	var before := _read_all(OUTPUT_DIR)
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, OUTPUT_DIR)
	assert_false(report.is_ok())
	assert_eq(report.errors.size(), 1)
	assert_string_contains(report.errors[0], "Ya hay datos importados")
	assert_eq(report.written_files.size(), 0)
	assert_eq(_read_all(OUTPUT_DIR), before, "no cambia nada")


func test_overwrite_produces_identical_files() -> void:
	var before := _read_all(OUTPUT_DIR)
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, OUTPUT_DIR, true)
	assert_true(report.is_ok(), report.get_summary())
	var after := _read_all(OUTPUT_DIR)
	assert_eq(after.keys(), before.keys(), "mismos archivos")
	var changed: Array[String] = []
	for path: String in before:
		if after.get(path, "") != before[path]:
			changed.append(path)
	assert_eq(changed, [] as Array[String], "archivos distintos")


## Las animaciones de un alien las pone la herramienta de assets (hito 4): sobrescribir los datos
## no las pierde.
func test_overwrite_keeps_alien_animations() -> void:
	var path := OUTPUT_DIR.path_join("aliens/pyronite.tres")
	var text := FileAccess.get_file_as_string(path)
	var line := "view_path = \"res://assets/sprites/aliens/pyronite/pyronite_view.tres\""
	if not text.contains(line):
		var skills := RegEx.create_from_string("(?m)^skills = .*$").search(text)
		assert_not_null(skills)
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text.insert(skills.get_end(), "\n" + line))
		file.close()
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, OUTPUT_DIR, true)
	assert_true(report.is_ok(), report.get_summary())
	assert_string_contains(FileAccess.get_file_as_string(path), line)
	var other := FileAccess.get_file_as_string(OUTPUT_DIR.path_join("aliens/insectoid.tres"))
	assert_false(other.contains("view_path"), "los demás aliens siguen sin animaciones")


## El fondo de un escenario lo pone la herramienta de assets (hito 5): sobrescribir los datos no
## lo pierde.
func test_overwrite_keeps_stage_backgrounds() -> void:
	var path := OUTPUT_DIR.path_join("stages/background_2.tres")
	var text := FileAccess.get_file_as_string(path)
	var line := "scene_path = \"res://assets/sprites/stages/background2/background_asset.tscn\""
	if not text.contains(line):
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text.strip_edges(false, true) + "\n" + line + "\n")
		file.close()
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, OUTPUT_DIR, true)
	assert_true(report.is_ok(), report.get_summary())
	assert_string_contains(FileAccess.get_file_as_string(path), line)
	var other := FileAccess.get_file_as_string(OUTPUT_DIR.path_join("stages/background_1.tres"))
	assert_false(other.contains("scene_path"), "los demás escenarios siguen sin fondo")


func test_missing_source_files_are_reported() -> void:
	var report := DataImporter.new().run("user://origen_que_no_existe", MISSING_OUTPUT_DIR)
	assert_false(report.is_ok())
	assert_eq(report.errors.size(), 3, report.get_summary())
	assert_eq(report.written_files.size(), 0)
	assert_false(DirAccess.dir_exists_absolute(MISSING_OUTPUT_DIR), "no crea la carpeta de salida")


func test_summary_lists_counts_and_errors() -> void:
	var summary := _report.get_summary()
	assert_string_contains(summary, "correcta")
	assert_string_contains(summary, "aliens 26")
	var report := DataImportReport.new()
	report.add_error("algo falló")
	report.add_warning("algo raro")
	assert_string_contains(report.get_summary(), "ERROR: algo falló")
	assert_string_contains(report.get_summary(), "AVISO: algo raro")
