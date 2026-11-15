class_name BattleHud
extends Node2D
## HUD de combate (BattleHUD del original; hito 5; D-025, D-046, D-047).
##
## Maneja la escena del HUD convertida de battlehud.swf igual que el original manejaba su clip: busca
## los clips por su nombre, los lleva a sus fotogramas y reproduce sus animaciones. Muestra:
## - el retrato, nivel, PV y MP del alien en combate de cada jugador, y sus stats;
## - los botones de cambio de alien, con su ficha al pasar por encima;
## - los botones de ataque, defensa y objetos, y sus menús (también el de aliens, para elegir a quién
##   se da un objeto o quién entra tras una derrota);
## - los iconos de estado de cada alien ([EffectsHud]), los avisos sobre los aliens
##   ([EffectsDisplayer]) y el cartel de cada habilidad ([SkillDisplayer]).
##
## Las decisiones del jugador 1 llegan por su [LocalInputProvider] (principio 3): cuando la pelea le
## pide una, el HUD muestra los botones con las opciones de la petición, y lo que elige el jugador
## se entrega al proveedor como una [PlayerAction]. El HUD no conoce las reglas: lo que se puede
## elegir es lo que trae la petición. Se usa con ratón, teclado o mando ([FlashButton]); cancelar
## (ui_cancel) cierra el menú abierto.
##
## Lo que muestra de cada alien lo dice [BattleHudAlien]. Quien reproduce los eventos de la pelea
## (la escena de combate) cambia esos valores y pide las animaciones con los métodos públicos, que
## son los del original con los mismos nombres en inglés.
##
## El arte que depende del contenido (retratos, caras, iconos, el reloj) es el que indican sus datos
## ([member ContentData.art], D-047) y se pone con [FlashArt].

## El menú abierto cambió (para pruebas y para la escena de combate).
signal menu_changed(menu: String)

const HUD_SCENE: String = "res://assets/sprites/ui/battlehud/hud_battle_asset.tscn"
const MARKER_SCENES: PackedStringArray = [
	"res://assets/sprites/ui/battlehud/alien_1_marker_asset.tscn",
	"res://assets/sprites/ui/battlehud/alien_2_marker_asset.tscn",
]
## Icono de las opciones sin habilidad (el fotograma «none» del original).
const EMPTY_SKILL_ICON: String = "res://assets/sprites/ui/battlehud/art/skill_icon/none.tscn"
## Unidades del escenario por píxel del original (D-028).
const STAGE_SCALE: float = 2.0
## Estados que el HUD trata aparte, como el original (EffectsFactory).
const PARALYZE_EFFECT: StringName = &"Paralyze"
const TAUNT_EFFECT: StringName = &"Taunt"
const TRAPPED_EFFECT: StringName = &"Trapped"
## Menús (_currentMenuShown del original).
const MENU_NONE: String = ""
const MENU_ATTACK: String = "Attack"
const MENU_DEFENSE: String = "Defense"
const MENU_ITEM: String = "item"
const MENU_ALIENS_ITEM: String = "aliensItem"
const MENU_ALIENS_NEXT: String = "aliensNext"
## Opciones de cada menú y botones de cambio de alien.
const MENU_OPTIONS: int = 4
const SWAP_BUTTONS: int = 3
## Stats secundarios, con los nombres de sus clips.
const STATS: Array[StringName] = [&"str", &"def", &"agl"]
## Duración de los deslizamientos de paneles y fichas (TweenLite del original), en segundos.
const SLIDE_TIME: float = 0.5
const BAR_TIME: float = 0.5
## Último fotograma al que se anima una barra de stat.
const STAT_BAR_MAX_FRAME: int = 102
## Posiciones x de la ficha de un botón de cambio de alien, en píxeles del original
## (onSwapButtonRollOver / onSwapButtonRollOut), para los jugadores 1 y 2.
const SWAP_INFO_SHOWN_X: float = 7.8
const SWAP_INFO_START_X: Array[float] = [-74.0, 81.8]
const SWAP_INFO_HIDDEN_X: Array[float] = [-80.0, 97.8]
## Desplazamiento de los paneles de stats y de los botones de cambio al ocultarse, en píxeles del
## original, si no hay configuración (StatsDeltaX y SwapsDeltaX).
const DEFAULT_STATS_SLIDE: float = 210.0
const DEFAULT_SWAPS_SLIDE: float = 160.0

## La escena del HUD (HUDBattleAsset).
var view: FlashClip
var effects_displayer: EffectsDisplayer
var skill_displayer: SkillDisplayer

var _provider: LocalInputProvider = null
var _request: ActionRequest = null
## Estado de la pelea: para los menús (inventario y habilidades), que se abren cuando no hay
## eventos pendientes.
var _state: BattleState = null
var _teams: Array[Array] = [[], []]
var _active: PackedInt32Array = [0, 0]
var _attack_menu: FlashClip
var _defense_menu: FlashClip
var _items_menu: FlashClip
var _aliens_menu: FlashClip
var _shadow: FlashClip
var _actions_buttons: FlashClip
var _menu_hider: FlashClip
var _infos: Array[FlashClip] = []
var _stats: Array[FlashClip] = []
var _swaps: Array[FlashClip] = []
var _effects_huds: Array[EffectsHud] = []
var _markers: Array[FlashClip] = []
var _blocker: Control
var _pass_button: Button
var _current_menu: String = MENU_NONE
var _current_skills: Array[SkillData] = []
var _inventory_items: Array[ItemData] = []
var _inventory_offset: int = 0
var _item_selected: ItemData = null
var _alien_selected_index: int = 0
var _secondary_stats_affected: bool = false
var _active_menu: FlashClip = null
var _on_menu_out_over: Callable = Callable()
var _attack_button_state: StringName = &"idle"
var _defense_button_state: StringName = &"idle"
var _item_button_state: StringName = &"idle"
var _stats_visible: Array[bool] = [true, true]
var _stats_shown_x: PackedFloat32Array = [0.0, 0.0]
var _stats_hidden_x: PackedFloat32Array = [0.0, 0.0]
var _swaps_visible: Array[bool] = [true, true]
var _swaps_shown_x: PackedFloat32Array = [0.0, 0.0]
var _swaps_hidden_x: PackedFloat32Array = [0.0, 0.0]
## Botón de cambio usable (el buttonMode del original): el alien de ese botón está vivo. Una
## posición por botón: los 3 del jugador 1 y luego los 3 del 2 (ver [method _swap_index]).
var _swap_usable: PackedByteArray = [0, 0, 0, 0, 0, 0]
var _on_stats_update_complete: Callable = Callable()
var _stats_update_passes_flag: bool = false
var _animations_active: int = 0
var _on_item_fx_end: Callable = Callable()
var _tweens: Dictionary[Object, Tween] = {}
## El jugador usa el teclado o el mando (no el ratón): los menús ponen el foco en su primer botón.
var _keyboard_mode: bool = false
## Botón que recibe el foco con teclado o mando en lo que muestra ahora el HUD.
var _focus_target: Control = null


func _ready() -> void:
	if view == null:
		_build()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# Lo que el HUD creó y no está en el árbol (Destroy del original).
		for node: Node in [_markers[0] if _markers.size() > 0 else null, _markers[1] if _markers.size() > 1 else null, _blocker]:
			if node != null and is_instance_valid(node) and node.get_parent() == null:
				node.free()
		if effects_displayer != null:
			effects_displayer.free_orphans()


