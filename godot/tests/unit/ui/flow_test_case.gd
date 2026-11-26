class_name FlowTestCase
extends GutTest
## Base de las pruebas del flujo del juego (hito 6): un [GameFlow] en un viewport que no se dibuja,
## el reloj de Flash en modo manual, el sonido silenciado y una carpeta de partidas propia, con las
## ayudas para ir de una pantalla a otra como lo haría el jugador. La usan las pruebas de las
## peleas, del tutorial y del recorrido del juego. (No empieza por «test_», así que GUT no la ejecuta
## sola.)

## Fotogramas de Flash como mucho para llegar a un estado (30 por segundo).
const MAX_FRAMES := 900
## Segundos de tiempo real como mucho para cargar una pelea.
const MAX_LOAD_SECONDS := 60.0

var _flow: GameFlow
var _original_dir: String
var _was_muted: bool = false


## Carpeta de partidas de la prueba; cada archivo de pruebas usa la suya.
func _save_dir() -> String:
	return "user://test_saves_flow"


func before_each() -> void:
	FlashClock.reset(true)
	_was_muted = AudioManager.is_muted()
	AudioManager.set_muted(true)
	_original_dir = SaveManager.save_dir
	SaveManager.save_dir = _save_dir()
	_clear_test_dir()
	GameState.profile = null
	# Las pantallas van en un viewport que no se dibuja: todo se procesa igual, pero las pruebas no
	# dependen de lo rápido que dibuje el equipo (con el renderizador por software, la pelea de
	# verdad no terminaba en dos minutos).
	var viewport := SubViewport.new()
	viewport.size = Vector2i(StageFrame.STAGE_SIZE)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child_autofree(viewport)
	_flow = GameFlow.new()
	_flow.auto_start = false
	viewport.add_child(_flow)
	_flow.initialize()


func after_each() -> void:
	Engine.time_scale = 1.0
	AudioManager.stop_all_sfx()
	AudioManager.stop_music()
	AudioManager.set_muted(_was_muted)
	if _flow != null and is_instance_valid(_flow):
		_flow.destroy_current_battle_game()
	# Las piezas de arte y la pelea se liberan al final del fotograma (queue_free).
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)
	GameState.profile = null
	_clear_test_dir()
	SaveManager.save_dir = _original_dir


func _clear_test_dir() -> void:
	var directory := _save_dir()
	if not DirAccess.dir_exists_absolute(directory):
		return
	for file_name: String in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file_name))
	DirAccess.remove_absolute(directory)


#region Ayudas

func _advance_until(condition: Callable, what: String) -> void:
	for frame: int in MAX_FRAMES:
		if condition.call():
			return
		FlashClip.advance_tree(_flow, 1)
	assert_true(condition.call(), "no se llegó a: " + what)


func _advance(frames: int) -> void:
	FlashClip.advance_tree(_flow, frames)


## Partida nueva sin tutorial con Pyronite y Tetramand de nivel alto, [param gold] de oro y nivel de
## jugador [param level], y el mapa abierto.
func _start(gold: int = 500, level: int = 5) -> PlayerProfile:
	var profile := GameState.new_game(false)
	profile.gold = gold
	profile.xp = AlienRegistry.formulas.player_level_xp(level - 1)
	for alien_id: StringName in [&"Pyronite", &"Tetramand"]:
		Progression.add_alien(profile, AlienRegistry.get_alien(alien_id))
		profile.get_alien(alien_id).xp = AlienRegistry.formulas.alien_level_xp(12)
	_flow.factory.map.show_faded_in()
	return profile


## Pulsa un botón (RollOutBtn) de la pantalla, como un clic.
func _press(widget: ScreenWidget, button_path: String) -> void:
	var button := widget.get_button(button_path)
	assert_not_null(button, button_path)
	if button == null:
		return
	assert_true(button.is_enabled(), "%s activo" % button_path)
	button.hit_area.pressed.emit()


## Zona activa del alien [param alien_id] en la lista de la selección de equipo.
func _option_area(team: TeamSelectionScreen, alien_id: StringName) -> FlashButton:
	for area: FlashButton in team._option_areas:
		if team._alien_of(team._option_areas[area]) == alien_id:
			return area
	return null


func _choose(team: TeamSelectionScreen, aliens: Array[StringName]) -> void:
	for alien_id: StringName in aliens:
		var area := _option_area(team, alien_id)
		assert_not_null(area, String(alien_id))
		if area != null:
			area.pressed.emit()


## Abre la selección de equipo para una pelea rápida desde el mapa.
func _open_quick_battle() -> TeamSelectionScreen:
	var team := _flow.factory.team_selection
	_press(_flow.factory.map, "quick_fight_btn")
	_advance_until(func() -> bool: return team.view.visible and team.is_completely_faded_in(), "selección de equipo")
	return team


## Espera a que la pantalla VS termine de cargar y pulsa «Participar»: empieza la pelea.
func _continue_from_vs() -> void:
	var vs := _flow.factory.level_loading_transition
	_advance_until(func() -> bool: return vs.view.visible and vs.is_completely_faded_in(), "pantalla VS")
	await wait_until(func() -> bool:
		_flow._process(0.0)
		return vs.get_button("continue_btn").is_enabled(), MAX_LOAD_SECONDS, "carga de la pelea")
	_press(vs, "continue_btn")
	_advance_until(func() -> bool: return _flow.battle_screen != null and not _flow.is_paused(), "empieza la pelea")


