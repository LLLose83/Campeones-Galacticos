extends GutTest
## Pelea rápida (DISEÑO §3 y §5.6): equipo y preparación de la pelea.

var _formulas: GameFormulas
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)
	Progression.add_alien(_profile, AlienRegistry.get_alien(&"Splixson"))


func test_team_rules() -> void:
	var one: Array[StringName] = [&"Insectoid"]
	var two: Array[StringName] = [&"Insectoid", &"Splixson"]
	var empty: Array[StringName] = []
	var repeated: Array[StringName] = [&"Insectoid", &"Insectoid"]
	var not_owned: Array[StringName] = [&"Pyronite"]
	var five: Array[StringName] = [&"Insectoid", &"Splixson", &"Pyronite", &"Gourmand", &"Tetramand"]
	assert_eq(QuickBattle.check_team(_profile, one), QuickBattle.TeamResult.OK)
	assert_eq(QuickBattle.check_team(_profile, two), QuickBattle.TeamResult.OK)
	assert_eq(QuickBattle.check_team(_profile, two, true), QuickBattle.TeamResult.TOO_MANY, "en el tutorial, un alien")
	assert_eq(QuickBattle.check_team(_profile, empty), QuickBattle.TeamResult.EMPTY)
	assert_eq(QuickBattle.check_team(_profile, repeated), QuickBattle.TeamResult.REPEATED)
	assert_eq(QuickBattle.check_team(_profile, not_owned), QuickBattle.TeamResult.NOT_OWNED)
	assert_eq(QuickBattle.check_team(_profile, five), QuickBattle.TeamResult.TOO_MANY)


func test_setup_has_one_rival_per_alien() -> void:
	var team: Array[StringName] = [&"Splixson", &"Insectoid"]
	var setup := QuickBattle.create_setup(_profile, team, SeededRng.with_seed(11), _formulas)
	assert_eq(setup.mode, BattleSetup.Mode.QUICK_BATTLE)
	assert_true(AlienRegistry.get_stages().has(setup.stage))
	assert_eq(setup.player_1.team[0].alien.id, &"Splixson")
	assert_same(setup.player_1.inventory, _profile.inventory)
	assert_eq(setup.player_2.team.size(), 2)
	for rival: AlienSpec in setup.player_2.team:
		assert_true(rival.rival)
	assert_ne(setup.player_2.watch_id, _profile.watch_id)
	assert_same(setup.player_2.emergency_item, AlienRegistry.get_item(&"Purify"))
	assert_eq(setup.player_2.inventory.get_entry_count(), 0, "la IA no lleva objetos")
	assert_same(setup.formulas, _formulas)


func test_same_seed_gives_same_setup() -> void:
	var team: Array[StringName] = [&"Splixson", &"Insectoid"]
	var first := QuickBattle.create_setup(_profile, team, SeededRng.with_seed(12), _formulas)
	var second := QuickBattle.create_setup(_profile, team, SeededRng.with_seed(12), _formulas)
	assert_same(first.stage, second.stage)
	assert_eq(first.player_2.watch_id, second.player_2.watch_id)
	assert_eq(first.rng_seed, second.rng_seed)
	for i: int in first.player_2.team.size():
		assert_eq(first.player_2.team[i].to_dict(), second.player_2.team[i].to_dict())
