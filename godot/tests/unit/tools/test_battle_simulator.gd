extends GutTest
## Simulador de peleas IA contra IA (hito 3): lectura de los equipos, registro en español,
## repetición con la misma semilla y escena.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")
const SimulatorScene := preload("res://tools/battle_simulator/battle_simulator.tscn")
const SimulatorScript := preload("res://tools/battle_simulator/battle_simulator.gd")


func test_teams_are_read_by_id_or_name_in_any_case() -> void:
	var errors := PackedStringArray()
	var team := BattleSimulation.parse_team("pyronite 10, INSECTOID:5\nSplixson 1", true, "equipo", errors)
	assert_eq(errors.size(), 0, ", ".join(errors))
	assert_eq(team.size(), 3)
	assert_eq([team[0].alien.id, team[0].level, team[0].rival], [&"Pyronite", 10, true])
	assert_eq([team[1].alien.id, team[1].level], [&"Insectoid", 5])
	assert_eq(team[2].alien.id, &"Splixson")
	assert_eq(BattleSimulation.find_alien("pyronite"), AlienRegistry.get_alien(&"Pyronite"))


func test_wrong_teams_are_explained() -> void:
	var errors := PackedStringArray()
	BattleSimulation.parse_team("Pikachu 5, Pyronite, Insectoid 120", false, "equipo 1", errors)
	assert_eq(errors.size(), 3)
	assert_string_contains(errors[0], "no existe el alien \"Pikachu\"")
	assert_string_contains(errors[1], "falta el nivel de Pyronite")
	assert_string_contains(errors[2], "Insectoid")
	errors.clear()
	BattleSimulation.parse_team("Insectoid 1, Splixson 1, Pyronite 1, Gourmand 1, Tetramand 1", false, "equipo 1", errors)
	assert_string_contains(errors[0], "el máximo es 4")
	errors.clear()
	BattleSimulation.parse_team("  ,  ", false, "equipo 2", errors)
	assert_string_contains(errors[0], "está vacío")


func test_simulation_with_errors_does_not_run() -> void:
	var simulation := BattleSimulation.new()
	simulation.team_2_text = "Nadie 3"
	var report := simulation.run()
	assert_false(report.is_ok())
	assert_true(report.text.begins_with("No se puede simular"))
	assert_eq(report.wins_1 + report.wins_2, 0)


func test_same_seed_gives_the_same_log() -> void:
	var simulation := BattleSimulation.new()
	simulation.rng_seed = 31
	var first := simulation.run()
	var second := simulation.run()
	assert_true(first.is_ok())
	assert_eq(first.text, second.text)
	assert_string_contains(first.text, "semilla 31")
	assert_string_contains(first.text, "Empieza la pelea: PYRONITE (J1) contra TETRAMAND (J2).")
	assert_string_contains(first.text, "Gana el jugador")
	simulation.rng_seed = 32
	assert_ne(simulation.run().text, first.text)


func test_random_seed_is_reported() -> void:
	var simulation := BattleSimulation.new()
	simulation.rng_seed = 0
	var report := simulation.run()
	assert_ne(report.rng_seed, 0)
	assert_string_contains(report.text, "semilla %d" % report.rng_seed)


func test_quick_battle_rivals_and_rewards() -> void:
	var simulation := BattleSimulation.new()
	simulation.team_1_text = "Splixson 5, Insectoid 4"
	simulation.quick_battle_rivals = true
	simulation.rng_seed = 7
	var report := simulation.run()
	assert_true(report.is_ok())
	assert_string_contains(report.text, "Jugador 2 (rivales de pelea rápida):")
	if report.wins_1 == 1:
		assert_string_contains(report.text, "Recompensa de pelea rápida")


func test_many_battles_give_a_summary() -> void:
	var simulation := BattleSimulation.new()
	simulation.battles = 20
	simulation.detailed_log = false
	var report := simulation.run()
	assert_eq(report.wins_1 + report.wins_2 + report.aborted, 20)
	assert_eq(report.aborted, 0)
	assert_eq(report.turns.size(), 20)
	assert_string_contains(report.text, "Resumen de 20 peleas:")
	assert_false(report.text.contains("Turno 1 ·"), "sin registro detallado")


