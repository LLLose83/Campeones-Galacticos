class_name WindowMode
extends Node
## Pantalla completa con Alt+Enter o F11 (D-057).
##
## La escena principal (main.gd) lo pone como su último hijo. En Godot, [method Node._input] llega
## primero al último nodo del árbol, así que las teclas funcionan en cualquier pantalla (también con
## Ben esperando o con una ventana abierta) antes de que otra cosa las use.
##
## Lee la acción del InputMap ([constant TOGGLE_ACTION], en project.godot), no teclas sueltas, para
## que el menú de opciones de la Fase 2 pueda cambiarla. El modo no se guarda: el juego empieza
## siempre en ventana hasta que ese menú lo recuerde.

## Acción del InputMap que cambia entre ventana y pantalla completa (Alt+Enter y F11).
const TOGGLE_ACTION: StringName = &"toggle_fullscreen"

## Modo de ventana al que se vuelve al salir de la pantalla completa: ventana o maximizada.
var _windowed_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED


func _input(event: InputEvent) -> void:
	if is_toggle_event(event):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()


## Cambia entre ventana y pantalla completa. Al volver, recupera la ventana como estaba
## (maximizada o no).
func toggle_fullscreen() -> void:
	var current: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if not is_fullscreen(current):
		_windowed_mode = current
	DisplayServer.window_set_mode(next_mode(current, _windowed_mode))


## true si [param event] pulsa la acción con sus teclas exactas: Alt+Enter o F11. Enter solo
## sigue siendo aceptar, y mantener la tecla no repite el cambio.
static func is_toggle_event(event: InputEvent) -> bool:
	return event.is_action_pressed(TOGGLE_ACTION, false, true)


## true si [param mode] es de pantalla completa.
static func is_fullscreen(mode: DisplayServer.WindowMode) -> bool:
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
			or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


## El modo al que se pasa desde [param current]: desde pantalla completa se vuelve a
## [param windowed]; desde cualquier otro, a la pantalla completa de Godot (sin bordes, que deja
## cambiar de ventana con Alt+Tab sin parpadeos).
static func next_mode(current: DisplayServer.WindowMode,
		windowed: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	if is_fullscreen(current):
		return windowed
	return DisplayServer.WINDOW_MODE_FULLSCREEN
