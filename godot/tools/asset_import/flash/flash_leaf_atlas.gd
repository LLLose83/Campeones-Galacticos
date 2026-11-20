class_name FlashLeafAtlas
extends RefCounted
## Renderiza con JPEXS las formas de una SWF y las coloca en hojas (hito 5, D-046).
##
## Cada forma se exporta como PNG a la escala que necesita ([member zooms]: 2 = una unidad del
## escenario por píxel). JPEXS hace el PNG con la esquina en los límites de la forma × escala y el
## tamaño de los límites redondeado hacia arriba; aquí se recorta lo transparente, se juntan las
## imágenes repetidas y se colocan en hojas de hasta 4096 px. Las formas que se transforman (morph)
## y los textos estáticos se renderizan con [FlashSyntheticRender]; un morph tiene una imagen por
## cada paso que usa ([member variants]), todas en la misma hoja. Los PNG exportados se quedan en
## la carpeta de trabajo y se reutilizan.

## Una forma colocada en una hoja.
class Leaf:
	extends RefCounted
	var character: int = 0
	var zoom: float = 2.0
	var page: int = 0
	## Rectángulo en la hoja (el del primer paso, en los morphs).
	var region: Rect2 = Rect2()
	## Esquina de la imagen respecto al origen de la forma, en píxeles de la imagen.
	var offset: Vector2 = Vector2.ZERO
	## Solo morphs: pasos renderizados (ordenados) y, para cada uno, su rectángulo y su esquina.
	var ratios: PackedInt32Array = []
	var variant_regions: Array[Rect2] = []
	var variant_offsets: PackedVector2Array = []
	## La forma llena su rectángulo (salvo el suavizado de los bordes): como máscara, puede recortar
	## con un rectángulo.
	var is_rectangle: bool = false
	## La forma es un rectángulo de un solo color que algún clip amplía mucho
	## ([member FlashLeafAtlas.magnified]): se dibuja con su rectángulo exacto, sin el borde
	## suavizado de la imagen, que ampliado se vería como una franja medio transparente.
	var is_solid_rectangle: bool = false
	## Límites de la forma en píxeles de Flash.
	var bounds: Rect2 = Rect2()


const IMPORT_SETTINGS: String = "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\nmipmaps/generate=false\n"
const MAX_PAGE_SIZE: int = 4096
## Separación entre los pasos de un morph dentro de su tira.
const VARIANT_PADDING: int = 2

var model: FlashSwfModel = null
var jpexs: Jpexs = null
var swf_path: String = ""
## XML de la SWF (JPEXS -swf2xml), para renderizar morphs y textos estáticos.
var xml_path: String = ""
## Carpeta de trabajo de esta SWF (fuera del proyecto).
var work_dir: String = ""
## Carpeta de las hojas (res://…).
var output_dir: String = ""
## Prefijo de las hojas (background1 → background1_0.png…).
var file_prefix: String = ""
var force: bool = false
## Escala de render de cada forma, morph o texto estático.
var zooms: Dictionary[int, float] = {}
## Pasos (ratio) que usa cada morph.
var variants: Dictionary[int, PackedInt32Array] = {}
## Formas que algún clip amplía más de lo que da su imagen (ver [member Leaf.is_solid_rectangle]).
var magnified: Dictionary[int, bool] = {}

var leaves: Dictionary[int, Leaf] = {}
## Texturas de las hojas (referencias por ruta, sin cargar la imagen).
var page_textures: Array[Texture2D] = []
var messages: PackedStringArray = []
var written_files: PackedStringArray = []

# Imágenes únicas que se colocan, con el rectángulo de cada paso dentro de ellas.
var _images: Array[Image] = []
var _image_rects: Array[Array] = []
var _fingerprints: Dictionary[String, int] = {}
var _image_of: Dictionary[int, int] = {}


## Exporta, recorta y coloca las formas. Devuelve false si algo falla.
func build() -> bool:
	var by_zoom: Dictionary[float, PackedInt32Array] = {}
	for character: int in zooms:
		var zoom := zooms[character]
		if not by_zoom.has(zoom):
			by_zoom[zoom] = PackedInt32Array()
		by_zoom[zoom].append(character)
	var zoom_values := by_zoom.keys()
	zoom_values.sort()
	for zoom: float in zoom_values:
		var characters := by_zoom[zoom]
		characters.sort()
		var shapes: PackedInt32Array = []
		var pieces: Array[FlashSyntheticRender.Item] = []
		for character: int in characters:
			var bounds := (model.characters[character] as FlashSwfModel.Character).bounds
			match model.get_kind(character):
				FlashSwfModel.Kind.SHAPE:
					shapes.append(character)
				FlashSwfModel.Kind.MORPH:
					var ratios: PackedInt32Array = variants.get(character, PackedInt32Array([0]))
					for ratio: int in ratios:
						pieces.append(FlashSyntheticRender.Item.new(character, ratio, bounds, true))
				FlashSwfModel.Kind.STATIC_TEXT:
					pieces.append(FlashSyntheticRender.Item.new(character, 0, bounds, false))
		var suffix := String.num(zoom, 2).replace(".", "_")
		if not _add_shapes(shapes, zoom, work_dir.path_join("formas_x%s" % suffix)):
			return false
		if not _add_pieces(pieces, zoom, work_dir.path_join("piezas_x%s" % suffix)):
			return false
	return _pack()


