extends GutTest
## HUD de combate (hito 5, parte 2): menús según la petición de la pelea, lo que se entrega al
## proveedor del jugador, botones de cambio, iconos de estado, avisos y cartel de habilidad. Usa la
## escena convertida de battlehud.swf y el reloj de Flash en modo manual.

const Helpers := preload("res://tests/unit/logic/battle_test_helpers.gd")

var _hud: BattleHud
var _provider: LocalInputProvider
var _state: BattleState


func before_each() -> void:
	FlashClock.reset(true)


func after_each() -> void:
	# Los menús y el cartel de habilidad suenan: se paran para que ninguno siga sonando al terminar
	# las pruebas (Godot avisaría de un recurso sin liberar al cerrarse).
	AudioManager.stop_all_sfx()
	# Las piezas de arte que se cambian se liberan al final del fotograma (queue_free). Se espera a
	# que se liberen, con el reloj aún parado, para que GUT no las cuente como huérfanas.
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)


#region Ayudas

## HUD con una pelea sin empezar: Pyronite (N6), Tetramand y Kinceleran contra dos rivales.
func _make_hud(inventory: Inventory = null) -> void:
	var team_1: Array[AlienSpec] = [Helpers.player_alien(&"Pyronite", 6), Helpers.player_alien(&"Tetramand", 5), Helpers.player_alien(&"Kinceleran", 4)]
	var team_2: Array[AlienSpec] = [Helpers.rival_alien(&"Methanosian", 5), Helpers.rival_alien(&"Appoplexian", 5)]
	var setup := Helpers.setup(team_1, team_2)
	if inventory != null:
		setup.player_1.inventory = inventory
	setup.player_1.watch_id = &"Watch3"
	_state = BattleEngine.new(setup).state
	_provider = LocalInputProvider.new()
	_hud = BattleHud.new()
	add_child_autofree(_hud)
	_hud.setup(_state, _provider)
	_hud.battle_intro()
	watch_signals(_provider)


func _request(options: Array[PlayerAction], kind: ActionRequest.Kind = ActionRequest.Kind.CHOOSE_ACTION) -> void:
	_provider.request_action(ActionRequest.new(kind, 1, options))


func _node(path: String) -> Node2D:
	return _hud.view.get_node_by_names(path)


func _press(path: String) -> void:
	FlashButton.attach(_node(path)).pressed.emit()


func _advance(ticks: int) -> void:
	FlashClip.advance_tree(_hud, ticks)


## Última acción que recibió el proveedor del jugador.
func _delivered() -> PlayerAction:
	var parameters: Variant = get_signal_parameters(_provider, "action_provided")
	return parameters[0] as PlayerAction if parameters != null else null

#endregion


func test_intro_shows_both_active_aliens() -> void:
	_make_hud()
	assert_eq(_node("P1_alien_info/alienName/alienName_txt").text, tr("PyroniteName"))
	assert_eq(_node("P1_alien_info/levelInfo/levelNumber").text, "6")
	assert_eq(_node("P1_alien_info/levelInfo/levelLabel").text, "LVL", "texto del juego por la clave del nombre (ContenedorTextosDinamicos)")
	var pyronite := _state.side_1.get_active_alien()
	assert_eq(_node("P1_alien_info/hp_value/current").text, str(pyronite.hp))
	assert_eq((_node("P1_alien_info/hp_bar") as FlashClip).get_current_frame(), 101, "barra llena")
	assert_eq(FlashArt.get_piece_path(_node("P1_alien_info/avatarContainer")), AlienRegistry.get_alien(&"Pyronite").get_art(ArtRoles.HUD_AVATAR))
	assert_eq(FlashArt.get_piece_path(_hud.get_alien_marker(1).get_node_by_names("wrist/watch")), AlienRegistry.get_watch(&"Watch3").get_art(ArtRoles.HUD_MARKER))
	assert_eq(_node("ActionsButtons/attack_btn/textContainer/ActionsMenuAttack").text, tr("ActionsMenuAttack"))


