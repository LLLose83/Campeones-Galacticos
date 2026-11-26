class_name GameFlow
extends Node2D
## Flujo del juego: porta MainApp del original (arranque, eventos entre pantallas y transiciones)
## y la parte de GameManager que crea y continúa la partida y lleva las peleas (hito 6, D-051).
##
## Es la pantalla que muestra la escena principal ([StageFrame]) y dura toda la sesión. Contiene
## las capas del original (LayerFactory), de abajo arriba: la pelea, su HUD, las pantallas
## ([ScreenFactory]), el tutorial y la pantalla de carga.
##
## Las pantallas avisan de lo que pasa con [method on_game_event] y los mismos nombres de evento
## que el original («NewGameClicked», «TeamForQuickBattleSelected», «BattleWon»…), y este nodo
## decide a dónde se va.
##
## Hito 6: el arranque, el menú, la partida nueva, continuar y el mapa (parte 1); las ventanas del
## mapa, que se abren entre ellas, sin eventos (parte 2); las peleas rápidas y los torneos, con la
## pantalla VS, la pausa para salir, la victoria y la derrota (parte 3); el tutorial y los avisos de
## los logros (parte 4).
##
## Tutorial ([TutorialManager]): una partida nueva empieza con él si los datos lo activan. Este nodo
## le dice cuándo se ganó la pelea rápida o la última pelea del torneo (GameManager.CheckTutorial) y
## cuándo se perdió una pelea del torneo, que también lo deja seguir (Battle.BattleIsOver).
##
## Logros (D-054): la lógica los da ([Badges]) y avisa por [signal EventBus.badge_earned]; el aviso
## ([BadgeNotice]) va en su propia capa, encima del tutorial.
##
## Peleas (GameManager): la pelea en curso es un [BattleGame] (lógica) y se muestra en una
## [BattleScreen] en la capa de la pelea. Mientras la pantalla VS tapa el juego se cargan sus
## recursos ([ResourceBatch]) y se prepara; al destaparla, empieza. En pausa (la ventana de salir,
## la victoria o la derrota encima) la pantalla de combate no se procesa: la pelea, sus animaciones y
## sus esperas se quedan quietas.
##
## Guardado automático (D-052): al terminar una pelea (lo gastado y lo ganado), al cobrar la cuota
## de un torneo, al sumar los premios de un torneo ganado y al volver al mapa, también si se
## abandona.

## Una pantalla avisó de un evento (para las pruebas y la depuración).
signal game_event(event_name: StringName)

## Tecla de prueba: premios de ejemplo en el mapa. Solo en compilaciones de depuración.
## No es una tecla de función: al ejecutar el juego desde el editor, la barra de juego de Godot
## (desde la 4.4) usa F9 para pausar el juego y F10 para avanzar un fotograma, aunque el juego
## tenga el foco. Hasta el 2026-11-20 era F9: pausaba el juego y había que pulsarla otra vez.
const DEBUG_REWARDS_KEY: Key = KEY_R
## Oro de los premios de ejemplo.
const DEBUG_REWARD_GOLD: int = 250
## Teclas de prueba de los logros, como las del original con test_badges (MainApp.OnKeyDown): la
## del 1 al 6 muestra el aviso de cada logro, en el orden de los datos, sin darlo ni guardarlo. Solo
## en compilaciones de depuración.
const DEBUG_BADGE_KEYS: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]

## Con false no arranca solo al entrar en el árbol (para las pruebas): hay que llamar a
## [method start_preloader] o a [method initialize].
@export var auto_start: bool = true

## Fábrica de pantallas (UIFactory.Instance).
var factory: ScreenFactory = null
## Tutorial (TutorialManager.Instance).
var tutorial: TutorialManager = TutorialManager.new()
## HUD de la pelea: salir, sonido y pausa (HUDManager.Instance).
var hud_manager: HudManager = null
## Pelea rápida o torneo en curso (GameManager.battleGame); null en el mapa.
var battle_game: BattleGame = null
## Pantalla de la pelea en curso (GameManager.battle); null si no hay.
var battle_screen: BattleScreen = null
## Equipo elegido en la selección de equipo (Player.AliensChosen).
var aliens_chosen: Array[StringName] = []
## Para pruebas y demostraciones: crea quien decide por el jugador 1 en cada pelea (sin argumentos,
## devuelve un [InputProvider]). Vacío: el jugador juega con el HUD.
var player_1_provider_factory: Callable = Callable()
## Aviso de los logros conseguidos.
var badge_notice: BadgeNotice = null

