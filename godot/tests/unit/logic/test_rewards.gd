extends GutTest
## Recompensas (DISEÑO §5.5) y entrega de premios en el mapa (DISEÑO §3 y §16).

var _formulas: GameFormulas
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)


func _rivals(list: Array) -> Array[AlienSpec]:
	var result: Array[AlienSpec] = []
	for entry: Array in list:
		result.append(AlienSpec.create(AlienRegistry.get_alien(entry[0]), entry[1], true))
	return result


func test_quick_battle_rewards() -> void:
	var rewards := Rewards.for_battle(_rivals([[&"Insectoid", 1]]), false, 100, 100, _formulas)
	assert_eq([rewards.gold, rewards.player_xp, rewards.alien_xp], [8, 6, 6])


func test_tournament_rewards_are_one_and_a_half() -> void:
	var rewards := Rewards.for_battle(_rivals([[&"Pyronite", 10]]), true, 100, 100, _formulas)
	assert_eq([rewards.gold, rewards.player_xp, rewards.alien_xp], [150, 150, 150])


func test_bonuses_apply_to_their_own_reward() -> void:
	# D-013: el oro usa la bonificación de oro (el original usaba la de XP, B2).
	var with_xp_bonus := Rewards.for_battle(_rivals([[&"Pyronite", 10]]), true, 150, 100, _formulas)
	assert_eq([with_xp_bonus.gold, with_xp_bonus.player_xp, with_xp_bonus.alien_xp], [150, 225, 225])
	var with_gold_bonus := Rewards.for_battle(_rivals([[&"Pyronite", 10]]), true, 100, 150, _formulas)
	assert_eq([with_gold_bonus.gold, with_gold_bonus.player_xp], [225, 150])


func test_winning_shares_alien_xp_and_leaves_the_rest_pending() -> void:
	Progression.add_alien(_profile, AlienRegistry.get_alien(&"Splixson"))
	var rewards := Rewards.BattleRewards.new()
	rewards.player_xp = 6
	rewards.alien_xp = 13
	rewards.gold = 8
	var team: Array[StringName] = [&"Insectoid", &"Splixson"]
	var gains := Rewards.apply_battle_win(_profile, team, rewards, _formulas)
	assert_eq(_profile.pending_rewards.xp, 6)
	assert_eq(_profile.pending_rewards.gold, 8)
	assert_eq(_profile.xp, 0, "la XP del jugador se entrega en el mapa")
	assert_eq(_profile.gold, 100)
	assert_eq(gains.size(), 2)
	assert_eq([gains[0].xp_before, gains[0].xp_after], [0, 6], "int(13 / 2)")
	assert_eq([gains[0].level_before, gains[0].level_after], [1, 2], "6 XP: nivel 2")
	assert_eq(_profile.get_alien(&"Splixson").xp, 6)


func test_tournament_completion_adds_its_prizes_once() -> void:
	var tournament_1 := AlienRegistry.get_tournament(&"Tournament1")
	Rewards.add_tournament_completion(_profile, tournament_1)
	var due := _profile.pending_rewards
	assert_eq([due.xp, due.gold], [30, 100])
	assert_eq(due.medals, [&"Card1"] as Array[StringName])
	assert_eq(due.aliens, [&"Gourmand"] as Array[StringName])
	assert_true(due.items.is_empty())
	# Si ya tiene la carta y el alien, solo se repiten el oro, la XP y el objeto.
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)
	_profile.medals.append(&"Card2")
	var tournament_2 := AlienRegistry.get_tournament(&"Tournament2")
	Rewards.add_tournament_completion(_profile, tournament_2)
	assert_true(_profile.pending_rewards.medals.is_empty())
	assert_eq(_profile.pending_rewards.items, [&"Heal_2"] as Array[StringName])


func test_pending_rewards_are_delivered_in_order() -> void:
	var due := _profile.pending_rewards
	due.items.append(&"Heal_2")
	due.aliens.append(&"Gourmand")
	due.medals.append(&"Card1")
	due.gold = 136
	due.xp = 58
	var kinds: Array[Rewards.Kind] = []
	var delivery := Rewards.deliver_next(_profile)
	while delivery != null:
		kinds.append(delivery.kind)
		delivery = Rewards.deliver_next(_profile)
	assert_eq(kinds, [Rewards.Kind.XP, Rewards.Kind.GOLD, Rewards.Kind.MEDAL, Rewards.Kind.ALIEN, Rewards.Kind.ITEM] as Array[Rewards.Kind])
	assert_eq(_profile.xp, 58)
	assert_eq(_profile.gold, 236)
	assert_true(_profile.has_medal(&"Card1"))
	assert_true(_profile.has_alien(&"Gourmand"))
	assert_eq(_profile.inventory.get_amount(&"Heal_2"), 1)
	assert_true(due.is_empty())


func test_tournament_1_totals_match_the_video() -> void:
	# Vídeo, parte 1: torneo 1 ganado → 58 XP y 136 de oro (Insectoid N1 en la pelea 1, Gourmand N2
	# en la 2 y el premio final).
	var team: Array[StringName] = [&"Insectoid"]
	for rivals: Array in [[[&"Insectoid", 1]], [[&"Gourmand", 2]]]:
		Rewards.apply_battle_win(_profile, team, Rewards.for_battle(_rivals(rivals), true, 100, 100, _formulas), _formulas)
	Rewards.add_tournament_completion(_profile, AlienRegistry.get_tournament(&"Tournament1"))
	assert_eq(_profile.pending_rewards.xp, 58)
	assert_eq(_profile.pending_rewards.gold, 136)
