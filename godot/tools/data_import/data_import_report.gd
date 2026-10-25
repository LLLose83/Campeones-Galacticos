@tool
class_name DataImportReport
extends RefCounted
## Resultado de una importación de datos (DataImporter): archivos escritos, recuentos, avisos y
## errores. El importador no lanza errores del motor; todo queda aquí.

## Problemas que impiden una importación correcta.
var errors: PackedStringArray = []
## Datos dudosos que no impiden importar (por ejemplo, un texto que falta).
var warnings: PackedStringArray = []
## Rutas de los archivos escritos, en orden.
var written_files: PackedStringArray = []
## Recuento de lo importado por tipo (aliens, items…).
var counts: Dictionary[StringName, int] = {}


## true si no hubo errores.
func is_ok() -> bool:
	return errors.is_empty()


func add_error(message: String) -> void:
	errors.append(message)


func add_warning(message: String) -> void:
	warnings.append(message)


func add_written_file(path: String) -> void:
	written_files.append(path)


## Suma uno al recuento de un tipo.
func count(kind: StringName) -> void:
	counts[kind] = get_count(kind) + 1


func get_count(kind: StringName) -> int:
	return int(counts.get(kind, 0))


## Resumen legible para la salida del editor.
func get_summary() -> String:
	var lines: PackedStringArray = []
	lines.append("Importación de datos: %s." % ("correcta" if is_ok() else "con errores"))
	var parts: PackedStringArray = []
	for kind: StringName in counts:
		parts.append("%s %d" % [kind, counts[kind]])
	if not parts.is_empty():
		lines.append("Importado: %s." % ", ".join(parts))
	lines.append("Archivos escritos: %d. Avisos: %d. Errores: %d." % [written_files.size(), warnings.size(), errors.size()])
	for message: String in errors:
		lines.append("ERROR: " + message)
	for message: String in warnings:
		lines.append("AVISO: " + message)
	return "\n".join(lines)