var _battle_layer: Node2D = null
var _hud_layer: Node2D = null
var _tutorial_layer: Node2D = null
var _badge_layer: Node2D = null
var _preloader_layer: Node2D = null
var _preloader: PreloaderScreen = null
## Escenas que cargó la pantalla de carga: se conservan para que abrir una pantalla no espere.
var _preloaded: Dictionary[String, Resource] = {}
var _initialized: bool = false
var _on_transition_fade_in_over: Callable = Callable()
var _on_transition_fade_out_begin: Callable = Callable()
var _on_transition_fade_out_over: Callable = Callable()
## Recursos de la pelea en curso: se conservan hasta volver al mapa (así reintentar no carga nada).
var _battle_batch: ResourceBatch = null
## Pantalla VS que espera la carga (_preloaderTransition).
var _preloader_transition: LevelLoadingTransitionScreen = null
## Resultado de la última pelea terminada.
var _last_result: BattleResult = null
## La pelea está en pausa (GameManager.paused).
var _paused: bool = true


func _init() -> void:
	# Capas de LayerFactory (BACKGROUND … FOREGROUND son la pelea).
	_battle_layer = _add_layer("BattleLayer")
	_hud_layer = _add_layer("HudLayer")
	factory = ScreenFactory.new()
	add_child(factory)
	_tutorial_layer = _add_layer("TutorialLayer")
	tutorial.setup(self, _tutorial_layer)
	factory.overlay = tutorial
	# Capa nueva del remake: los avisos de los logros, encima del tutorial (D-054).
	_badge_layer = _add_layer("BadgeLayer")
	badge_notice = BadgeNotice.new()
	_badge_layer.add_child(badge_notice)
	_preloader_layer = _add_layer("PreloaderLayer")
	set_process(false)


func _ready() -> void:
	if auto_start:
		start_preloader()


func _add_layer(layer_name: String) -> Node2D:
	var layer := Node2D.new()
	layer.name = layer_name
	add_child(layer)
	return layer


#region Arranque (MainApp)

## Muestra la pantalla de carga y carga las pantallas (StartPreloader).
func start_preloader() -> void:
	if _preloader != null or _initialized:
		return
	_preloader = PreloaderScreen.new()
	add_child(_preloader)
	_preloader.load_complete.connect(_on_cache_complete, CONNECT_ONE_SHOT)
	var paths := ScreenFactory.get_scene_paths()
	paths.append(HudManager.SCENE)
	paths.append(TutorialManager.VIEW_SCENE)
	_preloader.start(_preloader_layer, paths)


func _on_cache_complete() -> void:
	_preloaded = _preloader.loaded
	initialize()
	_preloader.animation_end.connect(_on_preloader_animation_end, CONNECT_ONE_SHOT)
	_preloader.fade_out()


## Prepara el juego (Initialize): capas, fábrica de pantallas, HUD de la pelea y tutorial. Lo llama
## la pantalla de carga al terminar; las pruebas pueden llamarlo directamente.
func initialize() -> void:
	if _initialized:
		return
	_initialized = true
	factory.initialize(self)
	hud_manager = HudManager.new()
	add_child(hud_manager)
	hud_manager.initialize(self, _hud_layer)


func _on_preloader_animation_end() -> void:
	var config := AlienRegistry.config
	if config != null and config.skip_menu_intro:
		factory.main_menu.show_faded_in()
	else:
		factory.main_menu.fade_in()
	_preloader.remove()
	_preloader = null

#endregion


#region Transiciones y eventos (MainApp)

## Reproduce una transición y llama a cada función en su momento (PlayTransition): con la pantalla
## ya tapada, al empezar a destaparla y al terminar.
func play_transition(transition: TransitionScreen, on_fade_in_over: Callable = Callable(),
		on_fade_out_begin: Callable = Callable(), on_fade_out_over: Callable = Callable(),
		show_faded_in: bool = false, html_text: String = "", html_text2: String = "",
		silence_music: bool = false) -> void:
	_on_transition_fade_in_over = on_fade_in_over
	_on_transition_fade_out_begin = on_fade_out_begin
	_on_transition_fade_out_over = on_fade_out_over
	if transition == null:
		# Sin transición, el cambio se hace igual.
		_transition_fade_in_over()
		_transition_fade_out_begin()
		_transition_fade_out_over()
		return
	transition.html_text = html_text
	transition.html_text2 = html_text2
	if silence_music:
		# Sfx.PlayMusic(Config.music_id_silence, 1): la música se apaga en un segundo.
		AudioManager.fade_music(1.0)
	if show_faded_in:
		transition.show_faded_in()
	else:
		transition.fade_in()


