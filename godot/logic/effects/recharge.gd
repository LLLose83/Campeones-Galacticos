extends EffectBehavior
## Recargar (Effect_Recharge): suma MP al instante. Desde una habilidad, un porcentaje de los MP
## máximos (todas las Defense1 lo llevan); desde un objeto, la potencia. Nunca menos de 1.


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power
	else:
		effect.calculated_power = percent_of(effect.target.max_mp, effect.power)
	effect.calculated_power = at_least_one(effect.calculated_power)


func affect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.mp += effect.calculated_power
