extends GutTest
## Logros locales (hito 6, parte 4; D-020 y D-054): las condiciones de las 6 insignias del original,
## que se consiguen una vez, se guardan en el perfil y se anuncian por EventBus.

var _formulas: GameFormulas
var _earned: Array[StringName] = []


func before_each() -> void:
	_formulas = AlienRegistry.formulas
	_earned.clear()
	EventBus.badge_earned.connect(_on_badge_earned)


func after_each() -> void:
	EventBus.badge_earned.disconnect(_on_badge_earned)


func _on_badge_earned(badge_id: StringName) -> void:
	_earned.append(badge_id)


func _profile() -> PlayerProfile:
	return Progression.new_profile(AlienRegistry.new_game, false, 99)


func test_a_badge_is_earned_once_saved_and_announced() -> void:
	var profile := _profile()
	assert_true(Badges.earn(profile, Badges.DEFEAT_1_VS_3), "nuevo")
	assert_false(Badges.earn(profile, Badges.DEFEAT_1_VS_3), "solo una vez")
	assert_eq(profile.badges, [Badges.DEFEAT_1_VS_3] as Array[StringName])
	assert_eq(_earned, [Badges.DEFEAT_1_VS_3] as Array[StringName], "se anuncia una vez")
	var saved := PlayerProfile.from_dict(profile.to_dict())
	assert_true(Badges.has_badge(saved, Badges.DEFEAT_1_VS_3), "se guarda con la partida")


func test_unknown_badges_are_not_given() -> void:
	var profile := _profile()
	GameLog.start_capture()
	assert_false(Badges.earn(profile, &"no_existe"))
	var logged := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "no_existe"), 1)
	assert_true(profile.badges.is_empty())


func test_all_badges_in_the_data_have_their_condition() -> void:
	var ids: Array[StringName] = []
	for badge: BadgeData in AlienRegistry.get_badges():
		ids.append(badge.id)
	assert_eq(ids, [Badges.WIN_FIRST_TOURNAMENT, Badges.TRAIN_10_STAT_POINTS, Badges.BUY_ALL_SHOP_ITEMS, Badges.DEFEAT_1_VS_3, Badges.COLLECT_ALL_ALIENS, Badges.WIN_ALL_TOURNAMENTS] as Array[StringName])


func test_first_tournament_won_gives_first_step() -> void:
	var profile := _profile()
	var tournaments := AlienRegistry.get_tournaments()
	Rewards.add_tournament_completion(profile, tournaments[0])
	assert_true(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "con la primera carta, aunque esté por entregar")
	assert_false(Badges.has_badge(profile, Badges.WIN_ALL_TOURNAMENTS))
	_earned.clear()
	Rewards.add_tournament_completion(profile, tournaments[0])
	assert_true(_earned.is_empty(), "ganar otra vez el mismo torneo no da nada")


func test_winning_a_tournament_again_without_a_new_card_gives_nothing() -> void:
	var profile := _profile()
	var tournaments := AlienRegistry.get_tournaments()
	profile.medals.append(tournaments[1].card_id)
	Rewards.add_tournament_completion(profile, tournaments[1])
	assert_false(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "ya tenía la carta: no es una nueva")


func test_all_tournaments_won_gives_supreme_champion() -> void:
	var profile := _profile()
	var tournaments := AlienRegistry.get_tournaments()
	for index: int in tournaments.size() - 1:
		profile.medals.append(tournaments[index].card_id)
	assert_false(Badges.has_badge(profile, Badges.WIN_ALL_TOURNAMENTS))
	Rewards.add_tournament_completion(profile, tournaments[tournaments.size() - 1])
	assert_true(Badges.has_badge(profile, Badges.WIN_ALL_TOURNAMENTS), "con la última carta")
	assert_false(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "no es la primera")