## Una pantalla avisa de que pasó algo (OnGameEvent). Los eventos sin caso se ignoran, como en el
## original.
func on_game_event(event_name: StringName) -> void:
	game_event.emit(event_name)
	match event_name:
		&"NewGameClicked":
			create_new_player()
			play_transition(factory.simple_transition, factory.main_menu.hide, factory.map.fade_in)
		&"ContinueClicked":
			if create_continue_player():
				play_transition(factory.simple_transition, factory.main_menu.hide, factory.map.fade_in)
		&"BackToMapFromPreloader":
			_battle_load_canceled()
		&"TeamForQuickBattleSelected":
			if create_quick_battle():
				load_prepare_and_start_battle()
		&"TeamForTournamentSelected":
			if create_tournament():
				play_transition(factory.simple_transition, factory.fixture.show_faded_in, _hide_all_for_fixture)
		&"FixturePlayClicked":
			load_prepare_and_start_battle()
		&"StartNextTournamentBattle":
			factory.game_won.hide()
			play_transition(factory.simple_transition, factory.fixture.show_faded_in)
		&"BattleWon":
			toggle_pause(true)
			_apply_battle_win()
			check_tutorial()
			factory.game_won.fade_in()
		&"TournamentFinished":
			play_transition(factory.simple_transition, factory.game_won.hide, factory.fixture.show_faded_in)
		&"GoBackToMapFromBattle":
			play_transition(factory.simple_transition, _go_back_to_map)
		&"BattleLost":
			toggle_pause(true)
			if battle_game != null:
				battle_game.record_loss()
			factory.game_lost.fade_in()
		&"BattleLostPlayClicked":
			play_transition(factory.simple_transition, _restart_battle)
		&"OnExitBtnClick":
			toggle_pause(true, true)
			factory.exit.fade_in()
		&"ExitNoBtnClick":
			factory.exit.fade_out()
			toggle_pause(false)
		&"ExitYesBtnClick":
			factory.exit.fade_out()
			play_transition(factory.simple_transition, _go_back_to_map)
		&"SimpleTransitionFadeInOver", &"LevelLoadingTransitionFadeInOver", &"PostLevelTransitionFadeInOver":
			_transition_fade_in_over()
		&"SimpleTransitionFadeOutBegin", &"LevelLoadingTransitionFadeOutBegin", &"PostLevelTransitionFadeOutBegin":
			_transition_fade_out_begin()
		&"SimpleTransitionFadeOutOver", &"PretLevelTransitionFadeOutOver", &"PostLevelTransitionFadeOutOver":
			_transition_fade_out_over()


# La función guardada se olvida antes de llamarla (el original la olvidaba después): así, si la
# función empieza otra transición, la de la nueva no se pierde.

func _transition_fade_in_over() -> void:
	var callback := _on_transition_fade_in_over
	_on_transition_fade_in_over = Callable()
	if callback.is_valid():
		callback.call()


func _transition_fade_out_begin() -> void:
	var callback := _on_transition_fade_out_begin
	_on_transition_fade_out_begin = Callable()
	if callback.is_valid():
		callback.call()


func _transition_fade_out_over() -> void:
	var callback := _on_transition_fade_out_over
	_on_transition_fade_out_over = Callable()
	if callback.is_valid():
		callback.call()

#endregion


#region Partida (GameManager)

## Empieza una partida nueva (GameManager.CreateNewPlayer).
func create_new_player() -> void:
	GameState.new_game(tutorial.is_available())
	tutorial.initialize()


## Recupera la partida guardada (GameManager.CreateContinuePlayer). Devuelve false si no se pudo.
func create_continue_player() -> bool:
	if not GameState.continue_game():
		return false
	tutorial.initialize()
	return true

#endregion


#region Peleas (GameManager y MainApp)

## Pelea rápida con el equipo elegido (GameManager.CreateQuickBattle). Devuelve false si el equipo
## no vale.
func create_quick_battle() -> bool:
	var profile := GameState.profile
	if profile == null:
		return false
	var check := QuickBattle.check_team(profile, aliens_chosen, tutorial.is_active())
	if check != QuickBattle.TeamResult.OK:
		GameLog.warning("GameFlow: equipo de pelea rápida no válido (%s): %s." % [aliens_chosen, QuickBattle.TeamResult.find_key(check)])
		return false
	destroy_current_battle_game()
	battle_game = BattleGame.create_quick_battle(aliens_chosen)
	return true


