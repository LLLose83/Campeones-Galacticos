class_name FlashSwfModel
extends RefCounted
## Contenido de una SWF leído del XML de JPEXS (-swf2xml), para convertir sus clips en escenas
## (hito 5, D-046).
##
## Guarda lo que necesita la conversión: los límites de cada forma, los textos dinámicos con su
## formato, los clips con su lista de visualización fotograma a fotograma (colocaciones, matrices,
## color, filtros, modos de fusión, máscaras y nombres), sus etiquetas y las clases enlazadas.
## Las medidas quedan en píxeles de Flash (twips / 20).

enum Kind { SHAPE, MORPH, SPRITE, EDIT_TEXT, STATIC_TEXT, BITMAP, FONT, BUTTON, SOUND, OTHER }


## Un personaje (Define*).
class Character:
	extends RefCounted
	var id: int = 0
	var kind: Kind = Kind.OTHER
	## Tipo según JPEXS (DefineShape3Tag…).
	var type: String = ""
	## Límites en píxeles de Flash (formas, textos; en morphs, la unión de inicio y fin).
	var bounds: Rect2 = Rect2()
	## Solo morphs: límites de inicio y de fin.
	var start_bounds: Rect2 = Rect2()
	var end_bounds: Rect2 = Rect2()
	## Solo textos dinámicos: atributos de DefineEditText y color.
	var attributes: Dictionary[String, String] = {}
	var text_color: Color = Color.BLACK
	## Solo fuentes: nombre, y ascendente y descendente en fracciones del tamaño (de DefineFont2/3;
	## 0 si la fuente no los indica).
	var font_name: String = ""
	var font_ascent: float = 0.0
	var font_descent: float = 0.0


## Una colocación (PlaceObject2/3) o retirada (RemoveObject) en un fotograma.
class Place:
	extends RefCounted
	var remove: bool = false
	var depth: int = 0
	## Personaje (-1 si la etiqueta no lo indica).
	var character: int = -1
	var move: bool = false
	var has_matrix: bool = false
	## Matriz en píxeles de Flash.
	var matrix: Transform2D = Transform2D.IDENTITY
	var has_color: bool = false
	var color_mult: Color = Color.WHITE
	## Suma de color, de -1 a 1 por canal (Flash: de -255 a 255).
	var color_add: Color = Color(0, 0, 0, 0)
	var has_name: bool = false
	var instance_name: String = ""
	var has_ratio: bool = false
	var ratio: int = 0
	var has_clip_depth: bool = false
	var clip_depth: int = 0
	var has_blend: bool = false
	var blend: int = 0
	## Filtros (null si la etiqueta no los indica; vacío si los quita).
	var filters: Array[Dictionary] = []
	var has_filters: bool = false
	var has_visible: bool = false
	var visible: bool = true


## Un clip (DefineSprite) o la línea de tiempo principal (id 0).
class Sprite:
	extends RefCounted
	var id: int = 0
	var frame_count: int = 1
	## Por fotograma, sus colocaciones y retiradas en orden.
	var frames: Array[Array] = []
	## Etiqueta → fotograma (desde 0).
	var labels: Dictionary[String, int] = {}


var path: String = ""
## Tamaño del escenario en píxeles de Flash.
var stage_size: Vector2 = Vector2.ZERO
var frame_rate: float = 30.0
var characters: Dictionary[int, Character] = {}
var sprites: Dictionary[int, Sprite] = {}
## Nombres de clase enlazados (SymbolClass): id → nombre.
var class_names: Dictionary[int, String] = {}
## Fuentes: id → nombre.
var font_names: Dictionary[int, String] = {}
## Línea de tiempo principal.
var main: Sprite = Sprite.new()

# Estado del lector.
var _stack: PackedStringArray = []
var _top: Dictionary = {}
var _top_depth: int = -1
var _sprite: Sprite = null
var _frame_ops: Array = []
var _place: Place = null
var _place_depth: int = -1
var _filter: Dictionary = {}
var _filter_list: String = ""
var _symbol_list: String = ""
var _symbol_ids: PackedInt32Array = []
var _symbol_names: PackedStringArray = []
var _text_target: String = ""


## Lee un XML de JPEXS. Devuelve null si no se puede leer.
static func load_file(file_path: String) -> FlashSwfModel:
	var parser := XMLParser.new()
	if parser.open(file_path) != OK:
		return null
	var model := FlashSwfModel.new()
	model.path = file_path
	if not model._parse(parser):
		return null
	return model


## Id del personaje enlazado a una clase, o -1.
func find_class(qualified_name: String) -> int:
	for character_id: int in class_names:
		if class_names[character_id] == qualified_name:
			return character_id
	return -1


