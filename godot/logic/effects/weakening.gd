extends StatChangeBehavior
## Debilitar (Effect_Weakening): baja la DEFENSA del rival en un porcentaje de la DEFENSA de quien lo
## lanza.


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.DEFENSE


func _lowers() -> bool:
	return true
