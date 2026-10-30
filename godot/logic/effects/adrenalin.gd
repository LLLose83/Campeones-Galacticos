extends StatChangeBehavior
## Adrenalina (Effect_Adrenalin): sube la AGILIDAD del propio alien. Desde un objeto se descuenta en
## E1 en lugar de en E3 (EffectData.consumed_at_from_item).


func _stat() -> AlienStats.Trainable:
	return AlienStats.Trainable.AGILITY


func _lowers() -> bool:
	return false