func get_kind(character_id: int) -> Kind:
	var character := characters.get(character_id) as Character
	return character.kind if character != null else Kind.OTHER


## Fuente por su nombre (la primera con ese nombre que tenga medidas), o null.
func find_font(font_name: String) -> Character:
	var found: Character = null
	for font_id: int in font_names:
		if font_names[font_id] != font_name:
			continue
		var font := characters.get(font_id) as Character
		if font == null:
			continue
		if font.font_ascent > 0.0:
			return font
		if found == null:
			found = font
	return found


## Clips alcanzables desde estos clips (incluidos), sin repetir.
func reachable_sprites(roots: PackedInt32Array) -> PackedInt32Array:
	var result: PackedInt32Array = []
	var pending: Array[int] = []
	for root: int in roots:
		pending.append(root)
	while not pending.is_empty():
		var sprite_id: int = pending.pop_back()
		if result.has(sprite_id) or not sprites.has(sprite_id):
			continue
		result.append(sprite_id)
		for frame: Array in sprites[sprite_id].frames:
			for place: Place in frame:
				if not place.remove and place.character >= 0 and sprites.has(place.character):
					pending.append(place.character)
	return result


func _parse(parser: XMLParser) -> bool:
	while parser.read() == OK:
		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				var empty := parser.is_empty()
				_open(parser, parser.get_node_name())
				if empty:
					_close(parser.get_node_name())
				else:
					_stack.append(parser.get_node_name())
			XMLParser.NODE_ELEMENT_END:
				var element := _stack[_stack.size() - 1]
				_stack.remove_at(_stack.size() - 1)
				_close(element)
			XMLParser.NODE_TEXT:
				_text(parser.get_node_data().strip_edges())
	for i: int in mini(_symbol_ids.size(), _symbol_names.size()):
		class_names[_symbol_ids[i]] = _symbol_names[i]
	for character: Character in characters.values():
		if character.kind == Kind.FONT and font_names.has(character.id):
			character.font_name = font_names[character.id]
	main.frame_count = main.frames.size()
	return not characters.is_empty() or not main.frames.is_empty()


## Profundidad del elemento que se abre (0 = <swf>).
func _depth() -> int:
	return _stack.size()


func _open(parser: XMLParser, element: String) -> void:
	var depth := _depth()
	if depth == 0 and element == "swf":
		frame_rate = float(parser.get_named_attribute_value_safe("frameRate"))
		return
	if depth == 1 and element == "displayRect":
		var rect := _rect(parser)
		stage_size = rect.size
		return
	var attributes := _attributes(parser)
	if element == "item" and depth == 2:
		_open_top(attributes, depth)
		return
	if element == "item" and _sprite != null and depth == 4:
		_open_control(attributes, depth)
		return
	if _place != null:
		_open_place_child(parser, element, attributes, depth)
		return
	if _top_depth >= 0 and depth == _top_depth + 1:
		_open_top_child(parser, element, attributes)
		return
	if not _symbol_list.is_empty() and element == "item":
		_text_target = "symbol"


func _open_top(attributes: Dictionary[String, String], depth: int) -> void:
	var type: String = attributes.get("type", "")
	_top = attributes
	_top_depth = depth
	if type == "DefineSpriteTag":
		_sprite = Sprite.new()
		_sprite.id = int(attributes.get("spriteId", "0"))
		_sprite.frame_count = int(attributes.get("frameCount", "1"))
		_frame_ops = []
		_add_character(_sprite.id, Kind.SPRITE, type)
		return
	if type.begins_with("PlaceObject") or type.begins_with("RemoveObject"):
		_begin_place(attributes, depth)
		if type.begins_with("RemoveObject"):
			_end_place(true)
		return
	if type == "ShowFrameTag":
		main.frames.append(_frame_ops)
		_frame_ops = []
		return
	if type == "FrameLabelTag":
		main.labels[attributes.get("name", "")] = main.frames.size()
		return
	if type == "DefineFontNameTag":
		font_names[int(attributes.get("fontId", "-1"))] = attributes.get("fontName", "")
		return
	if type.begins_with("DefineFont") and attributes.has("fontName"):
		var font_id := int(attributes.get("fontID", attributes.get("fontId", "-1")))
		var font := _add_character(font_id, Kind.FONT, type)
		# DefineFont3 mide en un cuadrado de 20480 unidades; DefineFont2, en uno de 1024.
		var em := 20480.0 if type == "DefineFont3Tag" else 1024.0
		font.font_ascent = int(attributes.get("fontAscent", "0")) / em
		font.font_descent = int(attributes.get("fontDescent", "0")) / em
		if not font_names.has(font_id):
			# JPEXS escribe el carácter nulo final del nombre como «\u0000».
			font_names[font_id] = attributes.get("fontName", "").replace("\\u0000", "")
		return
	var kind := _kind_for(type)
	if kind == Kind.OTHER:
		return
	var character_id := _character_id(attributes)
	if character_id < 0:
		return
	var character := _add_character(character_id, kind, type)
	if kind == Kind.EDIT_TEXT:
		character.attributes = attributes


