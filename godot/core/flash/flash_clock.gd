class_name FlashClock
extends RefCounted
## Reloj común de los clips convertidos de Flash (D-046): 30 fotogramas por segundo, como el
## original.
##
## Todos los clips avanzan con el mismo contador ([member tick]), así los subclips van sincronizados
## con su padre como en Flash. El primer clip que se procesa en cada fotograma del motor lo actualiza
## con el tiempo transcurrido (respeta Engine.time_scale). Tras una pausa larga del motor avanza como
## mucho [constant MAX_TICKS_PER_FRAME] fotogramas: como Flash, se ralentiza en vez de saltar.
##
## En las pruebas se usa el modo manual: [member manual] = true y [method advance].

const FRAME_RATE: float = 30.0
const MAX_TICKS_PER_FRAME: int = 4

## Fotogramas de Flash transcurridos.
static var tick: int = 0
## Modo manual: solo avanza con [method advance].
static var manual: bool = false
static var _process_frame: int = -1
static var _time: float = 0.0


## Avanza el reloj con el tiempo de este fotograma del motor (una vez por fotograma).
static func sync(delta: float) -> void:
	if manual:
		return
	var frame := Engine.get_process_frames()
	if frame == _process_frame:
		return
	_process_frame = frame
	_time += delta
	var ticks := floori(_time * FRAME_RATE)
	if ticks <= 0:
		return
	_time -= ticks / FRAME_RATE
	if ticks > MAX_TICKS_PER_FRAME:
		ticks = MAX_TICKS_PER_FRAME
		_time = 0.0
	tick += ticks


## Modo manual: avanza [param ticks] fotogramas de Flash.
static func advance(ticks: int = 1) -> void:
	tick += ticks


## Vuelve al estado inicial (pruebas).
static func reset(manual_mode: bool = false) -> void:
	tick = 0
	manual = manual_mode
	_process_frame = -1
	_time = 0.0
