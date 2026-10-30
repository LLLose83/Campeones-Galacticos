extends GutTest
## Reglas del combate (DISEÑO §6, §7 y §16; D-012, D-014, D-015, D-025, D-040): turnos, ataque,
## defensa, cambios, objetos, efectos y fin de la pelea. El azar se fuerza con ScriptedRng: cada
## número de "rolls" es un Math.random() del original, en el mismo orden.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")
const Kind := BattleEvent.Kind

var _rules: GameRules


func before_all() -> void:
	_rules = AlienRegistry.rules


func after_each() -> void:
	_rules.stat_changes_revert_on_expire = false


func _request(engine: BattleEngine) -> ActionRequest:
	return engine.get_pending_request()


func _p1(engine: BattleEngine, index: int = 0) -> BattleAlien:
	return engine.state.side_1.aliens[index]


func _p2(engine: BattleEngine, index: int = 0) -> BattleAlien:
	return engine.state.side_2.aliens[index]


func _phase_events(events: Array[BattleEvent], phase: EffectData.Phase) -> Array[BattleEvent]:
	# Eventos de un momento de efectos: desde su EFFECTS_PHASE hasta el siguiente evento de otro tipo.
	var result: Array[BattleEvent] = []
	var inside := false
	for event: BattleEvent in events:
		if event.kind == Kind.EFFECTS_PHASE:
			inside = event.get_value("phase") == phase
			continue
		if inside and event.kind in [Kind.EFFECT_APPLIED, Kind.EFFECT_TRIGGERED, Kind.EFFECT_REMOVED, Kind.VITALS_CHANGED, Kind.ATTRIBUTES_CHANGED, Kind.ALIEN_DEFEATED]:
			result.append(event)
		else:
			inside = false
	return result


#region Turnos y ataque

func test_player_1_starts_and_turns_alternate() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1))
	var first := engine.take_events()
	assert_eq(H.kinds(H.without_empty_phases(first)), ["BATTLE_STARTED", "TURN_STARTED"] as Array[String])
	assert_eq(first[1].player, 1)
	assert_eq(_request(engine).player_number, 1)
	assert_eq(_request(engine).kind, ActionRequest.Kind.CHOOSE_ACTION)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(_request(engine).player_number, 2)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(_request(engine).player_number, 1)
	assert_eq(engine.state.turn, 3)


func test_action_menu_offers_unlocked_affordable_skills() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1))
	var options := _request(engine).options
	# Insectoid N1: Attack1 y Attack2 (nivel 1), Defense1. Defense2 pide nivel 3. Sin objetos ni
	# aliens para cambiar.
	var expected: Array[PlayerAction] = [PlayerAction.attack(&"Attack1"), PlayerAction.attack(&"Attack2"), PlayerAction.defend(&"Defense1")]
	assert_eq(options.size(), expected.size())
	for i: int in expected.size():
		assert_true(options[i].equals(expected[i]), "opción %d: %s" % [i, options[i]])
	_p1(engine).mp = 0
	H.act(engine, PlayerAction.defend(&"Defense1"))
	H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(_p1(engine).mp, 5, "Defense1 recarga el 35 % de 17")
	assert_false(_request(engine).allows(PlayerAction.attack(&"Attack2")), "Attack2 cuesta 12 MP")
	assert_true(_request(engine).allows(PlayerAction.attack(&"Attack1")))


func test_hit_damage_matches_design_vector() -> void:
	# DISEÑO §17: Insectoid J N1, Arañar (7.4) → Insectoid rival N1: daño 6.
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1), [0.99, 0.99])
	var events := H.act(engine, PlayerAction.attack(&"Attack1"))
	var hit := H.of_kind(events, Kind.ATTACK_HIT)
	assert_eq(hit.size(), 1)
	assert_eq(hit[0].player, 2)
	assert_eq(hit[0].get_value("damage"), 6)
	assert_eq(hit[0].get_value("critical"), false)
	assert_eq(_p2(engine).hp, 21 - 6)
	assert_eq(hit[0].get_value("hp"), 15)


func test_critical_hit_matches_design_vector() -> void:
	# DISEÑO §17: crítico 11. El segundo número decide el crítico (13 % en este caso).
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1), [0.99, 0.0])
	var hit := H.of_kind(H.act(engine, PlayerAction.attack(&"Attack1")), Kind.ATTACK_HIT)
	assert_eq(hit[0].get_value("damage"), 11)
	assert_eq(hit[0].get_value("critical"), true)