func _open_top_child(parser: XMLParser, element: String, attributes: Dictionary[String, String]) -> void:
	var type: String = _top.get("type", "")
	if type == "SymbolClassTag" and (element == "tags" or element == "names"):
		_symbol_list = element
		return
	var character := characters.get(_character_id(_top)) as Character
	if character == null:
		return
	match element:
		"shapeBounds", "bounds", "textBounds":
			character.bounds = _rect(parser)
		"startBounds":
			character.start_bounds = _rect(parser)
			character.bounds = character.start_bounds
		"endBounds":
			character.end_bounds = _rect(parser)
			character.bounds = character.start_bounds.merge(character.end_bounds)
		"textColor":
			character.text_color = _color(attributes)


func _open_control(attributes: Dictionary[String, String], depth: int) -> void:
	var type: String = attributes.get("type", "")
	if type.begins_with("PlaceObject") or type.begins_with("RemoveObject"):
		_begin_place(attributes, depth)
		if type.begins_with("RemoveObject"):
			_end_place(true)
	elif type == "ShowFrameTag":
		_sprite.frames.append(_frame_ops)
		_frame_ops = []
	elif type == "FrameLabelTag":
		_sprite.labels[attributes.get("name", "")] = _sprite.frames.size()


func _begin_place(attributes: Dictionary[String, String], depth: int) -> void:
	var place := Place.new()
	place.remove = String(attributes.get("type", "")).begins_with("RemoveObject")
	place.depth = int(attributes.get("depth", "0"))
	if attributes.get("placeFlagHasCharacter", "false") == "true" or (attributes.get("type", "") == "PlaceObjectTag" and attributes.has("characterId")):
		place.character = int(attributes.get("characterId", "-1"))
	place.move = attributes.get("placeFlagMove", "false") == "true"
	place.has_matrix = attributes.get("placeFlagHasMatrix", "false") == "true"
	place.has_color = attributes.get("placeFlagHasColorTransform", "false") == "true"
	place.has_name = attributes.get("placeFlagHasName", "false") == "true"
	place.instance_name = attributes.get("name", "")
	place.has_ratio = attributes.get("placeFlagHasRatio", "false") == "true"
	place.ratio = int(attributes.get("ratio", "0"))
	place.has_clip_depth = attributes.get("placeFlagHasClipDepth", "false") == "true"
	place.clip_depth = int(attributes.get("clipDepth", "0"))
	place.has_blend = attributes.get("placeFlagHasBlendMode", "false") == "true"
	place.blend = int(attributes.get("blendMode", "0"))
	place.has_filters = attributes.get("placeFlagHasFilterList", "false") == "true"
	place.has_visible = attributes.get("placeFlagHasVisible", "false") == "true"
	place.visible = attributes.get("visible", "1") != "0"
	_place = place
	_place_depth = depth


func _end_place(_immediate: bool) -> void:
	if _place == null:
		return
	_frame_ops.append(_place)
	_place = null
	_place_depth = -1


func _open_place_child(_parser: XMLParser, element: String, attributes: Dictionary[String, String], depth: int) -> void:
	var level := depth - _place_depth
	if level == 1:
		match element:
			"matrix":
				_place.matrix = _matrix(attributes)
			"colorTransform":
				_read_color_transform(attributes)
			"surfaceFilterList":
				pass
		return
	if level == 2 and element == "item" and _stack[_stack.size() - 1] == "surfaceFilterList":
		_filter = {}
		_filter.merge(attributes)
		_filter["colors"] = []
		_filter["ratios"] = []
		_filter["matrix"] = []
		_place.filters.append(_filter)
		return
	if level == 3 and not _filter.is_empty():
		match element:
			"glowColor", "dropShadowColor", "shadowColor":
				_filter["color"] = _color(attributes)
			"highlightColor":
				_filter["highlight"] = _color(attributes)
			"matrix", "gradientColors", "gradientRatio":
				_filter_list = element
		return
	if level == 4 and element == "item" and not _filter_list.is_empty():
		if _filter_list == "gradientColors":
			(_filter["colors"] as Array).append(_color(attributes))
		else:
			_text_target = _filter_list