func test_request_opens_the_action_buttons() -> void:
	_make_hud()
	assert_true(_hud.is_blocked() == false and not _node("ActionsButtons").visible, "sin petición no hay botones")
	_request([PlayerAction.attack(&"Attack1"), PlayerAction.swap(1)])
	assert_true(_node("ActionsButtons").visible)
	assert_false(_hud.is_blocked())
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_NONE)
	assert_true(_hud.is_swaps_visible(1) and _hud.is_swaps_visible(2), "los botones de cambio entran (BattleState_ActionMenu)")
	assert_false(_hud._pass_button.visible, "pasar solo cuando la petición lo ofrece")


func test_attack_menu_lists_the_skills_of_the_request() -> void:
	_make_hud()
	_request([PlayerAction.attack(&"Attack1")])
	_press("ActionsButtons/attack_btn/hitArea_mc")
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_ATTACK)
	assert_true(_node("AttackMenu").visible)
	var pyronite := AlienRegistry.get_alien(&"Pyronite")
	var first := _node("AttackMenu/option1/base") as FlashClip
	assert_eq(first.get_current_label(), &"attack")
	assert_eq(first.get_node_by_names("optionLabel/optionNameTxt").text, tr(pyronite.get_skill(&"Attack1").name_key))
	assert_eq(first.get_node_by_names("cost/value").text, "--", "sin coste")
	assert_eq(FlashArt.get_piece_path(first.get_child_by_name(&"icon_container")), pyronite.get_art(ArtRoles.hud_attack_icon(1)))
	var second := _node("AttackMenu/option2/base") as FlashClip
	assert_eq(second.get_current_label(), &"attacknomp", "Bola de fuego no está en la petición")
	assert_false(_node("AttackMenu/option2/hitArea_mc").visible)
	var empty := _node("AttackMenu/option3/base") as FlashClip
	assert_eq(empty.get_current_label(), &"attackempty")
	assert_eq(FlashArt.get_piece_path(empty.get_child_by_name(&"icon_container")), BattleHud.EMPTY_SKILL_ICON)
	assert_true(_hud.is_stats_visible(2) and not _hud.is_stats_visible(1), "con los ataques se ven los stats del rival")


func test_choosing_a_skill_delivers_it_and_blocks() -> void:
	_make_hud()
	_request([PlayerAction.attack(&"Attack1"), PlayerAction.attack(&"Attack2")])
	_press("ActionsButtons/attack_btn/hitArea_mc")
	_press("AttackMenu/option2/hitArea_mc")
	assert_signal_emit_count(_provider, "action_provided", 1)
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.attack(&"Attack2")))
	assert_true(_hud.is_blocked())
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_NONE)
	assert_false(_hud.is_swaps_visible(1), "al elegir se van los botones de cambio (Leave de BattleState_ActionMenu)")
	_press("ActionsButtons/attack_btn/hitArea_mc")
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_NONE, "bloqueado no abre menús")


## Elige el primer ataque con los botones y el menú ya en reposo.
func _choose_first_attack(options: Array[PlayerAction]) -> void:
	_request(options)
	_advance(30)
	_press("ActionsButtons/attack_btn/hitArea_mc")
	_advance(30)
	_press("AttackMenu/option1/hitArea_mc")


func test_next_request_before_the_menu_leaves_keeps_the_buttons() -> void:
	_make_hud()
	_choose_first_attack([PlayerAction.attack(&"Attack1")])
	# La pelea resuelve el turno sin animaciones y pide otra acción mientras sale el menú de ataque.
	_request([PlayerAction.attack(&"Attack1")])
	_advance(30)
	var buttons := _node("ActionsButtons") as FlashClip
	assert_true(buttons.visible)
	assert_eq(buttons.get_current_label(), &"idle", "no se desvanecen al acabar de salir el menú")
	assert_false(_node("AttackMenu").visible)
	for button_name: String in ["attack_btn", "defend_btn", "item_btn"]:
		assert_eq((_node("ActionsButtons/" + button_name) as FlashClip).get_current_label(), &"idle", button_name + " vuelve a su estado normal")


func test_replacement_request_before_the_menu_leaves_keeps_the_aliens_menu() -> void:
	_make_hud()
	_choose_first_attack([PlayerAction.attack(&"Attack1")])
	# El alien del jugador cae en ese turno: la pelea pide el siguiente mientras sale el menú de ataque.
	_state.side_1.get_active_alien().hp = 0
	_request([PlayerAction.swap(1), PlayerAction.swap(2)], ActionRequest.Kind.CHOOSE_REPLACEMENT)
	_advance(30)
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_ALIENS_NEXT)
	assert_true(_node("AliensMenu").visible, "el final del menú de ataque no esconde el de aliens")
	assert_false(_node("AttackMenu").visible)
	_press("AliensMenu/option2/hitArea_mc")
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.swap(1)))


