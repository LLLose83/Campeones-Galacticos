extends GutTest
## Pantallas y flujo del juego (hito 6, parte 1; D-051 y D-052): orden de capas, menú principal,
## partida nueva, aviso de partida nueva, continuar y premios en el mapa con guardado automático.
## Usa las pantallas convertidas, el reloj de Flash en modo manual y una carpeta de partidas propia.

const TEST_DIR := "user://test_saves_screens"
## Fotogramas de Flash como mucho para llegar a un estado (30 por segundo).
const MAX_FRAMES := 900

var _flow: GameFlow
var _original_dir: String


func before_each() -> void:
	FlashClock.reset(true)
	_original_dir = SaveManager.save_dir
	SaveManager.save_dir = TEST_DIR
	_clear_test_dir()
	GameState.profile = null
	_flow = GameFlow.new()
	_flow.auto_start = false
	add_child_autofree(_flow)
	_flow.initialize()


func after_each() -> void:
	AudioManager.stop_all_sfx()
	AudioManager.stop_music()
	# Las piezas de arte que se cambian se liberan al final del fotograma (queue_free).
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)
	GameState.profile = null
	_clear_test_dir()
	SaveManager.save_dir = _original_dir


func _clear_test_dir() -> void:
	if not DirAccess.dir_exists_absolute(TEST_DIR):
		return
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)


#region Ayudas

## Avanza el reloj de Flash hasta que se cumpla [param condition] (o se acaben los fotogramas).
func _advance_until(condition: Callable, what: String) -> void:
	for frame: int in MAX_FRAMES:
		if condition.call():
			return
		FlashClip.advance_tree(_flow, 1)
	assert_true(condition.call(), "no se llegó a: " + what)


func _advance(frames: int) -> void:
	FlashClip.advance_tree(_flow, frames)


## Pulsa un botón de la pantalla, como un clic.
func _press(widget: ScreenWidget, button_path: String) -> void:
	var button := widget.get_button(button_path)
	assert_not_null(button, button_path)
	assert_true(button.is_enabled(), "%s activo" % button_path)
	button.hit_area.pressed.emit()


func _map_text(path: String) -> String:
	return _flow.factory.map.get_text(path).text


func _open_map() -> MapScreen:
	var map := _flow.factory.map
	_advance_until(func() -> bool: return _flow.factory.is_created(&"Map") and map.is_completely_faded_in(), "mapa abierto")
	return map

#endregion


func test_screens_keep_the_original_layer_order() -> void:
	var factory := _flow.factory
	# Se crean en otro orden; la pila queda como en el original.
	var transition := factory.simple_transition
	var reward := factory.map_reward
	var menu := factory.main_menu
	var map := factory.map
	var warning := factory.new_game_warning
	var shop := factory.shop
	var watches := factory.watch_selection
	var cards := factory.cards_screen
	var training := factory.alien_training
	var confirmation := factory.buy_confirmation
	var no_gold := factory.no_gold_warning
	# Las de las peleas (parte 3).
	var exit := factory.exit
	var level_loading := factory.level_loading_transition
	var team := factory.team_selection
	var won := factory.game_won
	var lost := factory.game_lost
	var fixture := factory.fixture
	var tournaments := factory.tournament_selection
	# Las del tutorial (parte 4).
	var first_alien := factory.first_alien_selection
	var first_alien_confirmation := factory.first_alien_confirmation
	var bottom_to_top: Array[ScreenWidget] = [exit, map, shop, watches, first_alien, first_alien_confirmation, tournaments, cards, fixture, lost, menu, reward, warning, won, training, confirmation, no_gold, team, level_loading, transition]
	for index: int in bottom_to_top.size() - 1:
		var below := bottom_to_top[index]
		var above := bottom_to_top[index + 1]
		assert_lt(below.view.get_index(), above.view.get_index(), "%s debajo de %s" % [below.name, above.name])
	for widget: ScreenWidget in bottom_to_top:
		assert_false(widget.view.visible, "%s empieza oculta" % widget.name)
	assert_null(factory.get_top_screen())
	assert_true(ScreenFactory.has_screen(&"TeamSelection"), "la selección de equipo, desde la parte 3")
	assert_true(ScreenFactory.has_screen(&"FirstAlienSelection"), "la elección del primer alien, desde la parte 4")
	assert_false(ScreenFactory.has_screen(&"Code"), "el canje de códigos llega en la Fase 3")


