class_name SaveLoadResult
extends RefCounted
## Resultado de leer una partida guardada: los datos ya migrados o el motivo del fallo.

var error: Error = OK
## Explicación del fallo para el registro (vacía si todo fue bien).
var message: String = ""
## Datos de la partida, ya en la versión actual del formato.
var data: Dictionary = {}
## Versión del formato con que se escribió el archivo, antes de migrar.
var original_version: int = 0
## true si los datos vienen de la copia de seguridad porque el archivo principal estaba dañado.
var from_backup: bool = false


static func success(payload: Dictionary, version: int) -> SaveLoadResult:
	var result := SaveLoadResult.new()
	result.data = payload
	result.original_version = version
	return result


static func failure(code: Error, text: String) -> SaveLoadResult:
	var result := SaveLoadResult.new()
	result.error = code
	result.message = text
	return result


func is_ok() -> bool:
	return error == OK
