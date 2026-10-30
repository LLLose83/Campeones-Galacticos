extends GutTest
## Fórmulas del original (D-010) con los vectores de DISEÑO §17 y las cifras del vídeo de pruebas
## (DISEÑO §16).

var _formulas: GameFormulas


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func _stats(alien_id: StringName, level: int, rival: bool) -> AlienStats:
	return _formulas.alien_stats(AlienRegistry.get_alien(alien_id), level, rival)


## [PV, MP, FUE, DEF, AGI, máx. FUE, máx. DEF, máx. AGI]
func _values(stats: AlienStats) -> Array[int]:
	return [stats.max_hp, stats.max_mp, stats.strength, stats.defense, stats.agility,
			stats.max_trained_strength, stats.max_trained_defense, stats.max_trained_agility]


func _power(alien_id: StringName, skill_id: StringName) -> float:
	return AlienRegistry.get_alien(alien_id).get_skill(skill_id).power


func test_game_uses_the_original_formulas() -> void:
	assert_true(_formulas is OriginalFormulas)
	assert_eq(_formulas.max_level(), 99)


func test_unknown_formulas_script_falls_back_to_the_original() -> void:
	var balance := AlienRegistry.balance.duplicate() as BalanceData
	balance.formulas_script = "res://logic/formulas/no_existe.gd"
	GameLog.start_capture()
	var formulas := GameFormulas.create(balance, AlienRegistry.rules)
	var logged := GameLog.stop_capture()
	assert_true(formulas is OriginalFormulas)
	assert_eq(GameLog.count_entries(logged, GameLog.Level.ERROR, "no_existe.gd"), 1)


func test_abstract_base_is_not_accepted_as_formulas() -> void:
	var balance := AlienRegistry.balance.duplicate() as BalanceData
	balance.formulas_script = "res://logic/formulas/game_formulas.gd"
	GameLog.start_capture()
	var formulas := GameFormulas.create(balance, AlienRegistry.rules)
	GameLog.stop_capture()
	assert_true(formulas is OriginalFormulas)


func test_level_thresholds_match_design() -> void:
	var alien: Array[int] = [6, 21, 51, 100, 172, 274, 409, 583, 800, 1064]
	var player: Array[int] = [18, 63, 153, 300, 516, 822, 1227, 1749, 2400, 3192]
	for i: int in alien.size():
		assert_eq(_formulas.alien_level_xp(i + 1), alien[i], "alien, nivel %d" % (i + 1))
		assert_eq(_formulas.player_level_xp(i + 1), player[i], "jugador, nivel %d" % (i + 1))
	assert_eq(_formulas.alien_level_xp(0), 0, "el nivel 1 empieza en 0")


func test_levels_from_xp_match_design() -> void:
	assert_eq(_formulas.alien_level(0), 1)
	assert_eq(_formulas.alien_level(5), 1)
	assert_eq(_formulas.alien_level(6), 2)
	assert_eq(_formulas.alien_level(583), 9)
	assert_eq(_formulas.player_level(17), 1)
	assert_eq(_formulas.player_level(18), 2)
	assert_eq(_formulas.player_level(64), 3, "LVL 3 con 64 XP en el vídeo")
	assert_eq(_formulas.alien_level(100000000), 99)
	assert_eq(_formulas.player_level(100000000), 99)


func test_player_alien_stats_match_design() -> void:
	assert_eq(_values(_stats(&"Insectoid", 1, false)), [21, 17, 13, 15, 13, 2, 2, 2] as Array[int])
	assert_eq(_values(_stats(&"Insectoid", 5, false)), [44, 34, 26, 30, 26, 13, 15, 13] as Array[int])
	assert_eq(_values(_stats(&"Pyronite", 10, false)), [64, 54, 54, 50, 57, 33, 31, 36] as Array[int])
	assert_eq(_values(_stats(&"Vaxasauriano", 25, false)), [234, 157, 154, 138, 115, 112, 100, 84] as Array[int])


