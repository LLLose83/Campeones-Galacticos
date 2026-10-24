class_name LocalInputProvider
extends InputProvider
## Jugador local: las decisiones llegan desde la interfaz (los menús del HUD de combate, que se
## manejan con ratón, teclado o mando).
##
## La interfaz escucha [signal request_received] para mostrar los menús con las opciones válidas
## y llama a [method submit] cuando el jugador elige. El proveedor no conoce la interfaz: así la
## misma lógica sirve para la interfaz de escritorio y para la táctil de la Fase 5.

## Hay que mostrar al jugador las opciones de esta petición.
signal request_received(request: ActionRequest)
## La petición se retiró: hay que ocultar los menús.
signal request_cancelled


## La interfaz entrega la elección del jugador. Devuelve false si no es válida.
func submit(action: PlayerAction) -> bool:
	return _deliver(action)


func _on_request(request: ActionRequest) -> void:
	request_received.emit(request)


func _on_cancel() -> void:
	request_cancelled.emit()
