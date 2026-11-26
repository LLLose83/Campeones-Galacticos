class_name ScreenFactory
extends Node2D
## Fábrica y capa de las pantallas del juego: porta ui.UIFactory del original (hito 6, D-051).
##
## Cada pantalla se crea la primera vez que se pide y se conserva, oculta, hasta el final. Su vista
## queda en la pila en el orden del original ([constant LAYER_ORDER]), se cree cuando se cree: el
## original las creaba todas al arrancar, en ese orden (UIFactory.Initialize).
##
## Además reparte el ratón, el teclado y el mando entre las pantallas: solo los botones de la que
## está encima reciben el foco, y la primera tecla de dirección o de aceptar enfoca su primer
## botón. Con el ratón no se enfoca nada, como en el HUD de combate (D-048).

## Pantallas en el orden de capas del original, de abajo arriba (también las que todavía no están
## portadas, para que su sitio no cambie).
const LAYER_ORDER: Array[StringName] = [
	&"Exit", &"Map", &"Shop", &"WatchSelection", &"FirstAlienSelection", &"FirstAlienConfirmation",
	&"TournamentSelection", &"CardsScreen", &"Fixture", &"GameLost", &"MainMenu", &"Code",
	&"MapReward", &"NewGameWarning", &"GameWon", &"AlienTraining", &"BuyConfirmation",
	&"NoGoldWarning", &"TeamSelection", &"LevelLoadingTransition", &"SimpleTransition",
]
## Carpeta de las pantallas convertidas.
const ART_DIR: String = "res://assets/sprites/ui/screens"
## Pantallas portadas: la clase que porta la del original…
const SCREEN_SCRIPTS: Dictionary[StringName, String] = {
	&"SimpleTransition": "res://ui/screens/simple_transition_screen.gd",
	&"MainMenu": "res://ui/screens/main_menu_screen.gd",
	&"NewGameWarning": "res://ui/screens/new_game_warning_screen.gd",
	&"Map": "res://ui/screens/map_screen.gd",
	&"MapReward": "res://ui/screens/map_reward_screen.gd",
	&"Shop": "res://ui/screens/shop_screen.gd",
	&"BuyConfirmation": "res://ui/screens/buy_confirmation_screen.gd",
	&"NoGoldWarning": "res://ui/screens/no_gold_screen.gd",
	&"AlienTraining": "res://ui/screens/alien_training_screen.gd",
	&"WatchSelection": "res://ui/screens/watch_selection_screen.gd",
	&"CardsScreen": "res://ui/screens/cards_screen.gd",
	&"TeamSelection": "res://ui/screens/team_selection_screen.gd",
	&"LevelLoadingTransition": "res://ui/screens/level_loading_transition_screen.gd",
	&"Exit": "res://ui/screens/exit_screen.gd",
	&"GameWon": "res://ui/screens/game_won_screen.gd",
	&"GameLost": "res://ui/screens/game_lost_screen.gd",
	&"TournamentSelection": "res://ui/screens/tournament_selection_screen.gd",
	&"Fixture": "res://ui/screens/fixture_screen.gd",
	&"FirstAlienSelection": "res://ui/screens/first_alien_selection_screen.gd",
	&"FirstAlienConfirmation": "res://ui/screens/first_alien_confirmation_screen.gd",
}
## … y su vista: la escena convertida de su SWF.
const SCREEN_SCENES: Dictionary[StringName, String] = {
	&"SimpleTransition": ART_DIR + "/transitions/simple_transition_asset.tscn",
	&"MainMenu": ART_DIR + "/splash/main_menu_asset.tscn",
	&"NewGameWarning": ART_DIR + "/newgamewarningscreen/new_game_warning_asset.tscn",
	&"Map": ART_DIR + "/map/map_asset.tscn",
	&"MapReward": ART_DIR + "/mapreward/map_reward_asset.tscn",
	&"Shop": ART_DIR + "/shopscreen/shop_screen_asset.tscn",
	&"BuyConfirmation": ART_DIR + "/buyscreen/buy_screen_asset.tscn",
	&"NoGoldWarning": ART_DIR + "/nogoldscreen/no_gold_asset.tscn",
	&"AlienTraining": ART_DIR + "/trainaliensscreen/train_aliens_screen_asset.tscn",
	&"WatchSelection": ART_DIR + "/watchselectionscreen/watch_selection_asset.tscn",
	&"CardsScreen": ART_DIR + "/tournamentcardsscreen/tournament_cards_screen_asset.tscn",
	&"TeamSelection": ART_DIR + "/teamselectionscreen/team_selection_screen_asset.tscn",
	&"LevelLoadingTransition": ART_DIR + "/transitions/level_loading_transition_asset.tscn",
	&"Exit": ART_DIR + "/exit/exit_asset.tscn",
	&"GameWon": ART_DIR + "/battlewonscreen/battle_won_screen_asset.tscn",
	&"GameLost": ART_DIR + "/battlelostscreen/game_lost_screen_asset.tscn",
	&"TournamentSelection": ART_DIR + "/tournamentselection/tournament_selection_asset.tscn",
	&"Fixture": ART_DIR + "/tournamentfixture/tournament_fixture_asset.tscn",
	&"FirstAlienSelection": ART_DIR + "/firstalienscreen/first_alien_screen_asset.tscn",
	&"FirstAlienConfirmation": ART_DIR + "/firstalienconfirmation/first_alien_confirmation_asset.tscn",
}
## Acciones de teclado y mando que mueven el foco o pulsan un botón.
const NAVIGATION_ACTIONS: Array[StringName] = [
	&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_accept", &"ui_focus_next", &"ui_focus_prev",
]
## Movimiento mínimo del ratón, en píxeles, para volver al modo de ratón.
const MOUSE_MOVE_THRESHOLD: float = 4.0

