@tool
class_name ShopEntryData
extends Resource
## Una opción de la tienda (shop.options): un objeto o un alien, nunca los dos.

## Objeto que se vende; vacío si la opción es un alien.
@export var item: ItemData
## Alien que se vende; vacío si la opción es un objeto.
@export var alien: AlienData
## Precio en oro.
@export var price: int = 0
## Nivel de jugador necesario para comprarlo (lvl).
@export var required_player_level: int = 0


## true si la opción vende un alien.
func is_alien() -> bool:
	return alien != null
