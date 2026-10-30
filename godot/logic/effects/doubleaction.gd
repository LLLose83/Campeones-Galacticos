extends EffectBehavior
## Galvan-Tec (Effect_DoubleAction): una acción más en este turno.


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func affect(_effect: BattleEffect, state: BattleState) -> void:
	state.actions_left += 1