func test_continue_is_enabled_only_with_a_saved_game() -> void:
	var menu := _flow.factory.main_menu
	menu.show_faded_in()
	assert_true(menu.is_completely_faded_in())
	assert_true(menu.get_button("play_btn").is_enabled())
	assert_false(menu.get_button("continue_btn").is_enabled(), "sin partida guardada")
	assert_false(menu.get_button("code_btn").is_enabled(), "«Código» llega en la fase 3")
	GameState.new_game(false)
	menu.show_faded_in()
	assert_true(menu.get_button("continue_btn").is_enabled(), "con partida guardada")


## Con el tutorial activo en los datos (como en el original), la partida nueva empieza con Ben en el
## mapa; el reloj y el nivel no se ven hasta elegir reloj.
func test_new_game_saves_and_starts_the_tutorial_on_the_map() -> void:
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	watch_signals(_flow)
	_press(factory.main_menu, "play_btn")
	assert_signal_emitted_with_parameters(_flow, "game_event", [&"NewGameClicked"])
	var profile := GameState.profile
	assert_not_null(profile, "partida nueva")
	assert_true(SaveManager.has_save(), "se guarda al empezar")
	assert_false(profile.tutorial_finished, "con tutorial")
	assert_eq(profile.get_alien_ids().size(), 0, "el primer alien se elige en el tutorial")
	assert_true(factory.simple_transition.view.visible, "transición")
	var map := _open_map()
	_advance_until(func() -> bool: return not factory.simple_transition.view.visible, "fin de la transición")
	assert_false(factory.main_menu.view.visible, "el menú se oculta detrás de la transición")
	assert_eq(factory.get_top_screen(), map)
	assert_eq(_map_text("player_gold_info/gold_number"), str(profile.gold))
	assert_eq(_map_text("player_medals_info/medals/current"), "0")
	assert_eq(_map_text("player_medals_info/medals/max"), str(AlienRegistry.get_tournaments().size()))
	assert_false(map.view.get_child_by_name(&"watch").visible, "el reloj no se ve hasta elegirlo")
	assert_false(map.get_clip("player_lvl_info").visible, "ni el nivel")
	var tutorial := _flow.tutorial
	assert_true(tutorial.is_active())
	assert_eq(tutorial.get_step(), TutorialManager.STEP_INTRODUCTION)
	assert_not_null(tutorial.get_step_view(), "Ben da la bienvenida")
	assert_true(tutorial.get_step_view().visible)


## Con el tutorial apagado en los datos, la partida nueva empieza con el primer alien por defecto y
## todo el mapa disponible.
func test_new_game_without_tutorial_opens_the_whole_map() -> void:
	var config := AlienRegistry.config
	var enabled := config.tutorial_enabled
	config.tutorial_enabled = false
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	_press(factory.main_menu, "play_btn")
	config.tutorial_enabled = enabled
	var profile := GameState.profile
	assert_true(profile.tutorial_finished, "sin tutorial pendiente")
	assert_true(profile.has_alien(AlienRegistry.new_game.default_first_alien.id), "con el primer alien por defecto")
	var map := _open_map()
	assert_false(_flow.tutorial.is_active())
	assert_eq(_map_text("player_lvl_info/level/level_number"), "1")
	for button_name: String in ["shop_btn", "quick_fight_btn", "tournament_btn", "aliens_btn"]:
		assert_true(map.get_button(button_name).is_enabled(), button_name)
		assert_true(map.get_button(button_name).hit_area.pressed.get_connections().size() > 0, "%s responde" % button_name)


func test_new_game_with_a_saved_game_asks_before_erasing_it() -> void:
	var saved := GameState.new_game(false)
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	_press(factory.main_menu, "play_btn")
	var warning := factory.new_game_warning
	assert_true(warning.view.visible, "aviso de partida nueva")
	assert_eq(GameState.profile, saved, "todavía no se borra nada")
	_advance_until(func() -> bool: return warning.is_completely_faded_in(), "aviso abierto")
	assert_eq(factory.get_top_screen(), warning)
	assert_true(factory.main_menu.is_focus_blocked(), "el menú no recibe el foco con el aviso encima")
	assert_eq(warning.get_default_focus(), warning.get_button("cancel_btn").hit_area, "el foco empieza en «Cancelar»")
	_press(warning, "cancel_btn")
	_advance_until(func() -> bool: return not warning.view.visible, "aviso cerrado")
	assert_eq(GameState.profile, saved)
	assert_false(factory.is_created(&"Map"), "se queda en el menú")
	assert_false(factory.main_menu.is_focus_blocked())
	_press(factory.main_menu, "play_btn")
	_advance_until(func() -> bool: return warning.is_completely_faded_in(), "aviso abierto otra vez")
	_press(warning, "accept_btn")
	assert_ne(GameState.profile, saved, "partida nueva")
	_open_map()