func test_log_lines_in_spanish() -> void:
	var engine := H.duel_engine(H.player_alien(&"Pyronite", 10), H.rival_alien(&"Insectoid", 5))
	var formatter := BattleLogFormatter.new(engine.state)
	var hit := BattleEvent.create(BattleEvent.Kind.ATTACK_HIT, 2, 0, {"damage": 23, "critical": true, "hp": 21})
	assert_eq(formatter.format_event(hit), "    INSECTOID (J2) recibe 23 de daño (crítico). PV 21/44")
	formatter.format_event(BattleEvent.create(BattleEvent.Kind.EFFECTS_PHASE, 1, 0, {"phase": EffectData.Phase.E3}))
	var applied := BattleEvent.create(BattleEvent.Kind.EFFECT_APPLIED, 2, 0, {"effect": &"Burn", "power": 6, "turns": 3, "listed": true})
	assert_eq(formatter.format_event(applied), "    [E3] Quemar sobre INSECTOID (J2): potencia 6, 3 turnos")
	var removed := BattleEvent.create(BattleEvent.Kind.EFFECT_REMOVED, 2, 0, {"effect": &"Courage", "reason": BattleEvent.REASON_WIPED})
	assert_eq(formatter.format_event(removed), "    [E3] Se anula Valor en INSECTOID (J2)")
	var vitals := BattleEvent.create(BattleEvent.Kind.VITALS_CHANGED, 1, 0, {"hp": 60, "mp": 30, "hp_delta": -4, "mp_delta": 0})
	assert_eq(formatter.format_event(vitals), "    [E3] PYRONITE (J1): PV -4 (60/64)")
	var turn := BattleEvent.create(BattleEvent.Kind.TURN_STARTED, 1, 0, {"turn": 3})
	assert_eq(formatter.format_event(turn), "\nTurno 3 · jugador 1 · PYRONITE (J1)")
	assert_eq(formatter.format_event(vitals), "    PYRONITE (J1): PV -4 (60/64)", "fuera de un momento de efectos, sin etiqueta")
	assert_eq(formatter.format_event(BattleEvent.create(BattleEvent.Kind.TURN_ENDED, 1, 0)), "")


func test_repeated_species_get_their_position() -> void:
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 3)]
	var engine := BattleEngine.new(H.setup([H.player_alien(&"Pyronite", 10)] as Array[AlienSpec], team_2))
	var formatter := BattleLogFormatter.new(engine.state)
	assert_eq(formatter.alien_name(2, 1), "INSECTOID (J2·2)")
	assert_eq(formatter.alien_name(1, 0), "PYRONITE (J1)")


func test_effects_without_original_text_have_a_name() -> void:
	assert_eq(BattleLogFormatter.effect_name(&"Courage"), "Valor")
	assert_eq(BattleLogFormatter.effect_name(&"Poison"), "VENENO")
	assert_eq(BattleLogFormatter.item_name(&"Purify"), "AMBER OGÍA")


func test_scene_shows_the_log() -> void:
	var scene: Control = SimulatorScene.instantiate()
	scene.set("save_log", false)
	scene.set("print_log", false)
	scene.set("detailed_log", false)
	scene.set("battles", 3)
	add_child_autofree(scene)
	var log_view := scene.get_node("%Log") as TextEdit
	assert_string_contains(log_view.text, "Resumen de 3 peleas:")


func test_log_can_be_saved() -> void:
	var path: String = SimulatorScript.save_report("registro de prueba", 99)
	assert_true(path.begins_with("user://simulaciones/"))
	assert_true(FileAccess.file_exists(path))
	assert_eq(FileAccess.get_file_as_string(path), "registro de prueba")
	DirAccess.remove_absolute(path)
