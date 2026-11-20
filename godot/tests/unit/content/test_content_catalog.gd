extends GutTest
## Contenido general importado contra DISEÑO.md: recuentos (§4), balance (§4 y §5.2), partida
## nueva (§3), reglas (§15 y DECISIONES), configuración, escenarios, insignias y efectos (§7).

## [id, texto del nombre ("" = sin nombre), a quién afecta, turnos base, estado negativo].
const EFFECT_CASES: Array[Array] = [
	[&"Heal", "CURAR", EffectData.Target.SELF, 0, false],
	[&"Courage", "", EffectData.Target.SELF, 0, false],
	[&"Hardness", "", EffectData.Target.SELF, 0, false],
	[&"Adrenalin", "", EffectData.Target.SELF, 0, false],
	[&"Purify", "Purificación", EffectData.Target.SELF, 0, false],
	[&"Damage_Reduction", "", EffectData.Target.SELF, 0, false],
	[&"Defense_Recharge", "", EffectData.Target.SELF, 0, false],
	[&"HP_regeneration", "Regeneración", EffectData.Target.SELF, 0, false],
	[&"Poison", "VENENO", EffectData.Target.OPPONENT, 0, true],
	[&"Burn", "Quemar", EffectData.Target.OPPONENT, 0, true],
	[&"Blind", "", EffectData.Target.OPPONENT, 1, false],
	[&"Weakening", "", EffectData.Target.OPPONENT, 1, false],
	[&"Brake", "", EffectData.Target.OPPONENT, 1, false],
	[&"Taunt", "Indefenso", EffectData.Target.OPPONENT, 1, true],
	[&"Paralyze", "Paralizado", EffectData.Target.OPPONENT, 1, true],
	[&"Trapped", "Atrapado", EffectData.Target.OPPONENT, 1, true],
	[&"Drain", "Drenar", EffectData.Target.OPPONENT, 0, false],
	[&"Wipe", "Limpieza", EffectData.Target.OPPONENT, 0, false],
	[&"Recharge", "Recargar", EffectData.Target.SELF, 0, false],
	[&"Invulnerability", "", EffectData.Target.SELF, 0, false],
	[&"Bonusxp", "", EffectData.Target.SELF, 0, false],
	[&"Bonusgold", "", EffectData.Target.SELF, 0, false],
	[&"Revive", "", EffectData.Target.SELF, 0, false],
	[&"Doubleaction", "", EffectData.Target.SELF, 0, false],
]

const AVAILABLE_ALIENS: Array[StringName] = [
	&"Insectoid", &"Nosedeenian", &"Gourmand", &"Pyronite", &"Splixson", &"Aracnochimpance",
	&"Tetramand", &"Conductoid", &"Vaxasauriano", &"Necrofriggiano", &"Transylian",
]


static func _ids(list: Array) -> Array[StringName]:
	var ids: Array[StringName] = []
	for content: ContentData in list:
		ids.append(content.id)
	return ids


func test_registry_loads_without_errors() -> void:
	assert_eq(AlienRegistry.get_load_errors(), PackedStringArray())
	assert_eq(AlienRegistry.get_data_dir(), "res://data")


func test_counts_match_design() -> void:
	assert_eq(AlienRegistry.get_aliens().size(), 26, "aliens")
	assert_eq(AlienRegistry.get_available_aliens().size(), 11, "aliens jugables")
	assert_eq(AlienRegistry.get_items().size(), 24, "objetos")
	assert_eq(AlienRegistry.get_effects().size(), 24, "efectos")
	assert_eq(AlienRegistry.get_tournaments().size(), 8, "torneos")
	assert_eq(AlienRegistry.get_stages().size(), 3, "escenarios")
	assert_eq(AlienRegistry.get_badges().size(), 6, "insignias")
	assert_eq(AlienRegistry.shop.entries.size(), 25, "opciones de la tienda")


func test_available_aliens_are_the_eleven_with_art() -> void:
	var ids := _ids(AlienRegistry.get_available_aliens())
	ids.sort()
	var expected := AVAILABLE_ALIENS.duplicate()
	expected.sort()
	assert_eq(ids, expected)


func test_data_only_aliens_never_appear_as_rivals() -> void:
	for alien: AlienData in AlienRegistry.get_aliens():
		if not alien.available:
			assert_gt(alien.min_level_to_appear, 99, str(alien.id))


func test_aliens_keep_the_order_of_config_json() -> void:
	var ids := _ids(AlienRegistry.get_aliens())
	assert_eq(ids.slice(0, 4), [&"Insectoid", &"Nosedeenian", &"Splixson", &"Pyronite"])
	assert_eq(ids[25], &"Galilean")


