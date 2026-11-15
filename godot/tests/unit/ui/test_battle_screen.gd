extends GutTest
## Pantalla de combate (hito 5, parte 3): una pelea entera de la IA contra la IA y un turno del
## jugador con el HUD (objetos sobre el alien en combate y en el banquillo, Omnitrix y ataque). Las
## peleas van aceleradas con Engine.time_scale, sin sonido y sin dibujarse. Ninguna espera del
## presentador puede quedarse sin terminar (su vigilante avisaría en el registro).

const Helpers := preload("res://tests/unit/logic/battle_test_helpers.gd")
const TIME_SCALE: float = 20.0
## Tiempo real máximo de cada espera de la prueba.
const MAX_WAIT: float = 30.0

var _screen: BattleScreen
var _finished: Array[BattleResult] = []
var _kinds: Array[BattleEvent.Kind] = []
var _was_muted: bool = false


func before_each() -> void:
	_was_muted = AudioManager.is_muted()
	AudioManager.set_muted(true)
	Engine.time_scale = TIME_SCALE
	_finished.clear()
	_kinds.clear()
	GameLog.start_capture()


func after_each() -> void:
	Engine.time_scale = 1.0
	GameLog.stop_capture()
	AudioManager.stop_music()
	AudioManager.stop_all_sfx()
	AudioManager.set_muted(_was_muted)
	# Lo que se libera al final del fotograma, antes de contar los nodos huérfanos.
	await get_tree().process_frame
	await get_tree().process_frame


func _start(team_1: Array[AlienSpec], team_2: Array[AlienSpec], provider_1: InputProvider = null, inventory: Inventory = null, seed_value: int = 3) -> void:
	var setup := Helpers.setup(team_1, team_2, seed_value)
	setup.stage = AlienRegistry.get_stages()[0]
	setup.player_2.emergency_item = AlienRegistry.rules.ai_emergency_item
	if inventory != null:
		setup.player_1.inventory = inventory
	# La pantalla va en un viewport que no se dibuja: todo se procesa igual, pero la prueba no
	# depende de lo rápido que dibuje el equipo.
	var viewport := SubViewport.new()
	viewport.size = Vector2i(StageFrame.STAGE_SIZE)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child_autofree(viewport)
	_screen = (load(BattleScreen.SCENE_PATH) as PackedScene).instantiate() as BattleScreen
	viewport.add_child(_screen)
	_screen.battle_finished.connect(func(result: BattleResult) -> void: _finished.append(result))
	_screen.start(setup, &"", provider_1)
	_screen.runner.advanced.connect(func(events: Array[BattleEvent]) -> void:
		for event: BattleEvent in events:
			_kinds.append(event.kind))


func _presenter_warnings() -> int:
	var entries := GameLog.stop_capture()
	GameLog.start_capture()
	return GameLog.count_entries(entries, GameLog.Level.WARNING, "BattlePresenter")


func _press(path: String) -> void:
	FlashButton.attach(_screen.hud.view.get_node_by_names(path)).pressed.emit()


## Espera a que el HUD reciba la siguiente petición de la pelea.
func _wait_request() -> bool:
	await wait_until(func() -> bool: return _screen.hud.get_request() != null, MAX_WAIT, "petición del jugador")
	return _screen.hud.get_request() != null


## Usa el objeto [param item_id] sobre el alien [param target] con los menús del HUD.
func _use_item(item_id: StringName, target: int) -> void:
	var hud := _screen.hud
	_press("ActionsButtons/item_btn/hitArea_mc")
	var option := -1
	for i: int in hud._inventory_items.size():
		if hud._inventory_items[i].id == item_id:
			option = i
	assert_between(option, 0, BattleHud.MENU_OPTIONS - 1, "%s en el menú de objetos" % item_id)
	_press("ItemsMenu/option%d/hitArea_mc" % (option + 1))
	await wait_until(func() -> bool: return hud.get_current_menu() == BattleHud.MENU_ALIENS_ITEM, MAX_WAIT, "menú de aliens")
	_press("AliensMenu/option%d/hitArea_mc" % (target + 1))


