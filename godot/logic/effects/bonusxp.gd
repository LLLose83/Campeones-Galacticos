extends EffectBehavior
## XP adicional (Effect_BonusExp): suma la potencia del objeto, en %, a la bonificación de XP de la
## pelea.


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	if effect.is_from_item():
		effect.calculated_power = effect.power
		effect.hits = item_turns(effect)


func affect(effect: BattleEffect, state: BattleState) -> void:
	state.xp_bonus += effect.calculated_power
