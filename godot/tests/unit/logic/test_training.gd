extends GutTest
## Entrenamiento (DISEÑO §5.3): 25 de oro por punto hasta el máximo del nivel.

var _formulas: GameFormulas
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)


func test_max_points_at_level_1() -> void:
	# Insectoid N1: máximo entrenable 2/2/2 (DISEÑO §17).
	for stat: AlienStats.Trainable in [AlienStats.Trainable.STRENGTH, AlienStats.Trainable.DEFENSE, AlienStats.Trainable.AGILITY]:
		assert_eq(Training.max_points(_profile, &"Insectoid", stat, _formulas), 2)


func test_training_charges_gold_and_adds_points() -> void:
	assert_eq(Training.cost(2, _formulas), 50)
	assert_eq(Training.train(_profile, &"Insectoid", AlienStats.Trainable.STRENGTH, 2, _formulas), Training.Result.OK)
	var insectoid := _profile.get_alien(&"Insectoid")
	assert_eq(insectoid.trained_strength, 2)
	assert_eq(_profile.gold, 50)
	assert_eq(Training.max_points(_profile, &"Insectoid", AlienStats.Trainable.STRENGTH, _formulas), 0)


func test_leveling_up_raises_the_maximum() -> void:
	var insectoid := _profile.get_alien(&"Insectoid")
	insectoid.trained_defense = 2
	insectoid.xp = _formulas.alien_level_xp(4)
	assert_eq(Training.max_points(_profile, &"Insectoid", AlienStats.Trainable.DEFENSE, _formulas), 13, "N5: máximo 15")


func test_invalid_requests_change_nothing() -> void:
	assert_eq(Training.train(_profile, &"Insectoid", AlienStats.Trainable.AGILITY, 0, _formulas), Training.Result.INVALID_POINTS)
	assert_eq(Training.train(_profile, &"Insectoid", AlienStats.Trainable.AGILITY, 3, _formulas), Training.Result.INVALID_POINTS)
	assert_eq(Training.train(_profile, &"Pyronite", AlienStats.Trainable.AGILITY, 1, _formulas), Training.Result.UNKNOWN_ALIEN)
	_profile.gold = 24
	assert_eq(Training.train(_profile, &"Insectoid", AlienStats.Trainable.AGILITY, 1, _formulas), Training.Result.NOT_ENOUGH_GOLD)
	assert_eq(_profile.gold, 24)
	assert_eq(_profile.get_alien(&"Insectoid").get_trained_total(), 0)