func test_continue_loads_the_saved_game() -> void:
	var saved := GameState.new_game(false)
	saved.gold = 777
	assert_true(GameState.save_game())
	GameState.profile = null
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	watch_signals(_flow)
	_press(factory.main_menu, "continue_btn")
	assert_signal_emitted_with_parameters(_flow, "game_event", [&"ContinueClicked"])
	assert_not_null(GameState.profile)
	assert_eq(GameState.profile.gold, 777)
	_open_map()
	assert_eq(_map_text("player_gold_info/gold_number"), "777")


## Con la tecla de premios de prueba llegan, uno detrás de otro, XP para subir de nivel, oro, una carta,
## un alien y un objeto. Cada uno vuela hasta su sitio, el mapa lo muestra y la partida se guarda.
func test_rewards_show_one_by_one_update_the_map_and_save() -> void:
	var profile := GameState.new_game(false)
	var gold_before := profile.gold
	var aliens_before := profile.get_alien_ids().size()
	var map := _flow.factory.map
	map.show_faded_in()
	assert_true(map.is_completely_faded_in())
	assert_true(_flow.debug_grant_rewards(), "premios de prueba")
	var reward := _flow.factory.map_reward
	var kinds: PackedStringArray = []
	for index: int in 5:
		_advance_until(func() -> bool: return reward.is_completely_faded_in(), "ventana de premio %d" % (index + 1))
		assert_eq(_flow.factory.get_top_screen(), reward)
		kinds.append(String(reward.get("_screen_type")))
		_press(reward, "accept_btn")
		_advance(1)
	_advance_until(func() -> bool: return not reward.view.visible, "sin más ventanas de premio")
	# El último premio todavía está volando.
	_advance(90)
	assert_eq(",".join(kinds), "xp,gold,medal,alien,item")
	assert_true(profile.pending_rewards.is_empty(), "no quedan premios pendientes")
	assert_eq(_map_text("player_lvl_info/level/level_number"), "2", "sube de nivel")
	assert_eq(_map_text("player_gold_info/gold_number"), str(gold_before + GameFlow.DEBUG_REWARD_GOLD))
	assert_eq(_map_text("player_medals_info/medals/current"), "1")
	assert_eq(profile.get_alien_ids().size(), aliens_before + 1)
	var saved := SaveManager.load_game()
	assert_true(saved.is_ok(), saved.message)
	assert_eq(int(saved.data["gold"]), profile.gold, "guardado automático")
	assert_true(map.get_button("shop_btn").is_enabled(), "el mapa vuelve a responder")


func test_debug_rewards_need_the_open_map() -> void:
	assert_false(_flow.debug_grant_rewards(), "sin partida")
	GameState.new_game(false)
	assert_false(_flow.debug_grant_rewards(), "sin el mapa abierto")


## La tecla de premios de prueba es la R. F9 y F10 son de la barra de juego del editor de Godot
## (pausar y avanzar un fotograma), que las recibe aunque el juego tenga el foco.
func test_debug_rewards_key_is_r() -> void:
	var profile := GameState.new_game(false)
	_flow.factory.map.show_faded_in()
	for keycode: Key in [KEY_F9, KEY_F10]:
		_flow._unhandled_key_input(_key_event(keycode))
	assert_true(profile.pending_rewards.is_empty(), "F9 y F10 no dan premios")
	assert_false(_flow.factory.is_created(&"MapReward"), "ni abren la ventana de premio")
	_flow._unhandled_key_input(_key_event(GameFlow.DEBUG_REWARDS_KEY))
	assert_eq(GameFlow.DEBUG_REWARDS_KEY, KEY_R)
	assert_true(_flow.factory.is_created(&"MapReward") and _flow.factory.map_reward.view.visible, "R abre la ventana del primer premio")
	assert_false(profile.pending_rewards.is_empty(), "y deja los demás pendientes")


func _key_event(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event
