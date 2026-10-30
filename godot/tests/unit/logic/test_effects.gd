extends GutTest
## Comportamientos de los efectos (DISEÑO §7; D-012, D-039): cálculo, momentos en que actúan y se
## descuentan, y reglas para aplicarse. Cada número de "rolls" es un Math.random() del original.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")

var _rules: GameRules


func before_all() -> void:
	_rules = AlienRegistry.rules


func after_each() -> void:
	_rules.stat_changes_revert_on_expire = false


## Estado de una pelea sin empezar: jugador 1 con Insectoid N5 (44 PV, 34 MP, 26/30/26) y jugador 2
## con Pyronite N10 (64 PV, 54 MP, 54/50/57).
func _state(rolls: Array[float] = []) -> BattleState:
	var engine := H.duel_engine(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Pyronite", 10), rolls)
	return engine.state


func _effect(state: BattleState, effect_id: StringName, power: int, source: BattleEffect.Source, min_turns: int = 0, max_turns: int = 0, chance: int = 100) -> BattleEffect:
	return BattleEffect.create(AlienRegistry.get_effect(effect_id), power, chance, min_turns, max_turns, source, state)


## Crea, prepara (lanza el jugador 1) y calcula un efecto.
func _calculated(state: BattleState, effect_id: StringName, power: int, source: BattleEffect.Source, min_turns: int = 0, max_turns: int = 0) -> BattleEffect:
	var effect := _effect(state, effect_id, power, source, min_turns, max_turns)
	effect.setup(state.side_1.aliens[0], state.side_2.aliens[0])
	effect.behavior.calculate(effect, state)
	return effect


#region Catálogo

func test_every_effect_has_its_behavior_script() -> void:
	assert_eq(AlienRegistry.get_effects().size(), 24)
	for data: EffectData in AlienRegistry.get_effects():
		assert_true(EffectBehaviors.exists(data.behavior), "%s → %s" % [data.id, data.behavior])
		var behavior := EffectBehaviors.get_behavior(data.behavior)
		var script := behavior.get_script() as Script
		assert_eq(script.resource_path, EffectBehaviors.script_path(data.behavior))
	assert_eq(AlienRegistry.get_load_errors().size(), 0)


func test_unknown_behavior_is_reported_once_and_does_nothing() -> void:
	var behavior_id := StringName("no_existe_%d" % Time.get_ticks_usec())
	GameLog.start_capture()
	var behavior := EffectBehaviors.get_behavior(behavior_id)
	EffectBehaviors.get_behavior(behavior_id)
	var logged := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(logged, GameLog.Level.ERROR, String(behavior_id)), 1)
	assert_false(EffectBehaviors.exists(behavior_id))
	assert_eq((behavior.get_script() as Script).resource_path, "res://logic/effects/effect_behavior.gd")


func test_family_bases_are_not_behaviors() -> void:
	assert_false(EffectBehaviors.exists(&"stat_change_behavior"))
	assert_false(EffectBehaviors.exists(&"periodic_hp_behavior"))
	assert_false(EffectBehaviors.exists(&"disable_behavior"))

#endregion

#region Cálculo

func test_raising_a_stat_from_a_skill_uses_the_target_base() -> void:
	# Valor 10 % sobre FUE 26 = 2; turnos 0 + 1 + ceil(0.5 × 2) = 2.
	var state := _state([0.5])
	var effect := _calculated(state, &"Courage", 10, BattleEffect.Source.SKILL, 1, 3)
	assert_eq(effect.calculated_power, 2)
	assert_eq(effect.hits, 2)
	effect.behavior.affect(effect, state)
	assert_eq(state.side_1.aliens[0].get_strength(), 28)


func test_lowering_a_stat_uses_the_casters_base() -> void:
	# Ceguera 10 % lanzada por Pyronite (FUE 54) sobre Insectoid: −5. Turnos: base 1 + 2 + 1.
	var state := _state([0.5])
	var effect := _effect(state, &"Blind", 10, BattleEffect.Source.SKILL, 2, 4)
	effect.setup(state.side_2.aliens[0], state.side_1.aliens[0])
	effect.behavior.calculate(effect, state)
	assert_eq(effect.calculated_power, 5)
	assert_eq(effect.hits, 1 + 2 + 1)
	effect.behavior.affect(effect, state)
	assert_eq(state.side_1.aliens[0].get_strength(), 21)


