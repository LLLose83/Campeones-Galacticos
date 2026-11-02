class_name FlashLeafAtlas
extends RefCounted
## Renderiza con JPEXS las formas de una SWF y las coloca en hojas (hito 5, D-046).
##
## Cada forma se exporta como PNG a la escala que necesita ([member zooms]: 2 = una unidad del
## escenario por píxel). JPEXS hace el PNG con la esquina en los límites de la forma × escala y el
## tamaño de los límites redondeado hacia arriba; aquí se recorta lo transparente, se juntan las
## imágenes repetidas y se colocan en hojas de hasta 4096 px. Los PNG exportados se quedan en la
## carpeta de trabajo y se reutilizan.

## Una forma colocada en una hoja.
class Leaf:
	extends RefCounted
	var character: int = 0
	var zoom: float = 2.0
	var page: int = 0
	## Rectángulo en la hoja.
	var region: Rect2 = Rect2()
	## Esquina de la imagen respecto al origen de la forma, en píxeles de la imagen.
	var offset: Vector2 = Vector2.ZERO


const IMPORT_SETTINGS: String = "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\nmipmaps/generate=false\n"
const MAX_PAGE_SIZE: int = 4096

var model: FlashSwfModel = null
var jpexs: Jpexs = null
var swf_path: String = ""
## Carpeta de trabajo de esta SWF (fuera del proyecto).
var work_dir: String = ""
## Carpeta de las hojas (res://…).
var output_dir: String = ""
## Prefijo de las hojas (background1 → background1_0.png…).
var file_prefix: String = ""
var force: bool = false
## Escala de render de cada forma.
var zooms: Dictionary[int, float] = {}

var leaves: Dictionary[int, Leaf] = {}
## Texturas de las hojas (referencias por ruta, sin cargar la imagen).
var page_textures: Array[Texture2D] = []
var messages: PackedStringArray = []
var written_files: PackedStringArray = []


## Exporta, recorta y coloca las formas. Devuelve false si algo falla.
func build() -> bool:
	var by_zoom: Dictionary[float, PackedInt32Array] = {}
	for character: int in zooms:
		var zoom := zooms[character]
		if not by_zoom.has(zoom):
			by_zoom[zoom] = PackedInt32Array()
		by_zoom[zoom].append(character)
	var images: Array[Image] = []
	var pending: Array[Leaf] = []
	var fingerprints: Dictionary[String, int] = {}
	var duplicates: Dictionary[int, int] = {}
	var zoom_values := by_zoom.keys()
	zoom_values.sort()
	for zoom: float in zoom_values:
		var characters := by_zoom[zoom]
		characters.sort()
		var directory := work_dir.path_join("formas_x%s" % String.num(zoom, 2).replace(".", "_"))
		if not _export_shapes(characters, zoom, directory):
			return false
		for character: int in characters:
			var image_path := directory.path_join("%d.png" % character)
			var image := Image.load_from_file(image_path)
			if image == null or image.is_empty():
				messages.append("No se pudo leer la forma %d (%s)." % [character, image_path])
				continue
			if image.get_format() != Image.FORMAT_RGBA8:
				image.convert(Image.FORMAT_RGBA8)
			var leaf := Leaf.new()
			leaf.character = character
			leaf.zoom = zoom
			var bounds := (model.characters[character] as FlashSwfModel.Character).bounds
			leaf.offset = bounds.position * zoom
			var used := image.get_used_rect()
			if not used.has_area():
				used = Rect2i(0, 0, 1, 1)
			leaf.offset += Vector2(used.position)
			var piece := image.get_region(used)
			var hashing := HashingContext.new()
			hashing.start(HashingContext.HASH_MD5)
			hashing.update(piece.get_data())
			var fingerprint := "%s@%dx%d" % [hashing.finish().hex_encode(), piece.get_width(), piece.get_height()]
			leaves[character] = leaf
			if fingerprints.has(fingerprint):
				duplicates[character] = fingerprints[fingerprint]
				continue
			fingerprints[fingerprint] = pending.size()
			pending.append(leaf)
			images.append(piece)
	return _pack(images, pending, duplicates)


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


func _pack(images: Array[Image], pending: Array[Leaf], duplicates: Dictionary[int, int]) -> bool:
	var sizes: Array[Vector2i] = []
	for image: Image in images:
		sizes.append(image.get_size())
	var packer := SpriteSheetPacker.new()
	packer.max_size = MAX_PAGE_SIZE
	if not packer.pack(sizes):
		messages.append("Una forma no cabe en una hoja de %d px." % MAX_PAGE_SIZE)
		return false
	var pages: Array[Image] = []
	for page_size: Vector2i in packer.page_sizes:
		pages.append(Image.create_empty(page_size.x, page_size.y, false, Image.FORMAT_RGBA8))
	for i: int in images.size():
		pages[packer.pages[i]].blit_rect(images[i], Rect2i(Vector2i.ZERO, images[i].get_size()), packer.positions[i])
		pending[i].page = packer.pages[i]
		pending[i].region = Rect2(packer.positions[i], images[i].get_size())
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
	# Las formas repetidas usan la imagen de la primera.
	for character: int in duplicates:
		var source := pending[duplicates[character]]
		var leaf := leaves[character]
		leaf.page = source.page
		leaf.region = source.region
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
