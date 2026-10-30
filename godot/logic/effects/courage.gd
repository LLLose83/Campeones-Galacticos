extends StatChangeBehavior
## Valor (Effect_Courage): sube la FUERZA del propio alien.


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.STRENGTH


func _lowers() -> bool:
	return false