## Crea el HUD (Initialize del original). Se llama sola al entrar en el árbol.
func _build() -> void:
	var fx_layer := Node2D.new()
	fx_layer.name = "FxLayer"
	add_child(fx_layer)
	view = (load(HUD_SCENE) as PackedScene).instantiate() as FlashClip
	view.name = "HUDBattleAsset"
	add_child(view)
	_attack_menu = view.get_clip(&"AttackMenu")
	_defense_menu = view.get_clip(&"DefenseMenu")
	_items_menu = view.get_clip(&"ItemsMenu")
	_shadow = view.get_clip(&"shadow")
	_shadow.visible = false
	_aliens_menu = view.get_clip(&"AliensMenu")
	_actions_buttons = view.get_clip(&"ActionsButtons")
	_infos = [view.get_clip(&"P1_alien_info"), view.get_clip(&"P2_alien_info")]
	_stats = [view.get_clip(&"P1_alien_stats"), view.get_clip(&"P2_alien_stats")]
	_swaps = [view.get_clip(&"swapButtonsP1"), view.get_clip(&"swapButtonsP2")]
	for scene_path: String in MARKER_SCENES:
		var marker := (load(scene_path) as PackedScene).instantiate() as FlashClip
		marker.name = scene_path.get_file().get_basename().to_pascal_case()
		_markers.append(marker)
	_effects_huds = [EffectsHud.new(view.get_clip(&"effectsHUDPlayer1")), EffectsHud.new(view.get_clip(&"effectsHUDPlayer2"))]
	effects_displayer = EffectsDisplayer.new(self, fx_layer)
	skill_displayer = SkillDisplayer.new(view)
	_blocker = Control.new()
	_blocker.name = "Blocker"
	_blocker.size = Vector2(1920, 1080)
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	# Mientras bloquea, el foco se queda en él: ni el teclado ni el mando llegan a los botones.
	_blocker.focus_mode = Control.FOCUS_ALL
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_blocker.set_focus_neighbor(side, ^".")
	_blocker.focus_next = ^"."
	_blocker.focus_previous = ^"."
	_create_pass_button()
	_init_actions_buttons()
	_init_skill_menus()
	_init_items_menu()
	_init_aliens_menu()
	_init_swap_buttons()
	for menu: FlashClip in [_attack_menu, _defense_menu, _items_menu, _aliens_menu]:
		menu.flash_event.connect(_on_menu_event.bind(menu))
	var config := AlienRegistry.config
	var stats_slide := (config.hud_stats_slide if config != null else DEFAULT_STATS_SLIDE) * STAGE_SCALE
	var swaps_slide := (config.hud_swaps_slide if config != null else DEFAULT_SWAPS_SLIDE) * STAGE_SCALE
	for player: int in [1, 2]:
		var stats := _stats[player - 1].get_child_by_name(&"stats")
		var direction := -1.0 if player == 1 else 1.0
		_stats_shown_x[player - 1] = stats.position.x
		_stats_hidden_x[player - 1] = stats.position.x + stats_slide * direction
		_swaps_shown_x[player - 1] = _swaps[player - 1].position.x
		_swaps_hidden_x[player - 1] = _swaps[player - 1].position.x + swaps_slide * direction
	hide_all()


#region Conexión con la pelea

## Conecta el HUD con la pelea: [param state] para los menús y [param provider], el proveedor del
## jugador 1, para recibir las peticiones y entregar lo que elija (null si el jugador 1 no es local).
## Los aliens que se muestran se toman del estado en este momento.
func setup(state: BattleState, provider: LocalInputProvider) -> void:
	if _provider != null:
		_provider.request_received.disconnect(_on_request_received)
		_provider.request_cancelled.disconnect(_on_request_cancelled)
	_state = state
	_provider = provider
	if _provider != null:
		_provider.request_received.connect(_on_request_received)
		_provider.request_cancelled.connect(_on_request_cancelled)
	for player: int in [1, 2]:
		var team: Array[BattleHudAlien] = []
		var side := state.get_side(player)
		for alien: BattleAlien in side.aliens:
			team.append(BattleHudAlien.from_battle_alien(alien))
		_teams[player - 1] = team
		_active[player - 1] = side.active_index
	var watch := AlienRegistry.get_watch(state.side_1.watch_id)
	var watch_container := _markers[0].get_node_by_names("wrist/watch")
	FlashArt.set_piece(watch_container, watch.get_art(ArtRoles.HUD_MARKER) if watch != null else "")


## Aliens de un jugador tal como los muestra el HUD.
func get_team(player: int) -> Array[BattleHudAlien]:
	var team: Array[BattleHudAlien] = []
	team.assign(_teams[player - 1])
	return team


## Alien [param team_index] de un jugador tal como lo muestra el HUD, o null.
func get_alien(player: int, team_index: int) -> BattleHudAlien:
	var team: Array = _teams[player - 1]
	return team[team_index] as BattleHudAlien if team_index >= 0 and team_index < team.size() else null


## El alien en combate de un jugador, tal como lo muestra el HUD.
func get_active_alien(player: int) -> BattleHudAlien:
	return get_alien(player, _active[player - 1])


## Posición en el equipo del alien en combate que muestra el HUD.
func get_active_index(player: int) -> int:
	return _active[player - 1]


## Cambia el alien en combate que muestra el HUD (al entrar uno nuevo).
func set_active_alien(player: int, team_index: int) -> void:
	_active[player - 1] = team_index


## Copia del estado de la pelea los valores de todos los aliens. Solo vale cuando no hay eventos
## pendientes de mostrar (al pedir una decisión).
func sync_from_state() -> void:
	if _state == null:
		return
	for player: int in [1, 2]:
		var side := _state.get_side(player)
		var team: Array = _teams[player - 1]
		for alien: BattleAlien in side.aliens:
			if alien.index < team.size():
				(team[alien.index] as BattleHudAlien).sync_from(alien)
		_active[player - 1] = side.active_index


## Marcador del alien en turno de un jugador (GetAlienMarker): lo coloca la escena de combate.
func get_alien_marker(player: int) -> FlashClip:
	return _markers[player - 1]


## Iconos de estado de un jugador (GetEffectsHUD).
func get_effects_hud(player: int) -> EffectsHud:
	return _effects_huds[player - 1]


## Menú abierto: MENU_NONE, MENU_ATTACK, MENU_DEFENSE, MENU_ITEM, MENU_ALIENS_ITEM o
## MENU_ALIENS_NEXT.
func get_current_menu() -> String:
	return _current_menu


## Petición del jugador 1 que el HUD está mostrando, o null.
func get_request() -> ActionRequest:
	return _request


## Al pedir la pelea una decisión al jugador 1 se abre el menú de acciones (Enter de
## BattleState_ActionMenu) o, si su alien cayó, el menú para elegir el siguiente.
func _on_request_received(request: ActionRequest) -> void:
	_request = request
	sync_from_state()
	if request.kind == ActionRequest.Kind.CHOOSE_REPLACEMENT:
		show_aliens_menu_for_next_alien()
		return
	set_block(false)
	set_p1_stats_alien_stats(get_active_alien(1))
	set_swap_buttons_active(true)
	set_swaps_visibility(1, true)
	set_swaps_visibility(2, true)
	show_actions_buttons()
	update_p1_actions_menus_active()
	_pass_button.visible = request.allows(PlayerAction.pass_turn())
	_focus_first_action_button()


func _on_request_cancelled() -> void:
	_request = null
	_pass_button.visible = false
	set_block(true)


## Entrega la elección del jugador al proveedor. Antes deja el HUD como el Leave de
## BattleState_ActionMenu: bloqueado y sin los botones de cambio.
func _submit(action: PlayerAction) -> void:
	_pass_button.visible = false
	set_block(true)
	set_swap_buttons_active(false)
	set_swaps_visibility(1, false)
	set_swaps_visibility(2, false)
	if _provider == null or _request == null:
		GameLog.warning("BattleHud: elección sin petición pendiente: %s" % action)
		return
	_request = null
	_provider.submit(action)


func _allows(action: PlayerAction) -> bool:
	return _request != null and _request.allows(action)

#endregion


#region Botones de acción

func _init_actions_buttons() -> void:
	_menu_hider = view.get_clip(&"menuHider_mc")
	_menu_hider.visible = false
	FlashButton.attach(_menu_hider, true).pressed.connect(_on_menu_hider_click)
	for button_name: StringName in [&"attack_btn", &"defend_btn", &"item_btn"]:
		var button_clip := _actions_buttons.get_clip(button_name)
		button_clip.flash_event.connect(_on_action_button_event.bind(button_name))
		var button := FlashButton.attach(button_clip.get_child_by_name(&"hitArea_mc"))
		button.hovered.connect(_on_action_button_over.bind(button_clip))
		button.unhovered.connect(_on_action_button_out.bind(button_clip))
		match button_name:
			&"attack_btn":
				button.pressed.connect(_on_skill_button_click.bind(MENU_ATTACK))
			&"defend_btn":
				button.pressed.connect(_on_skill_button_click.bind(MENU_DEFENSE))
			_:
				button.pressed.connect(_on_items_button_click)


## Botón para pasar el turno cuando no se puede atacar, defender ni cambiar de alien (D-040). El
## original no lo tenía (la pelea se quedaba bloqueada): es un botón provisional con la fuente del
## juego, hasta tener su arte.
func _create_pass_button() -> void:
	_pass_button = Button.new()
	_pass_button.name = "PassTurn"
	_pass_button.text = "BattlePassTurn"
	_pass_button.position = Vector2(1170, 960)
	_pass_button.size = Vector2(300, 70)
	var fonts := FontCatalog.load_default()
	if fonts != null:
		_pass_button.add_theme_font_override(&"font", fonts.get_font("Aldo the Apache"))
	_pass_button.add_theme_font_size_override(&"font_size", 40)
	_pass_button.visible = false
	_pass_button.pressed.connect(_on_pass_pressed)
	view.add_child(_pass_button)


func _on_pass_pressed() -> void:
	if _blocked() or not _allows(PlayerAction.pass_turn()):
		return
	AudioManager.play_sfx(&"ClickSnd")
	_actions_buttons.goto_and_play(&"out")
	_submit(PlayerAction.pass_turn())


func _set_all_player_options_to_idle() -> void:
	if _attack_button_state != &"blocked":
		_attack_button_state = &"idle"
	if _defense_button_state != &"blocked":
		_defense_button_state = &"idle"
	_item_button_state = &"idle"
	_apply_button_states()


