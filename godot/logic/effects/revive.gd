extends EffectBehavior
## Revivir (Effect_Revive; Flor de energía): devuelve a un alien derrotado con un porcentaje de sus
## PV máximos (nunca menos de 1) y le quita todos sus efectos.


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func calculate(effect: BattleEffect, _state: BattleState) -> void:
	effect.calculated_power = at_least_one(percent_of(effect.target.max_hp, effect.power))


func affect(effect: BattleEffect, state: BattleState) -> void:
	effect.target.hp += effect.calculated_power
	for other: BattleEffect in effect.target.effects.duplicate():
		other.wipe(state)


## Solo sobre un alien derrotado.
func accepts_item_target(alien: BattleAlien, _state: BattleState) -> bool:
	return not alien.is_alive()