func test_damage_with_defense_reduction_matches_design_vector() -> void:
	# DISEÑO §17: con una defensa del 55 %, 2.
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1), [0.99, 0.99])
	H.give_effect(engine.state, &"Damage_Reduction", _p2(engine), _p2(engine), 1, 55, true)
	var hit := H.of_kind(H.act(engine, PlayerAction.attack(&"Attack1")), Kind.ATTACK_HIT)
	assert_eq(hit[0].get_value("damage"), 2)


func test_miss_does_no_damage_and_applies_no_effects() -> void:
	# Esquivar: 5 %. Un primer número de 0.01 es esquiva. Attack2 lleva Ceguera.
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1), [0.01])
	var events := H.act(engine, PlayerAction.attack(&"Attack2"))
	assert_eq(H.of_kind(events, Kind.ATTACK_MISSED).size(), 1)
	assert_eq(H.of_kind(events, Kind.ATTACK_HIT).size(), 0)
	assert_eq(H.of_kind(events, Kind.EFFECT_APPLIED).size(), 0)
	assert_eq(_p2(engine).hp, 21)
	assert_eq(_p1(engine).mp, 17 - 12, "el MP se paga aunque falle")


func test_skill_mp_is_paid_when_chosen() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1), [0.99, 0.99, 0.9, 0.5])
	var events := H.act(engine, PlayerAction.attack(&"Attack2"))
	var used := H.of_kind(events, Kind.SKILL_USED)
	assert_eq(used[0].get_value("skill"), &"Attack2")
	assert_eq(used[0].get_value("mp_cost"), 12)
	assert_eq(used[0].get_value("mp"), 5)
	assert_eq(_p1(engine).mp, 5)


func test_effect_turns_are_rolled_at_impact_before_the_critical() -> void:
	# Splixson N5, Telaraña (Attack3: Atrapado 100 %, 70 %, 1–3 turnos). Orden del original: acierto,
	# turnos de Atrapado (al crear el efecto), crítico y, en E3, la probabilidad del efecto.
	var engine := H.duel(H.player_alien(&"Splixson", 5), H.rival_alien(&"Insectoid", 5), [0.99, 0.9, 0.0, 0.1])
	var events := H.act(engine, PlayerAction.attack(&"Attack3"))
	assert_eq(H.of_kind(events, Kind.ATTACK_HIT)[0].get_value("critical"), true)
	var applied := H.of_kind(events, Kind.EFFECT_APPLIED)
	assert_eq(applied.size(), 1)
	assert_eq(applied[0].get_value("effect"), &"Trapped")
	assert_eq(applied[0].player, 2)
	assert_eq(applied[0].get_value("turns"), 1 + 1 + 2, "base 1 + mínimo 1 + ceil(0.9 × 2)")
	assert_true(_p2(engine).has_effect(&"Trapped"))


func test_enemy_effects_need_the_enemy_alive() -> void:
	# Si el ataque derrota al rival, sus efectos para el rival no se aplican.
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1)]
	var team_1: Array[AlienSpec] = [H.player_alien(&"Splixson", 5)]
	var engine := H.started(H.setup(team_1, team_2), [0.99, 0.5, 0.99])
	var events := H.act(engine, PlayerAction.attack(&"Attack3"))
	assert_eq(H.of_kind(events, Kind.ALIEN_DEFEATED).size(), 1)
	assert_eq(H.of_kind(events, Kind.EFFECT_APPLIED).size(), 0)
	assert_false(_p2(engine).has_effect(&"Trapped"))


func test_battle_ends_as_soon_as_the_last_enemy_falls() -> void:
	var engine := H.duel(H.player_alien(&"Pyronite", 10), H.rival_alien(&"Insectoid", 1), [0.99, 0.99])
	var events := H.act(engine, PlayerAction.attack(&"Attack1"))
	assert_eq(H.kinds(events), ["SKILL_USED", "ATTACK_HIT", "ALIEN_DEFEATED", "BATTLE_ENDED"] as Array[String])
	assert_true(engine.is_finished())
	assert_null(_request(engine))
	var result := engine.get_result()
	assert_eq(result.winner, 1)
	assert_true(result.player_1_won())
	assert_eq(result.turns, 1)
	assert_eq([result.team_size_1, result.team_size_2, result.alive_1, result.alive_2], [1, 1, 1, 0])
	GameLog.start_capture()
	assert_false(engine.submit(PlayerAction.attack(&"Attack1")), "la pelea ya terminó")
	GameLog.stop_capture()


func test_submit_rejects_actions_outside_the_request() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1))
	GameLog.start_capture()
	assert_false(engine.submit(PlayerAction.attack(&"Attack3")))
	assert_false(engine.submit(PlayerAction.swap(1)))
	var logged := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "no permitida"), 2)
	assert_not_null(_request(engine), "la petición sigue pendiente")

