extends EffectBehavior
## Curar (Effect_Heal): suma PV al instante. Desde una habilidad, un porcentaje de los PV máximos;
## desde un objeto, potencia / 2 + un porcentaje de los PV máximos. Nunca menos de 1.


func calculate(effect: BattleEffect, state: BattleState) -> void:
	var max_hp := effect.target.max_hp
	if effect.is_from_item():
		effect.calculated_power = As3Math.to_int(effect.power / 2.0 + max_hp * (effect.power / 100.0))
		effect.hits = item_turns(effect)
	else:
		effect.calculated_power = percent_of(max_hp, effect.power)
		effect.hits = roll_skill_turns(effect, state)
	effect.calculated_power = at_least_one(effect.calculated_power)


func affect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.hp += effect.calculated_power