func test_rival_stats_use_the_level_reduction() -> void:
	assert_eq(_values(_stats(&"Insectoid", 1, true)), [21, 17, 6, 15, 7, 1, 2, 1] as Array[int])
	var insectoid_5 := _stats(&"Insectoid", 5, true)
	assert_eq([insectoid_5.max_hp, insectoid_5.max_mp, insectoid_5.strength, insectoid_5.defense, insectoid_5.agility],
			[44, 34, 21, 27, 26])
	assert_eq(_values(_stats(&"Pyronite", 10, true)), _values(_stats(&"Pyronite", 10, false)), "desde nivel 8 no hay reducción")
	assert_eq(_values(_stats(&"Vaxasauriano", 25, true)), [234, 157, 154, 138, 115, 112, 100, 84] as Array[int])


func test_splixson_level_4_matches_the_video() -> void:
	# Panel de stats del vídeo: FUERZA 23 + 5 entrenados = 28/33, DEFENSA 23/33, AGILIDAD 27/39.
	var stats := _stats(&"Splixson", 4, false)
	assert_eq([stats.strength, stats.strength + stats.max_trained_strength], [23, 33])
	assert_eq([stats.defense, stats.defense + stats.max_trained_defense], [23, 33])
	assert_eq([stats.agility, stats.agility + stats.max_trained_agility], [27, 39])


func test_insectoid_attack_vector() -> void:
	var attacker := _stats(&"Insectoid", 1, false)
	var victim := _stats(&"Insectoid", 1, true)
	var power := _power(&"Insectoid", &"Attack1")
	assert_almost_eq(power, 7.4, 0.0001)
	assert_eq(_formulas.attack_damage(attacker.strength, 1, victim.defense, power, false, 0), 6)
	assert_eq(_formulas.attack_damage(attacker.strength, 1, victim.defense, power, true, 0), 11)
	assert_eq(_formulas.attack_damage(attacker.strength, 1, victim.defense, power, false, 55), 2, "defensa del 55 %")
	assert_almost_eq(_formulas.evasion_chance(attacker.agility, victim.agility), 0.05, 0.000001)
	assert_almost_eq(_formulas.critical_chance(attacker.agility, victim.agility), 0.13, 0.000001)


func test_pyronite_attack_vector() -> void:
	var attacker := _stats(&"Pyronite", 10, false)
	var victim := _stats(&"Tetramand", 10, true)
	var power := _power(&"Pyronite", &"Attack4")
	assert_almost_eq(power, 12.8, 0.0001)
	assert_eq(_formulas.attack_damage(attacker.strength, 10, victim.defense, power, false, 0), 23)
	assert_eq(_formulas.attack_damage(attacker.strength, 10, victim.defense, power, true, 0), 37)
	assert_almost_eq(_formulas.evasion_chance(attacker.agility, victim.agility), 0.05, 0.000001)
	assert_almost_eq(_formulas.critical_chance(attacker.agility, victim.agility), 0.17, 0.000001)


func test_chances_are_capped() -> void:
	assert_almost_eq(_formulas.evasion_chance(1, 1000), 1.0, 0.000001, "esquiva máxima 1")
	assert_almost_eq(_formulas.critical_chance(1000, 1), 0.3, 0.000001, "crítico máximo 0,3")
	assert_almost_eq(_formulas.evasion_chance(100, 1), 0.05, 0.000001, "nunca baja de la base")


func test_damage_is_never_below_the_minimum() -> void:
	# B4 · D-014: con Invulnerabilidad (reducción 100 %) o más, el golpe hace 1.
	assert_eq(_formulas.attack_damage(13, 1, 15, 7.4, false, 100), 1)
	assert_eq(_formulas.attack_damage(13, 1, 15, 7.4, false, 145), 1)
	assert_eq(_formulas.attack_damage(1, 1, 500, 1.0, false, 0), 1)