#endregion

#region Defensa

func test_defense_reduces_damage_until_its_next_e2() -> void:
	# Insectoid N5 defiende con Defense1 (30 %): Pyronite N10 le haría 24 y le hace int(24 × 0.7).
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Pyronite", 10), [0.99, 0.99])
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var applied := H.of_kind(events, Kind.EFFECT_APPLIED)
	assert_eq(applied[0].get_value("effect"), &"Damage_Reduction")
	assert_eq(applied[0].get_value("power"), 30)
	assert_eq(applied[1].get_value("effect"), &"Recharge")
	assert_eq(_p1(engine).damage_reduction, 30)
	var events_2 := H.act(engine, PlayerAction.attack(&"Attack1"))
	var hit := H.of_kind(events_2, Kind.ATTACK_HIT)
	assert_eq(hit[0].get_value("damage"), 16)
	# En su siguiente turno, la reducción se va en E2, antes del menú.
	var e2 := _phase_events(events_2, EffectData.Phase.E2)
	assert_eq(_p1(engine).damage_reduction, 0)
	assert_eq(H.of_kind(e2, Kind.EFFECT_REMOVED)[0].get_value("effect"), &"Damage_Reduction")
	assert_eq(H.of_kind(e2, Kind.EFFECT_REMOVED)[0].get_value("reason"), BattleEvent.REASON_EXPIRED)


func test_defense_recharges_mp() -> void:
	# Defense1 de Insectoid: Recargar 35 % de 17 MP = 5.
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1))
	_p1(engine).mp = 2
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var vitals := H.of_kind(events, Kind.VITALS_CHANGED)
	assert_eq(vitals[0].get_value("mp_delta"), 5)
	assert_eq(_p1(engine).mp, 7)

#endregion

#region Cambios y derrotas

func test_voluntary_swap_spends_the_action() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 1), H.player_alien(&"Splixson", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1)]
	var engine := H.started(H.setup(team_1, team_2))
	assert_true(_request(engine).allows(PlayerAction.swap(1)))
	var events := H.without_empty_phases(H.act(engine, PlayerAction.swap(1)))
	assert_eq(H.kinds(events).slice(0, 3), ["ALIEN_SWAPPED", "TURN_ENDED", "TURN_STARTED"] as Array[String])
	assert_eq(events[0].alien_index, 1)
	assert_eq(events[0].get_value("from"), 0)
	assert_eq(events[0].get_value("reason"), BattleEvent.SWAP_VOLUNTARY)
	assert_eq(engine.state.side_1.active_index, 1)
	assert_eq(_request(engine).player_number, 2)


func test_replacement_acts_in_the_same_turn() -> void:
	# DISEÑO §16, prueba 4: el alien que entra tras una derrota actúa en ese mismo turno, sin E1 ni E2.
	var team_1: Array[AlienSpec] = [H.player_alien(&"Pyronite", 10)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1), H.rival_alien(&"Splixson", 5)]
	var engine := H.started(H.setup(team_1, team_2), [0.99, 0.99])
	H.act(engine, PlayerAction.attack(&"Attack1"))
	var request := _request(engine)
	assert_eq(request.kind, ActionRequest.Kind.CHOOSE_REPLACEMENT)
	assert_eq(request.player_number, 2)
	assert_eq(request.options.size(), 1)
	assert_true(request.allows(PlayerAction.swap(1)))
	var events := H.act(engine, PlayerAction.swap(1))
	assert_eq(H.kinds(events), ["ALIEN_SWAPPED"] as Array[String])
	assert_eq(events[0].get_value("reason"), BattleEvent.SWAP_REPLACEMENT)
	assert_eq(_request(engine).kind, ActionRequest.Kind.CHOOSE_ACTION)
	assert_eq(_request(engine).player_number, 2)


func test_alien_defeated_by_its_own_poison_is_replaced_at_end_of_turn() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 1)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1)]
	var engine := H.started(H.setup(team_1, team_2))
	_p2(engine).hp = 2
	H.give_effect(engine.state, &"Poison", _p1(engine), _p2(engine), 3, 5)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var e4 := _phase_events(events, EffectData.Phase.E4)
	assert_eq(H.kinds(e4), ["EFFECT_TRIGGERED", "VITALS_CHANGED", "ALIEN_DEFEATED"] as Array[String])
	assert_eq(e4[2].player, 2)
	assert_eq(_request(engine).kind, ActionRequest.Kind.CHOOSE_REPLACEMENT)
	assert_eq(_request(engine).player_number, 2)
	events = H.act(engine, PlayerAction.swap(1))
	assert_eq(H.kinds(events).slice(0, 3), ["ALIEN_SWAPPED", "TURN_ENDED", "TURN_STARTED"] as Array[String])
	assert_eq(events[1].player, 2)
	assert_eq(events[1].alien_index, 1)
	assert_eq(_request(engine).player_number, 1)
	assert_true(_p2(engine).has_effect(&"Poison"), "el alien derrotado conserva sus efectos")


