@abstract
class_name IdList
extends RefCounted
## Conversión de listas de ids entre StringName (en memoria) y texto (en los archivos JSON).


## Lista de ids a partir de un valor leído de JSON. Ignora lo que no sea una lista y los ids vacíos.
static func from_variant(value: Variant) -> Array[StringName]:
	var result: Array[StringName] = []
	if value is Array:
		for id: Variant in value:
			var text := str(id)
			if not text.is_empty():
				result.append(StringName(text))
	return result


## Lista de ids como texto, para guardarla en JSON.
static func to_strings(ids: Array[StringName]) -> Array[String]:
	var result: Array[String] = []
	for id: StringName in ids:
		result.append(String(id))
	return result