## Transición sencilla entre pantallas (UIFactory.SimpleTransition).
var simple_transition: SimpleTransitionScreen:
	get:
		return get_screen(&"SimpleTransition") as SimpleTransitionScreen
var main_menu: MainMenuScreen:
	get:
		return get_screen(&"MainMenu") as MainMenuScreen
var new_game_warning: NewGameWarningScreen:
	get:
		return get_screen(&"NewGameWarning") as NewGameWarningScreen
var map: MapScreen:
	get:
		return get_screen(&"Map") as MapScreen
var map_reward: MapRewardScreen:
	get:
		return get_screen(&"MapReward") as MapRewardScreen
var shop: ShopScreen:
	get:
		return get_screen(&"Shop") as ShopScreen
var buy_confirmation: BuyConfirmationScreen:
	get:
		return get_screen(&"BuyConfirmation") as BuyConfirmationScreen
var no_gold_warning: NoGoldScreen:
	get:
		return get_screen(&"NoGoldWarning") as NoGoldScreen
var alien_training: AlienTrainingScreen:
	get:
		return get_screen(&"AlienTraining") as AlienTrainingScreen
var watch_selection: WatchSelectionScreen:
	get:
		return get_screen(&"WatchSelection") as WatchSelectionScreen
var cards_screen: CardsScreen:
	get:
		return get_screen(&"CardsScreen") as CardsScreen
var team_selection: TeamSelectionScreen:
	get:
		return get_screen(&"TeamSelection") as TeamSelectionScreen
## Pantalla VS antes de cada pelea (UIFactory.LevelLoadingTransition).
var level_loading_transition: LevelLoadingTransitionScreen:
	get:
		return get_screen(&"LevelLoadingTransition") as LevelLoadingTransitionScreen
var exit: ExitScreen:
	get:
		return get_screen(&"Exit") as ExitScreen
var game_won: GameWonScreen:
	get:
		return get_screen(&"GameWon") as GameWonScreen
var game_lost: GameLostScreen:
	get:
		return get_screen(&"GameLost") as GameLostScreen
var tournament_selection: TournamentSelectionScreen:
	get:
		return get_screen(&"TournamentSelection") as TournamentSelectionScreen
var fixture: FixtureScreen:
	get:
		return get_screen(&"Fixture") as FixtureScreen
## Elección del primer alien en el tutorial (UIFactory.FirstAlienSelection).
var first_alien_selection: FirstAlienSelectionScreen:
	get:
		return get_screen(&"FirstAlienSelection") as FirstAlienSelectionScreen
var first_alien_confirmation: FirstAlienConfirmationScreen:
	get:
		return get_screen(&"FirstAlienConfirmation") as FirstAlienConfirmationScreen

## Tutorial, en su capa encima de las pantallas: mientras espera a que se pulse su botón, se queda
## con el teclado y el mando ([method TutorialManager.is_blocking]).
var overlay: TutorialManager = null

var _flow: GameFlow = null
var _widgets: Dictionary[StringName, ScreenWidget] = {}
var _widget_nodes: Node = null
## Se juega con teclado o mando (true) o con ratón (false).
var _keyboard_mode: bool = false


func _init() -> void:
	name = "UiLayer"
	_widget_nodes = Node.new()
	_widget_nodes.name = "Widgets"
	add_child(_widget_nodes)


## Prepara la fábrica (UIFactory.Initialize). El original creaba aquí todas las pantallas; aquí se
## crean al pedirlas.
func initialize(flow: GameFlow) -> void:
	_flow = flow


## true si esa pantalla está portada en esta versión.
static func has_screen(screen_id: StringName) -> bool:
	return SCREEN_SCRIPTS.has(screen_id) and SCREEN_SCENES.has(screen_id)


## Escenas convertidas de todas las pantallas portadas (para la pantalla de carga).
static func get_scene_paths() -> PackedStringArray:
	return PackedStringArray(SCREEN_SCENES.values())