func test_menu_opened_before_the_previous_one_leaves_stays_open() -> void:
	_make_hud()
	var options: Array[PlayerAction] = [PlayerAction.attack(&"Attack1"), PlayerAction.defend(&"Defense1")]
	_choose_first_attack(options)
	_request(options)
	# El jugador abre las defensas antes de que acabe de salir el menú de ataque.
	_press("ActionsButtons/defend_btn/hitArea_mc")
	_advance(30)
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_DEFENSE)
	assert_true(_node("DefenseMenu").visible)
	_press("DefenseMenu/option1/hitArea_mc")
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.defend(&"Defense1")))


func test_menu_hider_and_cancel_close_the_menu() -> void:
	_make_hud()
	_request([PlayerAction.defend(&"Defense1")])
	_press("ActionsButtons/defend_btn/hitArea_mc")
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_DEFENSE)
	assert_true(_hud.is_stats_visible(1), "con las defensas se ven los stats propios")
	FlashButton.attach(_node("menuHider_mc")).pressed.emit()
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_NONE)
	assert_false(_node("menuHider_mc").visible)
	assert_true(_hud.is_swaps_visible(1))
	_press("ActionsButtons/defend_btn/hitArea_mc")
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	_hud._unhandled_input(cancel)
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_NONE, "cancelar hace lo mismo que el clic fuera")
	assert_signal_not_emitted(_provider, "action_provided")


func test_items_menu_asks_for_the_target() -> void:
	var inventory := Inventory.new()
	inventory.add(&"Heal_1", 2)
	inventory.add(&"Revive", 1)
	_make_hud(inventory)
	_request([PlayerAction.use_item(&"Heal_1", 0), PlayerAction.use_item(&"Heal_1", 2)])
	_press("ActionsButtons/item_btn/hitArea_mc")
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_ITEM)
	var heal := _node("ItemsMenu/option1/base") as FlashClip
	assert_eq(heal.get_current_label(), &"item")
	assert_eq(heal.get_node_by_names("left/value").text, "2")
	assert_eq((_node("ItemsMenu/option2/base") as FlashClip).get_current_label(), &"unavailable", "Revivir no está en la petición")
	assert_eq((_node("ItemsMenu/option3/base") as FlashClip).get_current_label(), &"empty")
	_press("ItemsMenu/option1/hitArea_mc")
	_advance(30)
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_ALIENS_ITEM, "al terminar de salir el menú de objetos")
	assert_true(_node("AliensMenu/option1/hitArea_mc").visible)
	assert_false(_node("AliensMenu/option2/hitArea_mc").visible, "Tetramand no es objetivo en la petición")
	assert_eq(_node("AliensMenu/option1/base/level/value").text, "6")
	_press("AliensMenu/option3/hitArea_mc")
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.use_item(&"Heal_1", 2)))


func test_replacement_request_opens_the_aliens_menu() -> void:
	_make_hud()
	_state.side_1.get_active_alien().hp = 0
	_request([PlayerAction.swap(1), PlayerAction.swap(2)], ActionRequest.Kind.CHOOSE_REPLACEMENT)
	assert_eq(_hud.get_current_menu(), BattleHud.MENU_ALIENS_NEXT)
	assert_false(_node("ActionsButtons").visible)
	assert_eq((_node("AliensMenu/option1/base") as FlashClip).get_current_label(), &"defeated")
	assert_false(_node("AliensMenu/option1/hitArea_mc").visible)
	assert_eq(_node("AliensMenu/option2/base/level/value").text, "LVL 5")
	_press("AliensMenu/option2/hitArea_mc")
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.swap(1)))