func test_menu_order_comes_from_config_xml() -> void:
	assert_eq(AlienRegistry.get_alien(&"PelarotaAlburiano").menu_order, 1)
	assert_eq(AlienRegistry.get_alien(&"Insectoid").menu_order, 6)
	assert_eq(AlienRegistry.get_alien(&"Appoplexian").menu_order, 26)
	var orders: Array[int] = []
	for alien: AlienData in AlienRegistry.get_aliens():
		orders.append(alien.menu_order)
	orders.sort()
	assert_eq(orders, range(1, 27))


func test_balance_matches_general_and_alien_stats() -> void:
	var balance := AlienRegistry.balance
	assert_almost_eq(balance.critical_multiplier, 1.55, 0.0001)
	assert_eq(balance.critical_base_damage, 2)
	assert_almost_eq(balance.critical_base_chance, 0.1, 0.0001)
	assert_almost_eq(balance.critical_max_chance, 0.3, 0.0001)
	assert_almost_eq(balance.evasion_base_chance, 0.05, 0.0001)
	assert_almost_eq(balance.evasion_max_chance, 1.0, 0.0001)
	assert_eq(balance.stat_training_cost, 25)
	assert_eq([balance.base_hp, balance.delta_hp, balance.base_mp, balance.delta_mp], [30, 8, 30, 7])
	assert_eq([balance.base_strength, balance.delta_strength, balance.training_delta_strength], [22, 5, 4])
	assert_eq([balance.base_defense, balance.delta_defense, balance.training_delta_defense], [22, 5, 4])
	assert_eq([balance.base_agility, balance.delta_agility, balance.training_delta_agility], [22, 5, 4])
	assert_eq(balance.max_item_amount, 99)


func test_rival_stat_reductions_match_design() -> void:
	var balance := AlienRegistry.balance
	assert_eq(balance.rival_stat_reductions.size(), 4)
	var cases: Array[Array] = [[1, 0.5, 1.0, 0.6], [2, 0.8, 0.9, 1.0], [5, 0.8, 0.9, 1.0], [6, 0.85, 0.9, 1.0], [7, 0.85, 0.9, 1.0], [8, 1.0, 1.0, 1.0], [99, 1.0, 1.0, 1.0]]
	for case: Array in cases:
		var level: int = case[0]
		var reduction := balance.get_rival_stat_reduction(level)
		assert_not_null(reduction, "nivel %d" % level)
		if reduction != null:
			assert_almost_eq(reduction.strength, float(case[1]), 0.0001, "FUE nivel %d" % level)
			assert_almost_eq(reduction.defense, float(case[2]), 0.0001, "DEF nivel %d" % level)
			assert_almost_eq(reduction.agility, float(case[3]), 0.0001, "AGI nivel %d" % level)
	# Fuera de los tramos se usa el último, como el original (GetRangeStatsMax).
	assert_same(balance.get_rival_stat_reduction(101), balance.rival_stat_reductions.back())


func test_new_game_matches_design() -> void:
	var new_game := AlienRegistry.new_game
	assert_eq(new_game.starting_gold, 100)
	assert_eq(new_game.starting_xp, 0)
	assert_eq(_ids(new_game.starting_items), [&"Heal_1", &"Heal_1"])
	assert_eq(new_game.starting_watch, &"Watch1")
	assert_eq(_ids(new_game.first_alien_choices), [&"Insectoid", &"Nosedeenian", &"Splixson"])
	assert_eq(new_game.default_first_alien.id, &"Insectoid")


func test_rules_start_with_the_decided_behaviour() -> void:
	var rules := AlienRegistry.rules
	assert_false(rules.stat_changes_revert_on_expire, "B1 · D-012: como el original")
	assert_eq(rules.min_damage, 1, "B4 · D-014: como el original")
	assert_eq(rules.ai_emergency_item.id, &"Purify", "B5 · D-015")
	assert_false(rules.rivals_always_allow_repeats, "B9 · D-016")
	assert_false(rules.tournament_fee_per_fight, "B3 · D-023: cobro único")