func _add_shapes(characters: PackedInt32Array, zoom: float, directory: String) -> bool:
	if characters.is_empty():
		return true
	if not _export_shapes(characters, zoom, directory):
		return false
	for character: int in characters:
		var image_path := directory.path_join("%d.png" % character)
		var image := _load(image_path)
		if image == null:
			messages.append("No se pudo leer la forma %d (%s)." % [character, image_path])
			continue
		var leaf := Leaf.new()
		leaf.character = character
		leaf.zoom = zoom
		var bounds := (model.characters[character] as FlashSwfModel.Character).bounds
		var used := _used_rect(image)
		leaf.offset = bounds.position * zoom + Vector2(used.position)
		var piece := image.get_region(used)
		leaf.bounds = bounds
		leaf.is_rectangle = _fills_rectangle(piece)
		leaf.is_solid_rectangle = leaf.is_rectangle and magnified.has(character) and _is_solid(piece)
		leaves[character] = leaf
		_add_image(character, [piece])
	return true


## true si la imagen (recortada) es opaca salvo en el borde de 1 píxel: una forma rectangular con
## los bordes suavizados.
static func _fills_rectangle(image: Image) -> bool:
	if image.get_width() <= 2 or image.get_height() <= 2:
		return image.detect_alpha() == Image.ALPHA_NONE
	var inner := image.get_region(Rect2i(1, 1, image.get_width() - 2, image.get_height() - 2))
	return inner.detect_alpha() == Image.ALPHA_NONE


## true si la imagen (recortada), sin su borde de 1 píxel, es toda del mismo color.
static func _is_solid(image: Image) -> bool:
	if image.get_width() <= 2 or image.get_height() <= 2:
		return false
	var inner := image.get_region(Rect2i(1, 1, image.get_width() - 2, image.get_height() - 2))
	if inner.get_format() != Image.FORMAT_RGBA8:
		inner.convert(Image.FORMAT_RGBA8)
	var data := inner.get_data()
	var expected := data.slice(0, 4)
	while expected.size() < data.size():
		expected.append_array(expected.duplicate())
	expected.resize(data.size())
	return data == expected


## Morphs y textos estáticos: cada pieza es un fotograma del render, con el origen del personaje
## en [method FlashSyntheticRender.Item.get_origin] × escala.
func _add_pieces(pieces: Array[FlashSyntheticRender.Item], zoom: float, directory: String) -> bool:
	if pieces.is_empty():
		return true
	var render := FlashSyntheticRender.new()
	render.jpexs = jpexs
	render.xml_path = xml_path
	render.force = force
	var ok := render.render(pieces, zoom, directory)
	messages.append_array(render.messages)
	if not ok:
		return false
	var by_character: Dictionary[int, Array] = {}
	var order: PackedInt32Array = []
	for i: int in pieces.size():
		var item := pieces[i]
		var image := _load(directory.path_join("%d.png" % (i + 1)))
		if image == null:
			messages.append("No se pudo leer la pieza %d del personaje %d." % [i + 1, item.character])
			return false
		var used := _used_rect(image)
		if not by_character.has(item.character):
			by_character[item.character] = []
			order.append(item.character)
		by_character[item.character].append([item.ratio, image.get_region(used), Vector2(used.position) - item.get_origin() * zoom])
	for character: int in order:
		var leaf := Leaf.new()
		leaf.character = character
		leaf.zoom = zoom
		var images: Array[Image] = []
		for entry: Array in by_character[character]:
			images.append(entry[1] as Image)
			leaf.variant_offsets.append(entry[2] as Vector2)
			if model.get_kind(character) == FlashSwfModel.Kind.MORPH:
				leaf.ratios.append(entry[0] as int)
		leaf.offset = leaf.variant_offsets[0]
		leaves[character] = leaf
		_add_image(character, images)
	return true


## Añade la imagen de un personaje (o la tira con sus pasos, en un morph), sin repetir imágenes
## iguales.
func _add_image(character: int, pieces: Array[Image]) -> void:
	var image := pieces[0]
	var rects: Array[Rect2i] = [Rect2i(Vector2i.ZERO, image.get_size())]
	if pieces.size() > 1:
		var strip := _strip(pieces)
		image = strip[0] as Image
		rects = strip[1] as Array[Rect2i]
	var fingerprint := _fingerprint(image)
	if _fingerprints.has(fingerprint):
		_image_of[character] = _fingerprints[fingerprint]
		return
	_fingerprints[fingerprint] = _images.size()
	_image_of[character] = _images.size()
	_images.append(image)
	_image_rects.append(rects)


