@tool
class_name FlashTimelineData
extends Resource
## Línea de tiempo de un clip de Flash convertido (D-046). La genera la herramienta de importación
## y la reproduce [FlashClip].
##
## Cada hijo del clip que aparece en la línea de tiempo es un hueco ([member slot_paths]): una
## profundidad de Flash con un personaje (forma, texto o subclip). Cada hueco tiene una lista de
## tramos ordenados por fotograma (key_*): desde [member key_frame] el hueco está como dice ese tramo
## hasta el siguiente. Un tramo con [member key_instance] 0 significa que el hueco está vacío; un
## número distinto del anterior, que Flash crea una instancia nueva (los subclips empiezan desde su
## primer fotograma).
##
## Los fotogramas se cuentan desde 0; la API de [FlashClip] los numera desde 1, como Flash.

## El hueco es una máscara (Flash clipDepth): lo que enmascara cuelga de su hijo «MaskContent».
const SLOT_MASK: int = 1

## Órdenes de los scripts de fotograma.
enum Command { STOP, PLAY, GOTO_AND_STOP, GOTO_AND_PLAY, DISPATCH, SET_VISIBLE }
## A quién se aplica una orden.
enum Target { SELF, PARENT }

@export var frame_count: int = 1
## Etiqueta → fotograma (desde 0).
@export var labels: Dictionary[StringName, int] = {}
## Fotograma (desde 0) → órdenes de su script, en orden: «stop», «play», «goto_and_stop:idle»,
## «goto_and_play:2», «dispatch:skillFinished», «visible:false». Con el prefijo «parent.» se
## aplican al clip padre.
@export var scripts: Dictionary[int, PackedStringArray] = {}
## Ruta de cada hueco desde el clip.
@export var slot_paths: Array[NodePath] = []
## Banderas de cada hueco (SLOT_*).
@export var slot_flags: PackedInt32Array = []
## Primer tramo de cada hueco; tiene un elemento más que huecos.
@export var slot_key_start: PackedInt32Array = [0]
## Fotograma en que empieza cada tramo.
@export var key_frame: PackedInt32Array = []
## Instancia de cada tramo (0 = hueco vacío).
@export var key_instance: PackedInt32Array = []
## Matriz de cada tramo: a, b, c, d, tx, ty (unidades del escenario).
@export var key_transform: PackedFloat32Array = []
## Dos colores por tramo: multiplicación y suma (la suma de 0 a 1 por canal, puede ser negativa).
@export var key_color: PackedColorArray = []
## Efecto de cada tramo (índice en [member effects], -1 = ninguno).
@export var key_effect: PackedInt32Array = []
## Variante de la forma (las formas que se transforman, morph), o 0.
@export var key_variant: PackedInt32Array = []
## Efectos distintos que usan los tramos.
@export var effects: Array[FlashEffectData] = []

var _cache_ready: bool = false
var _frame_keys: Array[PackedInt32Array] = []
var _key_slot: PackedInt32Array = []
var _label_frames: PackedInt32Array = []
var _label_names: Array[StringName] = []
var _commands: Dictionary[int, Array] = {}


func get_slot_count() -> int:
	return slot_paths.size()


## Tramo vigente del hueco [param slot] en el fotograma [param frame], o -1 si aún no tiene.
func key_at(slot: int, frame: int) -> int:
	var low := slot_key_start[slot]
	var high := slot_key_start[slot + 1] - 1
	if high < low or key_frame[low] > frame:
		return -1
	while low < high:
		var middle := (low + high + 1) >> 1
		if key_frame[middle] <= frame:
			low = middle
		else:
			high = middle - 1
	return low


## Tramos que empiezan en [param frame].
func get_frame_keys(frame: int) -> PackedInt32Array:
	_build_cache()
	return _frame_keys[frame] if frame >= 0 and frame < _frame_keys.size() else PackedInt32Array()


## Hueco de un tramo.
func get_key_slot(key: int) -> int:
	_build_cache()
	return _key_slot[key]


func get_transform(key: int) -> Transform2D:
	var i := key * 6
	return Transform2D(Vector2(key_transform[i], key_transform[i + 1]), Vector2(key_transform[i + 2], key_transform[i + 3]), Vector2(key_transform[i + 4], key_transform[i + 5]))


func get_color_mult(key: int) -> Color:
	return key_color[key * 2]


func get_color_add(key: int) -> Color:
	return key_color[key * 2 + 1]


func get_effect(key: int) -> FlashEffectData:
	var index := key_effect[key]
	return effects[index] if index >= 0 else null


## Fotograma (desde 0) de una etiqueta o de un número de fotograma (desde 1, como Flash), o -1.
func find_frame(target: Variant) -> int:
	if target is int:
		var number: int = target
		return clampi(number - 1, 0, frame_count - 1)
	if target is String or target is StringName:
		return labels.get(StringName(target), -1)
	return -1


## Etiqueta del fotograma o de la anterior más cercana (currentLabel de Flash), o vacío.
func get_label_at(frame: int) -> StringName:
	_build_cache()
	var result := &""
	for i: int in _label_frames.size():
		if _label_frames[i] > frame:
			break
		result = _label_names[i]
	return result


## Etiqueta exacta de un fotograma, o vacío.
func get_frame_label(frame: int) -> StringName:
	_build_cache()
	var index := _label_frames.find(frame)
	return _label_names[index] if index >= 0 else &""


## Órdenes del script de un fotograma: [destino (Target), orden (Command), argumento].
func get_commands(frame: int) -> Array:
	if not scripts.has(frame):
		return []
	if not _commands.has(frame):
		_commands[frame] = parse_commands(scripts[frame])
	return _commands[frame]


## Convierte las órdenes de texto en [destino, orden, argumento]. Las que no conoce se ignoran.
static func parse_commands(lines: PackedStringArray) -> Array:
	var result: Array = []
	for line: String in lines:
		var target := Target.SELF
		var text := line
		if text.begins_with("parent."):
			target = Target.PARENT
			text = text.substr(7)
		var command_name := text.get_slice(":", 0)
		var argument_text := text.substr(command_name.length() + 1) if text.contains(":") else ""
		var argument: Variant = StringName(argument_text)
		if argument_text.is_valid_int():
			argument = int(argument_text)
		match command_name:
			"stop":
				result.append([target, Command.STOP, null])
			"play":
				result.append([target, Command.PLAY, null])
			"goto_and_stop":
				result.append([target, Command.GOTO_AND_STOP, argument])
			"goto_and_play":
				result.append([target, Command.GOTO_AND_PLAY, argument])
			"dispatch":
				result.append([target, Command.DISPATCH, StringName(argument_text)])
			"visible":
				result.append([target, Command.SET_VISIBLE, argument_text == "true"])
	return result


func _build_cache() -> void:
	if _cache_ready:
		return
	_cache_ready = true
	_frame_keys.resize(maxi(frame_count, 1))
	for frame: int in _frame_keys.size():
		_frame_keys[frame] = PackedInt32Array()
	_key_slot.resize(key_frame.size())
	for slot: int in get_slot_count():
		for key: int in range(slot_key_start[slot], slot_key_start[slot + 1]):
			_key_slot[key] = slot
			var frame := key_frame[key]
			if frame >= 0 and frame < _frame_keys.size():
				_frame_keys[frame].append(key)
	var sorted: Array = []
	for label: StringName in labels:
		sorted.append([labels[label], label])
	sorted.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and str(a[1]) < str(b[1])))
	for entry: Array in sorted:
		_label_frames.append(entry[0])
		_label_names.append(entry[1])