func _apply_button_states() -> void:
	_actions_buttons.get_clip(&"attack_btn").goto_and_stop(_attack_button_state)
	_actions_buttons.get_clip(&"defend_btn").goto_and_stop(_defense_button_state)
	_actions_buttons.get_clip(&"item_btn").goto_and_stop(_item_button_state)


func _on_action_button_event(event_name: StringName, button_name: StringName) -> void:
	if event_name != &"outEnd":
		return
	match button_name:
		&"attack_btn":
			_actions_buttons.get_clip(button_name).goto_and_stop(_attack_button_state)
		&"defend_btn":
			_actions_buttons.get_clip(button_name).goto_and_stop(_defense_button_state)
		_:
			_actions_buttons.get_clip(button_name).goto_and_stop(_item_button_state)


func _on_action_button_over(button_clip: FlashClip) -> void:
	if button_clip.get_current_label() != &"idleselected":
		button_clip.goto_and_play(&"over")
		AudioManager.play_sfx(&"RollOverAtkDefItemBtnSnd")


func _on_action_button_out(button_clip: FlashClip) -> void:
	if button_clip.get_current_label() != &"idleselected":
		button_clip.goto_and_play(&"out")


func _on_menu_hider_click() -> void:
	if _active_menu == null or _blocked():
		return
	# Si se cierra mientras sale el menú de objetos, ya no se abre el de elegir a quién se da.
	_on_menu_out_over = Callable()
	_set_all_player_options_to_idle()
	_current_menu = MENU_NONE
	_menu_hider.visible = false
	_active_menu.goto_and_play(&"out")
	_shadow.goto_and_play(&"out")
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	set_swaps_visibility(1, true)
	set_swaps_visibility(2, true)
	menu_changed.emit(_current_menu)
	_focus_first_action_button()


func _unhandled_input(event: InputEvent) -> void:
	# Cancelar hace lo que el clic fuera del menú (solo en los menús que se pueden cerrar).
	if event.is_action_pressed(&"ui_cancel") and _menu_hider.visible and not _blocked():
		get_viewport().set_input_as_handled()
		_on_menu_hider_click()


## Clic en el botón de ataque o de defensa (onAttackButtonClick / onDefenseButtonClick).
func _on_skill_button_click(menu: String) -> void:
	if _blocked():
		return
	if _current_menu != menu:
		_show_actions_menu(menu)
		_items_menu.visible = false
		_aliens_menu.visible = false
		set_stats_visibility(1, menu == MENU_DEFENSE)
		set_stats_visibility(2, menu == MENU_ATTACK)
		set_swaps_visibility(1, false)
		set_swaps_visibility(2, false)
	else:
		_set_all_player_options_to_idle()
		_items_menu.visible = false
		_aliens_menu.visible = false
		_active_menu.goto_and_play(&"out")
		_shadow.goto_and_play(&"out")
		_current_menu = MENU_NONE
		_menu_hider.visible = false
		set_stats_visibility(1, false)
		set_stats_visibility(2, false)
		set_swaps_visibility(1, true)
		set_swaps_visibility(2, true)
		menu_changed.emit(_current_menu)
	AudioManager.play_sfx(&"ClickSnd")


func _on_items_button_click() -> void:
	if _blocked():
		return
	if _current_menu != MENU_ITEM:
		_show_items_menu()
		_aliens_menu.visible = false
		_attack_menu.visible = false
		_defense_menu.visible = false
		set_stats_visibility(1, true)
		set_stats_visibility(2, false)
		set_swaps_visibility(1, false)
		set_swaps_visibility(2, false)
	else:
		_set_all_player_options_to_idle()
		_items_menu.goto_and_play(&"out")
		_shadow.goto_and_play(&"out")
		_attack_menu.visible = false
		_defense_menu.visible = false
		set_stats_visibility(1, false)
		set_stats_visibility(2, false)
		set_swaps_visibility(1, true)
		set_swaps_visibility(2, true)
		_current_menu = MENU_NONE
		_menu_hider.visible = false
		menu_changed.emit(_current_menu)
	AudioManager.play_sfx(&"ClickSnd")


## Muestra los botones de acción (ShowActionsButtons).
func show_actions_buttons() -> void:
	# Al elegir un ataque o una defensa, los botones se desvanecen cuando acaba de salir el menú. Si la
	# pelea vuelve a pedir una acción antes (en la herramienta de prueba, o en un turno sin
	# animaciones), ese desvanecimiento ya no toca: los botones se quedan y vuelven a su estado normal.
	if _on_menu_out_over == _fade_out_actions_buttons:
		_on_menu_out_over = Callable()
		_set_all_player_options_to_idle()
	_actions_buttons.visible = true
	if _actions_buttons.get_current_label() != &"idle":
		AudioManager.play_sfx(&"ActionButtonsIn")
		_actions_buttons.goto_and_play(&"in")
		_set_all_player_options_to_idle()


## Bloquea el ataque si el alien del jugador 1 está paralizado y la defensa si está provocado
## (UpdateP1ActionsMenusActive).
func update_p1_actions_menus_active() -> void:
	var alien := _state.side_1.get_active_alien() if _state != null else null
	var paralyzed := alien != null and alien.has_effect(PARALYZE_EFFECT)
	var taunted := alien != null and alien.has_effect(TAUNT_EFFECT)
	_set_button_blocked(&"attack_btn", paralyzed)
	_attack_button_state = &"blocked" if paralyzed else &"idle"
	_set_button_blocked(&"defend_btn", taunted)
	_defense_button_state = &"blocked" if taunted else &"idle"


func _set_button_blocked(button_name: StringName, blocked: bool) -> void:
	var button_clip := _actions_buttons.get_clip(button_name)
	button_clip.get_child_by_name(&"hitArea_mc").visible = not blocked
	button_clip.goto_and_stop(&"blocked" if blocked else &"idle")


func _focus_first_action_button() -> void:
	for button_name: StringName in [&"attack_btn", &"defend_btn", &"item_btn"]:
		var area := _actions_buttons.get_clip(button_name).get_child_by_name(&"hitArea_mc")
		if area.is_visible_in_tree():
			_set_focus_target(FlashButton.attach(area))
			return
	if _pass_button.visible:
		_set_focus_target(_pass_button)


## Elige el botón que recibe el foco con teclado o mando. Con el ratón no se enfoca nada (los
## botones se verían como si tuvieran el ratón encima, y el original no lo hacía).
func _set_focus_target(control: Control) -> void:
	_focus_target = control
	if _keyboard_mode:
		_grab_focus_target.call_deferred()


func _grab_focus_target() -> void:
	if _blocked() or _focus_target == null or not is_instance_valid(_focus_target):
		return
	if _focus_target.is_visible_in_tree() and _focus_target.focus_mode != Control.FOCUS_NONE:
		_focus_target.grab_focus()


## Distingue si se juega con el ratón o con teclado o mando (para el foco de los menús).
func _input(event: InputEvent) -> void:
	var mouse := (event is InputEventMouseButton and event.is_pressed()) \
		or (event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > 4.0)
	if mouse:
		if _keyboard_mode:
			_keyboard_mode = false
			var focused := get_viewport().gui_get_focus_owner()
			if focused != null and focused != _blocker and view.is_ancestor_of(focused):
				focused.release_focus()
		return
	var navigation := event is InputEventKey or event is InputEventJoypadButton \
		or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5)
	if not navigation or not event.is_pressed() or _keyboard_mode:
		return
	_keyboard_mode = true
	# La primera tecla solo enfoca el botón del menú que se ve.
	if get_viewport().gui_get_focus_owner() == null and not _blocked() and _focus_target != null:
		_grab_focus_target()
		if get_viewport().gui_get_focus_owner() != null:
			get_viewport().set_input_as_handled()

#endregion


#region Menús de ataque y defensa

func _init_skill_menus() -> void:
	for menu: FlashClip in [_attack_menu, _defense_menu]:
		var rest_label := &"attack" if menu == _attack_menu else &"defense"
		for number: int in range(1, MENU_OPTIONS + 1):
			var option := menu.get_clip(StringName("option%d" % number))
			var button := FlashButton.attach(option.get_child_by_name(&"hitArea_mc"))
			button.pressed.connect(_on_option_selected.bind(number - 1))
			button.hovered.connect(_on_option_roll_over.bind(option, number - 1))
			button.unhovered.connect(_on_option_roll_out.bind(option))
			var base := option.get_clip(&"base")
			base.flash_event.connect(_on_option_base_event.bind(base, rest_label))


func _on_option_base_event(event_name: StringName, base: FlashClip, rest_label: StringName) -> void:
	if event_name == &"outEnd":
		base.goto_and_stop(rest_label)


func _on_option_roll_out(option: FlashClip) -> void:
	option.get_clip(&"base").goto_and_play(&"out")
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)