func test_battle_ends_when_your_last_alien_falls_to_its_own_effects() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 1), H.rival_alien(&"Insectoid", 1))
	_p1(engine).hp = 1
	H.give_effect(engine.state, &"Burn", _p2(engine), _p1(engine), 2, 3)
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(H.kinds(events).slice(-2), ["ALIEN_DEFEATED", "BATTLE_ENDED"] as Array[String])
	assert_eq(engine.get_result().winner, 2)


func test_trapped_blocks_swapping_but_not_the_omnitrix() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 1), H.player_alien(&"Splixson", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1)]
	var setup := H.setup(team_1, team_2)
	setup.player_1.inventory.add(&"Switch")
	var engine := BattleEngine.new(setup)
	H.give_effect(engine.state, &"Trapped", _p2(engine), _p1(engine), 3)
	engine.start()
	var request := _request(engine)
	assert_eq(request.options_of_kind(PlayerAction.Kind.SWAP).size(), 0)
	assert_true(request.allows(PlayerAction.use_item(&"Switch", 1)))
	assert_false(request.allows(PlayerAction.use_item(&"Switch", 0)), "no se cambia por el que ya está")
	var events := H.act(engine, PlayerAction.use_item(&"Switch", 1))
	assert_eq(H.kinds(events), ["ITEM_USED", "ALIEN_SWAPPED"] as Array[String])
	assert_eq(events[1].get_value("reason"), BattleEvent.SWAP_ITEM)
	assert_eq(_request(engine).player_number, 1, "el Omnitrix no gasta la acción")
	assert_eq(setup.player_1.inventory.get_amount(&"Switch"), 0)


func test_prototech_swaps_the_enemy_at_random() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 1)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1), H.rival_alien(&"Splixson", 5), H.rival_alien(&"Gourmand", 5)]
	var setup := H.setup(team_1, team_2)
	setup.player_1.inventory.add(&"SwitchE")
	var engine := H.started(setup, [0.7])
	assert_true(_request(engine).allows(PlayerAction.use_item(&"SwitchE", 0)))
	var events := H.act(engine, PlayerAction.use_item(&"SwitchE", 0))
	# Candidatos: 1 y 2. ceil(0.7 × 2) − 1 = 1 → el segundo candidato, la posición 2.
	assert_eq(events[1].kind, Kind.ALIEN_SWAPPED)
	assert_eq(events[1].player, 2)
	assert_eq(events[1].alien_index, 2)
	assert_eq(events[1].get_value("reason"), BattleEvent.SWAP_ENEMY_ITEM)
	assert_eq(engine.state.side_2.active_index, 2)
	assert_eq(_request(engine).player_number, 1)

#endregion

#region Objetos

func test_items_do_not_spend_the_action() -> void:
	# DISEÑO §6.1. Smoothie simple (Heal 20) sobre Insectoid N5 (44 PV): int(20 / 2 + 44 × 0.2) = 18.
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1)]
	var setup := H.setup(team_1, team_2)
	setup.player_1.inventory.add(&"Heal_1", 2)
	var engine := H.started(setup)
	_p1(engine).hp = 20
	var events := H.act(engine, PlayerAction.use_item(&"Heal_1", 0))
	assert_eq(H.kinds(events), ["ITEM_USED", "EFFECTS_PHASE", "EFFECT_APPLIED", "VITALS_CHANGED"] as Array[String])
	assert_eq(events[2].get_value("power"), 18)
	assert_eq(events[2].get_value("from_item"), true)
	assert_eq(events[3].get_value("hp"), 38)
	assert_eq(_p1(engine).hp, 38)
	assert_eq(setup.player_1.inventory.get_amount(&"Heal_1"), 1, "se gasta del inventario del perfil")
	assert_eq(_request(engine).player_number, 1)
	assert_eq(_request(engine).kind, ActionRequest.Kind.CHOOSE_ACTION)


