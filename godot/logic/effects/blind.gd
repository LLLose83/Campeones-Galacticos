extends StatChangeBehavior
## Ceguera (Effect_Blind): baja la FUERZA del rival en un porcentaje de la FUERZA de quien la lanza.


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.STRENGTH


func _lowers() -> bool:
	return true
