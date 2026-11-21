class_name GameFlow
extends Node2D
## Flujo del juego: porta MainApp del original (arranque, eventos entre pantallas y transiciones)
## y la parte de GameManager que crea y continúa la partida (hito 6, D-051).
##
## Es la pantalla que muestra la escena principal ([StageFrame]) y dura toda la sesión. Contiene
## las capas del original (LayerFactory), de abajo arriba: la pelea, su HUD, las pantallas
## ([ScreenFactory]), el tutorial y la pantalla de carga.
##
## Las pantallas avisan de lo que pasa con [method on_game_event] y los mismos nombres de evento
## que el original («NewGameClicked», «ContinueClicked»…), y este nodo decide a dónde se va.
##
## Hito 6: el arranque, el menú, la partida nueva, continuar y el mapa (parte 1); las ventanas del
## mapa (parte 2) se abren entre ellas, sin eventos. Las peleas, los torneos y la salida (partes 3 y
## 4) añaden sus eventos aquí.

## Una pantalla avisó de un evento (para las pruebas y la depuración).
signal game_event(event_name: StringName)

## Tecla de prueba: premios de ejemplo en el mapa. Solo en compilaciones de depuración.
## No es una tecla de función: al ejecutar el juego desde el editor, la barra de juego de Godot
## (desde la 4.4) usa F9 para pausar el juego y F10 para avanzar un fotograma, aunque el juego
## tenga el foco. Hasta el 2026-11-20 era F9: pausaba el juego y había que pulsarla otra vez.
const DEBUG_REWARDS_KEY: Key = KEY_R
## Oro de los premios de ejemplo.
const DEBUG_REWARD_GOLD: int = 250

## Con false no arranca solo al entrar en el árbol (para las pruebas): hay que llamar a
## [method start_preloader] o a [method initialize].
@export var auto_start: bool = true

## Fábrica de pantallas (UIFactory.Instance).
var factory: ScreenFactory = null
## Tutorial (TutorialManager.Instance).
var tutorial: TutorialManager = TutorialManager.new()

var _battle_layer: Node2D = null
var _hud_layer: Node2D = null
var _tutorial_layer: Node2D = null
var _preloader_layer: Node2D = null
var _preloader: PreloaderScreen = null
## Escenas que cargó la pantalla de carga: se conservan para que abrir una pantalla no espere.
var _preloaded: Dictionary[String, Resource] = {}
var _initialized: bool = false
var _on_transition_fade_in_over: Callable = Callable()
var _on_transition_fade_out_begin: Callable = Callable()
var _on_transition_fade_out_over: Callable = Callable()


func _init() -> void:
	# Capas de LayerFactory (BACKGROUND … FOREGROUND son la pelea, parte 3).
	_battle_layer = _add_layer("BattleLayer")
	_hud_layer = _add_layer("HudLayer")
	factory = ScreenFactory.new()
	add_child(factory)
	_tutorial_layer = _add_layer("TutorialLayer")
	_preloader_layer = _add_layer("PreloaderLayer")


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
	_preloader.start(_preloader_layer, ScreenFactory.get_scene_paths())


func _on_cache_complete() -> void:
	_preloaded = _preloader.loaded
	initialize()
	_preloader.animation_end.connect(_on_preloader_animation_end, CONNECT_ONE_SHOT)
	_preloader.fade_out()


## Prepara el juego (Initialize): capas, fábrica de pantallas y tutorial. Lo llama la pantalla de
## carga al terminar; las pruebas pueden llamarlo directamente.
func initialize() -> void:
	if _initialized:
		return
	_initialized = true
	factory.initialize(self)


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
		&"SimpleTransitionFadeInOver", &"LevelLoadingTransitionFadeInOver", &"PostLevelTransitionFadeInOver":
			_transition_fade_in_over()
		&"SimpleTransitionFadeOutBegin", &"LevelLoadingTransitionFadeOutBegin", &"PostLevelTransitionFadeOutBegin":
			_transition_fade_out_begin()
		&"SimpleTransitionFadeOutOver", &"PretLevelTransitionFadeOutOver", &"PostLevelTransitionFadeOutOver":
			_transition_fade_out_over()


# Como el original: primero se llama a la función guardada y después se olvida.

func _transition_fade_in_over() -> void:
	if _on_transition_fade_in_over.is_valid():
		_on_transition_fade_in_over.call()
	_on_transition_fade_in_over = Callable()


func _transition_fade_out_begin() -> void:
	if _on_transition_fade_out_begin.is_valid():
		_on_transition_fade_out_begin.call()
	_on_transition_fade_out_begin = Callable()


func _transition_fade_out_over() -> void:
	if _on_transition_fade_out_over.is_valid():
		_on_transition_fade_out_over.call()
	_on_transition_fade_out_over = Callable()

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


#region HUD de la pelea (HUDManager)

## Oculta el HUD de la pelea (HUDManager.Hide). El HUD llega en la parte 3 del hito 6.
func hide_hud(_immediately: bool = false) -> void:
	pass

#endregion


#region Ayudas de prueba (las teclas de depuración de MainApp.OnKeyDown)

func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == DEBUG_REWARDS_KEY:
		if debug_grant_rewards():
			get_viewport().set_input_as_handled()


## Da premios de ejemplo (XP para subir un nivel, oro, la primera carta, un alien y un objeto que
## falten) y los entrega en el mapa, como al volver de una pelea. Solo funciona con el mapa abierto y
## sin ventanas encima, también justo después de cerrar una ([method MapScreen.is_open]). Sirve
## para probar el mapa antes de que existan las peleas.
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