func test_item_stat_changes_are_flat_and_last_base_plus_one() -> void:
	var state := _state()
	var courage := _calculated(state, &"Courage", 5, BattleEffect.Source.ITEM)
	assert_eq([courage.calculated_power, courage.hits], [5, 1])
	var brake := _calculated(state, &"Brake", 7, BattleEffect.Source.ITEM)
	assert_eq([brake.calculated_power, brake.hits], [7, 2], "Freno tiene 1 turno base")


func test_stat_changes_are_at_least_one() -> void:
	var state := _state()
	var effect := _calculated(state, &"Hardness", 1, BattleEffect.Source.SKILL, 1, 1)
	assert_eq(effect.calculated_power, 1, "int(30 × 0.01) = 0 → 1")


func test_total_stats_never_drop_below_one() -> void:
	var alien := _state().side_1.aliens[0]
	alien.add_bonus(AlienStats.Trainable.DEFENSE, -100)
	assert_eq(alien.get_defense(), 1)


func test_heal_from_skill_and_item() -> void:
	var state := _state()
	assert_eq(_calculated(state, &"Heal", 25, BattleEffect.Source.SKILL, 1, 1).calculated_power, 11, "44 × 0.25")
	assert_eq(_calculated(state, &"Heal", 50, BattleEffect.Source.ITEM).calculated_power, 47, "50 / 2 + 44 × 0.5")


func test_periodic_damage_and_healing() -> void:
	var state := _state()
	assert_eq(_calculated(state, &"Poison", 10, BattleEffect.Source.SKILL, 2, 2).calculated_power, 6, "10 % de los 64 PV de Pyronite")
	assert_eq(_calculated(state, &"Poison", 10, BattleEffect.Source.ITEM).calculated_power, 6, "Veneno de objeto: también %")
	assert_eq(_calculated(state, &"Burn", 7, BattleEffect.Source.ITEM).calculated_power, 7, "Quemar de objeto: fijo")
	var regeneration := _calculated(state, &"HP_regeneration", 20, BattleEffect.Source.ITEM)
	assert_eq([regeneration.calculated_power, regeneration.hits], [8, 1], "20 % de 44, 1 turno")


func test_periodic_effects_act_in_every_matching_phase() -> void:
	var state := _state()
	var poison := _calculated(state, &"Poison", 10, BattleEffect.Source.SKILL, 3, 3)
	var pyronite := state.side_2.aliens[0]
	assert_false(poison.check_affect(EffectData.Phase.E3, state))
	assert_true(poison.check_affect(EffectData.Phase.E4, state))
	assert_true(poison.check_affect(EffectData.Phase.E4, state))
	assert_false(poison.check_affect(EffectData.Phase.ITEM, state), "nunca al usar el objeto")
	assert_eq(pyronite.hp, 64 - 12)


func test_other_effects_act_once() -> void:
	var state := _state()
	var courage := _calculated(state, &"Courage", 10, BattleEffect.Source.SKILL, 1, 1)
	assert_true(courage.check_affect(EffectData.Phase.E3, state))
	assert_false(courage.check_affect(EffectData.Phase.E3, state))
	assert_eq(state.side_1.aliens[0].get_strength(), 26 + 2)


func test_item_effects_act_when_used() -> void:
	var state := _state()
	var courage := _calculated(state, &"Courage", 5, BattleEffect.Source.ITEM)
	assert_true(courage.check_affect(EffectData.Phase.ITEM, state))
	var skill_courage := _calculated(state, &"Courage", 10, BattleEffect.Source.SKILL, 1, 1)
	assert_false(skill_courage.check_affect(EffectData.Phase.ITEM, state))


func test_drain_has_no_minimum() -> void:
	var state := _state()
	var drain := _effect(state, &"Drain", 1, BattleEffect.Source.SKILL, 1, 1)
	drain.setup(state.side_1.aliens[0], state.side_1.aliens[0])
	drain.behavior.calculate(drain, state)
	assert_eq(drain.calculated_power, 0, "int(34 × 0.01) = 0, sin mínimo")


func test_recharge_has_a_minimum_of_one() -> void:
	var state := _state()
	assert_eq(_calculated(state, &"Recharge", 1, BattleEffect.Source.SKILL).calculated_power, 1)
	assert_eq(_calculated(state, &"Recharge", 25, BattleEffect.Source.ITEM).calculated_power, 25, "de objeto: fijo")
	assert_eq(_calculated(state, &"Recharge", 35, BattleEffect.Source.SKILL).hits, 1)