func _on_option_roll_over(option: FlashClip, index: int) -> void:
	option.get_clip(&"base").goto_and_play(&"over")
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)
	AudioManager.play_sfx(&"RollOverSnd")
	if _current_menu == MENU_ITEM or index >= _current_skills.size():
		return
	# Las flechas van en el panel propio con las defensas y en el del rival con los ataques (en el
	# original, también las de los efectos del ataque sobre uno mismo).
	var player := 1 if _current_menu == MENU_DEFENSE else 2
	_show_stats_change_indicators(player, stats_affected_by(_current_skills[index].effects))


func _on_option_selected(index: int) -> void:
	if _blocked() or index >= _current_skills.size():
		return
	var skill := _current_skills[index]
	var action := PlayerAction.attack(skill.id) if skill.is_attack() else PlayerAction.defend(skill.id)
	if not _allows(action):
		return
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	if _current_menu != MENU_ITEM:
		_active_menu.goto_and_play(&"out")
		_on_menu_out_over = _fade_out_actions_buttons
	_current_menu = MENU_NONE
	_menu_hider.visible = false
	_shadow.goto_and_play(&"out")
	AudioManager.play_sfx(&"ClickSnd")
	menu_changed.emit(_current_menu)
	_submit(action)


func _fade_out_actions_buttons() -> void:
	_actions_buttons.goto_and_play(&"out")


## Abre el menú de ataque o de defensa con las habilidades del alien en combate (ShowActionsMenu):
## las que no puede usar salen apagadas y las posiciones sin habilidad, vacías.
func _show_actions_menu(menu: String) -> void:
	_current_menu = menu
	_menu_hider.visible = true
	_attack_menu.visible = false
	_defense_menu.visible = false
	var alien := _state.side_1.get_active_alien()
	var kind := SkillData.Kind.ATTACK if menu == MENU_ATTACK else SkillData.Kind.DEFENSE
	_current_skills.clear()
	for skill: SkillData in alien.skills:
		if skill.kind == kind:
			_current_skills.append(skill)
	if menu == MENU_ATTACK:
		_active_menu = _attack_menu
		_attack_button_state = &"idleselected"
		if _defense_button_state != &"blocked":
			_defense_button_state = &"idlenotselected"
	else:
		_active_menu = _defense_menu
		if _attack_button_state != &"blocked":
			_attack_button_state = &"idlenotselected"
		_defense_button_state = &"idleselected"
	_item_button_state = &"idlenotselected"
	_apply_button_states()
	var base_label := menu.to_lower()
	var first_enabled: FlashButton = null
	for number: int in range(1, MENU_OPTIONS + 1):
		var option := _active_menu.get_clip(StringName("option%d" % number))
		var base := option.get_clip(&"base")
		var hit_area := option.get_child_by_name(&"hitArea_mc")
		var icon := base.get_child_by_name(&"icon_container")
		if number <= _current_skills.size():
			var skill := _current_skills[number - 1]
			var action := PlayerAction.attack(skill.id) if skill.is_attack() else PlayerAction.defend(skill.id)
			# El original solo miraba los MP; la petición dice además si se puede usar.
			var enabled := skill.mp_cost <= alien.mp and _allows(action)
			base.goto_and_stop(StringName(base_label) if enabled else StringName(base_label + "nomp"))
			hit_area.visible = enabled
			# El icono va por la posición en el menú, como en el original (<alien><Attack|Defense><n>).
			var role := ArtRoles.hud_attack_icon(number) if skill.is_attack() else ArtRoles.hud_defense_icon(number)
			FlashArt.set_piece(icon, alien.get_data().get_art(role))
			base.get_clip(&"optionLabel").get_text(&"optionNameTxt").text = SkillDisplayer.tr_skill_name(skill)
			base.get_clip(&"cost").get_text(&"value").text = str(skill.mp_cost) if skill.mp_cost > 0 else "--"
			if enabled and first_enabled == null:
				first_enabled = FlashButton.attach(hit_area)
		else:
			base.goto_and_stop(StringName(base_label + "empty"))
			FlashArt.set_piece(icon, EMPTY_SKILL_ICON)
			hit_area.visible = false
	_active_menu.visible = true
	_active_menu.goto_and_play(&"in")
	AudioManager.play_sfx(&"MenuFadeIn")
	if not _shadow.visible:
		_shadow.visible = true
		_shadow.goto_and_play(&"in")
	menu_changed.emit(_current_menu)
	if first_enabled != null:
		_set_focus_target(first_enabled)


## Stats que cambian los efectos de una habilidad o un objeto (GetStatsAffectedByEffects): pares
## [signo, stat], con signo «+» o «-» y stat «hp», «mp», «str», «def» o «agl».
static func stats_affected_by(applications: Array[EffectApplicationData]) -> Array[PackedStringArray]:
	var result: Array[PackedStringArray] = []
	for application: EffectApplicationData in applications:
		if application == null or application.effect == null:
			continue
		var stat := stat_clip_name(application.effect.affected_stat)
		if not stat.is_empty():
			result.append(PackedStringArray(["-" if application.effect.lowers_stat else "+", stat]))
	return result


## Nombre de un stat en los clips del HUD, o vacío.
static func stat_clip_name(stat: EffectData.Stat) -> String:
	match stat:
		EffectData.Stat.HP:
			return "hp"
		EffectData.Stat.MP:
			return "mp"
		EffectData.Stat.STRENGTH:
			return "str"
		EffectData.Stat.DEFENSE:
			return "def"
		EffectData.Stat.AGILITY:
			return "agl"
	return ""


## Flechas de los stats que cambiaría una habilidad u objeto en el panel de un jugador
## (ShowP1StatsChangeIndicators y la parte de onOptionRollOver).
func _show_stats_change_indicators(player: int, changes: Array[PackedStringArray]) -> void:
	if player == 1:
		_secondary_stats_affected = false
	var stats_clip := _stats[player - 1]
	for change: PackedStringArray in changes:
		var indicator: FlashClip
		if change[1] == "hp" or change[1] == "mp":
			indicator = stats_clip.get_clip(StringName(change[1] + "Indicator"))
		else:
			indicator = stats_clip.get_clip(&"stats").get_clip(StringName(change[1] + "Indicator"))
		if indicator == null:
			continue
		if player == 1:
			_secondary_stats_affected = true
		indicator.goto_and_stop(&"up" if change[0] == "+" else &"down")
		indicator.visible = true


func _hide_stats_indicators(player: int) -> void:
	var stats_clip := _stats[player - 1]
	stats_clip.get_clip(&"hpIndicator").visible = false
	stats_clip.get_clip(&"mpIndicator").visible = false
	var inner := stats_clip.get_clip(&"stats")
	for stat: StringName in STATS:
		inner.get_clip(StringName(stat + "Indicator")).visible = false


## Al terminar de salir un menú (evento menuOutOver de su línea de tiempo) se esconde y se hace lo
## que quedó pendiente. El original escondía el menú activo; aquí se esconde el que avisa, y solo
## deja de ser el activo si lo era: si la pelea pidió otra cosa antes de que acabara de salir (por
## ejemplo, elegir el siguiente alien) o el jugador abrió ya otro menú, ese sigue abierto.
func _on_menu_event(event_name: StringName, menu: FlashClip) -> void:
	if event_name != &"menuOutOver":
		return
	menu.visible = false
	if _active_menu == menu:
		_active_menu = null
	if _on_menu_out_over.is_valid():
		var callback := _on_menu_out_over
		_on_menu_out_over = Callable()
		callback.call()

#endregion


#region Menú de objetos

func _init_items_menu() -> void:
	for button_name: StringName in [&"upBtn", &"downBtn"]:
		var scroll := _items_menu.get_clip(button_name)
		var button := FlashButton.attach(scroll.get_child_by_name(&"hitArea_mc"))
		button.pressed.connect(_on_items_scroll.bind(-1 if button_name == &"upBtn" else 1))
		button.hovered.connect(_on_items_scroll_over.bind(scroll))
		button.unhovered.connect(_on_items_scroll_out.bind(scroll))
	for number: int in range(1, MENU_OPTIONS + 1):
		var option := _items_menu.get_clip(StringName("option%d" % number))
		var button := FlashButton.attach(option.get_child_by_name(&"hitArea_mc"))
		button.pressed.connect(_on_item_selected.bind(number - 1))
		button.hovered.connect(_on_item_roll_over.bind(option, number - 1))
		button.unhovered.connect(_on_item_roll_out.bind(option))
		var base := option.get_clip(&"base")
		base.flash_event.connect(_on_option_base_event.bind(base, &"item"))


func _on_items_scroll_over(scroll: FlashClip) -> void:
	AudioManager.play_sfx(&"RollOverSnd")
	scroll.goto_and_play(&"over")


func _on_items_scroll_out(scroll: FlashClip) -> void:
	scroll.goto_and_play(&"out")


func _on_items_scroll(direction: int) -> void:
	if _blocked():
		return
	AudioManager.play_sfx(&"ScrollUpBtnSnd" if direction < 0 else &"ScrollDownBtnSnd")
	_inventory_offset += direction
	_update_items_scroll()