## Junta los pasos de un morph en una tira vertical (en columnas si no cabe), con los pasos iguales
## en el mismo rectángulo. Devuelve [imagen, rectángulos].
static func _strip(pieces: Array[Image]) -> Array:
	var rects: Array[Rect2i] = []
	var unique: Dictionary[String, int] = {}
	var placed: Array[Image] = []
	var placed_rects: Array[Rect2i] = []
	var cursor := Vector2i.ZERO
	var column_width := 0
	var size := Vector2i.ZERO
	var limit := MAX_PAGE_SIZE - 8
	for piece: Image in pieces:
		var fingerprint := _fingerprint(piece)
		if unique.has(fingerprint):
			rects.append(placed_rects[unique[fingerprint]])
			continue
		if cursor.y > 0 and cursor.y + piece.get_height() > limit:
			cursor = Vector2i(cursor.x + column_width + VARIANT_PADDING, 0)
			column_width = 0
		var rect := Rect2i(cursor, piece.get_size())
		unique[fingerprint] = placed.size()
		placed.append(piece)
		placed_rects.append(rect)
		rects.append(rect)
		cursor.y += piece.get_height() + VARIANT_PADDING
		column_width = maxi(column_width, piece.get_width())
		size = size.max(rect.end)
	var strip := Image.create_empty(maxi(size.x, 1), maxi(size.y, 1), false, Image.FORMAT_RGBA8)
	for i: int in placed.size():
		strip.blit_rect(placed[i], Rect2i(Vector2i.ZERO, placed[i].get_size()), placed_rects[i].position)
	return [strip, rects]


func _export_shapes(characters: PackedInt32Array, zoom: float, directory: String) -> bool:
	var missing: PackedInt32Array = []
	for character: int in characters:
		if force or not FileAccess.file_exists(directory.path_join("%d.png" % character)):
			missing.append(character)
	if missing.is_empty():
		return true
	DirAccess.make_dir_recursive_absolute(directory)
	var ids: PackedStringArray = []
	for character: int in missing:
		ids.append(str(character))
	var arguments: PackedStringArray = ["-zoom", String.num(zoom, 4), "-selectid", ",".join(ids), "-format", "shape:png", "-export", "shape", directory, swf_path]
	if not jpexs.run(arguments):
		messages.append("JPEXS no pudo exportar las formas a escala %s: %s" % [zoom, jpexs.last_output.right(400)])
		return false
	return true


func _pack() -> bool:
	var sizes: Array[Vector2i] = []
	for image: Image in _images:
		sizes.append(image.get_size())
	var packer := SpriteSheetPacker.new()
	packer.max_size = MAX_PAGE_SIZE
	if not packer.pack(sizes):
		messages.append("Una forma no cabe en una hoja de %d px." % MAX_PAGE_SIZE)
		return false
	var pages: Array[Image] = []
	for page_size: Vector2i in packer.page_sizes:
		pages.append(Image.create_empty(page_size.x, page_size.y, false, Image.FORMAT_RGBA8))
	for i: int in _images.size():
		pages[packer.pages[i]].blit_rect(_images[i], Rect2i(Vector2i.ZERO, _images[i].get_size()), packer.positions[i])
	DirAccess.make_dir_recursive_absolute(output_dir)
	for page: int in pages.size():
		var page_path := output_dir.path_join("%s_%d.png" % [file_prefix, page])
		var error := pages[page].save_png(page_path)
		if error != OK:
			messages.append("No se pudo guardar %s (error %d)." % [page_path, error])
			return false
		written_files.append(page_path)
		_write_import_settings(page_path)
		var texture := CompressedTexture2D.new()
		texture.take_over_path(page_path)
		page_textures.append(texture)
	for character: int in leaves:
		var leaf := leaves[character]
		var index := _image_of[character]
		var position := Vector2(packer.positions[index])
		var rects: Array = _image_rects[index]
		leaf.page = packer.pages[index]
		leaf.region = Rect2(position + Vector2((rects[0] as Rect2i).position), (rects[0] as Rect2i).size)
		if not leaf.ratios.is_empty():
			for rect: Rect2i in rects:
				leaf.variant_regions.append(Rect2(position + Vector2(rect.position), rect.size))
	return true


func _write_import_settings(page_path: String) -> void:
	var import_path := page_path + ".import"
	if FileAccess.file_exists(import_path):
		return
	var file := FileAccess.open(import_path, FileAccess.WRITE)
	if file == null:
		messages.append("No se pudo escribir %s." % import_path)
		return
	file.store_string(IMPORT_SETTINGS)
	file.close()
	written_files.append(import_path)


static func _load(path: String) -> Image:
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		return null
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image


static func _used_rect(image: Image) -> Rect2i:
	var used := image.get_used_rect()
	return used if used.has_area() else Rect2i(0, 0, 1, 1)


static func _fingerprint(image: Image) -> String:
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_MD5)
	hashing.update(image.get_data())
	return "%s@%dx%d" % [hashing.finish().hex_encode(), image.get_width(), image.get_height()]