## Torneo con el equipo elegido (GameManager.CreateTournament): sortea sus rivales y su cuadro, y
## se lo pasa al cuadro. Devuelve false si el equipo no vale.
func create_tournament() -> bool:
	var profile := GameState.profile
	var tournament := factory.team_selection.tournament
	if profile == null or tournament == null:
		return false
	var check := TournamentRules.check_team(profile, tournament, aliens_chosen)
	if check != TournamentRules.TeamResult.OK:
		GameLog.warning("GameFlow: equipo no válido para %s (%s): %s." % [tournament.id, aliens_chosen, TournamentRules.TeamResult.find_key(check)])
		return false
	destroy_current_battle_game()
	battle_game = BattleGame.create_tournament(profile, tournament, aliens_chosen, GameState.rng, AlienRegistry.formulas)
	factory.fixture.tournament_created(battle_game)
	return true


## Prepara la pelea que toca, abre la pantalla VS y carga lo que necesita
## (LoadPrepareAndStartBattle). Con la pantalla tapada se ocultan el mapa y las ventanas; al
## destaparla empieza la pelea.
func load_prepare_and_start_battle() -> void:
	if battle_game == null or GameState.profile == null:
		return
	battle_game.prepare_battle(GameState.profile, GameState.rng, AlienRegistry.formulas)
	_preloader_transition = factory.level_loading_transition
	if _battle_batch == null:
		_battle_batch = ResourceBatch.new()
	_battle_batch.start(battle_resource_paths(battle_game.current_setup))
	_preloader_transition.batch = _battle_batch
	_preloader_transition.prepare_to_load_level()
	play_transition(_preloader_transition, _hide_all_for_battle, Callable(), start_current_battle)
	set_process(true)


func _process(_delta: float) -> void:
	if _battle_batch == null or _battle_batch.is_canceled():
		set_process(false)
		return
	if _battle_batch.poll():
		set_process(false)
		_on_level_loaded()


## Terminó la carga (OnLevelLoaded): se prepara la pelea y aparece «Participar».
func _on_level_loaded() -> void:
	prepare_battle()
	if _preloader_transition != null:
		_preloader_transition.load_complete()


## Lo que carga la pantalla VS para una pelea: el HUD de combate y sus marcadores, el escenario y
## las animaciones de los aliens de los dos equipos con el logo de su reloj.
static func battle_resource_paths(setup: BattleSetup) -> PackedStringArray:
	var paths := PackedStringArray([BattleHud.HUD_SCENE])
	paths.append_array(BattleHud.MARKER_SCENES)
	if setup == null:
		return paths
	if setup.stage != null and not setup.stage.scene_path.is_empty():
		paths.append(setup.stage.scene_path)
	for side: BattleSideSetup in [setup.player_1, setup.player_2]:
		for spec: AlienSpec in side.team:
			if spec.alien == null or spec.alien.view_path.is_empty() or not ResourceLoader.exists(spec.alien.view_path):
				continue
			var view := load(spec.alien.view_path) as AlienViewData
			if view == null:
				continue
			paths.append(view.frames_path)
			var logo: String = view.watch_logo_paths.get(side.watch_id, "")
			if not logo.is_empty():
				paths.append(logo)
	return paths


## Prepara la pelea actual en la capa de la pelea (GameManager.PrepareBattle): se ve el fondo.
func prepare_battle() -> void:
	_destroy_battle()
	if battle_game == null or battle_game.current_setup == null:
		return
	battle_screen = (load(BattleScreen.SCENE_PATH) as PackedScene).instantiate() as BattleScreen
	_battle_layer.add_child(battle_screen)
	var provider_1: InputProvider = player_1_provider_factory.call() if player_1_provider_factory.is_valid() else null
	battle_screen.prepare(battle_game.current_setup, battle_game.get_music(), provider_1)
	battle_screen.battle_finished.connect(_on_battle_finished)


## Empieza la pelea preparada (GameManager.StartCurrentBattle): el HUD aparece y empieza la
## presentación.
func start_current_battle() -> void:
	if battle_screen == null:
		return
	toggle_pause(false)
	hud_manager.show_hud()
	battle_screen.begin()


