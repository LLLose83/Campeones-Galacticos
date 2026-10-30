@abstract
class_name StatChangeBehavior
extends EffectBehavior
## Efectos que suben o bajan un stat de combate: Valor, Dureza y Adrenalina (a uno mismo) y
## Ceguera, Debilitar y Freno (al rival) (Effect_Courage y similares; DISEÑO §7).
##
## Desde un objeto cambian el stat en la potencia del objeto. Desde una habilidad, en un porcentaje
## del stat base (base + entrenado, sin bonificaciones): el del objetivo si lo sube y el de quien lo
## lanza si lo baja (Ceguera usa la FUE del atacante). Nunca menos de 1.
##
## B1 · D-012: el cambio dura toda la pelea, como en el original, aunque el efecto termine o se
## anule. Con GameRules.stat_changes_revert_on_expire se devuelve al terminar o al anularse.


## Stat que cambia.
@abstract func _stat() -> AlienStats.Trainable


## true si lo baja.
@abstract func _lowers() -> bool


func calculate(effect: BattleEffect, state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power
		effect.hits = item_turns(effect)
	else:
		var base_alien := effect.owner if _lowers() else effect.target
		effect.calculated_power = percent_of(base_alien.get_base_stat(_stat()), effect.power)
		effect.hits = roll_skill_turns(effect, state)
	effect.calculated_power = at_least_one(effect.calculated_power)


func affect(effect: BattleEffect, _state: BattleState) -> void:
	var change := -effect.calculated_power if _lowers() else effect.calculated_power
	effect.target.add_bonus(_stat(), change)
	effect.applied_change += change


func unaffect(effect: BattleEffect, state: BattleState) -> void:
	if effect.applied_change == 0 or state.rules == null or not state.rules.stat_changes_revert_on_expire:
		return
	effect.target.add_bonus(_stat(), -effect.applied_change)
	effect.applied_change = 0
