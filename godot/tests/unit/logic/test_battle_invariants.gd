extends GutTest
## Pruebas de propiedades del combate: cientos de peleas con equipos al azar y un jugador que elige
## al azar entre todas sus opciones (también todos los objetos), comprobando después de cada paso
## que el estado sigue siendo coherente. Complementan las pruebas de reglas concretas.

const H := preload("res://tests/unit/logic/battle_test_helpers.gd")
const BATTLES: int = 150
const MAX_DECISIONS: int = 3000
## Todos los objetos, para que el jugador al azar los use.
const ITEMS: Array[StringName] = [
	&"Heal_1", &"Heal_3", &"Courage_2", &"Hardness_2", &"Adrenalin_2", &"Recharge_2", &"Purify",
	&"Elixir", &"Invulnerability", &"Bonusxp", &"Bonusgold", &"Switch", &"SwitchE", &"Revive",
	&"Doubleaction",
]

var _rules: GameRules
var _problems: PackedStringArray = []


## Elige al azar entre todas las opciones de cada petición.
class RandomInputProvider:
	extends InputProvider
	var rng: SeededRng

	func _init(decision_rng: SeededRng) -> void:
		rng = decision_rng

	func _on_request(request: ActionRequest) -> void:
		_deliver(request.options[rng.index(request.options.size())])


func before_all() -> void:
	_rules = AlienRegistry.rules


func after_each() -> void:
	_rules.stat_changes_revert_on_expire = false


func test_random_battles_keep_the_state_consistent() -> void:
	for i: int in BATTLES:
		_play(i, i % 3 == 0)
	assert_eq(_problems.size(), 0, "\n".join(_problems.slice(0, 20)))


func _play(index: int, revert_stats: bool) -> void:
	_rules.stat_changes_revert_on_expire = revert_stats
	var rng := SeededRng.with_seed(1000 + index)
	var setup := H.setup(_random_team(rng, false), _random_team(rng, true), rng.next_seed())
	for item_id: StringName in ITEMS:
		setup.player_1.inventory.add(item_id, rng.range_int(0, 2))
	var engine := BattleEngine.new(setup)
	var player_1 := RandomInputProvider.new(SeededRng.with_seed(rng.next_seed()))
	var player_2: InputProvider
	if index % 2 == 0:
		player_2 = AIInputProvider.new(engine.state, SeededRng.with_seed(rng.next_seed()))
	else:
		player_2 = RandomInputProvider.new(SeededRng.with_seed(rng.next_seed()))
	var runner := BattleRunner.new(engine, player_1, player_2)
	runner.max_decisions = MAX_DECISIONS
	var label := "pelea %d" % index
	var history: Array[BattleEvent] = []
	runner.advanced.connect(func(events: Array[BattleEvent]) -> void:
		history.append_array(events)
		_check_state(engine, label, revert_stats))
	var result := runner.run_to_end()
	if result == null:
		_problems.append("%s: no terminó en %d decisiones" % [label, MAX_DECISIONS])
		return
	_check_end(engine, result, history, label)


func _random_team(rng: SeededRng, rival: bool) -> Array[AlienSpec]:
	var available := AlienRegistry.get_available_aliens()
	var team: Array[AlienSpec] = []
	for i: int in rng.range_int(1, 4):
		var alien := available[rng.index(available.size())]
		team.append(AlienSpec.create(alien, rng.range_int(1, 30), rival))
	return team


## Coherencia del estado tras cada tanda de eventos.
func _check_state(engine: BattleEngine, label: String, revert_stats: bool) -> void:
	var state := engine.state
	for side: BattleSide in [state.side_1, state.side_2]:
		for alien: BattleAlien in side.aliens:
			var where := "%s J%d#%d" % [label, alien.player, alien.index]
			if alien.hp < 0 or alien.hp > alien.max_hp or alien.mp < 0 or alien.mp > alien.max_mp:
				_problems.append("%s: PV %d/%d, MP %d/%d" % [where, alien.hp, alien.max_hp, alien.mp, alien.max_mp])
			var reduction := 0
			var bonus := [0, 0, 0]
			for effect: BattleEffect in alien.effects:
				if effect.hits <= 0:
					_problems.append("%s: %s sigue en la lista con %d turnos" % [where, effect.get_id(), effect.hits])
				if effect.wiped:
					_problems.append("%s: %s anulado sigue en la lista" % [where, effect.get_id()])
				if not effect.affecting:
					continue
				if effect.get_id() in [&"Damage_Reduction", &"Invulnerability"]:
					reduction += effect.calculated_power
				if effect.behavior is StatChangeBehavior and effect.target == alien:
					var stat := (effect.behavior as StatChangeBehavior)._stat()
					bonus[stat] += effect.applied_change
			if alien.damage_reduction != reduction:
				_problems.append("%s: reducción de daño %d, sus efectos suman %d" % [where, alien.damage_reduction, reduction])
			if revert_stats and [alien.bonus_strength, alien.bonus_defense, alien.bonus_agility] != bonus:
				_problems.append("%s: bonificaciones %s, sus efectos suman %s" % [where, [alien.bonus_strength, alien.bonus_defense, alien.bonus_agility], bonus])
		for item_id: StringName in side.inventory.get_item_ids():
			if side.inventory.get_amount(item_id) < 0:
				_problems.append("%s: %s con unidades negativas" % [label, item_id])
	var request := engine.get_pending_request()
	if request != null:
		if request.options.is_empty():
			_problems.append("%s: petición sin opciones" % label)
		if request.player_number != state.active_player:
			_problems.append("%s: la petición es para el jugador %d y juega el %d" % [label, request.player_number, state.active_player])


## Coherencia del final y de la secuencia de eventos.
func _check_end(engine: BattleEngine, result: BattleResult, history: Array[BattleEvent], label: String) -> void:
	var winner := engine.state.get_side(result.winner)
	var loser := engine.state.get_side(BattleState.opponent_of(result.winner))
	if not winner.has_alive_aliens() or loser.has_alive_aliens():
		_problems.append("%s: gana el jugador %d con %d vivos contra %d" % [label, result.winner, winner.count_alive(), loser.count_alive()])
	if history.is_empty() or history[-1].kind != BattleEvent.Kind.BATTLE_ENDED:
		_problems.append("%s: el último evento no es BATTLE_ENDED" % label)
	var expected_player := 1
	for event: BattleEvent in history:
		if event.kind == BattleEvent.Kind.TURN_STARTED:
			if event.player != expected_player:
				_problems.append("%s: turno %s de jugador %d, tocaba el %d" % [label, event.get_value("turn"), event.player, expected_player])
			expected_player = BattleState.opponent_of(event.player)
		if event.kind == BattleEvent.Kind.ITEM_USED and event.player == 2 and not event.get_value("emergency", false) and engine.state.side_2.inventory.get_entry_count() == 0:
			_problems.append("%s: la IA usó un objeto que no tenía" % label)