## La pantalla con ese nombre (el de su propiedad en UIFactory); la crea si hace falta. Devuelve
## null si no está portada o no se puede crear.
func get_screen(screen_id: StringName) -> ScreenWidget:
	if _widgets.has(screen_id):
		return _widgets[screen_id]
	if not has_screen(screen_id):
		GameLog.warning("ScreenFactory: la pantalla «%s» no existe en esta versión." % screen_id)
		return null
	var widget := _create_screen(screen_id)
	if widget != null:
		_widgets[screen_id] = widget
	return widget


## true si esa pantalla ya se creó.
func is_created(screen_id: StringName) -> bool:
	return _widgets.has(screen_id)


## La pantalla visible que está más arriba, o null.
func get_top_screen() -> ScreenWidget:
	for index: int in range(LAYER_ORDER.size() - 1, -1, -1):
		var widget: ScreenWidget = _widgets.get(LAYER_ORDER[index])
		if widget != null and widget.view.visible:
			return widget
	return null


func _create_screen(screen_id: StringName) -> ScreenWidget:
	var widget_script := load(SCREEN_SCRIPTS[screen_id]) as GDScript
	var scene := load(SCREEN_SCENES[screen_id]) as PackedScene
	if widget_script == null or scene == null:
		GameLog.error("ScreenFactory: no se pudo cargar la pantalla «%s» (%s, %s)." % [screen_id, SCREEN_SCRIPTS[screen_id], SCREEN_SCENES[screen_id]])
		return null
	var view := scene.instantiate() as FlashClip
	var widget := widget_script.new() as ScreenWidget
	if view == null or widget == null:
		GameLog.error("ScreenFactory: la pantalla «%s» no es un ScreenWidget con una vista FlashClip." % screen_id)
		if view != null:
			view.free()
		if widget != null:
			widget.free()
		return null
	view.name = String(screen_id)
	widget.name = String(screen_id)
	_add_view(screen_id, view)
	_widget_nodes.add_child(widget)
	var layer := LAYER_ORDER.find(screen_id)
	widget.setup(view, _flow, self, layer)
	# Como UIFactory.Initialize: oculta y parada en su primer fotograma.
	widget.hide()
	view.goto_and_stop(1)
	widget.view_visibility_changed.connect(update_focus_scopes)
	update_focus_scopes()
	return widget


## Añade la vista en su sitio de la pila: debajo de la primera pantalla ya creada que va encima.
func _add_view(screen_id: StringName, view: FlashClip) -> void:
	add_child(view)
	var layer := LAYER_ORDER.find(screen_id)
	if layer < 0:
		GameLog.warning("ScreenFactory: «%s» no está en el orden de capas; queda encima." % screen_id)
		return
	for index: int in range(layer + 1, LAYER_ORDER.size()):
		var above: ScreenWidget = _widgets.get(LAYER_ORDER[index])
		if above != null:
			move_child(view, above.view.get_index())
			return


#region Ratón, teclado y mando

## Solo la pantalla visible de más arriba deja enfocar sus botones; ninguna mientras el tutorial
## espera a que se pulse su botón. Se llama sola al mostrar u ocultar una pantalla; el tutorial la
## llama cuando cambia.
func update_focus_scopes() -> void:
	var top := get_top_screen()
	var covered := _is_overlay_blocking()
	for widget: ScreenWidget in _widgets.values():
		if widget.view.visible:
			widget.set_focus_blocked(covered or widget != top)


func _is_overlay_blocking() -> bool:
	return overlay != null and overlay.is_blocking()


func _input(event: InputEvent) -> void:
	var mouse := (event is InputEventMouseButton and event.is_pressed()) \
		or (event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > MOUSE_MOVE_THRESHOLD)
	if mouse:
		if _keyboard_mode:
			_keyboard_mode = false
			var focused := get_viewport().gui_get_focus_owner()
			if focused != null and is_ancestor_of(focused):
				focused.release_focus()
		return
	if not _is_navigation(event):
		return
	_keyboard_mode = true
	# Sin nada enfocado en la pantalla de arriba (o en el tutorial, si espera a que se pulse su
	# botón), la tecla solo enfoca su primer botón.
	var owner_control := get_viewport().gui_get_focus_owner()
	var target: Control = null
	if _is_overlay_blocking():
		if overlay.contains(owner_control):
			return
		target = overlay.get_default_focus()
	else:
		var top := get_top_screen()
		if top == null:
			return
		if owner_control != null and top.view.is_ancestor_of(owner_control):
			return
		target = top.get_default_focus()
	if target != null:
		target.grab_focus()
		get_viewport().set_input_as_handled()


static func _is_navigation(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	for action: StringName in NAVIGATION_ACTIONS:
		if event.is_action(action):
			return true
	return false

#endregion