func _on_item_roll_out(option: FlashClip) -> void:
	option.get_clip(&"base").goto_and_play(&"out")
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)


func _on_item_roll_over(option: FlashClip, index: int) -> void:
	option.get_clip(&"base").goto_and_play(&"over")
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)
	var item_index := _inventory_offset + index
	if item_index < _inventory_items.size():
		_show_stats_change_indicators(1, stats_affected_by(_inventory_items[item_index].effects))
	AudioManager.play_sfx(&"RollOverSnd")


func _on_item_selected(index: int) -> void:
	if _blocked():
		return
	var item_index := _inventory_offset + index
	if item_index >= _inventory_items.size() or not _item_usable(_inventory_items[item_index]):
		return
	AudioManager.play_sfx(&"ClickSnd")
	_item_selected = _inventory_items[item_index]
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	_items_menu.goto_and_play(&"out")
	if _item_selected.targetable:
		_on_menu_out_over = show_aliens_menu_for_item
		return
	_shadow.goto_and_play(&"out")
	_current_menu = MENU_NONE
	_menu_hider.visible = false
	_set_all_player_options_to_idle()
	_alien_selected_index = _active[0]
	menu_changed.emit(_current_menu)
	_submit(PlayerAction.use_item(_item_selected.id, _active[0]))


## Objetos del jugador con unidades, en el orden del inventario (FiltrateItemsWithoutCharges).
func _usable_inventory() -> Array[ItemData]:
	var result: Array[ItemData] = []
	var inventory := _state.side_1.inventory
	for item_id: StringName in inventory.get_item_ids():
		if inventory.get_amount(item_id) <= 0:
			continue
		var item := AlienRegistry.get_item(item_id)
		if item != null:
			result.append(item)
	return result


## true si la petición deja usar el objeto sobre algún alien (CanItemBeUsed).
func _item_usable(item: ItemData) -> bool:
	if _request == null:
		return false
	for option: PlayerAction in _request.options_of_kind(PlayerAction.Kind.USE_ITEM):
		if option.item_id == item.id:
			return true
	return false


func _show_items_menu() -> void:
	_current_menu = MENU_ITEM
	_menu_hider.visible = true
	_inventory_items = _usable_inventory()
	_inventory_offset = 0
	_update_items_scroll()
	_active_menu = _items_menu
	_items_menu.visible = true
	_items_menu.goto_and_play(&"in")
	if _attack_button_state != &"blocked":
		_attack_button_state = &"idlenotselected"
	if _defense_button_state != &"blocked":
		_defense_button_state = &"idlenotselected"
	_item_button_state = &"idleselected"
	_apply_button_states()
	AudioManager.play_sfx(&"MenuFadeIn")
	if not _shadow.visible:
		_shadow.visible = true
		_shadow.goto_and_play(&"in")
	menu_changed.emit(_current_menu)
	for number: int in range(1, MENU_OPTIONS + 1):
		var area := _items_menu.get_clip(StringName("option%d" % number)).get_child_by_name(&"hitArea_mc")
		if area.visible:
			_set_focus_target(FlashButton.attach(area))
			break


func _update_items_scroll() -> void:
	if _inventory_offset + MENU_OPTIONS >= _inventory_items.size():
		_inventory_offset = _inventory_items.size() - MENU_OPTIONS
	if _inventory_offset < 0:
		_inventory_offset = 0
	for number: int in range(1, MENU_OPTIONS + 1):
		var option := _items_menu.get_clip(StringName("option%d" % number))
		var base := option.get_clip(&"base")
		var hit_area := option.get_child_by_name(&"hitArea_mc")
		var icon := base.get_child_by_name(&"icon_container")
		var item_index := _inventory_offset + number - 1
		if item_index < _inventory_items.size():
			var item := _inventory_items[item_index]
			var usable := _item_usable(item)
			base.goto_and_stop(&"item" if usable else &"unavailable")
			hit_area.visible = usable
			FlashArt.set_piece(icon, item.get_art(ArtRoles.HUD_ICON))
			base.get_clip(&"optionLabel").get_text(&"optionNameTxt").text = tr(item.name_key)
			base.get_clip(&"left").get_text(&"value").text = str(_state.side_1.inventory.get_amount(item.id))
		else:
			base.goto_and_stop(&"empty")
			# El fotograma «none» de los iconos de objeto está vacío.
			FlashArt.set_piece(icon, "")
			hit_area.visible = false
	var can_go_up := _inventory_offset > 0
	var can_go_down := _inventory_offset + MENU_OPTIONS < _inventory_items.size()
	for pair: Array in [[&"upBtn", can_go_up], [&"downBtn", can_go_down]]:
		var scroll := _items_menu.get_clip(pair[0])
		scroll.get_clip(&"base").goto_and_stop(&"on" if pair[1] else &"off")
		scroll.get_child_by_name(&"hitArea_mc").visible = pair[1]

#endregion


#region Menú de aliens

func _init_aliens_menu() -> void:
	for number: int in range(1, MENU_OPTIONS + 1):
		var option := _aliens_menu.get_clip(StringName("option%d" % number))
		var button := FlashButton.attach(option.get_child_by_name(&"hitArea_mc"))
		button.pressed.connect(_on_alien_selected.bind(number - 1))
		button.hovered.connect(_on_alien_roll_over.bind(option, number - 1))
		button.unhovered.connect(_on_alien_roll_out.bind(option))
		var base := option.get_clip(&"base")
		base.flash_event.connect(_on_alien_base_event.bind(base, number - 1))


func _on_alien_base_event(event_name: StringName, base: FlashClip, index: int) -> void:
	if event_name != &"outEnd":
		return
	var alien := get_alien(1, index)
	base.goto_and_stop(&"alien" if alien != null and alien.is_alive() else &"defeated")


func _on_alien_roll_out(option: FlashClip) -> void:
	option.get_clip(&"base").goto_and_play(&"out")
	if _current_menu == MENU_ALIENS_ITEM or _current_menu == MENU_ALIENS_NEXT:
		set_stats_visibility(1, false)


func _on_alien_roll_over(option: FlashClip, index: int) -> void:
	option.get_clip(&"base").goto_and_play(&"over")
	var alien := get_alien(1, index)
	if alien != null and alien.is_alive():
		set_p1_stats_alien_stats(alien)
		set_stats_visibility(1, true)
		# El original comprobaba aquí el menú «aliensItems», que no existe (el de objetos es
		# «aliensItem»): las flechas del objeto nunca salían en este menú. Se deja igual.
	AudioManager.play_sfx(&"RollOverSnd")


## Menú de aliens para elegir a quién se da el objeto elegido (ShowAliensMenuForItem). Se pueden
## elegir los que la petición acepta como objetivo de ese objeto.
func show_aliens_menu_for_item() -> void:
	_current_menu = MENU_ALIENS_ITEM
	_menu_hider.visible = true
	_active_menu = _aliens_menu
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	_fill_aliens_menu(true)
	var item_info := _aliens_menu.get_clip(&"item_info")
	item_info.visible = true
	_aliens_menu.get_clip(&"title_mc").get_text(&"titleTxt").text = tr("AliensMenuTitle")
	item_info.get_clip(&"optionLabel").get_text(&"optionNameTxt").text = tr(_item_selected.name_key)
	FlashArt.set_piece(item_info.get_child_by_name(&"icon_container"), _item_selected.get_art(ArtRoles.HUD_ICON))
	_aliens_menu.visible = true
	_aliens_menu.goto_and_play(&"in")
	menu_changed.emit(_current_menu)
	_focus_first_alien_option()


## Menú de aliens para elegir cuál entra tras una derrota (ShowAliensMenuForNextAlien).
func show_aliens_menu_for_next_alien() -> void:
	_current_menu = MENU_ALIENS_NEXT
	_active_menu = _aliens_menu
	set_block(false)
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	set_swaps_visibility(1, false)
	set_swaps_visibility(2, false)
	_fill_aliens_menu(false)
	_aliens_menu.get_clip(&"item_info").visible = false
	_aliens_menu.get_clip(&"title_mc").get_text(&"titleTxt").text = tr("AliensMenuTitleDefeat")
	_actions_buttons.visible = false
	_aliens_menu.visible = true
	_aliens_menu.goto_and_play(&"in")
	menu_changed.emit(_current_menu)
	_focus_first_alien_option()


