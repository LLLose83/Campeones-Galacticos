extends StatChangeBehavior
## Dureza (Effect_Hardness): sube la DEFENSA del propio alien.


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.DEFENSE


func _lowers() -> bool:
	return false