func test_items_can_target_benched_aliens() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 5), H.player_alien(&"Splixson", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Insectoid", 1)]
	var setup := H.setup(team_1, team_2)
	setup.player_1.inventory.add(&"Courage_1")
	var engine := H.started(setup)
	assert_true(_request(engine).allows(PlayerAction.use_item(&"Courage_1", 1)))
	var events := H.act(engine, PlayerAction.use_item(&"Courage_1", 1))
	assert_eq(events[0].alien_index, 1)
	assert_eq(_p1(engine, 1).get_strength(), 26 + 5)
	assert_true(_p1(engine, 1).has_effect(&"Courage"))
	assert_eq(_p1(engine, 0).get_strength(), 26)


func test_courage_stays_after_it_expires() -> void:
	# DISEÑO §16, prueba 2 (B1, D-012): Splixson N4 con 5 puntos de fuerza entrenados, Fuerza
	# Tiranopede: FUERZA 28 → 33, y sigue en 33 cuando el efecto termina.
	var splixson := H.player_alien(&"Splixson", 4)
	splixson.trained_strength = 5
	var setup := H.setup([splixson] as Array[AlienSpec], [H.rival_alien(&"Insectoid", 1)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Courage_1")
	var engine := H.started(setup)
	assert_eq(_p1(engine).get_strength(), 28)
	H.act(engine, PlayerAction.use_item(&"Courage_1", 0))
	assert_eq(_p1(engine).get_strength(), 33)
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var e3 := _phase_events(events, EffectData.Phase.E3)
	assert_eq(H.of_kind(e3, Kind.EFFECT_REMOVED)[0].get_value("effect"), &"Courage")
	assert_false(_p1(engine).has_effect(&"Courage"))
	assert_eq(_p1(engine).get_strength(), 33)


func test_stat_changes_can_revert_when_they_expire() -> void:
	# Opción de D-012 (desactivada en el juego): el cambio se devuelve al terminar el efecto.
	_rules.stat_changes_revert_on_expire = true
	var splixson := H.player_alien(&"Splixson", 4)
	splixson.trained_strength = 5
	var setup := H.setup([splixson] as Array[AlienSpec], [H.rival_alien(&"Insectoid", 1)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Courage_1")
	var engine := H.started(setup)
	H.act(engine, PlayerAction.use_item(&"Courage_1", 0))
	assert_eq(_p1(engine).get_strength(), 33)
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(_p1(engine).get_strength(), 28)
	var attributes := H.of_kind(_phase_events(events, EffectData.Phase.E3), Kind.ATTRIBUTES_CHANGED)
	assert_eq(attributes[0].get_value("strength_delta"), -5)


func test_once_per_turn_items_and_invulnerability_minimum_damage() -> void:
	# Invulnerabilidad: una vez por turno; aun así cada golpe hace 1 de daño (B4, D-014).
	var setup := H.setup([H.player_alien(&"Insectoid", 5)] as Array[AlienSpec], [H.rival_alien(&"Pyronite", 10)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Invulnerability", 2)
	var engine := H.started(setup, [0.99, 0.99])
	var invulnerability := PlayerAction.use_item(&"Invulnerability", 0)
	assert_true(_request(engine).allows(invulnerability))
	H.act(engine, invulnerability)
	assert_eq(_p1(engine).damage_reduction, 100)
	assert_false(_request(engine).allows(invulnerability), "ya se usó en este turno")
	H.act(engine, PlayerAction.attack(&"Attack1"))
	var hit := H.of_kind(H.act(engine, PlayerAction.attack(&"Attack1")), Kind.ATTACK_HIT)
	assert_eq(hit[0].get_value("damage"), 1)
	assert_eq(_p1(engine).damage_reduction, 0, "se fue en el E2 de su siguiente turno")
	assert_true(_request(engine).allows(invulnerability), "en el turno siguiente se puede volver a usar")


func test_bonus_items_once_per_battle() -> void:
	var setup := H.setup([H.player_alien(&"Pyronite", 10)] as Array[AlienSpec], [H.rival_alien(&"Insectoid", 1)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Bonusxp", 2)
	setup.player_1.inventory.add(&"Bonusgold", 2)
	var engine := H.started(setup, [0.99, 0.99])
	H.act(engine, PlayerAction.use_item(&"Bonusxp", 0))
	H.act(engine, PlayerAction.use_item(&"Bonusgold", 0))
	assert_eq([engine.state.xp_bonus, engine.state.gold_bonus], [150, 150])
	assert_eq(_request(engine).options_of_kind(PlayerAction.Kind.USE_ITEM).size(), 0)
	H.act(engine, PlayerAction.attack(&"Attack1"))
	var result := engine.get_result()
	assert_eq([result.xp_bonus, result.gold_bonus], [150, 150])


func test_galvan_tec_gives_a_second_action() -> void:
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Splixson", 5), H.rival_alien(&"Insectoid", 5)]
	var setup := H.setup([H.player_alien(&"Pyronite", 10)] as Array[AlienSpec], team_2)
	setup.player_1.inventory.add(&"Doubleaction", 2)
	var engine := H.started(setup, [0.99, 0.99, 0.99, 0.99])
	H.act(engine, PlayerAction.use_item(&"Doubleaction", 0))
	assert_eq(engine.state.actions_left, 2)
	assert_false(_request(engine).allows(PlayerAction.use_item(&"Doubleaction", 0)), "una vez por turno")
	var events := H.act(engine, PlayerAction.attack(&"Attack1"))
	assert_eq(_p2(engine).hp, 41 - 32)
	assert_eq(H.of_kind(events, Kind.TURN_ENDED).size(), 0)
	assert_eq(_request(engine).player_number, 1, "segunda acción")
	events = H.act(engine, PlayerAction.attack(&"Attack1"))
	assert_false(_p2(engine).is_alive())
	assert_eq(H.of_kind(events, Kind.TURN_ENDED)[0].player, 1)
	assert_eq(_request(engine).kind, ActionRequest.Kind.CHOOSE_REPLACEMENT)


func test_revive_brings_back_a_defeated_alien_without_effects() -> void:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Insectoid", 5), H.player_alien(&"Splixson", 5)]
	var setup := H.setup(team_1, [H.rival_alien(&"Insectoid", 1)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Revive")
	var engine := BattleEngine.new(setup)
	var splixson := _p1(engine, 1)
	H.give_effect(engine.state, &"Poison", _p2(engine), splixson, 2, 4)
	splixson.hp = 0
	engine.start()
	var item_options := _request(engine).options_of_kind(PlayerAction.Kind.USE_ITEM)
	assert_eq(item_options.size(), 1, "solo sobre el alien derrotado")
	assert_true(item_options[0].equals(PlayerAction.use_item(&"Revive", 1)))
	var events := H.act(engine, PlayerAction.use_item(&"Revive", 1))
	# Flor de energía (Revive 50) sobre Splixson N5 (41 PV): int(41 × 0.5) = 20.
	assert_eq(splixson.hp, 20)
	assert_false(splixson.has_effect(&"Poison"))
	var removed := H.of_kind(events, Kind.EFFECT_REMOVED)
	assert_eq(removed[0].get_value("reason"), BattleEvent.REASON_WIPED)


func test_amber_ogia_removes_enemy_effects_but_not_lost_stats() -> void:
	var setup := H.setup([H.player_alien(&"Insectoid", 5)] as Array[AlienSpec], [H.rival_alien(&"Insectoid", 5)] as Array[AlienSpec])
	setup.player_1.inventory.add(&"Purify")
	var engine := BattleEngine.new(setup)
	var alien := _p1(engine)
	H.give_effect(engine.state, &"Poison", _p2(engine), alien, 3, 4)
	H.give_effect(engine.state, &"Blind", _p2(engine), alien, 3, 5, true)
	H.give_effect(engine.state, &"Courage", alien, alien, 2, 3, true)
	engine.start()
	assert_eq(alien.get_strength(), 26 - 5 + 3)
	var events := H.act(engine, PlayerAction.use_item(&"Purify", 0))
	assert_false(alien.has_effect(&"Poison"))
	assert_false(alien.has_effect(&"Blind"))
	assert_true(alien.has_effect(&"Courage"), "solo quita lo que puso el rival")
	assert_eq(H.of_kind(events, Kind.EFFECT_REMOVED).size(), 2)
	assert_eq(alien.get_strength(), 26 - 5 + 3, "B1: no devuelve la fuerza perdida")
	assert_false(_request(engine).allows(PlayerAction.use_item(&"Purify", 0)), "ya no sufre ningún estado")

#endregion

#region Efectos en los turnos

func test_poison_hits_at_the_victims_e4_and_expires() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	H.give_effect(engine.state, &"Poison", _p2(engine), _p1(engine), 2, 3)
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var e4 := _phase_events(events, EffectData.Phase.E4)
	assert_eq(H.kinds(e4), ["EFFECT_TRIGGERED", "VITALS_CHANGED"] as Array[String])
	assert_eq(e4[1].get_value("hp_delta"), -3)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	events = H.act(engine, PlayerAction.defend(&"Defense1"))
	e4 = _phase_events(events, EffectData.Phase.E4)
	assert_eq(H.kinds(e4), ["EFFECT_TRIGGERED", "VITALS_CHANGED", "EFFECT_REMOVED"] as Array[String])
	assert_eq(_p1(engine).hp, 44 - 6)
	assert_false(_p1(engine).has_effect(&"Poison"))


func test_regeneration_heals_at_e1() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	_p1(engine).hp = 10
	H.give_effect(engine.state, &"HP_regeneration", _p1(engine), _p1(engine), 2, 4)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	var events := H.act(engine, PlayerAction.defend(&"Defense1"))
	var e1 := _phase_events(events, EffectData.Phase.E1)
	assert_eq(H.kinds(e1), ["EFFECT_TRIGGERED", "VITALS_CHANGED"] as Array[String])
	assert_eq(_p1(engine).hp, 14)


func test_paralyze_blocks_attacks_for_turns_minus_one() -> void:
	# DISEÑO §7: N turnos de Paralizado bloquean N − 1, porque el primer descuento es en E1.
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	H.give_effect(engine.state, &"Paralyze", _p1(engine), _p2(engine), 2)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_eq(_request(engine).player_number, 2)
	assert_eq(_request(engine).options_of_kind(PlayerAction.Kind.ATTACK).size(), 0)
	assert_gt(_request(engine).options_of_kind(PlayerAction.Kind.DEFEND).size(), 0)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	H.act(engine, PlayerAction.defend(&"Defense1"))
	assert_false(_p2(engine).has_effect(&"Paralyze"))
	assert_gt(_request(engine).options_of_kind(PlayerAction.Kind.ATTACK).size(), 0)


func test_taunt_blocks_defending() -> void:
	var engine := H.duel_engine(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	H.give_effect(engine.state, &"Taunt", _p2(engine), _p1(engine), 3)
	engine.start()
	var request := _request(engine)
	assert_eq(request.options_of_kind(PlayerAction.Kind.DEFEND).size(), 0)
	assert_gt(request.options_of_kind(PlayerAction.Kind.ATTACK).size(), 0)
	assert_eq(request.options_of_kind(PlayerAction.Kind.PASS).size(), 0)


func test_paralyze_is_not_applied_over_taunt() -> void:
	# Pyronite N13, Attack4: Quemar 100 % y Paralizado 30 %. El rival ya está Indefenso: Paralizado
	# no se aplica ni tira su probabilidad.
	var engine := H.duel(H.player_alien(&"Pyronite", 13), H.rival_alien(&"Tetramand", 10), [0.99, 0.5, 0.99, 0.01, 0.5])
	H.give_effect(engine.state, &"Taunt", _p1(engine), _p2(engine), 3)
	var events := H.act(engine, PlayerAction.attack(&"Attack4"))
	var applied := H.of_kind(events, Kind.EFFECT_APPLIED)
	assert_true(_p2(engine).is_alive())
	assert_eq(applied.size(), 1)
	assert_eq(applied[0].get_value("effect"), &"Burn")
	assert_false(_p2(engine).has_effect(&"Paralyze"))
	var rng := engine.state.rng as H.ScriptedRng
	assert_eq(rng.used, 5, "acierto, turnos de Paralizado, crítico, probabilidad y turnos de Quemar")


func test_wipe_removes_self_buffs_but_not_damage_reduction() -> void:
	# Aracnochimpance N6, Attack3: Indefenso 30 % y Limpieza 100 %.
	var engine := H.duel(H.player_alien(&"Aracnochimpance", 6), H.rival_alien(&"Insectoid", 5), [0.99, 0.5, 0.99, 0.9, 0.5])
	var rival := _p2(engine)
	H.give_effect(engine.state, &"Courage", rival, rival, 2, 4, true)
	H.give_effect(engine.state, &"Damage_Reduction", rival, rival, 1, 30, true)
	var events := H.act(engine, PlayerAction.attack(&"Attack3"))
	assert_false(rival.has_effect(&"Courage"))
	assert_false(rival.has_effect(&"Taunt"), "0.9 > 30 %")
	var e3 := _phase_events(events, EffectData.Phase.E3)
	var applied := H.of_kind(e3, Kind.EFFECT_APPLIED)
	assert_eq(applied.size(), 1)
	assert_eq(applied[0].get_value("effect"), &"Wipe")
	var removed := H.of_kind(e3, Kind.EFFECT_REMOVED)
	assert_eq(removed.size(), 1, "la reducción de daño no se anula")
	assert_eq(removed[0].get_value("effect"), &"Courage")
	assert_eq(removed[0].get_value("reason"), BattleEvent.REASON_WIPED)
	assert_eq(removed[0].player, 2)
	assert_eq(rival.get_strength(), 21 + 4, "B1: la fuerza ganada se queda")
	# La reducción de daño termina por sí sola en el E2 del rival.
	var e2_removed := H.of_kind(_phase_events(events, EffectData.Phase.E2), Kind.EFFECT_REMOVED)
	assert_eq(e2_removed[0].get_value("effect"), &"Damage_Reduction")
	assert_eq(e2_removed[0].get_value("reason"), BattleEvent.REASON_EXPIRED)


func test_drain_takes_mp_from_the_rival() -> void:
	# Gourmand N5, Attack3: Drenar 35 % de los 34 MP de Insectoid N5 = 11.
	var engine := H.duel(H.player_alien(&"Gourmand", 5), H.rival_alien(&"Insectoid", 5), [0.99, 0.99, 0.5, 0.5])
	var events := H.act(engine, PlayerAction.attack(&"Attack3"))
	assert_eq(_p2(engine).mp, 34 - 11)
	var vitals := H.of_kind(_phase_events(events, EffectData.Phase.E3), Kind.VITALS_CHANGED)
	var rival_vitals := vitals.filter(func(event: BattleEvent) -> bool: return event.player == 2)
	assert_eq(rival_vitals[0].get_value("mp_delta"), -11)

#endregion

#region D-015: sin acciones posibles

func test_ai_gets_free_emergency_amber_ogia_when_it_cannot_act() -> void:
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	H.give_effect(engine.state, &"Paralyze", _p1(engine), _p2(engine), 3)
	H.give_effect(engine.state, &"Taunt", _p1(engine), _p2(engine), 3)
	H.act(engine, PlayerAction.defend(&"Defense1"))
	var request := _request(engine)
	assert_eq(request.player_number, 2)
	var expected: Array[PlayerAction] = [PlayerAction.use_item(&"Purify", 0), PlayerAction.pass_turn()]
	assert_eq(request.options.size(), 2)
	for i: int in expected.size():
		assert_true(request.options[i].equals(expected[i]), str(request.options[i]))
	var events := H.act(engine, PlayerAction.use_item(&"Purify", 0))
	assert_eq(events[0].get_value("emergency"), true)
	assert_false(_p2(engine).has_effect(&"Paralyze"))
	assert_false(_p2(engine).has_effect(&"Taunt"))
	assert_eq(engine.state.side_2.inventory.get_amount(&"Purify"), 0, "no estaba en el inventario")
	request = _request(engine)
	assert_eq(request.player_number, 2)
	assert_gt(request.options_of_kind(PlayerAction.Kind.ATTACK).size(), 0)
	assert_eq(request.options_of_kind(PlayerAction.Kind.PASS).size(), 0)


func test_without_any_action_the_turn_can_be_passed() -> void:
	# El jugador no tiene objeto de emergencia: solo puede pasar.
	var engine := H.duel(H.player_alien(&"Insectoid", 5), H.rival_alien(&"Insectoid", 5))
	H.give_effect(engine.state, &"Paralyze", _p2(engine), _p1(engine), 3)
	H.give_effect(engine.state, &"Taunt", _p2(engine), _p1(engine), 3)
	H.act(engine, PlayerAction.attack(&"Attack1"))
	H.act(engine, PlayerAction.defend(&"Defense1"))
	var request := _request(engine)
	assert_eq(request.player_number, 1)
	assert_eq(request.options.size(), 1)
	assert_true(request.options[0].equals(PlayerAction.pass_turn()))
	var events := H.without_empty_phases(H.act(engine, PlayerAction.pass_turn()))
	assert_eq(H.kinds(events).slice(0, 2), ["TURN_PASSED", "TURN_ENDED"] as Array[String])
	assert_eq(_request(engine).player_number, 2)

#endregion

#region Determinismo

func test_same_seed_and_decisions_give_the_same_battle() -> void:
	var first := _scripted_battle(77)
	var second := _scripted_battle(77)
	assert_eq(first, second)
	assert_ne(first, _scripted_battle(78), "otra semilla, otra pelea")


## Una pelea en la que ambos usan siempre su primera opción.
func _scripted_battle(rng_seed: int) -> Array[Dictionary]:
	var team_1: Array[AlienSpec] = [H.player_alien(&"Pyronite", 10), H.player_alien(&"Insectoid", 5)]
	var team_2: Array[AlienSpec] = [H.rival_alien(&"Tetramand", 10), H.rival_alien(&"Splixson", 5)]
	var engine := BattleEngine.new(H.setup(team_1, team_2, rng_seed))
	engine.start()
	var history: Array[Dictionary] = []
	var steps := 0
	while not engine.is_finished() and steps < 300:
		var request := engine.get_pending_request()
		var options := request.options_of_kind(PlayerAction.Kind.ATTACK)
		engine.submit(options[-1] if not options.is_empty() else request.options[0])
		steps += 1
	for event: BattleEvent in engine.take_events():
		history.append(event.to_dict())
	return history

#endregion

