class_name FrameScripts
extends RefCounted
## Scripts de fotograma de una clase de la SWF, leídos del código que exporta JPEXS (hitos 4 y 5).
##
## En las SWF de los aliens, cada clip con código solo hace dos cosas en sus fotogramas: pararse
## (stop()) y avisar al juego (parent.dispatchEvent(new Event("attackImpact"))). Esta clase saca
## ambas cosas de addFrameScript(índice, función, …) y del cuerpo de cada función.
##
## Para convertir clips en escenas (hito 5, D-046) también traduce cada instrucción a una orden de
## [FlashTimelineData]: stop, play, gotoAndStop, gotoAndPlay, dispatchEvent y visible, en el propio
## clip o en su padre. Las instrucciones que no conoce quedan en [member Frame.unknown].
##
## Las pantallas (hito 6) lanzan sus eventos con una constante: new Event(UIWidget.FADE_IN).
## [method load_class] la sustituye por su texto, que lee de la clase en la misma carpeta de scripts.


## Lo que ocurre en un fotograma.
class Frame:
	extends RefCounted
	## Llama a stop(): el clip se queda en este fotograma.
	var stop: bool = false
	## Eventos que lanza, en orden (attackImpact, attackEnd…).
	var events: PackedStringArray = []
	## Órdenes para FlashTimelineData, en orden («stop», «parent.dispatch:skillFinished»…).
	var commands: PackedStringArray = []
	## Instrucciones que no se pudieron traducir.
	var unknown: PackedStringArray = []


## Constantes ya leídas: «carpeta|Clase.CONSTANTE» → texto ("" si no existe).
static var _constants: Dictionary[String, String] = {}
## Archivo de cada clase ya buscada: «carpeta|Clase» → ruta ("" si no existe).
static var _class_files: Dictionary[String, String] = {}

## Fotogramas con script (empezando en 1) → [Frame].
var frames: Dictionary[int, Frame] = {}


## Lee el código fuente de una clase. Sin addFrameScript devuelve un FrameScripts vacío.
static func parse(source: String) -> FrameScripts:
	var result := FrameScripts.new()
	var call_pattern := RegEx.create_from_string("addFrameScript\\(([^;]*)\\);")
	var found := call_pattern.search(source)
	if found == null:
		return result
	var parts := found.get_string(1).split(",")
	var event_pattern := RegEx.create_from_string("new Event\\(\\s*\"([^\"]+)\"")
	for i: int in range(0, parts.size() - 1, 2):
		var index := int(parts[i].strip_edges())
		var function_name := parts[i + 1].strip_edges().trim_prefix("this.")
		var body := _function_body(source, function_name)
		var frame := Frame.new()
		frame.stop = body.contains("stop()")
		for event_match: RegExMatch in event_pattern.search_all(body):
			frame.events.append(event_match.get_string(1))
		for statement: String in body.split(";", false):
			var command := translate_statement(statement)
			if command.is_empty():
				if not statement.strip_edges().is_empty():
					frame.unknown.append(statement.strip_edges())
			else:
				frame.commands.append(command)
		result.frames[index + 1] = frame
	return result


## Traduce una instrucción de un script de fotograma a una orden de FlashTimelineData, o "" si no
## la conoce.
static func translate_statement(statement: String) -> String:
	var text := _compact(statement)
	text = text.replace("this.", "").replace("MovieClip(parent)", "parent").replace("MovieClip(this.parent)", "parent")
	var prefix := ""
	if text.begins_with("parent."):
		prefix = "parent."
		text = text.substr(7)
	if text == "stop()":
		return prefix + "stop"
	if text == "play()":
		return prefix + "play"
	var goto_match := RegEx.create_from_string("^(gotoAndStop|gotoAndPlay)\\((.+)\\)$").search(text)
	if goto_match != null:
		var command := "goto_and_stop" if goto_match.get_string(1) == "gotoAndStop" else "goto_and_play"
		var argument := goto_match.get_string(2)
		if argument.begins_with("\"") and argument.ends_with("\""):
			argument = argument.substr(1, argument.length() - 2)
		elif not argument.is_valid_int():
			return ""
		return "%s%s:%s" % [prefix, command, argument]
	var dispatch := RegEx.create_from_string("^dispatchEvent\\(newEvent\\(\"([^\"]+)\"\\)\\)$").search(text)
	if dispatch != null:
		return "%sdispatch:%s" % [prefix, dispatch.get_string(1)]
	var visibility := RegEx.create_from_string("^visible=(true|false)$").search(text)
	if visibility != null:
		return "%svisible:%s" % [prefix, visibility.get_string(1)]
	return ""


## Quita los espacios fuera de las comillas.
static func _compact(statement: String) -> String:
	var result := ""
	var quoted := false
	for character: String in statement.strip_edges():
		if character == "\"":
			quoted = not quoted
		if not quoted and character in [" ", "\t", "\n", "\r"]:
			continue
		result += character
	return result


## Órdenes por fotograma (desde 0), para FlashTimelineData.scripts.
func get_commands() -> Dictionary[int, PackedStringArray]:
	var result: Dictionary[int, PackedStringArray] = {}
	for frame_number: int in frames:
		var frame := frames[frame_number]
		if not frame.commands.is_empty():
			result[frame_number - 1] = frame.commands
	return result


