extends GutTest
## Torneos importados contra DISEÑO §10: requisitos, equipo, premios y rivales de cada pelea.

const DesignTables := preload("res://tests/unit/content/design_tables.gd")


static func _id_of(content: ContentData) -> StringName:
	return content.id if content != null else &""


func test_tournament_matches_design(expected: Dictionary = use_parameters(DesignTables.TOURNAMENTS)) -> void:
	var tournament_id: StringName = expected["id"]
	var tournament := AlienRegistry.get_tournament(tournament_id)
	assert_not_null(tournament, "Falta el torneo %s." % tournament_id)
	if tournament == null:
		return
	assert_eq(tr(tournament.name_key), expected["name"], "nombre")
	assert_eq(tournament.required_player_level, expected["required_level"], "nivel")
	assert_eq(tournament.entry_fee, expected["fee"], "cuota")
	assert_eq(_id_of(tournament.required_alien), expected["required_alien"], "alien requerido")
	assert_eq([tournament.min_team_size, tournament.max_team_size], expected["team"], "equipo")
	assert_eq(tournament.reward_gold, expected["reward_gold"], "oro")
	assert_eq(tournament.reward_xp, expected["reward_xp"], "XP")
	assert_eq(tournament.card_id, expected["card"], "carta")
	assert_ne(tr(tournament.card_name_key), String(tournament.card_name_key), "nombre de la carta")
	assert_eq(_id_of(tournament.reward_item), expected["reward_item"], "objeto de premio")
	assert_eq(_id_of(tournament.reward_alien), expected["reward_alien"], "alien de premio")
	var fights: Array = expected["fights"]
	assert_eq(tournament.fights.size(), fights.size(), "número de peleas")
	for index: int in mini(tournament.fights.size(), fights.size()):
		_assert_fight(tournament.fights[index], fights[index], "%s P%d" % [tournament_id, index + 1])


func _assert_fight(fight: TournamentFightData, expected: Array, label: String) -> void:
	assert_eq(_id_of(fight.stage), expected[0], label + ": escenario")
	assert_true(fight.rival_items.is_empty(), label + ": la IA no lleva objetos")
	var rivals: Array = expected[1]
	assert_eq(fight.rivals.size(), rivals.size(), label + ": número de rivales")
	for index: int in mini(fight.rivals.size(), rivals.size()):
		var rival := fight.rivals[index]
		var expected_rival: Array = rivals[index]
		var rival_label := "%s, rival %d" % [label, index + 1]
		assert_eq(_id_of(rival.alien), expected_rival[0], rival_label)
		assert_eq(rival.is_random(), (expected_rival[0] as StringName).is_empty(), rival_label + ": aleatorio")
		assert_eq(rival.level, expected_rival[1], rival_label + ": nivel")
		assert_almost_eq(rival.trained_strength, float(expected_rival[2]), 0.0001, rival_label + ": FUE")
		assert_almost_eq(rival.trained_defense, float(expected_rival[3]), 0.0001, rival_label + ": DEF")
		assert_almost_eq(rival.trained_agility, float(expected_rival[4]), 0.0001, rival_label + ": AGI")


func test_tournaments_are_in_order() -> void:
	var ids: Array[StringName] = []
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		ids.append(tournament.id)
	assert_eq(ids, [&"Tournament1", &"Tournament2", &"Tournament3", &"Tournament4", &"Tournament5", &"Tournament6", &"Tournament7", &"Tournament8"])


func test_card_names() -> void:
	assert_eq(tr(AlienRegistry.get_tournament(&"Tournament1").card_name_key), "GOURMAND")
	assert_eq(tr(AlienRegistry.get_tournament(&"Tournament8").card_name_key), "VAXASAURIAN")
