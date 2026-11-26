extends GutTest
## GameState (hito 6, D-052): partida nueva, continuar y guardado automático en una ranura.
## Usan una carpeta propia para no tocar las partidas reales.

const TEST_DIR := "user://test_saves_game_state"

var _original_dir: String


func before_each() -> void:
	_original_dir = SaveManager.save_dir
	SaveManager.save_dir = TEST_DIR
	_clear_test_dir()
	GameState.profile = null


func after_each() -> void:
	GameState.profile = null
	_clear_test_dir()
	SaveManager.save_dir = _original_dir


func _clear_test_dir() -> void:
	if not DirAccess.dir_exists_absolute(TEST_DIR):
		return
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)


func test_new_game_without_tutorial_gives_the_first_alien_and_saves() -> void:
	assert_false(GameState.has_saved_game())
	var profile := GameState.new_game(false)
	assert_not_null(profile)
	assert_eq(GameState.profile, profile)
	assert_true(profile.tutorial_finished, "sin tutorial pendiente: al continuarla no empieza el tutorial")
	assert_eq(profile.get_alien_ids().size(), 1, "un alien para empezar")
	assert_true(profile.has_alien(&"Insectoid"), "el primer alien por defecto")
	assert_true(GameState.has_saved_game(), "se guarda al empezar")


func test_new_game_with_tutorial_starts_without_aliens_at_the_first_section() -> void:
	var profile := GameState.new_game(true)
	assert_false(profile.tutorial_finished, "tutorial pendiente")
	assert_eq(profile.tutorial_section, 0, "primera sección")
	assert_eq(profile.get_alien_ids().size(), 0, "el primer alien se elige en el tutorial")
	assert_eq(profile.watch_id, AlienRegistry.new_game.starting_watch)
	assert_true(GameState.has_saved_game(), "se guarda al empezar")


func test_continue_without_a_saved_game_fails() -> void:
	GameLog.start_capture()
	assert_false(GameState.continue_game())
	var entries := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(entries, GameLog.Level.ERROR), 1, "avisa de que no pudo cargar")
	assert_null(GameState.profile)


func test_continue_loads_what_was_saved() -> void:
	var profile := GameState.new_game(false)
	profile.gold = 1234
	assert_true(GameState.save_game())
	GameState.profile = null
	assert_true(GameState.continue_game())
	assert_ne(GameState.profile, profile, "un perfil nuevo, leído del archivo")
	assert_eq(GameState.profile.gold, 1234)
	assert_eq(GameState.profile.get_alien_ids(), profile.get_alien_ids())
	assert_true(GameState.profile.tutorial_finished)


func test_save_without_a_game_does_nothing() -> void:
	assert_false(GameState.save_game())
	assert_false(GameState.has_saved_game())