## Rellena las opciones del menú de aliens. Con [param for_item] se pueden elegir los objetivos
## del objeto que acepta la petición; si no, los aliens que pueden entrar.
func _fill_aliens_menu(for_item: bool) -> void:
	var team: Array = _teams[0]
	for number: int in range(1, MENU_OPTIONS + 1):
		var option := _aliens_menu.get_clip(StringName("option%d" % number))
		var base := option.get_clip(&"base")
		var hit_area := option.get_child_by_name(&"hitArea_mc")
		if number > team.size():
			base.goto_and_stop(&"empty")
			hit_area.visible = false
			continue
		var alien := team[number - 1] as BattleHudAlien
		FlashArt.set_piece(base.get_child_by_name(&"face_container"), alien.data.get_art(ArtRoles.HUD_MENU_FACE))
		base.get_clip(&"alienName").get_text(&"alienNameTxt").text = alien.get_display_name()
		# El original pone el número solo al elegir objetivo y «LVL n» al elegir quién entra.
		base.get_clip(&"level").get_text(&"value").text = str(alien.level) if for_item else "LVL %d" % alien.level
		update_basic_stat_bar(alien.max_hp, alien.hp, base.get_clip(&"hp_value"), base.get_clip(&"hp_bar"))
		update_basic_stat_bar(alien.max_mp, alien.mp, base.get_clip(&"mp_value"), base.get_clip(&"mp_bar"))
		var altered := base.get_child_by_name(&"altered")
		if alien.is_alive():
			base.goto_and_stop(&"alien")
			altered.visible = alien.negative_state
		else:
			base.goto_and_stop(&"defeated")
			altered.visible = false
		var action := PlayerAction.use_item(_item_selected.id, alien.index) if for_item else PlayerAction.swap(alien.index)
		hit_area.visible = _allows(action)


func _focus_first_alien_option() -> void:
	for number: int in range(1, MENU_OPTIONS + 1):
		var area := _aliens_menu.get_clip(StringName("option%d" % number)).get_child_by_name(&"hitArea_mc")
		if area.visible:
			_set_focus_target(FlashButton.attach(area))
			return


func _on_alien_selected(index: int) -> void:
	if _blocked():
		return
	var action := PlayerAction.use_item(_item_selected.id, index) if _current_menu == MENU_ALIENS_ITEM else PlayerAction.swap(index)
	if not _allows(action):
		return
	AudioManager.play_sfx(&"ClickSnd")
	_menu_hider.visible = false
	_set_all_player_options_to_idle()
	_alien_selected_index = index
	var alien := get_alien(1, index)
	if alien != null:
		set_p1_stats_alien_stats(alien)
	if _current_menu != MENU_ALIENS_ITEM:
		_aliens_menu.goto_and_play(&"out")
		set_stats_visibility(1, false)
	_shadow.goto_and_play(&"out")
	_current_menu = MENU_NONE
	menu_changed.emit(_current_menu)
	_submit(action)


## Prepara el HUD para mostrar los efectos de un objeto (SetUpForItemEffects): con
## [param target_on_field] (el objetivo es el alien en combate) el menú de aliens se cierra.
func set_up_for_item_effects(target_on_field: bool) -> void:
	_current_menu = MENU_NONE
	_menu_hider.visible = false
	if target_on_field:
		_aliens_menu.goto_and_play(&"out")
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)
	set_stats_visibility(1, _secondary_stats_affected)
	set_stats_visibility(2, false)


## Cierra el menú de aliens (HideAliensMenu): con su animación de salida salvo que
## [param immediately] lo pida, y luego llama a [param on_done].
func hide_aliens_menu(immediately: bool, on_done: Callable = Callable()) -> void:
	if not immediately:
		_on_menu_out_over = on_done
		_aliens_menu.goto_and_play(&"out")
	elif on_done.is_valid():
		on_done.call()


## Prepara el HUD para un cambio de alien con un objeto (SetUpForItemSwap).
func set_up_for_item_swap() -> void:
	_current_menu = MENU_NONE
	_menu_hider.visible = false
	_aliens_menu.goto_and_play(&"out")
	set_block(true)
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	set_swaps_visibility(1, true)
	set_swaps_visibility(2, true)


## Animación del objeto sobre la opción del alien elegido en el menú de aliens; llama a
## [param on_done] al terminar (showFxOnAlienOption).
func show_fx_on_alien_option(on_done: Callable = Callable()) -> void:
	_on_item_fx_end = on_done
	var option := _aliens_menu.get_clip(StringName("option%d" % (_alien_selected_index + 1)))
	var item_fx := option.get_clip(&"itemFx")
	if not item_fx.flash_event.is_connected(_on_item_fx_event):
		item_fx.flash_event.connect(_on_item_fx_event)
	item_fx.goto_and_play(2)
	var base := option.get_clip(&"base")
	var alien := get_alien(1, _alien_selected_index)
	if alien != null:
		base.get_child_by_name(&"altered").visible = alien.negative_state
	update_swap_aliens(1)
	if alien != null and alien.is_alive():
		base.goto_and_stop(&"alien")


func _on_item_fx_event(event_name: StringName) -> void:
	if event_name != &"itemFxEnd" or not _on_item_fx_end.is_valid():
		return
	var callback := _on_item_fx_end
	_on_item_fx_end = Callable()
	callback.call()

#endregion


#region Botones de cambio de alien

func _init_swap_buttons() -> void:
	for player: int in [1, 2]:
		var swaps := _swaps[player - 1]
		for number: int in range(1, SWAP_BUTTONS + 1):
			var button_clip := swaps.get_clip(StringName("alien%d" % number))
			button_clip.visible = true
			swaps.get_clip(StringName("alien%dInfo" % number)).visible = false
			var area := button_clip.get_child_by_name(&"hitArea_mc")
			area.visible = true
			_swap_usable[_swap_index(player, number - 1)] = 1
			# Los del rival solo enseñan la ficha: no se pulsan ni reciben el foco.
			var button := FlashButton.attach(area, player == 2)
			if player == 1:
				button.pressed.connect(_on_swap_button_click.bind(number - 1))
			button.hovered.connect(_on_swap_button_roll_over.bind(player, number))
			button.unhovered.connect(_on_swap_button_roll_out.bind(player, number))


func _on_swap_button_roll_over(player: int, number: int) -> void:
	var info := _swaps[player - 1].get_clip(StringName("alien%dInfo" % number))
	info.visible = true
	var container := info.get_clip(&"container_mc")
	AudioManager.play_sfx(&"RollOverSnd")
	container.position.x = SWAP_INFO_START_X[player - 1] * STAGE_SCALE
	_tween_x(container, SWAP_INFO_SHOWN_X * STAGE_SCALE, SLIDE_TIME)


func _on_swap_button_roll_out(player: int, number: int) -> void:
	var info := _swaps[player - 1].get_clip(StringName("alien%dInfo" % number))
	info.visible = true
	var container := info.get_clip(&"container_mc")
	var hidden_x := SWAP_INFO_HIDDEN_X[player - 1]
	var duration := absf(hidden_x - container.position.x / STAGE_SCALE) / 100.0 * 0.4
	_tween_x(container, hidden_x * STAGE_SCALE, duration)


## Alien del botón de cambio número [param slot] (desde 0): los botones muestran el equipo en
## orden, saltándose el alien en combate.
func swap_slot_alien(player: int, slot: int) -> BattleHudAlien:
	var active := _active[player - 1]
	var count := 0
	for alien: BattleHudAlien in _teams[player - 1]:
		if alien.index == active:
			continue
		if count == slot:
			return alien
		count += 1
	return null


func _on_swap_button_click(slot: int) -> void:
	# Con un menú abierto los botones de cambio están ocultos (y, en el original, tapados).
	if _blocked() or _current_menu != MENU_NONE:
		return
	var alien := swap_slot_alien(1, slot)
	if alien == null:
		return
	var action := PlayerAction.swap(alien.index)
	# Atrapado (o sin acción posible), el clic no hace nada, como en el original.
	if not _allows(action):
		return
	_attack_menu.visible = false
	_actions_buttons.visible = false
	set_stats_visibility(1, false)
	set_stats_visibility(2, false)
	_current_menu = MENU_NONE
	AudioManager.play_sfx(&"ClickSnd")
	_submit(action)


## Botones de cambio de alien de un jugador (UpdateSwapAliens).
func update_swap_aliens(player: int) -> void:
	var swaps := _swaps[player - 1]
	var active := get_active_alien(player)
	swaps.get_child_by_name(&"aliens_title_mc").visible = _teams[player - 1].size() > 1
	for slot: int in SWAP_BUTTONS:
		var button_clip := swaps.get_clip(StringName("alien%d" % (slot + 1)))
		var info := swaps.get_clip(StringName("alien%dInfo" % (slot + 1)))
		var alien := swap_slot_alien(player, slot)
		if alien == null:
			button_clip.visible = false
			info.visible = false
			continue
		button_clip.visible = true
		info.visible = false
		FlashArt.set_piece(button_clip.get_child_by_name(&"container_mc"), alien.data.get_art(ArtRoles.HUD_SWAP_FACE))
		var altered := button_clip.get_child_by_name(&"altered")
		if not alien.is_alive():
			button_clip.goto_and_stop(&"defeated")
			altered.visible = false
			_swap_usable[_swap_index(player, slot)] = 0
		else:
			button_clip.goto_and_stop(&"trapped" if active != null and active.trapped else &"idle")
			altered.visible = alien.negative_state
			# El original solo lo volvía a activar en el jugador 1; los del rival seguían activos
			# desde el principio (salvo los de aliens derrotados).
			if player == 1:
				_swap_usable[_swap_index(player, slot)] = 1
		_update_swap_info(info.get_clip(&"container_mc"), alien)


