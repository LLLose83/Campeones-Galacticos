class_name WindowMode
extends Node
## Pantalla completa con Alt+Enter o F11, y Control+Comando+F en Mac (D-057, D-060, D-065).
##
## La escena principal (main.gd) lo pone como su último hijo. En Godot, [method Node._input] llega
## primero al último nodo del árbol, así que las teclas funcionan en cualquier pantalla (también con
## Ben esperando o con una ventana abierta) antes de que otra cosa las use.
##
## Lee la acción del InputMap ([constant TOGGLE_ACTION], en project.godot), no teclas sueltas, para
## que el menú de opciones de la Fase 2 pueda cambiarla. El modo no se guarda: el juego empieza
## siempre en ventana hasta que ese menú lo recuerde.
##
## Defensas (D-060), porque una vez, tras horas de juego, la ventana volvía sola a pantalla
## completa al salir de ella:
## - Un cambio que llega menos de [constant TOGGLE_COOLDOWN_MSEC] ms después del anterior no se hace
##   y queda un aviso en el registro.
## - Cada cambio de modo queda en el registro del juego (user://logs/godot.log) con la hora, también
##   los que no pide el juego (maximizar con la barra de título, minimizar).
## - Si la ventana pasa sola a pantalla completa, queda un aviso en el registro y el siguiente
##   cambio sale a una ventana normal, no maximizada.

## Acción del InputMap que cambia entre ventana y pantalla completa: Alt+Enter, F11 y, para Mac,
## Control+Comando+F (allí el sistema suele quedarse con F11).
const TOGGLE_ACTION: StringName = &"toggle_fullscreen"
## Tiempo mínimo entre dos cambios pedidos con las teclas, en milisegundos.
const TOGGLE_COOLDOWN_MSEC: int = 500

## Modo de ventana al que se vuelve al salir de la pantalla completa: ventana o maximizada.
var _windowed_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED
## Último modo conocido de la ventana sin minimizar: el que pidió el juego o el que se vio después.
var _last_mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED
## La ventana estaba minimizada la última vez que se miró.
var _minimized: bool = false
## Momento del último cambio pedido con las teclas (Time.get_ticks_msec), o −1 si no hubo ninguno.
var _last_toggle_msec: int = -1


func _ready() -> void:
	var mode := _get_mode()
	if mode != DisplayServer.WINDOW_MODE_MINIMIZED:
		_last_mode = mode


func _input(event: InputEvent) -> void:
	if not is_toggle_event(event):
		return
	get_viewport().set_input_as_handled()
	var now := Time.get_ticks_msec()
	if is_too_soon(_last_toggle_msec, now):
		_log_warning("se ignora un cambio repetido, %d ms después del anterior." % (now - _last_toggle_msec))
		return
	_last_toggle_msec = now
	toggle_fullscreen()


func _process(_delta: float) -> void:
	_check_mode()


## Cambia entre ventana y pantalla completa. Al volver, recupera la ventana como estaba
## (maximizada o no).
func toggle_fullscreen() -> void:
	var current := _get_mode()
	if current == DisplayServer.WINDOW_MODE_WINDOWED or current == DisplayServer.WINDOW_MODE_MAXIMIZED:
		_windowed_mode = current
	var target := next_mode(current, _windowed_mode)
	_log_info("%s → %s, pedido por el juego." % [mode_name(current), mode_name(target)])
	_set_mode(target)
	_last_mode = target
	_minimized = false
	# Si el modo no quedó como se pidió, se ve aquí mismo.
	_check_mode()