## Pausa o reanuda la pelea (TogglePause). Con [param show_pause], el HUD aparece de golpe con el
## cartel de pausa (al abrir la ventana de salir).
func toggle_pause(pause: bool, show_pause: bool = false) -> void:
	if pause == _paused:
		return
	if pause:
		_paused = true
		if battle_screen != null:
			battle_screen.process_mode = Node.PROCESS_MODE_DISABLED
		if show_pause:
			hud_manager.hide_hud(true)
			hud_manager.show_hud(true)
			hud_manager.on_pause()
	else:
		_do_resume()


func _do_resume() -> void:
	if battle_screen != null:
		battle_screen.process_mode = Node.PROCESS_MODE_INHERIT
		FlashClip.skip_missed_ticks(battle_screen)
	hud_manager.on_resume()
	_paused = false


## La pelea está en pausa.
func is_paused() -> bool:
	return _paused


## Se vio el final de la pelea (Battle.BattleIsOver): se ocultan los botones del HUD, se guarda lo
## gastado y se avisa de la victoria o la derrota. Ganar con un alien contra tres o más da el logro
## «Maestro»; perder una pelea del torneo del tutorial también termina ese paso.
func _on_battle_finished(result: BattleResult) -> void:
	_last_result = result
	hud_manager.hide_hud(true)
	var won := result != null and result.player_1_won()
	if won and GameState.profile != null:
		Badges.check_battle_won(GameState.profile, result)
	GameState.save_game()
	if won:
		on_game_event(&"BattleWon")
	else:
		if tutorial.must_show(TutorialManager.STEP_TOURNAMENT):
			tutorial.step_complete(TutorialManager.STEP_TOURNAMENT)
		on_game_event(&"BattleLost")


## El tutorial sigue tras ganar su pelea rápida o la última pelea de su torneo
## (GameManager.CheckTutorial).
func check_tutorial() -> void:
	if not tutorial.is_active() or battle_game == null:
		return
	if not battle_game.is_tournament():
		tutorial.step_complete(TutorialManager.STEP_FIGHT)
	elif battle_game.run.is_last_fight():
		tutorial.step_complete(TutorialManager.STEP_TOURNAMENT)


## Recompensas de la pelea ganada (UIGameWon.UpdateRewards): la XP del jugador y el oro quedan
## pendientes, la XP de aliens se reparte entre el equipo, y se guarda la partida.
func _apply_battle_win() -> void:
	var profile := GameState.profile
	if battle_game == null or profile == null:
		return
	var formulas := AlienRegistry.formulas
	var rewards := battle_game.get_battle_rewards(_last_result, formulas)
	battle_game.last_gains = Rewards.apply_battle_win(profile, battle_game.team, rewards, formulas)
	GameState.save_game()


## «Continuar» en la victoria (GameManager.CheckNextBattle): al mapa tras una pelea rápida; en un
## torneo, al cuadro con la pelea siguiente o, si era la última, con el torneo ganado.
func check_next_battle() -> void:
	if battle_game == null:
		on_game_event(&"GoBackToMapFromBattle")
	elif not battle_game.is_tournament():
		on_game_event(&"GoBackToMapFromBattle")
	elif battle_game.run.is_last_fight():
		battle_game.record_win()
		on_game_event(&"TournamentFinished")
	else:
		_advance_tournament()


## Pasa a la pelea siguiente del torneo (GameManager.AdvanceTournament).
func _advance_tournament() -> void:
	_destroy_battle()
	battle_game.record_win()
	on_game_event(&"StartNextTournamentBattle")


## Cobra la cuota del torneo si toca (UITournamentSelection.ChargeFee, D-023) y guarda la partida.
func charge_tournament_fee() -> void:
	var profile := GameState.profile
	if battle_game == null or profile == null:
		return
	if battle_game.charge_fee(profile, AlienRegistry.rules) > 0:
		GameState.save_game()
		if factory.is_created(&"Map"):
			factory.map.update_player_gold()


## Suma a los pendientes los premios del torneo ganado, una vez, y guarda la partida
## (UIFixture.UpdateRewards).
func add_tournament_rewards() -> void:
	if battle_game != null and GameState.profile != null and battle_game.add_completion_rewards(GameState.profile):
		GameState.save_game()


## «Reintentar» tras perder una pelea rápida (RestartBattle y GameManager.Reset): los mismos
## rivales, sin pantalla VS.
func _restart_battle() -> void:
	factory.game_lost.hide()
	if battle_game == null or GameState.profile == null:
		return
	battle_game.prepare_battle(GameState.profile, GameState.rng, AlienRegistry.formulas)
	prepare_battle()
	start_current_battle()


