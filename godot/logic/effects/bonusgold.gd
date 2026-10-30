extends EffectBehavior
## Bono de oro (Effect_BonusGold): suma la potencia del objeto, en %, a la bonificación de oro de la
## pelea, que con D-013 sí multiplica el oro ganado.


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power
		effect.hits = item_turns(effect)


func affect(effect: BattleEffect, state: BattleState) -> void:
	state.gold_bonus += effect.calculated_power