## Mira si el modo de la ventana cambió sin que lo pidiera el juego y lo deja en el registro.
## Minimizar y volver no cuenta como cambio: se compara con el modo de antes de minimizar.
func _check_mode() -> void:
	var mode := _get_mode()
	if mode == DisplayServer.WINDOW_MODE_MINIMIZED:
		if not _minimized:
			_minimized = true
			_log_info("la ventana se minimizó (estaba en %s)." % mode_name(_last_mode))
		return
	if _minimized:
		_minimized = false
		_log_info("la ventana vuelve de minimizada, en %s." % mode_name(mode))
	if mode == _last_mode:
		return
	if is_unrequested_fullscreen(_last_mode, mode):
		_log_warning("la ventana pasó sola a pantalla completa (%s → %s). El próximo cambio la deja en una ventana normal." % [mode_name(_last_mode), mode_name(mode)])
	else:
		_log_info("la ventana cambió sin que lo pidiera el juego: %s → %s." % [mode_name(_last_mode), mode_name(mode)])
	_windowed_mode = windowed_after_unrequested(_last_mode, mode, _windowed_mode)
	_last_mode = mode


## Modo actual de la ventana. Las pruebas lo cambian para no tocar la ventana de verdad.
func _get_mode() -> DisplayServer.WindowMode:
	return DisplayServer.window_get_mode()


## Cambia el modo de la ventana. Las pruebas lo cambian para no tocar la ventana de verdad.
func _set_mode(mode: DisplayServer.WindowMode) -> void:
	DisplayServer.window_set_mode(mode)


func _log_info(message: String) -> void:
	GameLog.info("WindowMode: [%s] %s" % [Time.get_time_string_from_system(), message])


func _log_warning(message: String) -> void:
	GameLog.warning("WindowMode: [%s] %s" % [Time.get_time_string_from_system(), message])


## true si [param event] pulsa la acción con sus teclas exactas: Alt+Enter, F11 o, en Mac,
## Control+Comando+F. Enter solo
## sigue siendo aceptar, y mantener la tecla no repite el cambio.
static func is_toggle_event(event: InputEvent) -> bool:
	return event.is_action_pressed(TOGGLE_ACTION, false, true)


## true si un cambio pedido en [param now_msec] llega demasiado pronto después del pedido en
## [param last_msec] (−1 si no hubo ninguno).
static func is_too_soon(last_msec: int, now_msec: int) -> bool:
	return last_msec >= 0 and now_msec - last_msec < TOGGLE_COOLDOWN_MSEC


## true si [param mode] es de pantalla completa.
static func is_fullscreen(mode: DisplayServer.WindowMode) -> bool:
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
			or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


## true si la ventana pasó de [param previous] a [param current] entrando en pantalla completa
## sin que lo pidiera el juego (el juego solo entra con sus teclas).
static func is_unrequested_fullscreen(previous: DisplayServer.WindowMode,
		current: DisplayServer.WindowMode) -> bool:
	return is_fullscreen(current) and not is_fullscreen(previous)


## Modo al que se volverá desde la pantalla completa después de un cambio de [param previous] a
## [param current] que no pidió el juego: si la ventana pasó sola a pantalla completa, a una
## ventana normal; si no, el de antes ([param windowed]).
static func windowed_after_unrequested(previous: DisplayServer.WindowMode,
		current: DisplayServer.WindowMode,
		windowed: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	if is_unrequested_fullscreen(previous, current):
		return DisplayServer.WINDOW_MODE_WINDOWED
	return windowed


## El modo al que se pasa desde [param current]: desde pantalla completa se vuelve a
## [param windowed]; desde cualquier otro, a la pantalla completa de Godot (sin bordes, que deja
## cambiar de ventana con Alt+Tab sin parpadeos).
static func next_mode(current: DisplayServer.WindowMode,
		windowed: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	if is_fullscreen(current):
		return windowed
	return DisplayServer.WINDOW_MODE_FULLSCREEN


## Nombre del modo para el registro.
static func mode_name(mode: DisplayServer.WindowMode) -> String:
	match mode:
		DisplayServer.WINDOW_MODE_WINDOWED:
			return "ventana"
		DisplayServer.WINDOW_MODE_MINIMIZED:
			return "minimizada"
		DisplayServer.WINDOW_MODE_MAXIMIZED:
			return "maximizada"
		DisplayServer.WINDOW_MODE_FULLSCREEN:
			return "pantalla completa"
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			return "pantalla completa exclusiva"
	return "modo %d" % mode