func test_ten_trained_points_in_one_alien_gives_trainer() -> void:
	var profile := _profile()
	profile.gold = 100000
	var alien_id := profile.get_alien_ids()[0]
	var owned := profile.get_alien(alien_id)
	owned.xp = _formulas.alien_level_xp(15)
	var points := 0
	for stat: AlienStats.Trainable in [AlienStats.Trainable.STRENGTH, AlienStats.Trainable.DEFENSE, AlienStats.Trainable.AGILITY]:
		var max_points := Training.max_points(profile, alien_id, stat, _formulas)
		var to_train := mini(max_points, 9 - points)
		if to_train > 0:
			assert_eq(Training.train(profile, alien_id, stat, to_train, _formulas), Training.Result.OK)
			points += to_train
	assert_eq(points, 9, "9 puntos entre los tres stats")
	assert_false(Badges.has_badge(profile, Badges.TRAIN_10_STAT_POINTS), "con 9, todavía no")
	for stat: AlienStats.Trainable in [AlienStats.Trainable.STRENGTH, AlienStats.Trainable.DEFENSE, AlienStats.Trainable.AGILITY]:
		if Training.max_points(profile, alien_id, stat, _formulas) > 0:
			assert_eq(Training.train(profile, alien_id, stat, 1, _formulas), Training.Result.OK)
			break
	assert_true(Badges.has_badge(profile, Badges.TRAIN_10_STAT_POINTS), "con 10")


func test_all_shop_items_give_full_team_even_if_spent() -> void:
	var profile := _profile()
	profile.gold = 1000000
	var shop := AlienRegistry.shop
	var items := shop.inventory_order
	for index: int in items.size() - 1:
		profile.inventory.add(items[index].id, 1)
	profile.inventory.use(items[0].id)
	Badges.check_items(profile)
	assert_false(Badges.has_badge(profile, Badges.BUY_ALL_SHOP_ITEMS), "falta uno")
	profile.xp = _formulas.player_level_xp(30)
	var last := shop.get_item_entry(items[items.size() - 1].id)
	assert_eq(Shop.buy(profile, shop, last, 1, _formulas), Shop.Result.OK)
	assert_true(Badges.has_badge(profile, Badges.BUY_ALL_SHOP_ITEMS), "al comprar el último (los gastados cuentan)")


func test_an_item_delivered_on_the_map_can_complete_the_shop() -> void:
	var profile := _profile()
	var items := AlienRegistry.shop.inventory_order
	for index: int in items.size() - 1:
		profile.inventory.add(items[index].id, 1)
	profile.pending_rewards.items.append(items[items.size() - 1].id)
	var delivery := Rewards.deliver_next(profile)
	assert_eq(delivery.kind, Rewards.Kind.ITEM)
	assert_true(Badges.has_badge(profile, Badges.BUY_ALL_SHOP_ITEMS))


func test_winning_one_against_three_gives_master() -> void:
	var profile := _profile()
	var result := BattleResult.new()
	result.winner = 1
	result.team_size_1 = 1
	result.team_size_2 = 2
	Badges.check_battle_won(profile, result)
	assert_false(Badges.has_badge(profile, Badges.DEFEAT_1_VS_3), "contra dos, no")
	result.team_size_1 = 2
	result.team_size_2 = 3
	Badges.check_battle_won(profile, result)
	assert_false(Badges.has_badge(profile, Badges.DEFEAT_1_VS_3), "con dos, no")
	result.team_size_1 = 1
	result.winner = 2
	Badges.check_battle_won(profile, result)
	assert_false(Badges.has_badge(profile, Badges.DEFEAT_1_VS_3), "perdida, no")
	result.winner = 1
	Badges.check_battle_won(profile, result)
	assert_true(Badges.has_badge(profile, Badges.DEFEAT_1_VS_3), "uno contra tres")


func test_the_last_available_alien_gives_collector() -> void:
	var profile := _profile()
	var available := AlienRegistry.get_available_aliens()
	for index: int in available.size() - 1:
		Progression.add_alien(profile, available[index])
	assert_false(Badges.has_badge(profile, Badges.COLLECT_ALL_ALIENS))
	Progression.add_alien(profile, available[available.size() - 1])
	assert_true(Badges.has_badge(profile, Badges.COLLECT_ALL_ALIENS))