## Pelea rápida con [param aliens] desde el mapa hasta que empieza.
func _start_quick_battle(aliens: Array[StringName]) -> void:
	var team := _open_quick_battle()
	_choose(team, aliens)
	_press(team, "play_btn")
	await _continue_from_vs()


## Simula el final de la pelea en curso: ganada o perdida.
func _finish_battle(won: bool) -> void:
	var result := BattleResult.new()
	result.winner = 1 if won else 2
	var setup := _flow.battle_game.current_setup
	result.team_size_1 = setup.player_1.team.size()
	result.team_size_2 = setup.player_2.team.size()
	_flow._on_battle_finished(result)


## Abre la selección de torneo y pasa al torneo número [param number].
func _open_tournament(number: int) -> TournamentSelectionScreen:
	var selection := _flow.factory.tournament_selection
	_press(_flow.factory.map, "tournament_btn")
	_advance_until(func() -> bool: return selection.view.visible and selection.is_completely_faded_in(), "selección de torneo")
	while AlienRegistry.get_tournaments().find(selection.get_tournament()) + 1 < number:
		_press(selection, "scrollRight")
	return selection


## Del torneo que se ve hasta el cuadro, con [param aliens].
func _enter_tournament(selection: TournamentSelectionScreen, aliens: Array[StringName]) -> FixtureScreen:
	var team := _flow.factory.team_selection
	_press(selection, "playContainer/accept_btn")
	_advance_until(func() -> bool: return not selection.view.visible and team.view.visible and team.is_completely_faded_in(), "equipo del torneo")
	_choose(team, aliens)
	_press(team, "play_btn")
	var fixture := _flow.factory.fixture
	_advance_until(func() -> bool: return fixture.view.visible and fixture.is_completely_faded_in() and not _flow.factory.simple_transition.view.visible, "cuadro")
	return fixture


func _press_fixture_play(fixture: FixtureScreen) -> void:
	var play := fixture.get_current_fixture().get_node_by_names("play_btn") as FlashRolloutButton
	assert_not_null(play)
	play.hit_area.pressed.emit()


## «Continuar» de la victoria, cuando ya se ve.
func _continue_after_win() -> void:
	var won := _flow.factory.game_won
	_advance_until(func() -> bool: return won.is_completely_faded_in(), "victoria")
	_press(won, "continueBtn")


## La partida guardada, leída del archivo; null si no hay o no se puede leer.
func _saved_profile() -> PlayerProfile:
	var result := SaveManager.load_game()
	return PlayerProfile.from_dict(result.data) if result.is_ok() else null


func _back_on_map() -> bool:
	return _flow.factory.map.view.visible and _flow.battle_game == null and not _flow.factory.simple_transition.view.visible


## Recoge los premios que entrega el mapa, ventana a ventana, hasta que no queda ninguno. Devuelve
## qué fue cada uno («xp», «gold», «medal», «alien» o «item»).
func _collect_map_rewards() -> PackedStringArray:
	var reward := _flow.factory.map_reward
	var kinds: PackedStringArray = []
	for index: int in 10:
		_advance_until(func() -> bool: return (reward.view.visible and reward.is_completely_faded_in()) or (not reward.view.visible and _map_is_settled()), "premio %d o mapa libre" % (index + 1))
		if not reward.view.visible:
			break
		kinds.append(String(reward.get("_screen_type")))
		_press(reward, "accept_btn")
		_advance(1)
	# El último premio todavía vuela hasta su sitio.
	_advance_until(func() -> bool: return not reward.view.visible, "sin ventanas de premio")
	_advance(90)
	return kinds


## El mapa terminó de entrar y ya no tiene premios por entregar.
func _map_is_settled() -> bool:
	var map := _flow.factory.map
	return map.view.visible and map.is_open() and GameState.profile != null and GameState.profile.pending_rewards.is_empty()


## Continúa la partida guardada desde el menú principal y espera al mapa.
func _continue_game() -> MapScreen:
	var menu := _flow.factory.main_menu
	menu.show_faded_in()
	_press(menu, "continue_btn")
	var map := _flow.factory.map
	_advance_until(func() -> bool: return map.view.visible and map.is_completely_faded_in() and not _flow.factory.simple_transition.view.visible, "mapa tras continuar")
	return map

#endregion


#region Tutorial

## Espera a que el tutorial muestre el paso [param step]: su vista (o la vacía, si el paso no tiene)
## y, si tiene, que se vea.
func _advance_until_step(step: int) -> void:
	var tutorial := _flow.tutorial
	_advance_until(func() -> bool:
		if tutorial.get_step() != step or tutorial.get_view() == null:
			return false
		var step_view := tutorial.get_step_view()
		if step_view == null or step_view != tutorial.get_view().get_timeline_children()[step]:
			return false
		return TutorialStep.is_empty_step(step_view) or step_view.visible, "paso %d del tutorial" % step)


## Espera a que el paso del tutorial que se ve deje pulsar su botón de aceptar y lo pulsa.
func _accept_tutorial_step() -> void:
	var tutorial := _flow.tutorial
	_advance_until(func() -> bool: return tutorial.get_default_focus() != null, "botón del paso %d" % tutorial.get_step())
	var area := tutorial.get_default_focus() as FlashButton
	assert_not_null(area, "botón de aceptar del paso %d" % tutorial.get_step())
	if area != null:
		area.pressed.emit()

#endregion
