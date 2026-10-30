extends GutTest
## Torneos (DISEÑO §10 y §16): requisitos, equipo, cuota (D-023) y avance.

var _formulas: GameFormulas
var _rules: GameRules
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas
	_rules = AlienRegistry.rules


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)


func after_each() -> void:
	_rules.tournament_fee_per_fight = false


func _tournament(id: StringName) -> TournamentData:
	return AlienRegistry.get_tournament(id)


func test_requirements() -> void:
	assert_eq(TournamentRules.unmet_requirements(_profile, _tournament(&"Tournament1"), _formulas).size(), 0)
	var tournament_3 := _tournament(&"Tournament3")
	var unmet := TournamentRules.unmet_requirements(_profile, tournament_3, _formulas)
	assert_eq(unmet, [TournamentRules.Requirement.PLAYER_LEVEL, TournamentRules.Requirement.REQUIRED_ALIEN] as Array[TournamentRules.Requirement])
	_profile.xp = _formulas.player_level_xp(4)
	Progression.add_alien(_profile, AlienRegistry.get_alien(&"Aracnochimpance"))
	assert_true(TournamentRules.can_enter(_profile, tournament_3, _formulas))
	var tournament_2 := _tournament(&"Tournament2")
	_profile.gold = 49
	assert_true(TournamentRules.Requirement.GOLD in TournamentRules.unmet_requirements(_profile, tournament_2, _formulas))


func test_team_rules() -> void:
	var tournament_3 := _tournament(&"Tournament3")
	Progression.add_alien(_profile, AlienRegistry.get_alien(&"Aracnochimpance"))
	Progression.add_alien(_profile, AlienRegistry.get_alien(&"Splixson"))
	var empty: Array[StringName] = []
	assert_eq(TournamentRules.check_team(_profile, tournament_3, empty), TournamentRules.TeamResult.TOO_FEW)
	var not_first: Array[StringName] = [&"Insectoid", &"Aracnochimpance"]
	assert_eq(TournamentRules.check_team(_profile, tournament_3, not_first), TournamentRules.TeamResult.REQUIRED_ALIEN_NOT_FIRST)
	var good: Array[StringName] = [&"Aracnochimpance", &"Insectoid", &"Splixson"]
	assert_eq(TournamentRules.check_team(_profile, tournament_3, good), TournamentRules.TeamResult.OK)
	var too_many: Array[StringName] = [&"Aracnochimpance", &"Insectoid", &"Splixson", &"Nosedeenian"]
	assert_eq(TournamentRules.check_team(_profile, tournament_3, too_many), TournamentRules.TeamResult.TOO_MANY)
	var repeated: Array[StringName] = [&"Aracnochimpance", &"Aracnochimpance"]
	assert_eq(TournamentRules.check_team(_profile, tournament_3, repeated), TournamentRules.TeamResult.REPEATED)
	var not_owned: Array[StringName] = [&"Aracnochimpance", &"Pyronite"]
	assert_eq(TournamentRules.check_team(_profile, tournament_3, not_owned), TournamentRules.TeamResult.NOT_OWNED)


func test_next_tournament_is_the_first_without_card() -> void:
	assert_eq(TournamentRules.next_tournament(_profile).id, &"Tournament1")
	_profile.medals.append(&"Card1")
	assert_eq(TournamentRules.next_tournament(_profile).id, &"Tournament2")
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		_profile.medals.append(tournament.card_id)
	assert_eq(TournamentRules.next_tournament(_profile).id, &"Tournament8")


func _start(id: StringName, seed_value: int = 1) -> TournamentRun:
	var team: Array[StringName] = [&"Insectoid"]
	return TournamentRun.start(_profile, _tournament(id), team, SeededRng.with_seed(seed_value), _formulas)


func test_fee_is_charged_once_by_default() -> void:
	# D-023: con 69 de oro, el torneo 2 cuesta 50 una sola vez.
	_profile.gold = 69
	var run := _start(&"Tournament2")
	assert_eq(run.charge_fee(_profile, _rules), 50)
	assert_eq(run.charge_fee(_profile, _rules), 0, "la misma pelea no se cobra dos veces")
	run.record_win()
	assert_eq(run.charge_fee(_profile, _rules), 0)
	assert_eq(_profile.gold, 19)


func test_fee_per_fight_replicates_the_original() -> void:
	# Vídeo, parte 1 y 2: 69 → 19 → 0 (el oro no baja de 0).
	_rules.tournament_fee_per_fight = true
	_profile.gold = 69
	var run := _start(&"Tournament2")
	assert_eq(run.charge_fee(_profile, _rules), 50)
	run.record_win()
	assert_eq(run.charge_fee(_profile, _rules), 19)
	assert_eq(_profile.gold, 0)
	assert_eq(run.fees_paid, 2)


func test_run_advances_fight_by_fight() -> void:
	var run := _start(&"Tournament4")
	assert_eq([run.get_fight_number(), run.get_fight_count()], [1, 3])
	assert_false(run.is_last_fight())
	run.record_win()
	run.record_win()
	assert_true(run.is_last_fight())
	assert_eq(run.get_current_fight(), _tournament(&"Tournament4").fights[2])
	run.record_win()
	assert_eq(run.state, TournamentRun.State.WON)
	assert_true(run.is_finished())


func test_losing_ends_the_run() -> void:
	var run := _start(&"Tournament1")
	run.record_loss()
	assert_eq(run.state, TournamentRun.State.LOST)
	run.record_win()
	assert_eq(run.state, TournamentRun.State.LOST)


func test_battle_setup_for_the_current_fight() -> void:
	var run := _start(&"Tournament1", 5)
	run.record_win()
	var setup := run.create_battle_setup(_profile, SeededRng.with_seed(8), _formulas)
	assert_eq(setup.mode, BattleSetup.Mode.TOURNAMENT)
	assert_same(setup.stage, _tournament(&"Tournament1").fights[1].stage)
	assert_eq(setup.player_1.team.size(), 1)
	assert_same(setup.player_1.inventory, _profile.inventory, "lo que se gasta en la pelea se gasta del perfil")
	assert_eq(setup.player_2.team[0].alien.id, &"Gourmand")
	assert_ne(setup.player_2.watch_id, _profile.watch_id)
	assert_same(setup.player_2.emergency_item, AlienRegistry.get_item(&"Purify"), "D-015")
	assert_true(setup.is_tournament())


func test_same_seed_gives_same_tournament() -> void:
	var first := _start(&"Tournament5", 21)
	var second := _start(&"Tournament5", 21)
	for f: int in first.get_fight_count():
		for i: int in first.get_rival_team(f).size():
			assert_eq(first.get_rival_team(f)[i].alien.id, second.get_rival_team(f)[i].alien.id)
	assert_eq(first.rival_watches, second.rival_watches)