func test_invulnerability_is_always_full_reduction() -> void:
	var state := _state()
	var effect := _calculated(state, &"Invulnerability", 40, BattleEffect.Source.ITEM)
	assert_eq([effect.calculated_power, effect.hits], [100, 1])
	effect.behavior.affect(effect, state)
	assert_eq(state.side_1.aliens[0].damage_reduction, 100)
	effect.behavior.unaffect(effect, state)
	assert_eq(state.side_1.aliens[0].damage_reduction, 0)


func test_disabling_effects_roll_their_turns_when_created() -> void:
	# Paralizado 1–2: base 1 + 1 + ceil(0.4 × 1) = 3, antes de calcular nada.
	var state := _state([0.4])
	var effect := _effect(state, &"Paralyze", 15, BattleEffect.Source.SKILL, 1, 2)
	assert_eq(effect.hits, 3)
	assert_eq((state.rng as H.ScriptedRng).used, 1)
	effect.setup(state.side_1.aliens[0], state.side_2.aliens[0])
	effect.behavior.calculate(effect, state)
	assert_eq(effect.hits, 3, "calcular no cambia sus turnos")
	assert_true(effect.behavior.blocks(PlayerAction.Kind.ATTACK))
	assert_false(effect.behavior.blocks(PlayerAction.Kind.DEFEND))


func test_turn_roll_with_equal_min_and_max_still_consumes_a_number() -> void:
	var state := _state([0.9])
	var effect := _calculated(state, &"Courage", 10, BattleEffect.Source.SKILL, 1, 1)
	assert_eq(effect.hits, 1)
	assert_eq((state.rng as H.ScriptedRng).used, 1)

#endregion

#region Duración y anulación

func test_consumption_only_in_its_phase_and_only_while_acting() -> void:
	var state := _state()
	var hardness := _calculated(state, &"Hardness", 10, BattleEffect.Source.ITEM)
	hardness.check_consumption(EffectData.Phase.E2, state)
	assert_eq(hardness.hits, 1, "aún no actúa")
	hardness.check_affect(EffectData.Phase.ITEM, state)
	hardness.check_consumption(EffectData.Phase.E3, state)
	assert_eq(hardness.hits, 1, "Dureza se descuenta en E2")
	hardness.check_consumption(EffectData.Phase.E2, state)
	assert_eq(hardness.hits, 0)
	assert_false(hardness.affecting)


func test_adrenalin_from_an_item_is_consumed_at_e1() -> void:
	var state := _state()
	var item := _calculated(state, &"Adrenalin", 5, BattleEffect.Source.ITEM)
	var skill := _calculated(state, &"Adrenalin", 10, BattleEffect.Source.SKILL, 1, 1)
	assert_eq(item.get_consumed_at(), EffectData.Phase.E1)
	assert_eq(skill.get_consumed_at(), EffectData.Phase.E3)


func test_stat_changes_stay_when_they_end_unless_the_option_is_on() -> void:
	var state := _state()
	var alien := state.side_1.aliens[0]
	var courage := _calculated(state, &"Courage", 5, BattleEffect.Source.ITEM)
	courage.check_affect(EffectData.Phase.ITEM, state)
	courage.check_consumption(EffectData.Phase.E3, state)
	assert_eq(alien.get_strength(), 31, "B1: el original no lo retira")
	_rules.stat_changes_revert_on_expire = true
	var second := _calculated(state, &"Courage", 5, BattleEffect.Source.ITEM)
	second.check_affect(EffectData.Phase.ITEM, state)
	assert_eq(alien.get_strength(), 36)
	second.check_consumption(EffectData.Phase.E3, state)
	assert_eq(alien.get_strength(), 31)


func test_wiping_twice_undoes_once() -> void:
	var state := _state()
	var alien := state.side_1.aliens[0]
	var reduction := _calculated(state, &"Damage_Reduction", 30, BattleEffect.Source.SKILL)
	reduction.check_affect(EffectData.Phase.E3, state)
	reduction.shown = true
	assert_eq(alien.damage_reduction, 30)
	reduction.wipe(state)
	reduction.wipe(state)
	assert_true(reduction.wiped)
	assert_eq(alien.damage_reduction, 0)

#endregion

#region Si se aplican