func _update_swap_info(container: FlashClip, alien: BattleHudAlien) -> void:
	update_basic_stat_bar(alien.max_hp, alien.hp, container.get_clip(&"hp_value"), container.get_clip(&"hp_bar"))
	update_basic_stat_bar(alien.max_mp, alien.mp, container.get_clip(&"mp_value"), container.get_clip(&"mp_bar"))


## Pone o quita el aspecto de atrapado en los botones de cambio (UpdateSwapAliensTrapped).
func update_swap_aliens_trapped(player: int, trapped: bool) -> void:
	var swaps := _swaps[player - 1]
	for slot: int in SWAP_BUTTONS:
		var button_clip := swaps.get_clip(StringName("alien%d" % (slot + 1)))
		if trapped and button_clip.get_current_label() == &"idle":
			button_clip.goto_and_stop(&"trapped")
		elif not trapped and button_clip.get_current_label() == &"trapped":
			button_clip.goto_and_stop(&"idle")


## Fichas de los botones de cambio de un jugador (UpdateSwapAliensStats).
func update_swap_aliens_stats(player: int) -> void:
	var swaps := _swaps[player - 1]
	for slot: int in SWAP_BUTTONS:
		var alien := swap_slot_alien(player, slot)
		if alien != null:
			_update_swap_info(swaps.get_clip(StringName("alien%dInfo" % (slot + 1))).get_clip(&"container_mc"), alien)


static func _swap_index(player: int, slot: int) -> int:
	return (player - 1) * SWAP_BUTTONS + slot


## Activa o desactiva los botones de cambio usables (SetSwapButtonsActive).
func set_swap_buttons_active(active: bool) -> void:
	for player: int in [1, 2]:
		var swaps := _swaps[player - 1]
		for slot: int in SWAP_BUTTONS:
			var area := swaps.get_clip(StringName("alien%d" % (slot + 1))).get_child_by_name(&"hitArea_mc")
			area.visible = active and _swap_usable[_swap_index(player, slot)] == 1

#endregion


#region Información de los aliens

## Oculta todo (HideAll).
func hide_all() -> void:
	_attack_menu.visible = false
	_defense_menu.visible = false
	_actions_buttons.visible = false
	_items_menu.visible = false
	_aliens_menu.visible = false
	_infos[0].visible = false
	_infos[1].visible = false
	_shadow.visible = false
	_shadow.goto_and_stop(&"idle")
	_pass_button.visible = false
	set_stats_visibility(1, false, true)
	set_stats_visibility(2, false, true)
	set_swaps_visibility(1, false, true)
	set_swaps_visibility(2, false, true)
	_hide_stats_indicators(1)
	_hide_stats_indicators(2)


## Presentación de la pelea (BattleIntro): fichas de los dos aliens y botones de cambio.
func battle_intro() -> void:
	set_up_alien_info(1)
	set_up_alien_info(2)
	update_swap_aliens(1)
	update_swap_aliens(2)
	_infos[0].visible = true
	_infos[1].visible = true


## Ficha y stats del alien en combate de un jugador (SetUpAlienInfo).
func set_up_alien_info(player: int) -> void:
	var alien := get_active_alien(player)
	if alien == null:
		return
	var info := _infos[player - 1]
	FlashArt.set_piece(info.get_child_by_name(&"avatarContainer"), alien.data.get_art(ArtRoles.HUD_AVATAR))
	info.get_clip(&"alienName").get_text(&"alienName_txt").text = alien.get_display_name()
	info.get_clip(&"levelInfo").get_text(&"levelNumber").text = str(alien.level)
	update_basic_stat_bar(alien.max_hp, alien.hp, info.get_clip(&"hp_value"), info.get_clip(&"hp_bar"))
	update_basic_stat_bar(alien.max_mp, alien.mp, info.get_clip(&"mp_value"), info.get_clip(&"mp_bar"))
	_set_stats_panel(player, alien)


## Barras de stats del panel del jugador 1 con los de [param alien] (SetP1StatsAlienStats).
func set_p1_stats_alien_stats(alien: BattleHudAlien) -> void:
	if alien != null:
		_set_stats_panel(1, alien)


func _set_stats_panel(player: int, alien: BattleHudAlien) -> void:
	var stats := _stats[player - 1].get_clip(&"stats")
	for stat: StringName in STATS:
		update_stat_bar(alien.get_max_stat(stat), alien.get_stat(stat), stats.get_clip(StringName(stat + "_value")), stats.get_clip(StringName(stat + "Bar")))


## Muestra u oculta (deslizando) el panel de stats de un jugador (SetStatsVisibility).
func set_stats_visibility(player: int, shown: bool, immediately: bool = false) -> void:
	if _stats_visible[player - 1] == shown:
		return
	_stats_visible[player - 1] = shown
	var stats := _stats[player - 1].get_child_by_name(&"stats")
	var target := _stats_shown_x[player - 1] if shown else _stats_hidden_x[player - 1]
	_kill_tween(stats)
	if immediately:
		stats.position.x = target
	else:
		_tween_x(stats, target, SLIDE_TIME)
	_hide_stats_indicators(player)


## true si el panel de stats del jugador está a la vista (o entrando).
func is_stats_visible(player: int) -> bool:
	return _stats_visible[player - 1]


## Muestra u oculta (deslizando) los botones de cambio de un jugador (SetSwapsVisibility). Ocultos,
## los del jugador 1 no reciben el foco.
func set_swaps_visibility(player: int, shown: bool, immediately: bool = false) -> void:
	if _swaps_visible[player - 1] == shown:
		return
	_swaps_visible[player - 1] = shown
	var swaps := _swaps[player - 1]
	var target := _swaps_shown_x[player - 1] if shown else _swaps_hidden_x[player - 1]
	_kill_tween(swaps)
	if immediately:
		swaps.position.x = target
	else:
		_tween_x(swaps, target, SLIDE_TIME)
	if player == 1:
		for number: int in range(1, SWAP_BUTTONS + 1):
			var area := swaps.get_clip(StringName("alien%d" % number)).get_child_by_name(&"hitArea_mc")
			FlashButton.attach(area).focus_mode = Control.FOCUS_ALL if shown else Control.FOCUS_NONE


## true si los botones de cambio del jugador están a la vista (o entrando).
func is_swaps_visible(player: int) -> bool:
	return _swaps_visible[player - 1]


## Texto y fotograma de una barra de PV o MP (UpdateBasicStatBar). Con [param animate], la barra va
## hasta su fotograma en medio segundo con el sonido de subir o bajar, y luego llama a
## [param on_done] (también si ya estaba en su sitio).
func update_basic_stat_bar(max_value: int, value: int, value_clip: FlashClip, bar: FlashClip, animate: bool = false, on_done: Callable = Callable()) -> void:
	_set_bar_texts(value_clip, value, max_value)
	var frame := bar_frame(value, max_value)
	if not animate:
		bar.goto_and_stop(frame)
		return
	_animate_bar(bar, frame, BAR_TIME, on_done)


## Igual con una barra de stat (UpdateStatBar): animada, no pasa del fotograma 102 y tarda 1,5 s por
## cada 100 fotogramas de recorrido.
func update_stat_bar(max_value: int, value: int, value_clip: FlashClip, bar: FlashClip, animate: bool = false, on_done: Callable = Callable()) -> void:
	_set_bar_texts(value_clip, value, max_value)
	var frame := bar_frame(value, max_value)
	if not animate:
		bar.goto_and_stop(frame)
		return
	frame = mini(frame, STAT_BAR_MAX_FRAME)
	_animate_bar(bar, frame, 1.5 * absf(frame - bar.get_current_frame()) / 100.0, on_done)


func _animate_bar(bar: FlashClip, frame: int, duration: float, on_done: Callable) -> void:
	if frame == bar.get_current_frame():
		if on_done.is_valid():
			on_done.call()
		return
	AudioManager.play_sfx(&"BarUpSnd" if frame > bar.get_current_frame() else &"BarDownSnd")
	_tween_frame(bar, frame, duration, on_done)


## Fotograma de una barra: ceil(valor / máximo × 100) + 1, como el original.
static func bar_frame(value: int, max_value: int) -> int:
	if max_value <= 0:
		return 1
	return ceili(float(value) / float(max_value) * 100.0) + 1


static func _set_bar_texts(value_clip: FlashClip, value: int, max_value: int) -> void:
	value_clip.get_text(&"current").text = str(value)
	value_clip.get_text(&"max").text = str(max_value)


## Anima la barra de PV de un jugador hasta los PV de su alien en combate (AnimateHPBar).
func animate_hp_bar(player: int, on_done: Callable = Callable()) -> void:
	var alien := get_active_alien(player)
	var info := _infos[player - 1]
	update_basic_stat_bar(alien.max_hp, alien.hp, info.get_clip(&"hp_value"), info.get_clip(&"hp_bar"), true, on_done)


