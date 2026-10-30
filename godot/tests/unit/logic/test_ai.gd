extends GutTest
## IA del combate (DISEÑO §6.3; B5, B6, D-015): pesos, sorteo, elección de habilidad y alien, y
## regla de emergencia. Cada número de "rolls" es un Math.random() de la IA.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")


## Estado con la IA (jugador 2) y su alien en combate. Equipo de la IA: Insectoid N5 y Splixson N5.
func _state() -> BattleState:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 5), H.rival_alien(&"Splixson", 5)]
	var state := BattleEngine.new(H.setup(team_1, team_2)).state
	state.active_player = 2
	return state


func _request(options: Array[PlayerAction], kind: ActionRequest.Kind = ActionRequest.Kind.CHOOSE_ACTION) -> ActionRequest:
	return ActionRequest.new(kind, 2, options)


func _full_options() -> Array[PlayerAction]:
	var options: Array[PlayerAction] = [
		PlayerAction.attack(&"Attack1"),
		PlayerAction.attack(&"Attack2"),
		PlayerAction.defend(&"Defense1"),
		PlayerAction.use_item(&"Heal_1", 0),
		PlayerAction.swap(1),
	]
	return options


func _choose(state: BattleState, request: ActionRequest, rolls: Array[float]) -> PlayerAction:
	return AIDecider.choose(request, state, H.ScriptedRng.new(rolls))


func test_weights_follow_the_design_table() -> void:
	assert_eq(AIDecider.weights(1.0, 1.0, 1.0, false), Vector2(0.0, 0.6), "paralizada")
	assert_eq(AIDecider.weights(1.0, 1.0, 0.29, true), Vector2(1.0, 0.0), "rival con menos del 30 %")
	assert_eq(AIDecider.weights(0.76, 0.1, 1.0, true), Vector2(0.8, 1.0), "más del 75 %")
	assert_eq(AIDecider.weights(0.5, 0.1, 1.0, true), Vector2(0.3, 1.0), "más del 40 % y poco MP")
	assert_eq(AIDecider.weights(0.5, 0.5, 1.0, true), Vector2(0.7, 0.9), "más del 40 %")
	assert_eq(AIDecider.weights(0.4, 1.0, 1.0, true), Vector2(0.8, 0.0), "40 % o menos")


func test_replacement_is_the_first_alive_alien() -> void:
	var options: Array[PlayerAction] = [PlayerAction.swap(1), PlayerAction.swap(2)]
	var choice := _choose(_state(), _request(options, ActionRequest.Kind.CHOOSE_REPLACEMENT), [])
	assert_true(choice.equals(PlayerAction.swap(1)))


func test_attacks_with_a_random_affordable_skill() -> void:
	# Vida > 75 %: ataca si x < 0.8. La habilidad: ceil(0.99 × 2) − 1 = la segunda.
	var choice := _choose(_state(), _request(_full_options()), [0.1, 0.99])
	assert_true(choice.equals(PlayerAction.attack(&"Attack2")))
	choice = _choose(_state(), _request(_full_options()), [0.1, 0.4])
	assert_true(choice.equals(PlayerAction.attack(&"Attack1")))


func test_defends_in_the_defense_zone() -> void:
	var choice := _choose(_state(), _request(_full_options()), [0.85, 0.5])
	assert_true(choice.equals(PlayerAction.defend(&"Defense1")))


func test_draws_again_when_the_option_is_not_possible() -> void:
	# Sin defensas (Indefensa): x = 0.9 cae en defender y vuelve a sortear.
	var options: Array[PlayerAction] = [PlayerAction.attack(&"Attack1"), PlayerAction.swap(1)]
	var rng := H.ScriptedRng.new([0.9, 0.1, 0.5])
	var choice := AIDecider.choose(_request(options), _state(), rng)
	assert_true(choice.equals(PlayerAction.attack(&"Attack1")))
	assert_eq(rng.used, 3)


func test_paralyzed_ai_defends_or_swaps() -> void:
	var state := _state()
	H.give_effect(state, &"Paralyze", state.side_1.aliens[0], state.side_2.aliens[0], 2)
	var options: Array[PlayerAction] = [PlayerAction.defend(&"Defense1"), PlayerAction.swap(1)]
	assert_true(_choose(state, _request(options), [0.7]).equals(PlayerAction.swap(1)), "x ≥ 0.6: cambia")
	assert_true(_choose(state, _request(options), [0.5, 0.5]).equals(PlayerAction.defend(&"Defense1")))


func test_low_health_ai_attacks_or_swaps() -> void:
	var state := _state()
	state.side_2.aliens[0].hp = 10
	assert_true(_choose(state, _request(_full_options()), [0.85]).equals(PlayerAction.swap(1)))


func test_never_uses_inventory_items() -> void:
	# B6: aunque tenga objetos, la IA no los usa.
	for i: int in 50:
		var roll := i / 50.0
		var choice := _choose(_state(), _request(_full_options()), [roll, 0.5])
		assert_ne(choice.kind, PlayerAction.Kind.USE_ITEM, "x = %s" % roll)


func test_fallback_swaps_when_the_draw_cannot_succeed() -> void:
	# D-015: rival con menos del 30 % → solo puede salir atacar; sin ataques posibles, cambia.
	var state := _state()
	state.side_1.aliens[0].hp = 5
	var options: Array[PlayerAction] = [PlayerAction.defend(&"Defense1"), PlayerAction.swap(1)]
	var rng := H.ScriptedRng.new([])
	assert_true(AIDecider.choose(_request(options), state, rng).equals(PlayerAction.swap(1)))
	assert_eq(rng.used, 0, "no sortea en vano")


func test_fallback_uses_the_emergency_item_and_then_passes() -> void:
	var state := _state()
	var emergency: Array[PlayerAction] = [PlayerAction.use_item(&"Heal_1", 0), PlayerAction.use_item(&"Purify", 0), PlayerAction.pass_turn()]
	assert_true(_choose(state, _request(emergency), []).equals(PlayerAction.use_item(&"Purify", 0)))
	var only_pass: Array[PlayerAction] = [PlayerAction.use_item(&"Heal_1", 0), PlayerAction.pass_turn()]
	assert_true(_choose(state, _request(only_pass), []).equals(PlayerAction.pass_turn()))


func test_provider_answers_in_the_same_call() -> void:
	var state := _state()
	var provider := AIInputProvider.new(state, SeededRng.with_seed(3))
	watch_signals(provider)
	var request := _request(_full_options())
	provider.request_action(request)
	assert_signal_emit_count(provider, "action_provided", 1)
	assert_false(provider.has_pending_request())
	var action: PlayerAction = get_signal_parameters(provider, "action_provided")[0]
	assert_true(request.allows(action))