func test_swap_buttons_skip_the_active_alien() -> void:
	_make_hud()
	_state.side_1.active_index = 1
	_request([PlayerAction.swap(0), PlayerAction.swap(2)])
	_hud.update_swap_aliens(1)
	assert_eq(_hud.swap_slot_alien(1, 0).index, 0)
	assert_eq(_hud.swap_slot_alien(1, 1).index, 2)
	assert_null(_hud.swap_slot_alien(1, 2))
	assert_false(_node("swapButtonsP1/alien3").visible, "solo hay dos aliens para cambiar")
	assert_eq(FlashArt.get_piece_path(_node("swapButtonsP1/alien2/container_mc")), AlienRegistry.get_alien(&"Kinceleran").get_art(ArtRoles.HUD_SWAP_FACE))
	_press("swapButtonsP1/alien2/hitArea_mc")
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.swap(2)))


func test_defeated_alien_swap_button_is_off() -> void:
	_make_hud()
	_state.side_1.get_alien(2).hp = 0
	_request([PlayerAction.swap(1)])
	_hud.update_swap_aliens(1)
	_hud.set_swap_buttons_active(true)
	assert_eq((_node("swapButtonsP1/alien2") as FlashClip).get_current_label(), &"defeated")
	assert_false(_node("swapButtonsP1/alien2/hitArea_mc").visible, "derrotado: sin ficha ni clic")
	assert_true(_node("swapButtonsP1/alien1/hitArea_mc").visible)
	_hud.set_swap_buttons_active(false)
	assert_false(_node("swapButtonsP1/alien1/hitArea_mc").visible)


func test_trapped_alien_cannot_swap() -> void:
	_make_hud()
	var own := _state.side_1.get_active_alien()
	Helpers.give_effect(_state, BattleHud.TRAPPED_EFFECT, _state.side_2.get_active_alien(), own, 2)
	_request([PlayerAction.attack(&"Attack1")])
	_hud.update_swap_aliens(1)
	assert_eq((_node("swapButtonsP1/alien1") as FlashClip).get_current_label(), &"trapped")
	_press("swapButtonsP1/alien1/hitArea_mc")
	assert_signal_not_emitted(_provider, "action_provided")


func test_paralyzed_alien_cannot_open_the_attacks() -> void:
	_make_hud()
	Helpers.give_effect(_state, BattleHud.PARALYZE_EFFECT, _state.side_2.get_active_alien(), _state.side_1.get_active_alien(), 2)
	_request([PlayerAction.defend(&"Defense1")])
	assert_eq((_node("ActionsButtons/attack_btn") as FlashClip).get_current_label(), &"blocked")
	assert_false(_node("ActionsButtons/attack_btn/hitArea_mc").visible)
	assert_true(_node("ActionsButtons/defend_btn/hitArea_mc").visible)


func test_pass_button_when_nothing_else_is_possible() -> void:
	_make_hud()
	_request([PlayerAction.pass_turn()])
	assert_true(_hud._pass_button.visible)
	assert_eq(tr(_hud._pass_button.text), "PASAR TURNO", "texto del remake (texts_remake.csv)")
	_hud._pass_button.pressed.emit()
	assert_true(_delivered() != null and _delivered().equals(PlayerAction.pass_turn()))
	assert_false(_hud._pass_button.visible)


func test_cancelled_request_blocks_the_hud() -> void:
	_make_hud()
	_request([PlayerAction.attack(&"Attack1")])
	_provider.cancel_request()
	assert_true(_hud.is_blocked())
	assert_null(_hud.get_request())


func test_bar_frame_follows_the_original() -> void:
	assert_eq(BattleHud.bar_frame(0, 50), 1)
	assert_eq(BattleHud.bar_frame(50, 50), 101)
	assert_eq(BattleHud.bar_frame(1, 3), 35, "ceil(33,3) + 1")
	assert_eq(BattleHud.bar_frame(7, 0), 1, "sin máximo")


func test_stats_affected_by_effects() -> void:
	var courage := AlienRegistry.get_item(&"Courage_1")
	assert_eq(BattleHud.stats_affected_by(courage.effects), [PackedStringArray(["+", "str"])] as Array[PackedStringArray])
	var heal := AlienRegistry.get_item(&"Heal_1")
	assert_eq(BattleHud.stats_affected_by(heal.effects), [PackedStringArray(["+", "hp"])] as Array[PackedStringArray])