## Instrucciones no traducidas: «fotograma: instrucción».
func get_unknown() -> PackedStringArray:
	var result: PackedStringArray = []
	for frame_number: int in frames:
		for statement: String in frames[frame_number].unknown:
			result.append("%d: %s" % [frame_number, statement])
	return result


## Lee la clase [param qualified_name] (por ejemplo pyronite_fla.buzzshockAttack_44) de la carpeta
## de scripts que exporta JPEXS. Si no existe devuelve un FrameScripts vacío.
static func load_class(scripts_dir: String, qualified_name: String) -> FrameScripts:
	var file_path := scripts_dir.path_join(qualified_name.replace(".", "/") + ".as")
	if not FileAccess.file_exists(file_path):
		return FrameScripts.new()
	return parse(resolve_event_constants(FileAccess.get_file_as_string(file_path), scripts_dir))


## Sustituye en [param source] cada new Event(Clase.CONSTANTE) por new Event("texto"), con el texto
## de la constante en la clase de [param scripts_dir] (por ejemplo UIWidget.FADE_IN → "OnFadeIn").
## Las constantes que no encuentra se quedan como están.
static func resolve_event_constants(source: String, scripts_dir: String) -> String:
	var pattern := RegEx.create_from_string("new Event\\(\\s*([A-Za-z_][\\w.]*)\\.([A-Za-z_]\\w*)\\s*\\)")
	var result := source
	for found: RegExMatch in pattern.search_all(source):
		var value := class_constant(scripts_dir, found.get_string(1), found.get_string(2))
		if not value.is_empty():
			result = result.replace(found.get_string(0), "new Event(\"%s\")" % value)
	return result


## Texto de la constante [param constant_name] (static const … :String = "…") de la clase
## [param class_reference] (con o sin paquete) en la carpeta de scripts, o "" si no existe.
static func class_constant(scripts_dir: String, class_reference: String, constant_name: String) -> String:
	var simple_name := class_reference.substr(class_reference.rfind(".") + 1)
	var key := "%s|%s.%s" % [scripts_dir, simple_name, constant_name]
	if _constants.has(key):
		return _constants[key]
	var value := ""
	var file_path := _find_class_file(scripts_dir, simple_name)
	if not file_path.is_empty():
		var pattern := RegEx.create_from_string("static\\s+const\\s+" + constant_name + "\\s*:\\s*String\\s*=\\s*\"([^\"]*)\"")
		var found := pattern.search(FileAccess.get_file_as_string(file_path))
		if found != null:
			value = found.get_string(1)
	_constants[key] = value
	return value


## Archivo <Clase>.as dentro de la carpeta de scripts (en cualquier paquete), o "".
static func _find_class_file(scripts_dir: String, simple_name: String) -> String:
	var key := "%s|%s" % [scripts_dir, simple_name]
	if not _class_files.has(key):
		_class_files[key] = _search_file(scripts_dir, simple_name + ".as")
	return _class_files[key]


static func _search_file(directory: String, file_name: String) -> String:
	if FileAccess.file_exists(directory.path_join(file_name)):
		return directory.path_join(file_name)
	var sub_dirs := DirAccess.get_directories_at(directory)
	sub_dirs.sort()
	for sub_dir: String in sub_dirs:
		var found := _search_file(directory.path_join(sub_dir), file_name)
		if not found.is_empty():
			return found
	return ""


## true si la clase [param qualified_name] de la carpeta de scripts que exporta JPEXS hereda
## directamente de [param base_name] (por ejemplo, ContenedorTextosDinamicos).
static func class_extends(scripts_dir: String, qualified_name: String, base_name: String) -> bool:
	var file_path := scripts_dir.path_join(qualified_name.replace(".", "/") + ".as")
	if not FileAccess.file_exists(file_path):
		return false
	var pattern := RegEx.create_from_string("\\bclass\\s+\\w+\\s+extends\\s+([\\w.]+)")
	var found := pattern.search(FileAccess.get_file_as_string(file_path))
	if found == null:
		return false
	var base := found.get_string(1)
	return base.substr(base.rfind(".") + 1) == base_name


## Primer fotograma con stop(), o 0 si el clip nunca se para.
func first_stop() -> int:
	var result := 0
	for frame_number: int in frames:
		if frames[frame_number].stop and (result == 0 or frame_number < result):
			result = frame_number
	return result


## Fotogramas que lanzan este evento, en orden.
func frames_with_event(event_name: String) -> PackedInt32Array:
	var result: PackedInt32Array = []
	for frame_number: int in frames:
		if frames[frame_number].events.has(event_name):
			result.append(frame_number)
	result.sort()
	return result


## Todos los eventos con su fotograma, ordenados por fotograma: [[fotograma, evento], …].
func all_events() -> Array[Array]:
	var result: Array[Array] = []
	var numbers := frames.keys()
	numbers.sort()
	for frame_number: int in numbers:
		for event_name: String in frames[frame_number].events:
			result.append([frame_number, event_name])
	return result


static func _function_body(source: String, function_name: String) -> String:
	var header := RegEx.create_from_string("function\\s+" + function_name + "\\s*\\(\\)[^{]*\\{")
	var found := header.search(source)
	if found == null:
		return ""
	# Las funciones de fotograma no tienen llaves anidadas; por si acaso se cuentan.
	var depth := 1
	var position := found.get_end()
	var start := position
	while position < source.length() and depth > 0:
		var character := source[position]
		if character == "{":
			depth += 1
		elif character == "}":
			depth -= 1
		position += 1
	return source.substr(start, position - start - 1)
