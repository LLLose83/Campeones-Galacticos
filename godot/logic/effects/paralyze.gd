extends DisableBehavior
## Paralizado (Effect_Paralyze): el afectado no puede atacar.


func _blocked_action() -> PlayerAction.Kind:
	return PlayerAction.Kind.ATTACK
