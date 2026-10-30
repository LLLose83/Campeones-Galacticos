extends GutTest
## BattleRunner (principio 3; D-025): peleas IA contra IA, jugador local con respuesta diferida,
## espera de la presentación y protección contra peleas que no terminan.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")


func _setup(rng_seed: int) -> BattleSetup:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Pyronite", 10), H.player_alien(&"Insectoid", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Tetramand", 10), H.rival_alien(&"Splixson", 5)]
	return H.setup(team_1, team_2, rng_seed)


func _ai_runner(rng_seed: int) -> BattleRunner:
	var engine := BattleEngine.new(_setup(rng_seed))
	var ai_1 := AIInputProvider.new(engine.state, SeededRng.with_seed(rng_seed * 2 + 1))
	var ai_2 := AIInputProvider.new(engine.state, SeededRng.with_seed(rng_seed * 2 + 2))
	var runner := BattleRunner.new(engine, ai_1, ai_2)
	runner.max_decisions = 1000
	return runner


func _event_log(runner: BattleRunner) -> Array[Dictionary]:
	var history: Array[Dictionary] = []
	runner.advanced.connect(func(events: Array[BattleEvent]) -> void:
		for event: BattleEvent in events:
			history.append(event.to_dict()))
	return history


func test_ai_battles_always_finish() -> void:
	for rng_seed: int in range(1, 31):
		var runner := _ai_runner(rng_seed)
		var history := _event_log(runner)
		var result := runner.run_to_end()
		assert_not_null(result, "semilla %d" % rng_seed)
		if result == null:
			continue
		assert_false(runner.was_aborted())
		assert_eq(history[-1]["kind"], "BATTLE_ENDED")
		assert_eq(history[-1]["values"]["winner"], result.winner)
		var winner_alive := result.alive_1 if result.winner == 1 else result.alive_2
		var loser_alive := result.alive_2 if result.winner == 1 else result.alive_1
		assert_gt(winner_alive, 0)
		assert_eq(loser_alive, 0)


func test_same_seeds_give_the_same_battle() -> void:
	var first := _ai_runner(5)
	var first_log := _event_log(first)
	first.run_to_end()
	var second := _ai_runner(5)
	var second_log := _event_log(second)
	second.run_to_end()
	assert_gt(first_log.size(), 10)
	assert_eq(first_log, second_log)


func test_local_player_is_asked_and_the_battle_goes_on_after_answering() -> void:
	var engine := BattleEngine.new(_setup(9))
	var local := LocalInputProvider.new()
	var runner := BattleRunner.new(engine, local, AIInputProvider.new(engine.state, SeededRng.with_seed(1)))
	watch_signals(local)
	watch_signals(runner)
	runner.start()
	assert_signal_emit_count(local, "request_received", 1)
	assert_true(local.has_pending_request())
	assert_signal_emitted(runner, "advanced")
	var request := local.get_pending_request()
	assert_true(local.submit(request.options_of_kind(PlayerAction.Kind.DEFEND)[0]))
	# La IA responde en el acto y vuelve a tocarle al jugador.
	assert_signal_emit_count(local, "request_received", 2)
	assert_true(local.has_pending_request())
	assert_ne(local.get_pending_request(), request)
	assert_eq(runner.get_decision_count(), 2)
	assert_eq(engine.state.turn, 3)


func test_hold_after_events_waits_for_the_presentation() -> void:
	var engine := BattleEngine.new(_setup(9))
	var local := LocalInputProvider.new()
	var runner := BattleRunner.new(engine, local, AIInputProvider.new(engine.state, SeededRng.with_seed(1)))
	runner.hold_after_events = true
	var batches: Array[int] = [0]
	runner.advanced.connect(func(_events: Array[BattleEvent]) -> void: batches[0] += 1)
	runner.start()
	assert_eq(batches[0], 1)
	assert_false(local.has_pending_request(), "la petición espera a que la escena termine")
	runner.resume()
	assert_true(local.has_pending_request())
	local.submit(local.get_pending_request().options_of_kind(PlayerAction.Kind.DEFEND)[0])
	assert_eq(batches[0], 2)
	assert_false(local.has_pending_request())
	runner.resume()
	assert_eq(batches[0], 3, "turno de la IA")
	runner.resume()
	assert_true(local.has_pending_request())


func test_endless_battles_are_stopped() -> void:
	var runner := _ai_runner(2)
	runner.max_decisions = 3
	GameLog.start_capture()
	var result := runner.run_to_end()
	var logged := GameLog.stop_capture()
	assert_null(result)
	assert_true(runner.was_aborted())
	assert_eq(runner.get_decision_count(), 3)
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "no terminó"), 1)
	assert_false(runner.get_provider(1).has_pending_request())
	assert_false(runner.get_provider(2).has_pending_request())


func test_finished_is_announced_once() -> void:
	var runner := _ai_runner(4)
	watch_signals(runner)
	runner.run_to_end()
	runner.resume()
	assert_signal_emit_count(runner, "finished", 1)


func test_a_quick_battle_can_be_played_and_rewarded() -> void:
	var formulas := AlienRegistry.formulas
	var profile := Progression.new_profile(AlienRegistry.new_game, false, 99)
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Splixson"))
	var team: Array[StringName] = [&"Insectoid", &"Splixson"]
	var setup := QuickBattle.create_setup(profile, team, SeededRng.with_seed(21), formulas)
	var engine := BattleEngine.new(setup)
	var runner := BattleRunner.new(engine, AIInputProvider.new(engine.state, SeededRng.with_seed(22)), AIInputProvider.new(engine.state, SeededRng.with_seed(23)))
	runner.max_decisions = 1000
	var result := runner.run_to_end()
	assert_not_null(result)
	var rewards := Rewards.for_battle(setup.player_2.team, false, result.xp_bonus, result.gold_bonus, formulas)
	assert_gt(rewards.gold, 0)
	assert_gt(rewards.player_xp, 0)
