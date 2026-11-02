class_name SwfDocument
extends RefCounted
## Índice de un XML exportado por JPEXS (-swf2xml), para leerlo y crear versiones modificadas
## (hito 4).
##
## Guarda el archivo en bytes y la posición de cada etiqueta de primer nivel, de las etiquetas de
## control de cada sprite y de sus matrices. Una versión modificada se crea sustituyendo tramos de
## bytes ([method build]); lo que no se toca se copia tal cual.

## Atributos que guardan el id de personaje según el tipo de etiqueta.
const CHARACTER_ID_ATTRIBUTES: PackedStringArray = [
	"spriteId", "shapeId", "characterID", "characterId", "fontID", "fontId", "buttonId", "soundId", "bitmapId",
]
const SHOW_FRAME: String = "<item type=\"ShowFrameTag\" forceWriteAsLong=\"false\"/>"


## Una etiqueta del XML.
class Tag:
	extends RefCounted
	## Tipo según JPEXS: DefineSpriteTag, PlaceObject2Tag, ShowFrameTag…
	var type: String = ""
	var attributes: Dictionary[String, String] = {}
	## Tramo del elemento completo en bytes: [start, end).
	var start: int = 0
	var end: int = 0
	## Posición siguiente al '>' de la etiqueta de apertura.
	var open_end: int = 0
	## Solo sprites: etiquetas de control de <subTags>, en orden.
	var sub_tags: Array[Tag] = []
	## Solo sprites: tramo del contenido de <subTags>, [sub_tags_start, sub_tags_end).
	var sub_tags_start: int = -1
	var sub_tags_end: int = -1
	## Solo PlaceObject (de primer nivel o dentro de un sprite): atributos de <matrix> y su tramo.
	var matrix: Dictionary[String, String] = {}
	var matrix_start: int = -1
	var matrix_end: int = -1

	func get_int(attribute: String, default_value: int = 0) -> int:
		return int(attributes.get(attribute, str(default_value)))

	func is_true(attribute: String) -> bool:
		return attributes.get(attribute, "false") == "true"

	## Id de personaje de una etiqueta Define*, o -1.
	func get_character_id() -> int:
		for attribute: String in CHARACTER_ID_ATTRIBUTES:
			if attributes.has(attribute):
				return int(attributes[attribute])
		return -1

	## Número de fotogramas de un sprite (atributo frameCount).
	func get_frame_count() -> int:
		return get_int("frameCount", 1)

	func is_place_object() -> bool:
		return type.begins_with("PlaceObject")

	func is_remove_object() -> bool:
		return type.begins_with("RemoveObject")


## Un tramo de bytes que se sustituye al crear una versión modificada.
class Replacement:
	extends RefCounted
	var start: int = 0
	var end: int = 0
	var text: String = ""

	func _init(from: int, to: int, new_text: String) -> void:
		start = from
		end = to
		text = new_text


var path: String = ""
var bytes: PackedByteArray = []
## Atributos de <swf> y tramo de su etiqueta de apertura.
var header: Dictionary[String, String] = {}
var header_start: int = -1
var header_open_end: int = -1
## Atributos de <displayRect> (en twips) y su tramo.
var display_rect: Dictionary[String, String] = {}
var display_rect_start: int = -1
var display_rect_end: int = -1
## Etiquetas de primer nivel, en orden.
var tags: Array[Tag] = []
## Etiquetas Define* por id de personaje.
var characters: Dictionary[int, Tag] = {}
## Nombres de clase enlazados (SymbolClass): id de personaje → nombre.
var class_names: Dictionary[int, String] = {}


## Lee un XML de JPEXS. Devuelve null si no se puede abrir.
static func load_file(file_path: String) -> SwfDocument:
	if not FileAccess.file_exists(file_path):
		return null
	var document := SwfDocument.new()
	document.path = file_path
	document.bytes = FileAccess.get_file_as_bytes(file_path)
	if document.bytes.is_empty() or not document._parse():
		return null
	return document


## Ids de personaje enlazados a una clase, en el orden de SymbolClass.
func find_class(qualified_name: String) -> PackedInt32Array:
	var result: PackedInt32Array = []
	for character_id: int in class_names:
		if class_names[character_id] == qualified_name:
			result.append(character_id)
	return result


## Etiqueta del personaje, o null.
func get_character(character_id: int) -> Tag:
	return characters.get(character_id) as Tag


## true si el personaje es un sprite (MovieClip).
func is_sprite(character_id: int) -> bool:
	var tag := get_character(character_id)
	return tag != null and tag.type == "DefineSpriteTag"


## Texto original de un tramo.
func slice_text(from: int, to: int) -> String:
	return bytes.slice(from, to).get_string_from_utf8()


## Crea el XML con estos tramos sustituidos (no pueden solaparse).
func build(replacements: Array[Replacement]) -> PackedByteArray:
	var sorted := replacements.duplicate()
	sorted.sort_custom(func(a: Replacement, b: Replacement) -> bool: return a.start < b.start)
	var result := PackedByteArray()
	var position := 0
	for replacement: Replacement in sorted:
		assert(replacement.start >= position, "SwfDocument: tramos solapados")
		result.append_array(bytes.slice(position, replacement.start))
		result.append_array(replacement.text.to_utf8_buffer())
		position = replacement.end
	result.append_array(bytes.slice(position))
	return result


