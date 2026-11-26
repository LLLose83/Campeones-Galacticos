extends GutTest
## Perfil del jugador: partida nueva, aliens, inventario y guardado del perfil (DISEÑO §3, §11 y §12).

var _formulas: GameFormulas


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func _new_profile(tutorial: bool = false) -> PlayerProfile:
	return Progression.new_profile(AlienRegistry.new_game, tutorial, AlienRegistry.balance.max_item_amount)


func _set_level(owned: OwnedAlien, level: int) -> void:
	owned.xp = _formulas.alien_level_xp(level - 1)


func test_new_profile_matches_design() -> void:
	var profile := _new_profile(true)
	assert_eq(profile.watch_id, &"Watch1")
	assert_eq(profile.xp, 0)
	assert_eq(profile.gold, 100)
	assert_eq(profile.inventory.get_item_ids(), [&"Heal_1"] as Array[StringName])
	assert_eq(profile.inventory.get_amount(&"Heal_1"), 2)
	assert_eq(profile.aliens.size(), 0, "con tutorial, el primer alien se elige en él")
	assert_true(profile.medals.is_empty())
	assert_true(profile.pending_rewards.is_empty())
	assert_false(profile.tutorial_finished)
	assert_eq(Progression.player_level(profile, _formulas), 1)


func test_new_profile_without_tutorial_starts_with_insectoid() -> void:
	var profile := _new_profile(false)
	assert_eq(profile.get_alien_ids(), [&"Insectoid"] as Array[StringName])
	assert_eq(profile.aliens[0].xp, 0)
	assert_eq(Progression.alien_level(profile.aliens[0], _formulas), 1)


func test_gold_never_goes_below_zero() -> void:
	var profile := _new_profile()
	profile.gold -= 500
	assert_eq(profile.gold, 0)


func test_new_alien_arrives_with_its_offsets() -> void:
	var profile := _new_profile()
	assert_true(Progression.add_alien(profile, AlienRegistry.get_alien(&"Pyronite")))
	var pyronite := profile.get_alien(&"Pyronite")
	assert_eq(pyronite.xp, 583)
	assert_eq(Progression.alien_level(pyronite, _formulas), 9)
	assert_false(Progression.add_alien(profile, AlienRegistry.get_alien(&"Pyronite")), "no se duplica")
	assert_eq(profile.aliens.size(), 2)


func test_watch_changes_only_to_a_watch_in_the_data() -> void:
	var profile := _new_profile()
	assert_true(Progression.set_watch(profile, &"Watch6"))
	assert_eq(profile.watch_id, &"Watch6")
	assert_false(Progression.set_watch(profile, &"Watch99"), "no existe")
	assert_eq(profile.watch_id, &"Watch6", "no cambia")


func test_collecting_all_available_aliens() -> void:
	var profile := _new_profile()
	assert_false(Progression.has_all_available_aliens(profile))
	for alien: AlienData in AlienRegistry.get_available_aliens():
		Progression.add_alien(profile, alien)
	assert_true(Progression.has_all_available_aliens(profile))


func test_max_alien_level_and_team_leader() -> void:
	var profile := PlayerProfile.new()
	assert_eq(Progression.max_alien_level(profile, _formulas), -1, "sin aliens, como el original")
	profile = _new_profile()
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Splixson"))
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Nosedeenian"))
	_set_level(profile.get_alien(&"Splixson"), 4)
	_set_level(profile.get_alien(&"Nosedeenian"), 4)
	assert_eq(Progression.max_alien_level(profile, _formulas), 4)
	var team: Array[StringName] = [&"Insectoid", &"Nosedeenian", &"Splixson"]
	assert_eq(Progression.team_leader_id(profile, team, _formulas), &"Nosedeenian", "con empate, el primero")


func test_team_specs_follow_the_team_order() -> void:
	var profile := _new_profile()
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Pyronite"))
	profile.get_alien(&"Insectoid").trained_strength = 2
	var team: Array[StringName] = [&"Pyronite", &"Insectoid", &"Ditto"]
	var specs := Progression.team_specs(profile, team, _formulas)
	assert_eq(specs.size(), 2, "omite lo que no tiene")
	assert_eq(specs[0].alien.id, &"Pyronite")
	assert_eq(specs[0].level, 9)
	assert_eq(specs[0].xp, 583)
	assert_false(specs[0].rival)
	assert_eq(specs[1].trained_strength, 2)


func test_inventory_caps_amounts_and_keeps_used_items() -> void:
	var inventory := Inventory.new(99)
	assert_eq(inventory.add(&"Heal_1", 60), 60)
	assert_eq(inventory.add(&"Heal_1", 60), 99)
	inventory.add(&"Purify")
	assert_true(inventory.use(&"Purify"))
	assert_false(inventory.use(&"Purify"), "no le quedan")
	assert_eq(inventory.get_amount(&"Purify"), 0)
	assert_true(inventory.has_entry(&"Purify"), "el objeto gastado sigue en la lista")
	assert_eq(inventory.get_entry_count(), 2)
	assert_eq(inventory.get_item_ids(), [&"Heal_1", &"Purify"] as Array[StringName])


func test_inventory_round_trip() -> void:
	var inventory := Inventory.new(99)
	inventory.add(&"Heal_2", 3)
	inventory.add(&"Switch")
	inventory.use(&"Switch")
	var copy := Inventory.from_array(inventory.to_array(), 99)
	assert_eq(copy.to_array(), inventory.to_array())
	assert_eq(Inventory.from_array([{"amount": 3}, "basura", {"id": "Elixir", "amount": 500}], 99).to_array(),
			[{"id": "Elixir", "amount": 99}] as Array[Dictionary])


func test_profile_round_trip() -> void:
	var profile := _new_profile()
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Pyronite"))
	profile.get_alien(&"Insectoid").trained_agility = 3
	profile.watch_id = &"Watch5"
	profile.gold = 345
	profile.xp = 64
	profile.medals.append(&"Card1")
	profile.inventory.add(&"Revive", 2)
	profile.pending_rewards.xp = 30
	profile.pending_rewards.items.append(&"Heal_2")
	profile.tutorial_finished = true
	profile.tutorial_section = 6
	profile.badges.append(&"win_first_tournament")
	var data := profile.to_dict()
	# Ida y vuelta por JSON, como en el archivo de la partida.
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(data))
	var restored := PlayerProfile.from_dict(parsed)
	assert_eq(restored.to_dict(), data)


func test_profile_from_incomplete_data_uses_defaults() -> void:
	var restored := PlayerProfile.from_dict({"gold": -10, "aliens": [{"xp": 5}, {"id": "Insectoid"}, {"id": "Insectoid"}]})
	assert_eq(restored.gold, 0)
	assert_eq(restored.watch_id, &"Watch1")
	assert_eq(restored.get_alien_ids(), [&"Insectoid"] as Array[StringName], "sin id o repetidos se descartan")
	assert_true(restored.pending_rewards.is_empty())
