@abstract
extends RefCounted
## Ayudas para las pruebas del combate: preparar peleas, forzar el azar y poner efectos a mano.
## Se usa con preload, como design_tables.gd.


## Generador que devuelve los números indicados en orden (y 0.5 cuando se acaban). Sirve para
## forzar aciertos, críticos y probabilidades sin buscar semillas.
class ScriptedRng:
	extends SeededRng
	var values: Array[float] = []
	var used: int = 0

	func _init(sequence: Array[float] = []) -> void:
		super()
		values = sequence

	func random() -> float:
		used += 1
		if values.is_empty():
			return 0.5
		return values.pop_front()


## Un alien del jugador (sin entrenar).
static func player_alien(alien_id: StringName, level: int) -> AlienSpec:
	return AlienSpec.create(AlienRegistry.get_alien(alien_id), level)


## Un alien rival (con la reducción de stats de los rivales).
static func rival_alien(alien_id: StringName, level: int) -> AlienSpec:
	return AlienSpec.create(AlienRegistry.get_alien(alien_id), level, true)


## Una pelea de exhibición entre dos equipos con las reglas y fórmulas del juego.
static func setup(team_1: Array[AlienSpec], team_2: Array[AlienSpec], rng_seed: int = 1) -> BattleSetup:
	var battle_setup := BattleSetup.new()
	battle_setup.rules = AlienRegistry.rules
	battle_setup.formulas = AlienRegistry.formulas
	battle_setup.rng_seed = rng_seed
	battle_setup.player_1.team = team_1
	battle_setup.player_2.team = team_2
	battle_setup.player_2.emergency_item = AlienRegistry.rules.ai_emergency_item
	return battle_setup


## Pelea 1 contra 1 sin empezar, con el azar forzado (para poner efectos antes del primer turno).
static func duel_engine(alien_1: AlienSpec, alien_2: AlienSpec, rolls: Array[float] = []) -> BattleEngine:
	var team_1: Array[AlienSpec] = [alien_1]
	var team_2: Array[AlienSpec] = [alien_2]
	var engine := BattleEngine.new(setup(team_1, team_2))
	engine.state.rng = ScriptedRng.new(rolls)
	return engine


## Pelea 1 contra 1 ya empezada, con el azar forzado. Se detiene en el menú del jugador 1.
static func duel(alien_1: AlienSpec, alien_2: AlienSpec, rolls: Array[float] = []) -> BattleEngine:
	var engine := duel_engine(alien_1, alien_2, rolls)
	engine.start()
	return engine


## Crea y empieza una pelea con el azar forzado por [param rolls].
static func started(battle_setup: BattleSetup, rolls: Array[float] = []) -> BattleEngine:
	var engine := BattleEngine.new(battle_setup)
	engine.state.rng = ScriptedRng.new(rolls)
	engine.start()
	return engine


## Pone en el alien un efecto que ya está actuando, como si lo hubiera lanzado [param owner]. Con
## [param apply_now] hace además lo que hace al actuar (subir un stat, reducir el daño…); sin él,
## el efecto queda en la lista sin haber cambiado nada (útil para Veneno o Regeneración, que
## actúan en cada turno). No consume números del azar de la pelea.
static func give_effect(state: BattleState, effect_id: StringName, owner: BattleAlien, target: BattleAlien, turns: int, effect_power: int = 0, apply_now: bool = false) -> BattleEffect:
	var effect := BattleEffect.new()
	effect.data = AlienRegistry.get_effect(effect_id)
	effect.behavior = EffectBehaviors.get_behavior(effect.data.behavior)
	effect.power = effect_power
	effect.setup(owner, target)
	effect.hits = turns
	effect.calculated_power = effect_power
	effect.affecting = true
	effect.shown = true
	if apply_now:
		effect.behavior.affect(effect, state)
	effect.target.effects.append(effect)
	return effect


## Entrega una acción y devuelve los eventos que produjo.
static func act(engine: BattleEngine, action: PlayerAction) -> Array[BattleEvent]:
	engine.take_events()
	if not engine.submit(action):
		push_error("La pelea rechazó la acción %s" % action)
	return engine.take_events()


## Eventos de un tipo.
static func of_kind(events: Array[BattleEvent], kind: BattleEvent.Kind) -> Array[BattleEvent]:
	var result: Array[BattleEvent] = []
	for event: BattleEvent in events:
		if event.kind == kind:
			result.append(event)
	return result


## Nombres de los tipos de evento, en orden (para comparar secuencias).
static func kinds(events: Array[BattleEvent]) -> Array[String]:
	var result: Array[String] = []
	for event: BattleEvent in events:
		result.append(event.get_kind_name())
	return result


## Eventos EFFECTS_PHASE seguidos de algún otro evento de efectos se quedan; los vacíos se quitan.
static func without_empty_phases(events: Array[BattleEvent]) -> Array[BattleEvent]:
	var result: Array[BattleEvent] = []
	for i: int in events.size():
		var event := events[i]
		if event.kind == BattleEvent.Kind.EFFECTS_PHASE:
			var next_is_phase_content := i + 1 < events.size() and events[i + 1].kind in [
				BattleEvent.Kind.EFFECT_APPLIED, BattleEvent.Kind.EFFECT_TRIGGERED,
				BattleEvent.Kind.EFFECT_REMOVED, BattleEvent.Kind.VITALS_CHANGED,
				BattleEvent.Kind.ATTRIBUTES_CHANGED, BattleEvent.Kind.ALIEN_DEFEATED,
			]
			if not next_is_phase_content:
				continue
		result.append(event)
	return result