## Etiqueta XML con estos atributos, en el orden dado. Escapa los valores.
static func element(name: String, attributes: Dictionary[String, String], self_closing: bool = true) -> String:
	var parts: PackedStringArray = ["<" + name]
	for key: String in attributes:
		parts.append("%s=\"%s\"" % [key, escape(attributes[key])])
	return " ".join(parts) + ("/>" if self_closing else ">")


static func escape(value: String) -> String:
	return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")


func _parse() -> bool:
	var parser := XMLParser.new()
	if parser.open_buffer(bytes) != OK:
		return false
	var stack: PackedStringArray = []
	var top: Tag = null
	var control: Tag = null
	var symbol_section := ""
	var symbol_ids: PackedInt32Array = []
	var symbol_names: PackedStringArray = []
	var reading_symbol := false
	while parser.read() == OK:
		var node_type := parser.get_node_type()
		if node_type == XMLParser.NODE_ELEMENT:
			var name := parser.get_node_name()
			var depth := stack.size()
			var is_empty := parser.is_empty()
			var start := _next_tag(parser.get_node_offset())
			if depth == 0 and name == "swf":
				header = _attributes(parser)
				header_start = start
				header_open_end = _tag_end(start)
			elif depth == 1 and name == "displayRect":
				display_rect = _attributes(parser)
				display_rect_start = start
				display_rect_end = _tag_end(start)
			elif depth == 2 and name == "item" and stack[1] == "tags":
				top = Tag.new()
				top.attributes = _attributes(parser)
				top.type = top.attributes.get("type", "")
				top.start = start
				top.open_end = _tag_end(start)
				tags.append(top)
				if is_empty:
					top.end = top.open_end
					top = null
			elif depth == 3 and top != null and name == "subTags":
				top.sub_tags_start = _tag_end(start)
			elif depth == 3 and top != null and name == "matrix" and top.is_place_object():
				top.matrix = _attributes(parser)
				top.matrix_start = start
				top.matrix_end = _tag_end(start)
			elif depth == 4 and top != null and name == "item" and stack[3] == "subTags":
				control = Tag.new()
				control.attributes = _attributes(parser)
				control.type = control.attributes.get("type", "")
				control.start = start
				control.open_end = _tag_end(start)
				top.sub_tags.append(control)
				if is_empty:
					control.end = control.open_end
					control = null
			elif depth == 5 and control != null and name == "matrix" and stack[4] == "item":
				control.matrix = _attributes(parser)
				control.matrix_start = start
				control.matrix_end = _tag_end(start)
			elif depth == 3 and top != null and top.type == "SymbolClassTag" and (name == "tags" or name == "names"):
				symbol_section = name
			elif depth == 4 and not symbol_section.is_empty() and name == "item":
				reading_symbol = true
			if not is_empty:
				stack.append(name)
		elif node_type == XMLParser.NODE_ELEMENT_END:
			var name := stack[stack.size() - 1]
			stack.remove_at(stack.size() - 1)
			var depth := stack.size()
			var start := _next_tag(parser.get_node_offset())
			if depth == 2 and name == "item" and top != null:
				top.end = _tag_end(start)
				if top.type.begins_with("Define"):
					var character_id := top.get_character_id()
					if character_id >= 0:
						characters[character_id] = top
				top = null
			elif depth == 3 and name == "subTags" and top != null:
				top.sub_tags_end = start
			elif depth == 4 and name == "item" and control != null and stack[3] == "subTags":
				control.end = _tag_end(start)
				control = null
			elif depth == 3 and (name == "tags" or name == "names"):
				symbol_section = ""
			elif depth == 4 and name == "item":
				reading_symbol = false
		elif node_type == XMLParser.NODE_TEXT and reading_symbol:
			var text := parser.get_node_data().strip_edges()
			if symbol_section == "tags":
				symbol_ids.append(int(text))
			else:
				symbol_names.append(text)
	# Etiquetas de primer nivel vacías (<item .../>): ya tienen su final; las Define* vacías se
	# registran aquí.
	for tag: Tag in tags:
		if tag.type.begins_with("Define") and not characters.has(tag.get_character_id()):
			var character_id := tag.get_character_id()
			if character_id >= 0:
				characters[character_id] = tag
	for i: int in mini(symbol_ids.size(), symbol_names.size()):
		class_names[symbol_ids[i]] = symbol_names[i]
	return header_start >= 0 and not tags.is_empty()


static func _attributes(parser: XMLParser) -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for i: int in parser.get_attribute_count():
		result[parser.get_attribute_name(i)] = parser.get_attribute_value(i)
	return result


## Primera posición con '<' a partir de [param from] (XMLParser a veces apunta al salto de línea
## anterior).
func _next_tag(from: int) -> int:
	var position := from
	while position < bytes.size() and bytes[position] != 60:  # '<'
		position += 1
	return position


## Posición siguiente al '>' que cierra la etiqueta que empieza en [param from], sin contar los
## que haya dentro de comillas.
func _tag_end(from: int) -> int:
	var position := from
	var quoted := false
	while position < bytes.size():
		var byte := bytes[position]
		if byte == 34:  # '"'
			quoted = not quoted
		elif byte == 62 and not quoted:  # '>'
			return position + 1
		position += 1
	return bytes.size()
