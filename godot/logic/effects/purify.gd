extends EffectBehavior
## Purify (Effect_Purify; Amber Ogía): si el alien sufre un estado negativo, le quita todos los
## efectos que le puso el rival. No devuelve los stats perdidos (B1 · D-012).


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func does_effect(effect: BattleEffect, state: BattleState) -> bool:
	if not effect.target.is_affected_by_negative_state():
		return false
	if effect.is_from_item():
		return true
	return roll_chance(effect.chance, state)


func affect(effect: BattleEffect, state: BattleState) -> void:
	for other: BattleEffect in effect.target.effects.duplicate():
		if not other.targets_self():
			other.wipe(state)


## Solo sobre un alien vivo con un estado negativo (menú de aliens del HUD del original).
func accepts_item_target(alien: BattleAlien, _state: BattleState) -> bool:
	return alien.is_alive() and alien.is_affected_by_negative_state()
