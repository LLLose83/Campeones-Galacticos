extends GutTest
## Generación de rivales (DISEÑO §5.6; D-016).

var _formulas: GameFormulas
var _rules: GameRules


func before_all() -> void:
	_formulas = AlienRegistry.formulas
	_rules = AlienRegistry.rules


func after_each() -> void:
	_rules.rivals_always_allow_repeats = false


func _ids(specs: Array[AlienSpec]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for spec: AlienSpec in specs:
		ids.append(spec.alien.id)
	return ids


func _candidate_ids(candidates: Array[RivalGenerator.Candidate]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for candidate: RivalGenerator.Candidate in candidates:
		ids.append(candidate.alien.id)
	return ids


func _team(levels: Array[int]) -> Array[AlienSpec]:
	var team: Array[AlienSpec] = []
	for level: int in levels:
		team.append(AlienSpec.create(AlienRegistry.get_alien(&"Insectoid"), level))
	return team


func test_candidates_depend_on_level_and_exclusions() -> void:
	assert_eq(_candidate_ids(RivalGenerator.candidates(1)), [&"Insectoid", &"Nosedeenian", &"Splixson"] as Array[StringName])
	var level_9 := _candidate_ids(RivalGenerator.candidates(9))
	assert_true(level_9.has(&"Pyronite"), "Pyronite aparece desde nivel 9")
	assert_true(level_9.has(&"Aracnochimpance"))
	for alien_id: StringName in level_9:
		assert_true(AlienRegistry.get_alien(alien_id).available)
	var excluded: Array[StringName] = [&"Insectoid"]
	assert_false(_candidate_ids(RivalGenerator.candidates(9, excluded)).has(&"Insectoid"))


func test_quick_team_has_one_rival_per_alien_without_training() -> void:
	var rng := SeededRng.with_seed(7)
	var rivals := RivalGenerator.quick_battle_team(_team([4, 8, 12]), 12, rng, _formulas)
	assert_eq(rivals.size(), 3)
	var levels: Array[int] = []
	for rival: AlienSpec in rivals:
		assert_true(rival.rival)
		assert_eq(rival.get_trained(AlienStats.Trainable.STRENGTH) + rival.get_trained(AlienStats.Trainable.DEFENSE) + rival.get_trained(AlienStats.Trainable.AGILITY), 0)
		levels.append(rival.level)
	levels.sort()
	assert_true(levels[0] >= 2 and levels[0] <= 4, "rival del N4")


func test_quick_team_does_not_repeat_while_there_are_candidates() -> void:
	for seed_value: int in 60:
		var rivals := RivalGenerator.quick_battle_team(_team([10, 10, 10, 10]), 10, SeededRng.with_seed(seed_value), _formulas)
		var ids := _ids(rivals)
		for alien_id: StringName in ids:
			assert_eq(ids.count(alien_id), 1, "semilla %d: %s" % [seed_value, ids])


func test_quick_team_repeats_only_when_candidates_run_out() -> void:
	# B9 · D-016: con nivel máximo 1 solo hay 3 candidatos para 4 rivales.
	for seed_value: int in 60:
		var ids := _ids(RivalGenerator.quick_battle_team(_team([1, 1, 1, 1]), 1, SeededRng.with_seed(seed_value), _formulas))
		assert_eq(ids.size(), 4)
		for alien_id: StringName in [&"Insectoid", &"Nosedeenian", &"Splixson"]:
			assert_true(ids.has(alien_id), "semilla %d: salen los 3 antes de repetir (%s)" % [seed_value, ids])


func test_option_allows_repeats_always() -> void:
	_rules.rivals_always_allow_repeats = true
	var repeated := false
	for seed_value: int in 60:
		var ids := _ids(RivalGenerator.quick_battle_team(_team([10, 10, 10]), 10, SeededRng.with_seed(seed_value), _formulas))
		for alien_id: StringName in ids:
			if ids.count(alien_id) > 1:
				repeated = true
	assert_true(repeated)


func test_same_seed_gives_same_rivals() -> void:
	var first := RivalGenerator.quick_battle_team(_team([5, 9]), 9, SeededRng.with_seed(99), _formulas)
	var second := RivalGenerator.quick_battle_team(_team([5, 9]), 9, SeededRng.with_seed(99), _formulas)
	assert_eq(_ids(first), _ids(second))
	assert_eq(first[0].level, second[0].level)


func test_tournament_fixed_slots_and_training() -> void:
	var tournament_4 := AlienRegistry.get_tournament(&"Tournament4")
	var teams := RivalGenerator.tournament_teams(tournament_4, 9, SeededRng.with_seed(4), _formulas)
	assert_eq(teams.size(), 3)
	var final_fight: Array[AlienSpec] = teams[2]
	var pyronite := final_fight[2]
	assert_eq(pyronite.alien.id, &"Pyronite")
	assert_eq(pyronite.level, 10)
	assert_eq([pyronite.trained_strength, pyronite.trained_defense, pyronite.trained_agility], [9, 15, 25])
	var second_fight: Array[AlienSpec] = teams[1]
	assert_eq(second_fight[0].alien.id, &"Transylian")


func test_tournament_random_slots_never_use_fixed_aliens_or_repeat_in_a_fight() -> void:
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		var fixed := RivalGenerator.fixed_aliens(tournament)
		for seed_value: int in 10:
			var teams := RivalGenerator.tournament_teams(tournament, 25, SeededRng.with_seed(seed_value), _formulas)
			for f: int in tournament.fights.size():
				var team: Array[AlienSpec] = teams[f]
				var slots := tournament.fights[f].rivals
				assert_eq(team.size(), slots.size())
				var ids := _ids(team)
				for i: int in slots.size():
					assert_eq(team[i].level, slots[i].level)
					if slots[i].is_random():
						assert_false(fixed.has(ids[i]), "%s pelea %d: %s es fijo" % [tournament.id, f + 1, ids[i]])
					assert_eq(ids.count(ids[i]), 1, "%s pelea %d sin repetir: %s" % [tournament.id, f + 1, ids])


func test_tournament_1_random_rival_comes_from_the_starters() -> void:
	var teams := RivalGenerator.tournament_teams(AlienRegistry.get_tournament(&"Tournament1"), 1, SeededRng.with_seed(3), _formulas)
	var first_fight: Array[AlienSpec] = teams[0]
	assert_true(first_fight[0].alien.id in [&"Insectoid", &"Nosedeenian", &"Splixson"])
	var second_fight: Array[AlienSpec] = teams[1]
	assert_eq(second_fight[0].alien.id, &"Gourmand")