func test_effects_hud_adds_hits_and_removes_icons() -> void:
	_make_hud()
	var effects := _hud.get_effects_hud(2)
	assert_false(effects.view.visible)
	var calls: Array[String] = []
	effects.show_new_effect(&"Poison", func() -> void: calls.append("entra"))
	assert_true(effects.view.visible)
	assert_eq(effects.get_shown(0), &"Poison")
	assert_eq(FlashArt.get_piece_path(effects.view.get_node_by_names("effect1/effectContainer")), AlienRegistry.get_effect(&"Poison").get_art(ArtRoles.HUD_ICON))
	_advance(15)
	assert_eq(calls, ["entra"] as Array[String])
	effects.effects_hit([&"Poison", &"Burn"] as Array[StringName], func() -> void: calls.append("golpe"))
	_advance(40)
	assert_eq(calls, ["entra", "golpe"] as Array[String], "Quemar no está: solo espera al de Veneno")
	effects.effects_gone([&"Poison"] as Array[StringName], func() -> void: calls.append("sale"))
	assert_eq(effects.get_effects(), [] as Array[StringName])
	_advance(45)
	assert_eq(calls, ["entra", "golpe", "sale"] as Array[String])
	assert_false(effects.view.visible)
	assert_eq(FlashArt.get_piece_path(effects.view.get_node_by_names("effect1/effectContainer")), EffectsHud.EMPTY_ICON)


func test_effects_displayer_completes_each_display_once() -> void:
	_make_hud()
	var calls: Array[String] = []
	_hud.effects_displayer.show_attack_hit(2, -12, true, func() -> void: calls.append("golpe"))
	_hud.effects_displayer.show_attack_dodged(1, func() -> void: calls.append("esquiva"))
	var notices: Array[EffectsDisplayer.Notice] = [EffectsDisplayer.Notice.new(AlienRegistry.get_effect(&"Poison"), 2), EffectsDisplayer.Notice.new(AlienRegistry.get_effect(&"Heal"), 1)]
	_hud.effects_displayer.show_new_effects(notices, func() -> void: calls.append("efectos"))
	_advance(120)
	calls.sort()
	assert_eq(calls, ["efectos", "esquiva", "golpe"] as Array[String])
	assert_eq(_hud.get_effects_hud(2).get_effects(), [&"Poison"] as Array[StringName], "Veneno es un estado: deja icono")
	assert_eq(_hud.get_effects_hud(1).get_effects(), [] as Array[StringName], "Curar no deja icono")
	var empty: Array[EffectsDisplayer.Notice] = []
	var done := [false]
	_hud.effects_displayer.show_new_effects(empty, func() -> void: done[0] = true)
	assert_true(done[0], "sin nada que mostrar termina en el acto")


func test_skill_displayer_shows_the_alien_face() -> void:
	_make_hud()
	var pyronite := AlienRegistry.get_alien(&"Pyronite")
	var done := [false]
	_hud.skill_displayer.show_skill(pyronite.get_skill(&"Attack2"), 1, pyronite, func() -> void: done[0] = true)
	var view := _hud.skill_displayer.view
	assert_true(view.visible)
	assert_true(view.get_child_by_name(&"attackP1").visible)
	assert_false(view.get_child_by_name(&"defenseP1").visible)
	assert_eq(view.get_node_by_names("attackP1/text/text_txt").text, tr(pyronite.get_skill(&"Attack2").name_key).to_upper())
	assert_eq(FlashArt.get_piece_path(view.get_node_by_names("attackP1/inner_mc")), pyronite.get_art(ArtRoles.HUD_ATTACK_FACE))
	_advance(50)
	assert_true(done[0])
	assert_false(view.visible)


func test_stats_changes_call_back() -> void:
	_make_hud()
	var results: Array = []
	var no_changes: Dictionary[int, Vector3i] = {}
	_hud.secondary_stats_change(no_changes, func(animated: bool) -> void: results.append(animated))
	assert_eq(results, [false], "sin cambios sigue en el acto (sin la espera de un segundo)")
	_hud.get_active_alien(2).hp -= 5
	var primary: Dictionary[int, Vector2i] = {2: Vector2i(-5, 0)}
	_hud.primary_stats_change(primary, func() -> void: results.append("pv"))
	_advance(60)
	await wait_seconds(0.7)
	assert_eq(results, [false, "pv"])
	assert_eq(_node("P2_alien_info/hp_value/current").text, str(_hud.get_active_alien(2).hp))
