extends EffectBehavior
## Recarga de defensa (Effect_Defense_Recharge): suma al instante un porcentaje de los MP máximos,
## también desde un objeto. Nunca menos de 1. Ningún contenido del original lo usa (D-012).


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	effect.calculated_power = at_least_one(percent_of(effect.target.max_mp, effect.power))


func affect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.mp += effect.calculated_power
