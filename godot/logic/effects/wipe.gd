extends EffectBehavior
## Limpieza (Effect_Wipe): anula las mejoras que el alien rival se puso a sí mismo, salvo la
## reducción de daño de su defensa. Solo se aplica si tiene alguna. No devuelve los stats ganados
## (B1 · D-012).


func on_created(effect: BattleEffect, _state: BattleState) -> void:
	effect.hits = 1


func does_effect(effect: BattleEffect, state: BattleState) -> bool:
	if _wipeable(state).is_empty():
		return false
	if effect.is_from_item():
		return true
	return roll_chance(effect.chance, state)


func affect(_effect: BattleEffect, state: BattleState) -> void:
	for other: BattleEffect in _wipeable(state):
		other.wipe(state)


## Efectos del alien rival actual (respecto al jugador en turno, como el original) que se puso él
## mismo, salvo la reducción de daño.
static func _wipeable(state: BattleState) -> Array[BattleEffect]:
	var result: Array[BattleEffect] = []
	for other: BattleEffect in state.get_enemy_alien().effects:
		if other.targets_self() and other.get_id() != BattleEffect.DAMAGE_REDUCTION_ID:
			result.append(other)
	return result