func _close(element: String) -> void:
	var depth := _depth()
	if element == "item" and _place != null and depth == _place_depth:
		_end_place(false)
		return
	if element == "item" and depth == 2 and _top_depth == 2:
		if _sprite != null:
			if not _frame_ops.is_empty():
				_sprite.frames.append(_frame_ops)
			_sprite.frame_count = maxi(_sprite.frame_count, _sprite.frames.size())
			sprites[_sprite.id] = _sprite
			_sprite = null
			_frame_ops = []
		_top = {}
		_top_depth = -1
		return
	if element == "item" and _place != null and depth == _place_depth + 2:
		_filter = {}
		return
	if element in ["matrix", "gradientColors", "gradientRatio"] and _place != null and depth == _place_depth + 3:
		_filter_list = ""
		return
	if element == "item":
		_text_target = ""
	if (element == "tags" or element == "names") and not _symbol_list.is_empty() and depth == 3:
		_symbol_list = ""


func _text(data: String) -> void:
	if data.is_empty() or _text_target.is_empty():
		return
	match _text_target:
		"symbol":
			if _symbol_list == "tags":
				_symbol_ids.append(int(data))
			else:
				_symbol_names.append(data)
		"matrix":
			(_filter["matrix"] as Array).append(float(data))
		"gradientRatio":
			(_filter["ratios"] as Array).append(int(data))


func _read_color_transform(attributes: Dictionary[String, String]) -> void:
	if attributes.get("hasMultTerms", "false") == "true":
		_place.color_mult = Color(
			int(attributes.get("redMultTerm", "256")) / 256.0,
			int(attributes.get("greenMultTerm", "256")) / 256.0,
			int(attributes.get("blueMultTerm", "256")) / 256.0,
			int(attributes.get("alphaMultTerm", "256")) / 256.0)
	if attributes.get("hasAddTerms", "false") == "true":
		_place.color_add = Color(
			int(attributes.get("redAddTerm", "0")) / 255.0,
			int(attributes.get("greenAddTerm", "0")) / 255.0,
			int(attributes.get("blueAddTerm", "0")) / 255.0,
			int(attributes.get("alphaAddTerm", "0")) / 255.0)


func _add_character(character_id: int, kind: Kind, type: String) -> Character:
	var character := Character.new()
	character.id = character_id
	character.kind = kind
	character.type = type
	characters[character_id] = character
	return character


static func _kind_for(type: String) -> Kind:
	if type.begins_with("DefineShape"):
		return Kind.SHAPE
	if type.begins_with("DefineMorphShape"):
		return Kind.MORPH
	if type == "DefineEditTextTag":
		return Kind.EDIT_TEXT
	if type.begins_with("DefineText"):
		return Kind.STATIC_TEXT
	if type.begins_with("DefineBits"):
		return Kind.BITMAP
	if type.begins_with("DefineButton"):
		return Kind.BUTTON
	if type.begins_with("DefineSound"):
		return Kind.SOUND
	return Kind.OTHER


static func _character_id(attributes: Dictionary) -> int:
	for key: String in ["spriteId", "shapeId", "characterID", "characterId", "buttonId", "soundId", "fontID", "fontId", "bitmapId"]:
		if attributes.has(key):
			return int(attributes[key])
	return -1


static func _attributes(parser: XMLParser) -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for i: int in parser.get_attribute_count():
		result[parser.get_attribute_name(i)] = parser.get_attribute_value(i)
	return result


static func _rect(parser: XMLParser) -> Rect2:
	var x_min := int(parser.get_named_attribute_value_safe("Xmin")) / 20.0
	var x_max := int(parser.get_named_attribute_value_safe("Xmax")) / 20.0
	var y_min := int(parser.get_named_attribute_value_safe("Ymin")) / 20.0
	var y_max := int(parser.get_named_attribute_value_safe("Ymax")) / 20.0
	return Rect2(x_min, y_min, x_max - x_min, y_max - y_min)


static func _matrix(attributes: Dictionary[String, String]) -> Transform2D:
	var a := 1.0
	var d := 1.0
	var b := 0.0
	var c := 0.0
	if attributes.get("hasScale", "false") == "true":
		a = float(attributes.get("scaleX", "1"))
		d = float(attributes.get("scaleY", "1"))
	if attributes.get("hasRotate", "false") == "true":
		b = float(attributes.get("rotateSkew0", "0"))
		c = float(attributes.get("rotateSkew1", "0"))
	var tx := int(attributes.get("translateX", "0")) / 20.0
	var ty := int(attributes.get("translateY", "0")) / 20.0
	return Transform2D(Vector2(a, b), Vector2(c, d), Vector2(tx, ty))


static func _color(attributes: Dictionary[String, String]) -> Color:
	return Color8(int(attributes.get("red", "0")), int(attributes.get("green", "0")), int(attributes.get("blue", "0")), int(attributes.get("alpha", "255")))
