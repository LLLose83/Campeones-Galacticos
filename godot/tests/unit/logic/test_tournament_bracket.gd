extends GutTest
## Cuadro del torneo (UIFixture, D-053) y partida de peleas en curso ([BattleGame]): equipos de
## cada ronda, quién pasa, relojes, líderes de relleno, la misma semilla da el mismo cuadro;
## reintentar una pelea rápida repite rivales; música, cuota única y premios de ganar una vez.

var _formulas: GameFormulas
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)
	_profile.xp = _formulas.player_level_xp(30)
	# Los aliens llegan con la XP que toca al nivel del jugador: se fija la de cada uno para que
	# Pyronite sea el de más nivel.
	for alien_id: StringName in [&"Pyronite", &"Tetramand", &"Conductoid", &"Aracnochimpance"]:
		Progression.add_alien(_profile, AlienRegistry.get_alien(alien_id))
		_profile.get_alien(alien_id).xp = _formulas.alien_level_xp(5)
	_profile.get_alien(&"Pyronite").xp = _formulas.alien_level_xp(12)


func after_each() -> void:
	AlienRegistry.rules.tournament_fee_per_fight = false


func _game(tournament_id: StringName, team: Array[StringName], seed_value: int = 5) -> BattleGame:
	return BattleGame.create_tournament(_profile, AlienRegistry.get_tournament(tournament_id), team, SeededRng.with_seed(seed_value), _formulas)


