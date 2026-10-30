extends GutTest
## Pruebas de PlayerAction y ActionRequest: el contrato entre la lógica del combate y quien decide.


func _sample_options() -> Array[PlayerAction]:
	var options: Array[PlayerAction] = [
		PlayerAction.attack(&"Scratch"),
		PlayerAction.attack(&"Cloning"),
		PlayerAction.defend(&"Defense1"),
		PlayerAction.use_item(&"Heal_1", 0),
		PlayerAction.swap(1),
		PlayerAction.pass_turn(),
	]
	return options


func test_equal_actions_are_equal() -> void:
	assert_true(PlayerAction.attack(&"Scratch").equals(PlayerAction.attack(&"Scratch")))
	assert_true(PlayerAction.swap(2).equals(PlayerAction.swap(2)))


func test_different_actions_are_not_equal() -> void:
	assert_false(PlayerAction.attack(&"Scratch").equals(PlayerAction.attack(&"Cloning")))
	assert_false(PlayerAction.attack(&"Scratch").equals(PlayerAction.defend(&"Scratch")))
	assert_false(PlayerAction.use_item(&"Heal_1", 0).equals(PlayerAction.use_item(&"Heal_1", 1)))
	assert_false(PlayerAction.swap(1).equals(null))
	assert_false(PlayerAction.pass_turn().equals(PlayerAction.swap(-1)))


func test_action_survives_json_round_trip() -> void:
	for action: PlayerAction in _sample_options():
		var text := JSON.stringify(action.to_dict())
		var restored := PlayerAction.from_dict(JSON.parse_string(text) as Dictionary)
		assert_not_null(restored)
		assert_true(action.equals(restored), "%s tras JSON" % action)


func test_from_dict_rejects_unknown_kind() -> void:
	assert_null(PlayerAction.from_dict({"kind": "DANCE"}))
	assert_null(PlayerAction.from_dict({}))


func test_request_allows_only_its_options() -> void:
	var request := ActionRequest.new(ActionRequest.Kind.CHOOSE_ACTION, 1, _sample_options())
	assert_true(request.allows(PlayerAction.attack(&"Cloning")))
	assert_true(request.allows(PlayerAction.use_item(&"Heal_1", 0)))
	assert_false(request.allows(PlayerAction.attack(&"Fireball")))
	assert_false(request.allows(PlayerAction.swap(3)))
	assert_false(request.allows(null))


func test_options_of_kind_keeps_order() -> void:
	var request := ActionRequest.new(ActionRequest.Kind.CHOOSE_ACTION, 2, _sample_options())
	var attacks := request.options_of_kind(PlayerAction.Kind.ATTACK)
	assert_eq(attacks.size(), 2)
	assert_eq(attacks[0].skill_id, &"Scratch")
	assert_eq(attacks[1].skill_id, &"Cloning")
	assert_eq(request.options_of_kind(PlayerAction.Kind.SWAP).size(), 1)
	assert_eq(request.player_number, 2)
