extends DisableBehavior
## Indefenso (Effect_Taunt): el afectado no puede defender.


func _blocked_action() -> PlayerAction.Kind:
	return PlayerAction.Kind.DEFEND