func test_rewards_vectors() -> void:
	var quick := _formulas.battle_reward_multiplier(false)
	var tournament := _formulas.battle_reward_multiplier(true)
	assert_eq(quick, 1.0)
	assert_eq(tournament, 1.5)
	# Pelea rápida contra un Insectoid N1: 8 de oro y 6 de XP.
	assert_eq(_formulas.rival_gold(8, 1, quick), 8)
	assert_eq(_formulas.rival_xp(45, 1, quick), 6)
	# Pelea de torneo contra Pyronite N10: 150 y 150.
	var pyronite := AlienRegistry.get_alien(&"Pyronite")
	assert_eq(_formulas.rival_gold(pyronite.money_value, 10, tournament), 150)
	assert_eq(_formulas.rival_xp(pyronite.xp_value, 10, tournament), 150)


func test_tournament_2_rewards_match_the_video() -> void:
	# Vídeo, parte 2: 223 XP (56 + 107 + 60) y 345 de oro (72 + 123 + 150).
	var fight_1: Array = [[&"Insectoid", 3], [&"Splixson", 3]]
	var fight_2: Array = [[&"Nosedeenian", 4], [&"Aracnochimpance", 5]]
	assert_eq(_fight_rewards(fight_1), [72, 56])
	assert_eq(_fight_rewards(fight_2), [123, 107])
	var tournament_2 := AlienRegistry.get_tournament(&"Tournament2")
	assert_eq(72 + 123 + tournament_2.reward_gold, 345)
	assert_eq(56 + 107 + tournament_2.reward_xp, 223)


func _fight_rewards(rivals: Array) -> Array[int]:
	var multiplier := _formulas.battle_reward_multiplier(true)
	var gold := 0
	var xp := 0
	for rival: Array in rivals:
		var alien := AlienRegistry.get_alien(rival[0])
		gold += _formulas.rival_gold(alien.money_value, rival[1], multiplier)
		xp += _formulas.rival_xp(alien.xp_value, rival[1], multiplier)
	return [gold, xp]


func test_reward_bonus_and_alien_share() -> void:
	assert_eq(_formulas.apply_reward_bonus(6, 100), 6)
	assert_eq(_formulas.apply_reward_bonus(6, 150), 9)
	assert_eq(_formulas.apply_reward_bonus(7, 150), 10)
	assert_eq(_formulas.alien_xp_share(6, 1), 6)
	assert_eq(_formulas.alien_xp_share(7, 2), 3)
	assert_eq(_formulas.alien_xp_share(150, 4), 37)
	assert_eq(_formulas.alien_xp_share(10, 0), 0)


func test_training_cost() -> void:
	assert_eq(_formulas.training_cost(1), 25)
	assert_eq(_formulas.training_cost(4), 100)


func test_tournament_rival_training() -> void:
	# Pyronite N10 del Torneo 4 (0,3 / 0,5 / 0,7 del máximo).
	var stats := _stats(&"Pyronite", 10, true)
	assert_eq(_formulas.rival_trained_points(stats.max_trained_strength, 0.3), 9)
	assert_eq(_formulas.rival_trained_points(stats.max_trained_defense, 0.5), 15)
	assert_eq(_formulas.rival_trained_points(stats.max_trained_agility, 0.7), 25)


func test_quick_rival_levels_follow_the_design_table() -> void:
	# DISEÑO §5.6: L ≤ 5 → L − (0…2); 6–10 → L + (0…1) o L − (0…2); > 10 → L + (0…2) o L − (0…1).
	var cases: Dictionary[int, Array] = {
		1: [1],
		3: [1, 2, 3],
		5: [3, 4, 5],
		8: [6, 7, 8, 9],
		10: [8, 9, 10, 11],
		12: [11, 12, 13, 14],
		99: [98, 99],
	}
	var rng := SeededRng.with_seed(2026)
	for level: int in cases:
		var expected: Array = cases[level]
		var seen: Dictionary[int, bool] = {}
		for i: int in 400:
			var rival_level := _formulas.quick_rival_level(level, rng)
			assert_true(rival_level in expected, "nivel %d → %d" % [level, rival_level])
			seen[rival_level] = true
		assert_eq(seen.size(), expected.size(), "nivel %d: salen todos los valores posibles" % level)