func _ids(teams: Array[TournamentBracket.Team]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for team: TournamentBracket.Team in teams:
		ids.append(team.leader_id)
	return ids


#region Cuadro

func test_bracket_has_one_round_per_fight_halving_teams() -> void:
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		var team: Array[StringName] = [&"Pyronite"]
		if tournament.required_alien != null:
			team = [tournament.required_alien.id]
		var bracket := _game(tournament.id, team).bracket
		var fights := tournament.fights.size()
		assert_eq(bracket.get_round_count(), fights, "%s: una ronda por pelea" % tournament.id)
		for round_index: int in fights:
			assert_eq(bracket.get_round(round_index).size(), 1 << (fights - round_index), "%s, ronda %d" % [tournament.id, round_index + 1])


func test_player_meets_each_fight_rival_round_by_round() -> void:
	var game := _game(&"Tournament7", [&"Pyronite", &"Tetramand"])
	var bracket := game.bracket
	assert_eq(bracket.player_team.leader_id, &"Pyronite", "tu líder: el de más nivel")
	assert_eq(bracket.player_team.watch_id, _profile.watch_id)
	for round_index: int in bracket.get_round_count():
		var teams := bracket.get_round(round_index)
		var player_position := -1
		for position: int in teams.size():
			if teams[position].type == TournamentBracket.TeamType.PLAYER:
				player_position = position
		assert_ne(player_position, -1, "estás en la ronda %d" % (round_index + 1))
		var rival: TournamentBracket.Team = teams[player_position ^ 1]
		assert_eq(rival.type, TournamentBracket.TeamType.WINNER, "en la ronda %d te toca un rival de verdad" % (round_index + 1))
		assert_eq(rival.leader_id, TournamentBracket.fight_leader_id(game.run, round_index), "el líder de la pelea %d (su último alien)" % (round_index + 1))
		assert_eq(rival.watch_id, game.run.rival_watches[round_index], "con el reloj de su pelea")


func test_progression_keeps_one_of_each_pair() -> void:
	var bracket := _game(&"Tournament8", [&"Conductoid"]).bracket
	for round_index: int in bracket.get_round_count() - 1:
		var teams := bracket.get_round(round_index)
		var next := bracket.get_round(round_index + 1)
		for pair: int in next.size():
			var first := teams[pair * 2]
			var second := teams[pair * 2 + 1]
			var alive := [first, second].filter(func(team: TournamentBracket.Team) -> bool: return team.state == TournamentBracket.TeamState.ALIVE)
			assert_eq(alive.size(), 1, "uno de cada pareja sigue (ronda %d)" % (round_index + 1))
			var winner: TournamentBracket.Team = alive[0]
			assert_eq(next[pair].leader_id, winner.leader_id, "y pasa a la ronda siguiente")
			if first.type == TournamentBracket.TeamType.PLAYER or second.type == TournamentBracket.TeamType.PLAYER:
				assert_eq(winner.type, TournamentBracket.TeamType.PLAYER, "tú siempre pasas")
			elif first.type == TournamentBracket.TeamType.WINNER or second.type == TournamentBracket.TeamType.WINNER:
				assert_eq(winner.type, TournamentBracket.TeamType.WINNER, "un rival de verdad pasa al de relleno")


func test_fillers_do_not_repeat_the_real_leaders_nor_your_watch() -> void:
	for seed_value: int in [1, 2, 3, 4, 5, 6, 7, 8]:
		var game := _game(&"Tournament8", [&"Conductoid"], seed_value)
		var leaders: Array[StringName] = [game.bracket.player_team.leader_id]
		for index: int in game.run.get_fight_count():
			leaders.append(TournamentBracket.fight_leader_id(game.run, index))
		for team: TournamentBracket.Team in game.bracket.get_round(0):
			assert_ne(team.leader_id, &"", "todos tienen líder")
			if team.type == TournamentBracket.TeamType.LOSER:
				assert_false(leaders.has(team.leader_id), "relleno %s distinto de los líderes de verdad (semilla %d)" % [team.leader_id, seed_value])
			if team.type != TournamentBracket.TeamType.PLAYER:
				assert_ne(team.watch_id, _profile.watch_id, "los rivales no llevan tu reloj")


func test_same_seed_gives_the_same_bracket() -> void:
	var first := _game(&"Tournament6", [&"Pyronite"], 42).bracket
	var second := _game(&"Tournament6", [&"Pyronite"], 42).bracket
	for round_index: int in first.get_round_count():
		assert_eq(_ids(first.get_round(round_index)), _ids(second.get_round(round_index)), "ronda %d" % (round_index + 1))

#endregion


#region Partida de peleas

func test_quick_battle_retry_keeps_the_rivals_with_a_new_seed() -> void:
	var rng := SeededRng.with_seed(8)
	var team: Array[StringName] = [&"Pyronite", &"Tetramand"]
	var game := BattleGame.create_quick_battle(team)
	var first := game.prepare_battle(_profile, rng, _formulas)
	assert_eq(first.player_2.team.size(), 2, "un rival por alien")
	assert_eq(game.get_music(), &"MusicBattle")
	var retry := game.prepare_battle(_profile, rng, _formulas)
	assert_eq(retry.player_2.team, first.player_2.team, "los mismos rivales")
	assert_eq(retry.stage, first.stage, "el mismo escenario")
	assert_eq(retry.player_2.watch_id, first.player_2.watch_id, "el mismo reloj rival")
	assert_ne(retry.rng_seed, first.rng_seed, "otra semilla")
	assert_eq(retry.player_1.team.size(), 2)
	assert_eq(game.current_setup, retry)


func test_tournament_music_changes_for_the_final() -> void:
	var game := _game(&"Tournament1", [&"Pyronite"])
	game.prepare_battle(_profile, SeededRng.with_seed(1), _formulas)
	assert_eq(game.get_music(), &"MusicTournament")
	game.record_win()
	assert_eq(game.get_music(), &"MusicTournamentFinal", "la última pelea")
	game.record_win()
	assert_true(game.is_tournament_won())


func test_fee_is_charged_once_and_completion_rewards_once() -> void:
	_profile.gold = 100
	var game := _game(&"Tournament2", [&"Pyronite"])
	assert_eq(game.charge_fee(_profile, AlienRegistry.rules), 50)
	assert_eq(game.charge_fee(_profile, AlienRegistry.rules), 0, "la misma pelea no cobra dos veces")
	game.record_win()
	assert_eq(game.charge_fee(_profile, AlienRegistry.rules), 0, "D-023: una sola vez")
	assert_eq(_profile.gold, 50)
	assert_false(game.add_completion_rewards(_profile), "sin ganar el torneo no hay premios")
	game.record_win()
	assert_true(game.add_completion_rewards(_profile))
	assert_false(game.add_completion_rewards(_profile), "una sola vez")
	var tournament := AlienRegistry.get_tournament(&"Tournament2")
	assert_eq(_profile.pending_rewards.gold, tournament.reward_gold)
	assert_true(_profile.pending_rewards.medals.has(tournament.card_id))


func test_battle_rewards_use_the_current_rivals() -> void:
	var game := BattleGame.create_quick_battle([&"Pyronite"] as Array[StringName])
	var setup := game.prepare_battle(_profile, SeededRng.with_seed(3), _formulas)
	var result := BattleResult.new()
	result.winner = 1
	var expected := Rewards.for_battle(setup.player_2.team, false, 100, 100, _formulas)
	var rewards := game.get_battle_rewards(result, _formulas)
	assert_eq(rewards.gold, expected.gold)
	assert_eq(rewards.player_xp, expected.player_xp)
	assert_gt(rewards.gold, 0)


func test_team_leader_is_the_highest_level_first_on_ties() -> void:
	var team: Array[StringName] = [&"Tetramand", &"Pyronite", &"Conductoid"]
	assert_eq(Progression.team_leader_id(_profile, team, _formulas), &"Pyronite")
	var tie: Array[StringName] = [&"Tetramand", &"Conductoid"]
	var level_t := Progression.alien_level(_profile.get_alien(&"Tetramand"), _formulas)
	var level_c := Progression.alien_level(_profile.get_alien(&"Conductoid"), _formulas)
	assert_eq(Progression.team_leader_id(_profile, tie, _formulas), &"Tetramand" if level_t >= level_c else &"Conductoid")

#endregion
