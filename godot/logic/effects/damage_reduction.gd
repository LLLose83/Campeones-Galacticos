extends EffectBehavior
## Reducción de daño (Effect_DamageReduction): la crea cada habilidad de defensa con su poder como
## porcentaje. Reduce el daño recibido hasta el siguiente E2 de quien defendió.


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	effect.calculated_power = effect.power
	effect.hits = 1


func affect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.damage_reduction += effect.calculated_power


func unaffect(effect: BattleEffect, _state: BattleState) -> void:
	effect.target.damage_reduction -= effect.calculated_power
