extends EffectBehavior
## Drenar (Effect_Drain): quita MP al rival al instante. Desde una habilidad, un porcentaje de sus MP
## máximos; desde un objeto, la potencia. Puede quitar 0: el original no aplica el mínimo de 1.


func calculate(effect: BattleEffect, state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power
		effect.hits = item_turns(effect)
	else:
		effect.calculated_power = percent_of(effect.target.max_mp, effect.power)
		effect.hits = roll_skill_turns(effect, state)


func affect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.mp -= effect.calculated_power
