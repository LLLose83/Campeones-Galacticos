class_name FlashSyntheticRender
extends RefCounted
## Renderiza con JPEXS los personajes que no se pueden exportar uno a uno como forma (hito 5,
## D-046): las formas que se transforman (morph), con una imagen por cada paso (ratio) que usa la
## línea de tiempo, y los textos estáticos (DefineText), que se convierten en imágenes como las
## formas.
##
## Crea una SWF a partir del XML de la original en la que la línea de tiempo principal coloca cada
## pieza sola, en su propio fotograma y con su origen en un punto conocido, y la exporta fotograma a
## fotograma con fondo transparente. Las imágenes quedan en la carpeta de trabajo y se reutilizan si
## la lista de piezas no cambia.

## Margen alrededor de cada pieza, en píxeles de Flash.
const MARGIN: float = 8.0
## Lista de piezas renderizadas en la carpeta (para reutilizarlas).
const MANIFEST_FILE: String = "piezas.txt"


## Una pieza: un personaje en un paso.
class Item:
	extends RefCounted
	var character: int = 0
	## Paso del morph (0 en los textos estáticos).
	var ratio: int = 0
	## Límites del personaje en píxeles de Flash.
	var bounds: Rect2 = Rect2()
	var is_morph: bool = false

	func _init(character_id: int, step: int, character_bounds: Rect2, morph: bool) -> void:
		character = character_id
		ratio = step
		bounds = character_bounds
		is_morph = morph

	## Posición del origen del personaje en el escenario, en píxeles de Flash (entera).
	func get_origin() -> Vector2:
		return Vector2(MARGIN, MARGIN) - bounds.position.floor()


var jpexs: Jpexs = null
## XML de la SWF original (JPEXS -swf2xml) y la SWF.
var xml_path: String = ""
var force: bool = false
var messages: PackedStringArray = []


## Renderiza [param items] a escala [param zoom] en [param directory]: la imagen del fotograma i + 1
## es la pieza i, con su origen en [method Item.get_origin] × [param zoom]. Devuelve false si falla.
func render(items: Array[Item], zoom: float, directory: String) -> bool:
	if items.is_empty():
		return true
	var manifest := _manifest(items, zoom)
	if not force and _is_cached(directory, manifest, items.size()):
		return true
	var document := SwfDocument.load_file(xml_path)
	if document == null:
		messages.append("No se pudo leer %s." % xml_path)
		return false
	DirAccess.make_dir_recursive_absolute(directory)
	for file_name: String in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file_name))
	var synthetic_xml := directory.path_join("piezas.xml")
	var synthetic_swf := directory.path_join("piezas.swf")
	var bytes := _build_xml(document, items)
	if bytes.is_empty():
		return false
	var file := FileAccess.open(synthetic_xml, FileAccess.WRITE)
	if file == null:
		messages.append("No se pudo escribir %s." % synthetic_xml)
		return false
	file.store_buffer(bytes)
	file.close()
	if not jpexs.xml_to_swf(synthetic_xml, synthetic_swf):
		messages.append("JPEXS no pudo crear %s: %s" % [synthetic_swf, jpexs.last_output.right(400)])
		return false
	if not jpexs.export_frames(synthetic_swf, directory, zoom, "", true):
		messages.append("JPEXS no pudo renderizar %s: %s" % [synthetic_swf, jpexs.last_output.right(400)])
		return false
	DirAccess.remove_absolute(synthetic_xml)
	DirAccess.remove_absolute(synthetic_swf)
	for i: int in items.size():
		if not FileAccess.file_exists(directory.path_join("%d.png" % (i + 1))):
			messages.append("JPEXS no renderizó la pieza %d (personaje %d)." % [i + 1, items[i].character])
			return false
	var manifest_file := FileAccess.open(directory.path_join(MANIFEST_FILE), FileAccess.WRITE)
	if manifest_file != null:
		manifest_file.store_string(manifest)
		manifest_file.close()
	return true


