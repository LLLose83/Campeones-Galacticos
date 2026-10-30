extends PeriodicHpBehavior
## Quemar (Effect_Burn): como Veneno, pero desde un objeto quita la potencia del objeto.


func _heals() -> bool:
	return false


func _item_power_is_flat() -> bool:
	return true
