extends GutTest
## Pruebas de SaveManager: escritura segura, copia de seguridad y eventos.
## Usan una carpeta propia para no tocar las partidas reales.

const TEST_DIR: String = "user://test_saves"

var _original_dir: String


func before_each() -> void:
	_original_dir = SaveManager.save_dir
	SaveManager.save_dir = TEST_DIR
	_clear_test_dir()


func after_each() -> void:
	_clear_test_dir()
	SaveManager.save_dir = _original_dir


func _clear_test_dir() -> void:
	if not DirAccess.dir_exists_absolute(TEST_DIR):
		return
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)


func _write_raw(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_save_then_load_returns_the_same_data() -> void:
	assert_eq(SaveManager.save_game({"gold": 345, "tutorial_finished": true}), OK)
	var result := SaveManager.load_game()
	assert_true(result.is_ok(), result.message)
	assert_eq(int(result.data["gold"]), 345)
	assert_eq(result.data["tutorial_finished"], true)
	assert_false(result.from_backup)


func test_file_has_versioned_envelope() -> void:
	SaveManager.save_game({"gold": 1})
	var envelope := JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_slot_path(1))) as Dictionary
	assert_eq(int(envelope["save_version"]), SaveFormat.CURRENT_VERSION)
	assert_eq(envelope["game_version"], ProjectSettings.get_setting("application/config/version"))
	assert_true(envelope.has("saved_at"))


func test_second_save_keeps_the_previous_one_as_backup() -> void:
	SaveManager.save_game({"gold": 1})
	SaveManager.save_game({"gold": 2})
	var backup := SaveFormat.parse(FileAccess.get_file_as_string(SaveManager.get_slot_path(1) + ".bak"))
	assert_eq(int(backup.data["gold"]), 1)
	assert_eq(int(SaveManager.load_game().data["gold"]), 2)
	assert_false(FileAccess.file_exists(SaveManager.get_slot_path(1) + ".tmp"))


func test_damaged_main_file_falls_back_to_backup() -> void:
	SaveManager.save_game({"gold": 1})
	SaveManager.save_game({"gold": 2})
	_write_raw(SaveManager.get_slot_path(1), "{ archivo cortado")
	GameLog.start_capture()
	var result := SaveManager.load_game()
	var logged := GameLog.stop_capture()
	assert_true(result.is_ok(), result.message)
	assert_true(result.from_backup)
	assert_eq(int(result.data["gold"]), 1)
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "copia de seguridad"), 1)


func test_missing_slot_fails_cleanly() -> void:
	assert_false(SaveManager.has_save(7))
	var result := SaveManager.load_game(7)
	assert_eq(result.error, ERR_FILE_NOT_FOUND)


func test_slots_are_independent() -> void:
	SaveManager.save_game({"gold": 10}, 1)
	SaveManager.save_game({"gold": 20}, 2)
	assert_eq(int(SaveManager.load_game(1).data["gold"]), 10)
	assert_eq(int(SaveManager.load_game(2).data["gold"]), 20)


func test_delete_removes_save_and_backup() -> void:
	SaveManager.save_game({"gold": 1})
	SaveManager.save_game({"gold": 2})
	SaveManager.delete_save()
	assert_false(SaveManager.has_save())


func test_saving_emits_game_saved() -> void:
	watch_signals(EventBus)
	SaveManager.save_game({"gold": 1}, 3)
	assert_signal_emitted_with_parameters(EventBus, "game_saved", [3])
	assert_signal_not_emitted(EventBus, "save_failed")