## XML de la SWF de las piezas: la original sin su línea de tiempo principal ni color de fondo,
## con un escenario donde cabe la pieza más grande y un fotograma por pieza.
func _build_xml(document: SwfDocument, items: Array[Item]) -> PackedByteArray:
	var stage := Vector2.ZERO
	for item: Item in items:
		stage = stage.max(item.bounds.size.ceil() + Vector2(MARGIN, MARGIN) * 2.0 + Vector2.ONE)
	var replacements: Array[SwfDocument.Replacement] = []
	var header := document.header.duplicate()
	header["frameCount"] = str(items.size())
	replacements.append(SwfDocument.Replacement.new(document.header_start, document.header_open_end, SwfDocument.element("swf", header, false)))
	var rect: Dictionary[String, String] = {
		"type": "RECT", "Xmax": str(roundi(stage.x * 20.0)), "Xmin": "0", "Ymax": str(roundi(stage.y * 20.0)), "Ymin": "0", "nbits": "20",
	}
	replacements.append(SwfDocument.Replacement.new(document.display_rect_start, document.display_rect_end, SwfDocument.element("displayRect", rect)))
	var timeline_end := -1
	for tag: SwfDocument.Tag in document.tags:
		var is_timeline := tag.is_place_object() or tag.is_remove_object() or tag.type in ["ShowFrameTag", "FrameLabelTag"]
		if tag.type == "SetBackgroundColorTag" or is_timeline:
			replacements.append(SwfDocument.Replacement.new(tag.start, tag.end, ""))
			if is_timeline:
				timeline_end = tag.end
	if timeline_end < 0:
		messages.append("La SWF no tiene línea de tiempo principal.")
		return PackedByteArray()
	var timeline: PackedStringArray = []
	for item: Item in items:
		timeline.append(_place_text(item))
		timeline.append(SwfDocument.SHOW_FRAME)
		timeline.append(SwfDocument.element("item", {"type": "RemoveObject2Tag", "depth": "1", "forceWriteAsLong": "false"}))
	# Las piezas van donde acababa la línea de tiempo original (después de todas las definiciones).
	replacements.append(SwfDocument.Replacement.new(timeline_end, timeline_end, "\n    ".join(timeline)))
	return document.build(replacements)


static func _place_text(item: Item) -> String:
	var origin := item.get_origin()
	var attributes: Dictionary[String, String] = {
		"type": "PlaceObject2Tag", "characterId": str(item.character), "depth": "1", "forceWriteAsLong": "false",
		"placeFlagHasCharacter": "true", "placeFlagHasClipActions": "false", "placeFlagHasClipDepth": "false",
		"placeFlagHasColorTransform": "false", "placeFlagHasMatrix": "true", "placeFlagHasName": "false",
		"placeFlagHasRatio": "true" if item.is_morph else "false", "placeFlagMove": "false",
	}
	if item.is_morph:
		attributes["ratio"] = str(item.ratio)
	var matrix: Dictionary[String, String] = {
		"type": "MATRIX", "hasRotate": "false", "hasScale": "false", "nRotateBits": "0", "nScaleBits": "0", "nTranslateBits": "20",
		"translateX": str(roundi(origin.x * 20.0)), "translateY": str(roundi(origin.y * 20.0)),
	}
	return SwfDocument.element("item", attributes, false) + SwfDocument.element("matrix", matrix) + "</item>"


static func _manifest(items: Array[Item], zoom: float) -> String:
	var lines: PackedStringArray = ["zoom %s" % String.num(zoom, 4)]
	for item: Item in items:
		lines.append("%d %d %s" % [item.character, item.ratio, var_to_str(item.bounds)])
	return "\n".join(lines) + "\n"


static func _is_cached(directory: String, manifest: String, count: int) -> bool:
	var manifest_path := directory.path_join(MANIFEST_FILE)
	if not FileAccess.file_exists(manifest_path) or FileAccess.get_file_as_string(manifest_path) != manifest:
		return false
	for i: int in count:
		if not FileAccess.file_exists(directory.path_join("%d.png" % (i + 1))):
			return false
	return true
