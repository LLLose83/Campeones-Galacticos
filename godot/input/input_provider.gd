class_name InputProvider
extends RefCounted
## Fuente de decisiones de un participante del combate (principio 3).
##
## El combate nunca lee teclas ni clics: pide una decisión con [method request_action] y espera
## la señal [signal action_provided]. Cada forma de jugar es una implementación de esta clase:
## - [LocalInputProvider]: el jugador de este equipo (ratón, teclado o mando, a través de la interfaz).
## - AIInputProvider (hito 3): la IA del original.
## - Táctil (Fase 5) y red (Fase 6).
## Para la lógica del combate todas son iguales.

## Hay una decisión válida para la petición pendiente.
signal action_provided(action: PlayerAction)

var _pending: ActionRequest = null


## La lógica del combate pide una decisión. Sustituye a la petición anterior, si la había.
func request_action(request: ActionRequest) -> void:
	_pending = request
	_on_request(request)


## La lógica retira la petición pendiente (por ejemplo, porque la pelea terminó).
func cancel_request() -> void:
	if _pending == null:
		return
	_pending = null
	_on_cancel()


func has_pending_request() -> bool:
	return _pending != null


func get_pending_request() -> ActionRequest:
	return _pending


## Las implementaciones llaman a este método para entregar su decisión. Devuelve false, sin
## emitir nada, si no hay una petición pendiente o si la acción no está entre sus opciones.
func _deliver(action: PlayerAction) -> bool:
	if _pending == null:
		GameLog.warning("InputProvider: acción entregada sin petición pendiente: %s" % action)
		return false
	if not _pending.allows(action):
		GameLog.warning("InputProvider: acción no permitida en esta petición: %s" % action)
		return false
	_pending = null
	action_provided.emit(action)
	return true


## Las implementaciones lo redefinen para reaccionar a una petición nueva.
func _on_request(_request: ActionRequest) -> void:
	pass


## Las implementaciones lo redefinen para reaccionar a una cancelación.
func _on_cancel() -> void:
	pass