## Vuelve al mapa (GoBackToMap): se acaba la pelea o el torneo y se guarda la partida.
func _go_back_to_map() -> void:
	destroy_current_battle_game()
	GameState.save_game()
	factory.map.fade_in()
	for screen_id: StringName in [&"GameLost", &"GameWon", &"Fixture"]:
		if factory.is_created(screen_id):
			factory.get_screen(screen_id).hide()


## «Volver» en la pantalla VS (BattleLoadCanceled).
func _battle_load_canceled() -> void:
	set_process(false)
	destroy_current_battle_game()
	play_transition(factory.simple_transition, factory.level_loading_transition.hide, factory.map.fade_in)


func _hide_all_for_battle() -> void:
	for screen_id: StringName in [&"Map", &"TeamSelection", &"Fixture"]:
		if factory.is_created(screen_id):
			factory.get_screen(screen_id).hide()


func _hide_all_for_fixture() -> void:
	for screen_id: StringName in [&"Map", &"TeamSelection"]:
		if factory.is_created(screen_id):
			factory.get_screen(screen_id).hide()


## Termina la pelea rápida o el torneo en curso (DestroyCurrentBattleGame): se quitan la pelea y sus
## recursos.
func destroy_current_battle_game() -> void:
	_destroy_battle()
	battle_game = null
	if _battle_batch != null:
		_battle_batch.cancel()
	_battle_batch = null
	_preloader_transition = null


## Quita la pelea de la capa de la pelea (DestroyBattle).
func _destroy_battle() -> void:
	if battle_screen == null:
		return
	toggle_pause(true)
	if battle_screen.battle_finished.is_connected(_on_battle_finished):
		battle_screen.battle_finished.disconnect(_on_battle_finished)
	battle_screen.get_parent().remove_child(battle_screen)
	battle_screen.queue_free()
	battle_screen = null

#endregion


#region HUD de la pelea (HUDManager)

## Oculta el HUD de la pelea (HUDManager.Hide).
func hide_hud(immediately: bool = false) -> void:
	if hud_manager != null:
		hud_manager.hide_hud(immediately)

#endregion


#region Ayudas de prueba (las teclas de depuración de MainApp.OnKeyDown)

func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == DEBUG_REWARDS_KEY:
		if debug_grant_rewards():
			get_viewport().set_input_as_handled()
	elif DEBUG_BADGE_KEYS.has(key.keycode):
		if debug_show_badge(DEBUG_BADGE_KEYS.find(key.keycode)):
			get_viewport().set_input_as_handled()


## Muestra el aviso del logro número [param index] (desde 0, en el orden de los datos) sin darlo ni
## guardarlo, para ver cómo queda. Devuelve false si no hay ese logro.
func debug_show_badge(index: int) -> bool:
	var badges := AlienRegistry.get_badges()
	if index < 0 or index >= badges.size() or badge_notice == null:
		return false
	badge_notice.show_badge(badges[index].id)
	return true


## Da premios de ejemplo (XP para subir un nivel, oro, la primera carta, un alien y un objeto que
## falten) y los entrega en el mapa, como al volver de una pelea. Solo funciona con el mapa abierto y
## sin ventanas encima, también justo después de cerrar una ([method MapScreen.is_open]). Sirve
## para probar el mapa sin tener que pelear.
func debug_grant_rewards() -> bool:
	var profile := GameState.profile
	if profile == null or not factory.is_created(&"Map"):
		return false
	var map_screen := factory.map
	if factory.get_top_screen() != map_screen or not map_screen.is_open():
		return false
	var pending := profile.pending_rewards
	var formulas := AlienRegistry.formulas
	var level := Progression.player_level(profile, formulas)
	pending.xp += maxi(formulas.player_level_xp(level) - profile.xp, 0) + 10
	pending.gold += DEBUG_REWARD_GOLD
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		if not profile.has_medal(tournament.card_id) and not pending.medals.has(tournament.card_id):
			pending.medals.append(tournament.card_id)
			break
	for alien: AlienData in AlienRegistry.get_available_aliens():
		if not profile.has_alien(alien.id) and not pending.aliens.has(alien.id):
			pending.aliens.append(alien.id)
			break
	var items := AlienRegistry.get_items()
	if not items.is_empty():
		pending.items.append(items[0].id)
	GameState.save_game()
	map_screen.on_fade_in_over()
	return true

#endregion
