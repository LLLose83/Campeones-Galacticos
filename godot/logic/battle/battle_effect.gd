class_name BattleEffect
extends RefCounted
## Un efecto aplicado en una pelea (Effect del original): sus datos, de dónde viene, la potencia
## calculada, los turnos que le quedan y a qué aliens afecta (DISEÑO §7; D-039).
##
## Lo que hace cada tipo de efecto está en su comportamiento ([member behavior], un script de
## res://logic/effects/). Este objeto guarda el estado y aplica las reglas comunes a todos:
## cuándo se descuenta un turno y qué pasa al anularlo.

## De dónde viene el efecto.
enum Source {
	ITEM, ## Un objeto: se aplica siempre y dura base_turns + 1.
	SKILL, ## Una habilidad: tira la probabilidad y sortea sus turnos.
}

## Efecto que crea cada habilidad de defensa con su poder como porcentaje (Skill.GenerateEffects).
const DAMAGE_REDUCTION_ID: StringName = &"Damage_Reduction"

## Tipo de efecto.
var data: EffectData
## Comportamiento que lo implementa.
var behavior: EffectBehavior
var source: Source = Source.SKILL
## Potencia de los datos (entera, como en el original).
var power: int = 0
## Probabilidad de los datos, en %.
var chance: int = 100
## Turnos mínimos y máximos de los datos.
var min_turns: int = 0
var max_turns: int = 0
## Potencia calculada al aplicarlo (cuánto cura, cuánto baja un stat…).
var calculated_power: int = 0
## Turnos que le quedan (hits del original).
var hits: int = 0
## Está actuando: ya hizo efecto y no ha terminado.
var affecting: bool = false
## Ya se mostró en pantalla (CheckShow). Los efectos de la lista de un alien siempre lo están.
var shown: bool = false
## Lo anularon (Purify, Limpieza o Revivir) y se quitará de la lista.
var wiped: bool = false
## Cuánto cambió un stat al actuar. Con la opción de B1 activada se devuelve al terminar (D-012).
var applied_change: int = 0
## Alien que lo lanzó (el objetivo, si viene de un objeto).
var owner: BattleAlien:
	get:
		return _owner_ref.get_ref() as BattleAlien if _owner_ref != null else null
	set(value):
		_owner_ref = weakref(value) if value != null else null
## Alien al que afecta.
var target: BattleAlien:
	get:
		return _target_ref.get_ref() as BattleAlien if _target_ref != null else null
	set(value):
		_target_ref = weakref(value) if value != null else null

# Referencias débiles: cada alien guarda sus efectos y, si el efecto guardara al alien, el ciclo de
# referencias no se liberaría nunca al terminar la pelea.
var _owner_ref: WeakRef = null
var _target_ref: WeakRef = null


## Crea un efecto. Algunos comportamientos sortean aquí sus turnos, como el original (Indefenso,
## Paralizado y Atrapado), así que se crea en el mismo momento que en el original.
static func create(effect_data: EffectData, effect_power: int, effect_chance: int, turns_min: int, turns_max: int, effect_source: Source, state: BattleState) -> BattleEffect:
	var effect := BattleEffect.new()
	effect.data = effect_data
	effect.behavior = EffectBehaviors.get_behavior(effect_data.behavior)
	effect.source = effect_source
	effect.power = effect_power
	effect.chance = effect_chance
	effect.min_turns = turns_min
	effect.max_turns = turns_max
	effect.behavior.on_created(effect, state)
	return effect


## Crea el efecto de una habilidad o un objeto con los parámetros de sus datos.
static func from_application(application: EffectApplicationData, effect_source: Source, state: BattleState) -> BattleEffect:
	return create(application.effect, application.power, application.chance, application.min_turns, application.max_turns, effect_source, state)


func get_id() -> StringName:
	return data.id


func targets_self() -> bool:
	return data.target == EffectData.Target.SELF


func is_immediate() -> bool:
	return data.immediate


func is_from_item() -> bool:
	return source == Source.ITEM


## Fase en que se descuenta un turno (solo Adrenalina cambia si viene de un objeto).
func get_consumed_at() -> EffectData.Phase:
	return data.consumed_at_from_item if is_from_item() else data.consumed_at


## Asigna quién lo lanza y a quién afecta (Effect.SetUp): a [param owner_alien] si es para sí mismo
## y a [param enemy_alien] si es para el rival.
func setup(owner_alien: BattleAlien, enemy_alien: BattleAlien) -> void:
	owner = owner_alien
	target = owner_alien if targets_self() else enemy_alien


## Hace efecto si toca en esta fase (Effect.CheckAffect). Devuelve true si actuó.
func check_affect(phase: EffectData.Phase, state: BattleState) -> bool:
	return behavior.check_affect(self, phase, state)


## Descuenta un turno si es su fase y lo termina al llegar a 0 (Effect.CheckConsumption).
func check_consumption(phase: EffectData.Phase, state: BattleState) -> void:
	if affecting and get_consumed_at() == phase:
		hits -= 1
		if hits == 0:
			affecting = false
			behavior.unaffect(self, state)


## Anula el efecto (Effect.Wipe): deja de actuar y se quitará de la lista. A diferencia del
## original, anularlo dos veces no deshace dos veces lo que hizo (con el contenido actual no
## puede ocurrir).
func wipe(state: BattleState) -> void:
	if wiped:
		return
	if affecting or shown:
		wiped = true
		behavior.unaffect(self, state)


func to_dict() -> Dictionary:
	return {
		"effect": String(data.id),
		"from_item": is_from_item(),
		"power": calculated_power,
		"turns": hits,
		"affecting": affecting,
	}