func test_ai_battle_is_shown_to_the_end() -> void:
	var team_1: Array[AlienSpec] = [Helpers.player_alien(&"Pyronite", 9)]
	var team_2: Array[AlienSpec] = [Helpers.rival_alien(&"Aracnochimpance", 4), Helpers.rival_alien(&"Insectoid", 4)]
	_start(team_1, team_2, AIInputProvider.new(null, SeededRng.with_seed(9)))
	await wait_until(func() -> bool: return not _finished.is_empty(), MAX_WAIT * 4, "final de la pelea")
	assert_eq(_finished.size(), 1, "se avisa del final una vez")
	if _finished.is_empty():
		return
	var result := _finished[0]
	assert_eq(result, _screen.engine.get_result())
	assert_false(_screen.hud.view.visible, "el HUD se oculta al acabar (HideView)")
	var loser := BattleState.opponent_of(result.winner)
	assert_false(_screen.presenter.get_active_actor(loser).is_on_stage(), "el último alien del perdedor cayó")
	assert_true(_screen.presenter.get_active_actor(result.winner).is_on_stage())
	assert_true(_kinds.has(BattleEvent.Kind.ATTACK_HIT))
	assert_true(_kinds.has(BattleEvent.Kind.ALIEN_SWAPPED) or result.winner == 2, "el rival saca su segundo alien")
	assert_eq(_presenter_warnings(), 0, "ninguna espera se quedó sin terminar")


func test_player_uses_items_swaps_and_attacks_with_the_hud() -> void:
	var inventory := Inventory.new()
	inventory.add(&"Courage_1", 1)
	inventory.add(&"Heal_1", 1)
	inventory.add(&"Switch", 1)
	var team_1: Array[AlienSpec] = [Helpers.player_alien(&"Pyronite", 6), Helpers.player_alien(&"Tetramand", 5)]
	var team_2: Array[AlienSpec] = [Helpers.rival_alien(&"Aracnochimpance", 6)]
	_start(team_1, team_2, null, inventory)
	var hud := _screen.hud
	assert_true(await _wait_request(), "el jugador empieza")
	# Objeto sobre el alien en combate: la fuerza sube y se ve en su panel.
	var strength := hud.get_active_alien(1).strength
	await _use_item(&"Courage_1", 0)
	assert_true(await _wait_request(), "tras el objeto se vuelve al menú (no gasta la acción)")
	assert_gt(hud.get_active_alien(1).strength, strength)
	# Objeto sobre el alien del banquillo: se muestra en su opción del menú de aliens.
	await _use_item(&"Heal_1", 1)
	assert_true(await _wait_request())
	assert_false(hud.view.get_node_by_names("AliensMenu").visible, "el menú de aliens sale al terminar")
	# Omnitrix: sale Pyronite y entra Tetramand.
	await _use_item(&"Switch", 1)
	assert_true(await _wait_request())
	assert_eq(hud.get_active_index(1), 1)
	assert_true(_screen.presenter.get_actor(1, 1).is_on_stage())
	assert_false(_screen.presenter.get_actor(1, 0).is_on_stage(), "Pyronite salió")
	# Ataque: juega la IA y vuelve el turno.
	var turn := _screen.engine.state.turn
	_press("ActionsButtons/attack_btn/hitArea_mc")
	_press("AttackMenu/option1/hitArea_mc")
	assert_true(await _wait_request(), "tras el turno de la IA vuelve a tocarle al jugador")
	assert_eq(_screen.engine.state.turn, turn + 2)
	assert_true(_kinds.has(BattleEvent.Kind.TURN_ENDED))
	assert_eq(_presenter_warnings(), 0, "ninguna espera se quedó sin terminar")
