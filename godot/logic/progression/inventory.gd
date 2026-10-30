class_name Inventory
extends RefCounted
## Objetos de un jugador y cuántas unidades tiene de cada uno, en el orden en que los consiguió
## (players/items/Inventory del original).
##
## Un objeto gastado se queda en la lista con 0 unidades, como en el original: así cuenta para la
## insignia "Equipo completo" (haber tenido alguna vez todos los objetos de la tienda). Se guarda por
## ids; quien necesite los datos del objeto los pide a AlienRegistry.

## Máximo de unidades de cada objeto (BalanceData.max_item_amount).
var max_amount: int = 99

var _ids: Array[StringName] = []
var _amounts: Array[int] = []


func _init(max_units: int = 99) -> void:
	max_amount = max_units


## Reconstruye un inventario guardado con [method to_array]. Ignora las entradas sin id.
static func from_array(data: Array, max_units: int = 99) -> Inventory:
	var inventory := Inventory.new(max_units)
	for entry: Variant in data:
		if not entry is Dictionary:
			continue
		var id := str((entry as Dictionary).get("id", ""))
		if id.is_empty():
			continue
		inventory._set_amount(StringName(id), int((entry as Dictionary).get("amount", 0)))
	return inventory


## Añade unidades de un objeto (Inventory.AddItem). Devuelve cuántas tiene después, con el máximo
## de [member max_amount].
func add(item_id: StringName, amount: int = 1) -> int:
	var index := _ids.find(item_id)
	if index == -1:
		_ids.append(item_id)
		_amounts.append(0)
		index = _ids.size() - 1
	_amounts[index] = mini(_amounts[index] + amount, max_amount)
	return _amounts[index]


## Gasta una unidad (Inventory.UseItem). Devuelve false si no quedaba ninguna.
func use(item_id: StringName) -> bool:
	var index := _ids.find(item_id)
	if index == -1 or _amounts[index] <= 0:
		return false
	_amounts[index] -= 1
	return true


## Unidades de un objeto (0 si nunca lo tuvo).
func get_amount(item_id: StringName) -> int:
	var index := _ids.find(item_id)
	return 0 if index == -1 else _amounts[index]


## true si el objeto está en la lista, aunque no le queden unidades.
func has_entry(item_id: StringName) -> bool:
	return _ids.has(item_id)


## Ids de los objetos en el orden en que se consiguieron, también los gastados.
func get_item_ids() -> Array[StringName]:
	return _ids.duplicate()


## Cuántos objetos distintos ha tenido.
func get_entry_count() -> int:
	return _ids.size()


func copy() -> Inventory:
	return Inventory.from_array(to_array(), max_amount)


func to_array() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i: int in _ids.size():
		result.append({"id": String(_ids[i]), "amount": _amounts[i]})
	return result


func _set_amount(item_id: StringName, amount: int) -> void:
	var index := _ids.find(item_id)
	if index == -1:
		_ids.append(item_id)
		_amounts.append(clampi(amount, 0, max_amount))
	else:
		_amounts[index] = clampi(amount, 0, max_amount)
