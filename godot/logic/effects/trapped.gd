extends DisableBehavior
## Atrapado (Effect_Trapped): el afectado no puede cambiar de alien (sí con el objeto Omnitrix, como
## en el original).


func _blocked_action() -> PlayerAction.Kind:
	return PlayerAction.Kind.SWAP
