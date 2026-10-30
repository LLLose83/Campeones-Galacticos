@abstract
class_name PeriodicHpBehavior
extends EffectBehavior
## Efectos que cambian los PV del afectado en cada turno suyo mientras duran: Veneno y Quemar quitan
## en E4 y Regeneración cura en E1 (Effect_Poison, Effect_Burn y Effect_HP_Regeneration;
## DISEÑO §7).
##
## La cantidad es un porcentaje de los PV máximos del afectado (Quemar desde un objeto: la potencia
## del objeto), nunca menos de 1. A diferencia del resto de efectos, actúan en cada fase que les
## toca, no solo la primera vez, y nunca al usar el objeto (el original redefine CheckAffect).


## true si cura; false si hace daño.
@abstract func _heals() -> bool


## true si desde un objeto la cantidad es la potencia del objeto y no un porcentaje.
func _item_power_is_flat() -> bool:
	return false


func calculate(effect: BattleEffect, state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power if _item_power_is_flat() else percent_of(effect.target.max_hp, effect.power)
		effect.hits = item_turns(effect)
	else:
		effect.calculated_power = percent_of(effect.target.max_hp, effect.power)
		effect.hits = roll_skill_turns(effect, state)
	effect.calculated_power = at_least_one(effect.calculated_power)


func check_affect(effect: BattleEffect, phase: EffectData.Phase, state: BattleState) -> bool:
	if effect.data.applies_at != phase:
		return false
	effect.affecting = true
	affect(effect, state)
	return true


func affect(effect: BattleEffect, _state: BattleState) -> void:
	if _heals():
		effect.target.hp += effect.calculated_power
	else:
		effect.target.hp -= effect.calculated_power