func test_unique_effects_do_not_stack() -> void:
	var state := _state([0.01])
	var pyronite := state.side_2.aliens[0]
	H.give_effect(state, &"Poison", state.side_1.aliens[0], pyronite, 2, 6)
	var poison := _effect(state, &"Poison", 10, BattleEffect.Source.SKILL, 2, 2)
	poison.setup(state.side_1.aliens[0], pyronite)
	assert_false(poison.behavior.does_effect(poison, state))
	assert_eq((state.rng as H.ScriptedRng).used, 0, "no tira la probabilidad")


func test_paralyze_and_taunt_block_each_other() -> void:
	var state := _state([0.01, 0.01, 0.01, 0.01])
	var caster := state.side_1.aliens[0]
	var pyronite := state.side_2.aliens[0]
	H.give_effect(state, &"Taunt", caster, pyronite, 2)
	var paralyze := _effect(state, &"Paralyze", 0, BattleEffect.Source.SKILL, 1, 1, 100)
	paralyze.setup(caster, pyronite)
	assert_false(paralyze.behavior.does_effect(paralyze, state))
	pyronite.effects.clear()
	H.give_effect(state, &"Paralyze", caster, pyronite, 2)
	var taunt := _effect(state, &"Taunt", 0, BattleEffect.Source.SKILL, 1, 1, 100)
	taunt.setup(caster, pyronite)
	assert_false(taunt.behavior.does_effect(taunt, state))


func test_chance_is_rolled_against_the_data() -> void:
	# Ceguera 35 %: random() <= 0.35.
	var state := _state([0.35, 0.36])
	var blind := _effect(state, &"Blind", 10, BattleEffect.Source.SKILL, 1, 1, 35)
	blind.setup(state.side_1.aliens[0], state.side_2.aliens[0])
	assert_true(blind.behavior.does_effect(blind, state))
	assert_false(blind.behavior.does_effect(blind, state))


func test_effects_that_ignore_chance() -> void:
	var state := _state([0.99])
	var recharge := _effect(state, &"Recharge", 35, BattleEffect.Source.SKILL, 1, 1, 0)
	recharge.setup(state.side_1.aliens[0], state.side_2.aliens[0])
	assert_true(recharge.behavior.does_effect(recharge, state))
	assert_eq((state.rng as H.ScriptedRng).used, 0)


func test_purify_skill_needs_a_negative_state() -> void:
	var state := _state([0.01])
	var alien := state.side_1.aliens[0]
	var purify := _effect(state, &"Purify", 100, BattleEffect.Source.SKILL, 1, 1, 100)
	purify.setup(alien, state.side_2.aliens[0])
	assert_false(purify.behavior.does_effect(purify, state))
	H.give_effect(state, &"Trapped", state.side_2.aliens[0], alien, 2)
	assert_true(purify.behavior.does_effect(purify, state))


func test_wipe_needs_a_buff_on_the_enemy() -> void:
	var state := _state([0.01])
	var pyronite := state.side_2.aliens[0]
	var wipe := _effect(state, &"Wipe", 20, BattleEffect.Source.SKILL, 1, 1, 100)
	wipe.setup(state.side_1.aliens[0], pyronite)
	H.give_effect(state, &"Damage_Reduction", pyronite, pyronite, 1, 30)
	assert_false(wipe.behavior.does_effect(wipe, state), "la reducción de daño no cuenta")
	H.give_effect(state, &"Hardness", pyronite, pyronite, 1, 5)
	assert_true(wipe.behavior.does_effect(wipe, state))


func test_item_targets() -> void:
	var state := _state()
	var alien := state.side_1.aliens[0]
	var heal := EffectBehaviors.get_behavior(&"heal")
	var revive := EffectBehaviors.get_behavior(&"revive")
	var purify := EffectBehaviors.get_behavior(&"purify")
	assert_true(heal.accepts_item_target(alien, state))
	assert_false(revive.accepts_item_target(alien, state))
	assert_false(purify.accepts_item_target(alien, state))
	H.give_effect(state, &"Poison", state.side_2.aliens[0], alien, 2, 3)
	assert_true(purify.accepts_item_target(alien, state))
	alien.hp = 0
	assert_false(heal.accepts_item_target(alien, state))
	assert_true(revive.accepts_item_target(alien, state))
	assert_false(purify.accepts_item_target(alien, state), "Purify solo sobre aliens vivos")

#endregion