## Igual con la barra de MP (AnimateMPBar).
func animate_mp_bar(player: int, on_done: Callable = Callable()) -> void:
	var alien := get_active_alien(player)
	var info := _infos[player - 1]
	update_basic_stat_bar(alien.max_mp, alien.mp, info.get_clip(&"mp_value"), info.get_clip(&"mp_bar"), true, on_done)


## Anima la barra de un stat (&"str", &"def" o &"agl") de un jugador, con su destello de subir o
## bajar según el signo de [param delta] (AnimateStatBar). [param alien] es el del panel; si es
## null, el que está en combate.
func animate_stat_bar(player: int, stat: StringName, delta: int, on_done: Callable = Callable(), alien: BattleHudAlien = null) -> void:
	if alien == null:
		alien = get_active_alien(player)
	var stats := _stats[player - 1].get_clip(&"stats")
	var fx := stats.get_clip(StringName(stat + "FxMc"))
	if fx != null:
		fx.goto_and_stop(&"good" if delta > 0 else &"bad")
	update_stat_bar(alien.get_max_stat(stat), alien.get_stat(stat), stats.get_clip(StringName(stat + "_value")), stats.get_clip(StringName(stat + "Bar")), true, on_done)


## Cambios de PV y MP de los aliens en combate, con sus carteles y sus barras
## (PrimaryStatsChange). [param changes]: por jugador, Vector2i(cambio de PV, cambio de MP); los
## valores nuevos ya están en sus [BattleHudAlien]. Llama a [param on_done] (sin argumentos) al
## acabar.
func primary_stats_change(changes: Dictionary[int, Vector2i], on_done: Callable = Callable()) -> void:
	_begin_stats_update(6, on_done, false)
	for player: int in [1, 2]:
		_update_primary_stats(player, changes.get(player, Vector2i.ZERO))


## Lo mismo con un objeto sobre el alien [param team_index] del jugador [param player]
## (PrimaryStatsChangeByItem): en su ficha si está en combate ([param on_field]) o en su opción del
## menú de aliens si no.
func primary_stats_change_by_item(player: int, team_index: int, change: Vector2i, on_field: bool, on_done: Callable = Callable()) -> void:
	if on_field:
		_begin_stats_update(3, on_done, false)
		_update_primary_stats(player, change)
	else:
		_begin_stats_update(2, on_done, false)
		_update_primary_stats_on_menu(player, team_index, change)


func _update_primary_stats(player: int, change: Vector2i) -> void:
	if change == Vector2i.ZERO:
		_animations_active -= 3
		if _animations_active == 0:
			_complete_stats_update(false)
		return
	effects_displayer.show_primary_stats_change(player, change.x, change.y, _on_animation_complete)
	if change.x != 0:
		animate_hp_bar(player, _on_animation_complete)
	else:
		_animations_active -= 1
	if change.y != 0:
		animate_mp_bar(player, _on_animation_complete)
	else:
		_animations_active -= 1


func _update_primary_stats_on_menu(player: int, team_index: int, change: Vector2i) -> void:
	var alien := get_alien(player, team_index)
	if change == Vector2i.ZERO or alien == null:
		_animations_active -= 2
		if _animations_active == 0:
			_complete_stats_update(false)
		return
	var base := _aliens_menu.get_clip(StringName("option%d" % (_alien_selected_index + 1))).get_clip(&"base")
	if change.x != 0:
		update_basic_stat_bar(alien.max_hp, alien.hp, base.get_clip(&"hp_value"), base.get_clip(&"hp_bar"), true, _on_animation_complete)
	else:
		_animations_active -= 1
	if change.y != 0:
		update_basic_stat_bar(alien.max_mp, alien.mp, base.get_clip(&"mp_value"), base.get_clip(&"mp_bar"), true, _on_animation_complete)
	else:
		_animations_active -= 1


## Cambios de FUERZA, DEFENSA y AGILIDAD de los aliens en combate, con sus carteles y sus barras
## (SecondaryStatsChange). [param changes]: por jugador, Vector3i(fuerza, defensa, agilidad); los
## valores nuevos ya están en sus [BattleHudAlien]. Llama a [param on_done] con un argumento: true
## si hubo algo que animar (el original esperaba entonces un segundo antes de seguir).
func secondary_stats_change(changes: Dictionary[int, Vector3i], on_done: Callable = Callable()) -> void:
	_begin_stats_update(7, on_done, true)
	var change_1: Vector3i = changes.get(1, Vector3i.ZERO)
	var change_2: Vector3i = changes.get(2, Vector3i.ZERO)
	if change_1 == Vector3i.ZERO and change_2 == Vector3i.ZERO:
		_animations_active = 0
		_complete_stats_update(false)
		return
	set_stats_visibility(1, change_1 != Vector3i.ZERO)
	set_stats_visibility(2, change_2 != Vector3i.ZERO)
	effects_displayer.show_stats_change(change_1, change_2, _on_animation_complete)
	for player: int in [1, 2]:
		var change := change_1 if player == 1 else change_2
		for axis: int in 3:
			if change[axis] != 0:
				animate_stat_bar(player, STATS[axis], change[axis], _on_animation_complete)
			else:
				_animations_active -= 1
	if _animations_active == 0:
		_complete_stats_update(false)


## Lo mismo con un objeto sobre el alien [param team_index] del jugador [param player]
## (SecondaryStatsChangeByItem). Con [param show_fx] (el objetivo está en combate) salen también
## los carteles. Llama a [param on_done] con un argumento, como [method secondary_stats_change].
func secondary_stats_change_by_item(player: int, team_index: int, change: Vector3i, show_fx: bool, on_done: Callable = Callable()) -> void:
	_begin_stats_update(3, on_done, true)
	if change == Vector3i.ZERO:
		_animations_active = 0
		_complete_stats_update(false)
		return
	set_stats_visibility(player, true)
	set_swaps_visibility(player, false)
	if show_fx:
		_animations_active += 1
		effects_displayer.show_stats_change(change if player == 1 else Vector3i.ZERO, change if player == 2 else Vector3i.ZERO, _on_animation_complete)
	var alien := get_alien(player, team_index)
	for axis: int in 3:
		if change[axis] != 0:
			animate_stat_bar(player, STATS[axis], change[axis], _on_animation_complete, alien)
		else:
			_animations_active -= 1
	if _animations_active == 0:
		_complete_stats_update(false)


func _begin_stats_update(animations: int, on_done: Callable, passes_flag: bool) -> void:
	_animations_active = animations
	_on_stats_update_complete = on_done
	_stats_update_passes_flag = passes_flag


func _on_animation_complete() -> void:
	_animations_active -= 1
	if _animations_active <= 0:
		_complete_stats_update(true)


func _complete_stats_update(animated: bool) -> void:
	if not _on_stats_update_complete.is_valid():
		return
	var callback := _on_stats_update_complete
	_on_stats_update_complete = Callable()
	if _stats_update_passes_flag:
		callback.call(animated)
	else:
		callback.call()

#endregion


#region Bloqueo y animaciones

## Bloquea (o desbloquea) el HUD mientras la pelea muestra lo que pasa (SetBlock).
func set_block(blocked: bool) -> void:
	if blocked:
		if _blocker.get_parent() == null:
			view.add_child(_blocker)
		else:
			view.move_child(_blocker, -1)
		_grab_blocker_focus.call_deferred()
	elif _blocker.get_parent() != null:
		if _blocker.has_focus():
			_blocker.release_focus()
		_blocker.get_parent().remove_child(_blocker)


func _grab_blocker_focus() -> void:
	if _blocker.is_inside_tree():
		_blocker.grab_focus()


## true si el HUD está bloqueado.
func is_blocked() -> bool:
	return _blocked()


func _blocked() -> bool:
	return _blocker.get_parent() != null


## Oculta el HUD y los marcadores (HideView).
func hide_view() -> void:
	view.visible = false
	for marker: FlashClip in _markers:
		marker.visible = false


func _tween_x(node: Node2D, target: float, duration: float) -> void:
	_kill_tween(node)
	# TweenLite usa por defecto una curva cuadrática que frena al final.
	var tween := create_tween()
	tween.tween_property(node, ^"position:x", target, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tweens[node] = tween


## Lleva un clip hasta un fotograma de forma lineal (TweenLite con «frame», que redondea el
## fotograma en cada paso).
func _tween_frame(clip: FlashClip, frame: int, duration: float, on_done: Callable) -> void:
	_kill_tween(clip)
	var tween := create_tween()
	tween.tween_method(func(value: float) -> void: clip.goto_and_stop(roundi(value)), float(clip.get_current_frame()), float(frame), duration)
	if on_done.is_valid():
		tween.tween_callback(on_done)
	_tweens[clip] = tween


func _kill_tween(node: Object) -> void:
	var tween: Tween = _tweens.get(node)
	if tween != null and tween.is_valid():
		tween.kill()
	_tweens.erase(node)

#endregion