func test_game_config_comes_from_config_xml() -> void:
	var config := AlienRegistry.config
	assert_eq(config.default_locale, "es")
	assert_true(config.tutorial_enabled)
	assert_false(config.skip_menu_intro)
	assert_almost_eq(config.master_volume, 1.0, 0.0001)
	assert_eq(config.sound_volumes.size(), 69)
	assert_almost_eq(config.get_sound_volume(&"MusicBattle"), 0.35, 0.0001)
	assert_almost_eq(config.get_sound_volume(&"RollOverAtkDefItemBtnSnd"), 1.4, 0.0001)
	assert_almost_eq(config.get_sound_volume(&"ClickOmnitrix"), 0.0, 0.0001)
	assert_almost_eq(config.get_sound_volume(&"SinVolumeConfigurado"), 1.0, 0.0001)
	assert_eq(config.tutorial_voices.size(), 6)
	assert_eq(config.tutorial_voices.get(&"TutorialIntroBenVoice"), &"TutorialBenVoice1")
	assert_eq(config.tutorial_voices.get(&"TutorialCongratulationsBenVoice"), &"TutorialBenVoice6")
	assert_eq(config.shop_item_info_offset, Vector2(-2.0, -4.0), "ItemInfoOffsetX e ItemInfoOffsetY")


func test_stages_are_the_three_backgrounds() -> void:
	assert_eq(_ids(AlienRegistry.get_stages()), [&"background1", &"background2", &"background3"])


func test_badges_come_from_config_xml() -> void:
	assert_eq(_ids(AlienRegistry.get_badges()), [&"win_first_tournament", &"train_10_stat_points_of_an_alien", &"buy_all_shop_items", &"defeat_1_vs_3", &"collect_all_aliens", &"win_all_tournaments"])
	assert_eq(AlienRegistry.get_badge(&"win_first_tournament").original_name, "PrimerPaso")
	assert_eq(AlienRegistry.get_badge(&"win_all_tournaments").original_name, "CampeonSupremo")


func test_effect_matches_design(case: Array = use_parameters(EFFECT_CASES)) -> void:
	var effect := AlienRegistry.get_effect(case[0])
	assert_not_null(effect, str(case[0]))
	if effect == null:
		return
	var expected_name: String = case[1]
	if expected_name.is_empty():
		assert_eq(effect.name_key, &"", "sin nombre")
	else:
		assert_eq(tr(effect.name_key), expected_name, "nombre")
	assert_eq(int(effect.target), int(case[2]), "a quién afecta")
	assert_eq(effect.base_turns, case[3], "turnos base")
	assert_eq(effect.is_negative_state(), case[4], "estado negativo")
	assert_eq(effect.behavior, StringName(str(effect.id).to_snake_case()), "comportamiento")


func test_effect_timings_follow_the_original_code() -> void:
	var poison := AlienRegistry.get_effect(&"Poison")
	assert_eq([poison.applies_at, poison.consumed_at], [EffectData.Phase.E4, EffectData.Phase.E4])
	var regeneration := AlienRegistry.get_effect(&"HP_regeneration")
	assert_eq([regeneration.applies_at, regeneration.consumed_at], [EffectData.Phase.E1, EffectData.Phase.E1])
	var hardness := AlienRegistry.get_effect(&"Hardness")
	assert_eq([hardness.applies_at, hardness.consumed_at], [EffectData.Phase.E3, EffectData.Phase.E2])
	var adrenalin := AlienRegistry.get_effect(&"Adrenalin")
	assert_eq([adrenalin.consumed_at, adrenalin.consumed_at_from_item], [EffectData.Phase.E3, EffectData.Phase.E1])
	var revive := AlienRegistry.get_effect(&"Revive")
	assert_eq(revive.applies_at, EffectData.Phase.ITEM)


func test_effect_rules_follow_the_original_code() -> void:
	assert_eq(AlienRegistry.get_effect(&"Paralyze").blocked_by, [&"Taunt"])
	assert_eq(AlienRegistry.get_effect(&"Taunt").blocked_by, [&"Paralyze"])
	assert_true(AlienRegistry.get_effect(&"Recharge").ignores_chance)
	assert_false(AlienRegistry.get_effect(&"Heal").ignores_chance)
	for effect_id: StringName in [&"HP_regeneration", &"Poison", &"Burn", &"Paralyze", &"Taunt", &"Trapped", &"Invulnerability"]:
		assert_true(AlienRegistry.get_effect(effect_id).unique, "%s no se acumula" % effect_id)
	assert_true(AlienRegistry.get_effect(&"Heal").immediate)
	assert_false(AlienRegistry.get_effect(&"Courage").immediate)
	var blind := AlienRegistry.get_effect(&"Blind")
	assert_eq(blind.affected_stat, EffectData.Stat.STRENGTH)
	assert_true(blind.lowers_stat)
