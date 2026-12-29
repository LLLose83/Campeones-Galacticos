@abstract
class_name GameLog
extends RefCounted
## Registro de errores, avisos y notas del juego (D-036, D-060).
##
## El juego informa aquí de lo que va mal en lugar de llamar directamente a [code]push_error()[/code]
## o [code]push_warning()[/code]. Normalmente GameLog los pasa al depurador de Godot, como antes.
## Las notas ([method info]) apuntan lo que conviene saber aunque no sea un problema. Todo acaba
## también en el registro del juego (user://logs/godot.log), también en el .exe.
## Las pruebas activan la captura: los mensajes se guardan en una lista para comprobarlos y no
## llegan al depurador. Así una prueba que provoca un error a propósito no deja entradas rojas o
## amarillas en el panel Depurador.
##
## [codeblock]
## GameLog.error("SaveManager: no se pudo guardar la partida.")
##
## # En una prueba:
## GameLog.start_capture()
## SaveManager.load_game()          # provoca un aviso
## var entries := GameLog.stop_capture()
## assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING, "copia de seguridad"), 1)
## [/codeblock]
##
## Los mensajes empiezan por el sistema que los produce ("AlienRegistry: …") porque en el
## depurador la línea de origen es la de este archivo.

enum Level {
	WARNING, ## Algo raro que el juego puede sobrellevar.
	ERROR, ## Algo que no debería pasar nunca.
	INFO, ## Algo que conviene dejar anotado aunque no sea un problema.
}

## true mientras se capturan los mensajes.
static var _capturing: bool = false
## Mensajes capturados: diccionarios con "level" (Level) y "message" (String).
static var _captured: Array[Dictionary] = []


## Informa de un error.
static func error(message: String) -> void:
	if _capturing:
		_captured.append({"level": Level.ERROR, "message": message})
		return
	push_error(message)


## Informa de un aviso.
static func warning(message: String) -> void:
	if _capturing:
		_captured.append({"level": Level.WARNING, "message": message})
		return
	push_warning(message)


## Deja una nota: va a la salida y al registro del juego sin marcarse como aviso.
static func info(message: String) -> void:
	if _capturing:
		_captured.append({"level": Level.INFO, "message": message})
		return
	print(message)


## Empieza a capturar los mensajes en lugar de mandarlos al depurador. Borra los capturados antes.
static func start_capture() -> void:
	_capturing = true
	_captured.clear()


## Deja de capturar y devuelve los mensajes capturados.
static func stop_capture() -> Array[Dictionary]:
	_capturing = false
	var entries: Array[Dictionary] = _captured.duplicate()
	_captured.clear()
	return entries


static func is_capturing() -> bool:
	return _capturing


## Mensajes capturados hasta ahora, sin borrarlos.
static func get_captured() -> Array[Dictionary]:
	return _captured.duplicate()


## Cuántas de [param entries] son del nivel indicado y contienen [param text] (cualquier texto si
## está vacío).
static func count_entries(entries: Array[Dictionary], level: Level, text: String = "") -> int:
	var count := 0
	for entry: Dictionary in entries:
		if entry.get("level") != level:
			continue
		# En Godot, contains("") da false: un texto vacío acepta cualquier mensaje.
		if text.is_empty() or str(entry.get("message", "")).contains(text):
			count += 1
	return count
