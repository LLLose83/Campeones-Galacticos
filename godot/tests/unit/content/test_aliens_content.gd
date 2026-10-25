extends GutTest
## Aliens importados contra las tablas de DISEÑO §9 (11 jugables) y el Anexo A (15 sin arte).

const DesignTables := preload("res://tests/unit/content/design_tables.gd")


func test_alien_matches_design(expected: Dictionary = use_parameters(DesignTables.ALIENS)) -> void:
	var alien_id: StringName = expected["id"]
	var alien := AlienRegistry.get_alien(alien_id)
	assert_not_null(alien, "Falta el alien %s." % alien_id)
	if alien == null:
		return
	assert_eq(tr(alien.name_key).to_upper(), str(expected["name"]).to_upper(), "nombre")
	assert_eq(alien.available, expected["available"], "disponible")
	var ratios: Array = expected["ratios"]
	var actual_ratios: Array = [
		alien.hp_ratio, alien.mp_ratio, alien.strength_ratio, alien.defense_ratio,
		alien.agility_ratio, alien.money_value, alien.xp_value, alien.spawn_weight,
		alien.min_level_to_appear,
	]
	assert_eq(actual_ratios, ratios, "ratios")
	var starting_xp: int = expected["starting_xp"]
	if starting_xp >= 0:
		assert_eq(alien.starting_xp, starting_xp, "XP al conseguirlo")
	var hit_sound: StringName = expected["hit_sound"]
	if hit_sound.is_empty():
		assert_null(alien.hit_sound, "sin sonido al recibir golpe")
	else:
		assert_not_null(alien.hit_sound, "sonido al recibir golpe")
		if alien.hit_sound != null:
			assert_eq(alien.hit_sound.sound_id, hit_sound, "sonido al recibir golpe")
	var skills: Array = expected["skills"]
	assert_eq(alien.skills.size(), skills.size(), "número de habilidades")
	for index: int in mini(alien.skills.size(), skills.size()):
		_assert_skill(alien, alien.skills[index], skills[index])


func _assert_skill(alien: AlienData, skill: SkillData, expected: Array) -> void:
	var label := "%s.%s" % [alien.id, expected[0]]
	assert_eq(skill.id, expected[0], label)
	var expected_name: String = expected[1]
	if expected_name.is_empty():
		assert_eq(skill.name_key, &"", label + ": sin nombre")
	else:
		assert_eq(tr(skill.name_key), expected_name, label + ": nombre")
	assert_eq(int(skill.kind), expected[2], label + ": tipo")
	assert_eq(skill.required_level, expected[3], label + ": nivel")
	assert_almost_eq(skill.power, float(expected[4]), 0.0001, label + ": poder")
	assert_eq(skill.mp_cost, expected[5], label + ": MP")
	var effects: Array = expected[6]
	assert_eq(skill.effects.size(), effects.size(), label + ": número de efectos")
	for index: int in mini(skill.effects.size(), effects.size()):
		var application := skill.effects[index]
		var expected_effect: Array = effects[index]
		var effect_label := "%s, efecto %d" % [label, index + 1]
		assert_eq(application.effect.id, expected_effect[0], effect_label)
		assert_eq(application.power, expected_effect[1], effect_label + ": potencia")
		assert_eq(application.chance, expected_effect[2], effect_label + ": probabilidad")
		if int(expected_effect[3]) >= 0:
			assert_eq(application.min_turns, expected_effect[3], effect_label + ": turnos mínimos")
			assert_eq(application.max_turns, expected_effect[4], effect_label + ": turnos máximos")


func test_every_alien_can_attack_and_defend_from_level_one() -> void:
	for alien: AlienData in AlienRegistry.get_aliens():
		var attack := alien.get_skill(&"Attack1")
		var defense := alien.get_skill(&"Defense1")
		assert_not_null(attack, "%s.Attack1" % alien.id)
		assert_not_null(defense, "%s.Defense1" % alien.id)
		if attack != null and defense != null:
			assert_eq([attack.required_level, attack.mp_cost, defense.required_level, defense.mp_cost], [1, 0, 1, 0], str(alien.id))


func test_skill_sounds_come_from_soundinfo() -> void:
	var insectoid := AlienRegistry.get_alien(&"Insectoid")
	var attack := insectoid.get_skill(&"Attack1")
	assert_eq(attack.sounds.size(), 1)
	assert_eq(attack.sounds[0].sound_id, &"InsectoidAttack1")
	assert_almost_eq(attack.sounds[0].volume, 0.45, 0.0001)
	# Un sonido vacío en el original significa que no hay sonido.
	assert_eq(insectoid.get_skill(&"Defense1").sounds.size(), 0)


func test_skills_of_kind_keep_the_original_order() -> void:
	var pyronite := AlienRegistry.get_alien(&"Pyronite")
	var attacks: Array[StringName] = []
	for skill: SkillData in pyronite.get_skills_of_kind(SkillData.Kind.ATTACK):
		attacks.append(skill.id)
	assert_eq(attacks, [&"Attack1", &"Attack2", &"Attack3", &"Attack4"])
	assert_eq(pyronite.get_skills_of_kind(SkillData.Kind.DEFENSE).size(), 3)
	assert_null(pyronite.get_skill(&"Defense4"))


func test_aliens_arrive_without_training() -> void:
	for alien: AlienData in AlienRegistry.get_aliens():
		var trained := [alien.starting_trained_strength, alien.starting_trained_defense, alien.starting_trained_agility]
		assert_eq(trained, [0, 0, 0], str(alien.id))
