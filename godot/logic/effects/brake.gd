extends StatChangeBehavior
## Freno (Effect_Brake): baja la AGILIDAD del rival en un porcentaje de la AGILIDAD de quien lo
## lanza.


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.AGILITY


func _lowers() -> bool:
	return true
