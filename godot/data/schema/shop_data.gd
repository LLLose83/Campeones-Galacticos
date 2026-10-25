@tool
class_name ShopData
extends Resource
## Tienda (shop en config.json; DISEÑO §11).

## Opciones de compra en el orden del original.
@export var entries: Array[ShopEntryData] = []
## Orden de los objetos en la lista "MIS ITEMS" (inventoryorder).
@export var inventory_order: Array[ItemData] = []


## Devuelve la opción que vende el objeto, o null si no se vende.
func get_item_entry(item_id: StringName) -> ShopEntryData:
	for entry: ShopEntryData in entries:
		if entry.item != null and entry.item.id == item_id:
			return entry
	return null


## Devuelve la opción que vende el alien, o null si no se vende.
func get_alien_entry(alien_id: StringName) -> ShopEntryData:
	for entry: ShopEntryData in entries:
		if entry.alien != null and entry.alien.id == alien_id:
			return entry
	return null
