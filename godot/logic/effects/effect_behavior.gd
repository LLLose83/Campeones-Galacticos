class_name EffectBehavior
extends RefCounted
## Comportamiento de un tipo de efecto (las clases Effect_* del original; DISEÑO §7; D-039).
##
## Cada EffectData indica su comportamiento por id (behavior) y EffectBehaviors carga el script
## res://logic/effects/<id>.gd. Varios efectos pueden compartir un comportamiento con datos
## distintos. El estado de cada efecto vive en BattleEffect; los comportamientos no guardan nada y
## reciben la pelea (BattleState) para consultar o cambiar lo que necesiten.
##
## Esta clase hace lo común del original, que cada comportamiento redefine cuando lo necesita:
## - [method does_effect]: no se aplica si es único y el objetivo ya lo tiene, ni si lo bloquea otro
##   efecto (EffectData.unique y blocked_by); se aplica siempre si ignora la probabilidad; si no,
##   tira la probabilidad (100 % desde un objeto).
## - [method check_affect]: actúa una sola vez, en su fase o al usarse si viene de un objeto.
## - Lo demás no hace nada.


## Al crear el efecto (InitializeEffect). Por defecto no hace nada.
func on_created(_effect: BattleEffect, _state: BattleState) -> void:
	pass


## Si el efecto llega a aplicarse (DoesEffect). Los efectos de los objetos no lo preguntan.
func does_effect(effect: BattleEffect, state: BattleState) -> bool:
	if effect.data.unique and effect.target.has_effect(effect.get_id()):
		return false
	for blocker: StringName in effect.data.blocked_by:
		if effect.target.has_effect(blocker):
			return false
	if effect.data.ignores_chance:
		return true
	var chance := 100 if effect.is_from_item() else effect.chance
	return roll_chance(chance, state)


## Calcula la potencia y los turnos (CalculateEffect). Por defecto no hace nada.
func calculate(_effect: BattleEffect, _state: BattleState) -> void:
	pass


## Actúa si toca en esta fase (CheckAffect). Devuelve true si actuó.
func check_affect(effect: BattleEffect, phase: EffectData.Phase, state: BattleState) -> bool:
	if effect.affecting:
		return false
	if effect.data.applies_at == phase or (phase == EffectData.Phase.ITEM and effect.is_from_item()):
		effect.affecting = true
		affect(effect, state)
		return true
	return false


## Lo que hace al actuar (Affect).
func affect(_effect: BattleEffect, _state: BattleState) -> void:
	pass


## Lo que deshace al terminar o al anularse (Unaffect).
func unaffect(_effect: BattleEffect, _state: BattleState) -> void:
	pass


## Acción que impide al alien que lo tiene (Paralizado impide atacar, Indefenso defender y
## Atrapado cambiar de alien).
func blocks(_action: PlayerAction.Kind) -> bool:
	return false


## Si un objeto con este efecto se puede usar sobre ese alien del equipo (menú de aliens del HUD del
## original). Por defecto, sobre los vivos.
func accepts_item_target(alien: BattleAlien, _state: BattleState) -> bool:
	return alien.is_alive()


#region Ayudas para los comportamientos

## Tira una probabilidad en % como el original: random() <= probabilidad / 100.
static func roll_chance(chance_percent: int, state: BattleState) -> bool:
	return state.rng.random() <= chance_percent / 100.0


## Turnos de un efecto de habilidad: base + mínimo + 1…(máximo − mínimo), o 0 si son iguales.
## Siempre consume un número aleatorio, como el original.
static func roll_skill_turns(effect: BattleEffect, state: BattleState) -> int:
	return effect.data.base_turns + effect.min_turns + state.rng.ceil_roll(effect.max_turns - effect.min_turns)


## Turnos de un efecto de objeto: base + 1.
static func item_turns(effect: BattleEffect) -> int:
	return effect.data.base_turns + 1


## Un porcentaje de un valor, truncado como int(valor × (potencia / 100)) en AS3.
static func percent_of(value: int, percent: int) -> int:
	return As3Math.to_int(value * (percent / 100.0))


## El original nunca deja una potencia calculada en 0 o menos.
static func at_least_one(value: int) -> int:
	return value if value > 0 else 1

#endregion
