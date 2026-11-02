class_name AlienViewBuilder
extends RefCounted
## Convierte los fotogramas renderizados de un alien en hojas de sprites, SpriteFrames y su
## AlienViewData (hito 4, D-018, D-041).
##
## - Cada fotograma se recorta a su zona visible y se coloca en una hoja por animación. Su
##   AtlasTexture guarda el margen hasta el lienzo completo, así todos los fotogramas comparten
##   origen y se dibujan con el mismo desplazamiento.
## - Los fotogramas repetidos (también entre animaciones) se guardan una sola vez.
## - Los fotogramas salen del render sin logo del Omnitrix (con los pocos píxeles en los que algún
##   reloj cubre menos tomados de ese reloj, ver [method lower_base_coverage]). Para cada reloj se
##   compara cada fotograma con el de su render y, en la zona que cambia (el logo), se calculan las
##   tres capas que AlienView dibuja encima para añadirlo (ver [method logo_layer_images] y
##   AlienViewData).

## Velocidad de las animaciones del original (fotogramas por segundo).
const FRAME_RATE: float = AlienViewData.FRAME_RATE
## Tamaño mínimo de bloque al buscar diferencias entre dos fotogramas.
const DIFF_BLOCK: int = 16
## Diferencia de opacidad a partir de la cual se avisa de un píxel del logo que las capas no pueden
## reproducir (con el logo, el fotograma cubriría menos que sin él: no debería ocurrir).
const ALPHA_LOSS_WARNING: int = 64
## Importación de las hojas (se escribe solo si el PNG aún no tiene .import). Los fotogramas van
## comprimidos para la tarjeta gráfica (BPTC en equipos, ASTC en móviles: 1 byte por píxel, sin
## diferencias visibles). Las capas del logo, pequeñas, sin pérdida: se dibujan encima del
## fotograma y deben coincidir con él.
const IMPORT_VRAM: String = "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\nmipmaps/generate=false\n"
const IMPORT_LOSSLESS: String = "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=false\n"

## Id del alien (Pyronite) y prefijo de sus archivos (pyronite).
var alien_id: StringName = &""
var file_prefix: String = ""
var source: AlienViewSource = null
## Carpeta de salida dentro del proyecto (res://assets/sprites/aliens/pyronite).
var output_dir: String = ""
## Fotogramas renderizados sin el logo del Omnitrix: carpeta con 1.png, 2.png…
var base_dir: String = ""
## Fotogramas renderizados con el logo de cada reloj: id del reloj → carpeta.
var frame_dirs: Dictionary[StringName, String] = {}
## Origen de AlienView dentro del lienzo, en píxeles.
var origin: Vector2 = Vector2.ZERO
## Lado máximo de las hojas.
var max_sheet_size: int = 4096
## Mensajes para el registro.
var messages: PackedStringArray = []
## Archivos escritos.
var written_files: PackedStringArray = []

## Píxeles en los que el fotograma con logo cubre bastante menos que sin él: las capas no pueden
## quitar opacidad, así que ahí el resultado no sería exacto (no debería ocurrir).
var _alpha_loss_pixels: int = 0
## Fotogramas únicos ya guardados: huella → AtlasTexture (para reutilizarlos).
var _unique_frames: Dictionary[String, AtlasTexture] = {}
## Tamaño del lienzo (igual en todos los fotogramas).
var _canvas: Vector2i = Vector2i.ZERO


## Un recorte pendiente de colocar en una hoja.
class Piece:
	extends RefCounted
	var image: Image = null
	## Rectángulo del recorte dentro del lienzo.
	var rect: Rect2i = Rect2i()
	## Huella para detectar recortes repetidos.
	var fingerprint: String = ""
	## Textura creada al colocarlo (o la del recorte igual ya guardado).
	var texture: AtlasTexture = null


## Crea todos los recursos. Devuelve el AlienViewData guardado, o null si algo falla.
func build() -> AlienViewData:
	if source == null or base_dir.is_empty():
		messages.append("Faltan los fotogramas sin logo.")
		return null
	DirAccess.make_dir_recursive_absolute(output_dir)
	var base_frames := SpriteFrames.new()
	base_frames.remove_animation(&"default")
	var watches: Array[StringName] = []
	for watch_id: StringName in frame_dirs:
		watches.append(watch_id)
	# Capas del logo por reloj: reloj → animación → lista por fotograma de [normal, suma, resta]
	# (null en las capas vacías).
	var logo_pieces: Dictionary[StringName, Dictionary] = {}
	for watch_id: StringName in watches:
		logo_pieces[watch_id] = {}
	for state: AlienViewSource.State in source.get_unique_states():
		var pieces: Array[Piece] = []
		var watch_pieces: Dictionary[StringName, Array] = {}
		for watch_id: StringName in watches:
			watch_pieces[watch_id] = []
		for i: int in state.frame_count:
			var frame_number := state.timeline_start + i
			var base := _load_image(base_dir, frame_number)
			if base == null:
				return null
			_canvas = base.get_size()
			var others: Array[Image] = []
			for watch_id: StringName in watches:
				var other := _load_image(frame_dirs[watch_id], frame_number)
				if other == null:
					return null
				others.append(other)
			lower_base_coverage(base, others)
			pieces.append(_make_piece(base, base.get_used_rect()))
			for w: int in watches.size():
				var other := others[w]
				var area := base.get_used_rect().merge(other.get_used_rect())
				var changed := _diff_rect(base, other, area)
				watch_pieces[watches[w]].append(_make_logo_layers(base, other, changed))
		_place_pieces(pieces, "%s_%s" % [file_prefix, state.label], state.label, true)
		base_frames.add_animation(state.label)
		base_frames.set_animation_speed(state.label, FRAME_RATE)
		base_frames.set_animation_loop(state.label, state.loops)
		for piece: Piece in pieces:
			base_frames.add_frame(state.label, piece.texture if piece != null else null)
		for watch_id: StringName in watches:
			logo_pieces[watch_id][state.label] = watch_pieces[watch_id]
	if _alpha_loss_pixels > 0:
		messages.append("Aviso: en %d píxeles el fotograma con logo cubre menos que sin él; ahí el resultado no es exacto." % _alpha_loss_pixels)
	var frames_path := output_dir.path_join("%s_frames.tres" % file_prefix)
	if not _save(base_frames, frames_path):
		return null
	# Recortes del logo: una hoja (o varias) por reloj.
	var watch_logo_paths: Dictionary[StringName, String] = {}
	for watch_id: StringName in watches:
		var logo_path := _build_logo_frames(watch_id, logo_pieces[watch_id])
		if logo_path.is_empty():
			return null
		watch_logo_paths[watch_id] = logo_path
	return _save_view(frames_path, watch_logo_paths)


## Rectángulo que contiene todos los píxeles distintos entre [param a] y [param b] dentro de
## [param area], o un rectángulo vacío si son iguales. Compara por bloques y solo baja a los que
## cambian.
static func diff_rect(a: Image, b: Image, area: Rect2i, block: int = DIFF_BLOCK) -> Rect2i:
	if not area.has_area():
		return Rect2i()
	if a.get_region(area).get_data() == b.get_region(area).get_data():
		return Rect2i()
	if area.size.x <= block and area.size.y <= block:
		return area
	var first := area
	var second := area
	if area.size.x >= area.size.y:
		first.size.x = area.size.x >> 1
		second.position.x = area.position.x + first.size.x
		second.size.x = area.size.x - first.size.x
	else:
		first.size.y = area.size.y >> 1
		second.position.y = area.position.y + first.size.y
		second.size.y = area.size.y - first.size.y
	var result := diff_rect(a, b, first, block)
	var other := diff_rect(a, b, second, block)
	if not result.has_area():
		return other
	if not other.has_area():
		return result
	return result.merge(other)


## Capas que, dibujadas encima de [param a] en [param rect], lo convierten en [param b]. Devuelve
## [normal, suma, resta] del tamaño de [param rect], con null en las capas que no hacen nada. Los
## colores se comparan premultiplicados por su opacidad, que es como se mezclan en pantalla:
## - Donde [param b] cubre más que [param a], capa normal: la opacidad que falta y el color que,
##   mezclado sobre [param a], da [param b]. Si ese color se sale de rango (pasa en píxeles casi
##   opacos, donde la opacidad apenas puede subir y no indica bien cuánto cubre el logo), el resto
##   va a las capas de suma y resta.
## - Donde cubre igual o menos, la diferencia de color: lo que sube va a la capa de suma y lo que
##   baja a la de resta (con opacidad completa en toda la zona, para que el filtrado no deje
##   bordes). Es exacto cuando la opacidad no cambia, que es lo habitual (el logo sobre el cuerpo o
##   dentro de una estela semitransparente).
## La suma y la resta no dependen del fondo: el resultado es exacto sobre cualquier fondo.
static func logo_layer_images(a: Image, b: Image, rect: Rect2i) -> Array[Image]:
	var result: Array[Image] = [null, null, null]
	if not rect.has_area():
		return result
	var pixels_a := a.get_region(rect).get_data()
	var pixels_b := b.get_region(rect).get_data()
	var over := PackedByteArray()
	over.resize(pixels_a.size())
	var opaque := Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	opaque.fill(Color(0.0, 0.0, 0.0, 1.0))
	var add := opaque.get_data()
	var subtract := add.duplicate()
	var used: Array[bool] = [false, false, false]
	for i: int in range(0, pixels_a.size(), 4):
		if pixels_a[i] == pixels_b[i] and pixels_a[i + 1] == pixels_b[i + 1] and pixels_a[i + 2] == pixels_b[i + 2] and pixels_a[i + 3] == pixels_b[i + 3]:
			continue
		var alpha_a := pixels_a[i + 3]
		var alpha_b := pixels_b[i + 3]
		var cover := 0.0
		if alpha_b > alpha_a:
			# Opacidad tal como queda guardada en la capa (8 bits).
			var cover_level := clampi(roundi(float(alpha_b - alpha_a) / float(255 - alpha_a) * 255.0), 1, 255)
			cover = cover_level / 255.0
			over[i + 3] = cover_level
			used[0] = true
		for channel: int in 3:
			var premultiplied_a := pixels_a[i + channel] * alpha_a / 255.0
			var premultiplied_b := pixels_b[i + channel] * alpha_b / 255.0
			var shown := premultiplied_a
			if cover > 0.0:
				var color := clampi(roundi((premultiplied_b - premultiplied_a * (1.0 - cover)) / cover), 0, 255)
				over[i + channel] = color
				shown = color * cover + premultiplied_a * (1.0 - cover)
			var delta := roundi(premultiplied_b - shown)
			if delta > 0:
				add[i + channel] = delta
				used[1] = true
			elif delta < 0:
				subtract[i + channel] = -delta
				used[2] = true
	var layers: Array[PackedByteArray] = [over, add, subtract]
	for layer: int in 3:
		if used[layer]:
			result[layer] = Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8, layers[layer])
	return result


## Las capas del logo solo pueden añadir cobertura. Donde algún reloj de [param others] cubre menos
## que [param base] (unos pocos píxeles del borde del logo en Insectoid y Pyronite, por cómo los
## dibuja JPEXS), [param base] toma el píxel del reloj que menos cubre; así todos los relojes se
## reconstruyen exactamente encima. Devuelve cuántos píxeles cambió.
static func lower_base_coverage(base: Image, others: Array[Image]) -> int:
	var lowered := 0
	for other: Image in others:
		# Fuera de la zona usada de [param base] su opacidad es 0: ahí nada cubre menos.
		var rect := diff_rect(base, other, base.get_used_rect())
		if not rect.has_area():
			continue
		var pixels_base := base.get_region(rect).get_data()
		var pixels_other := other.get_region(rect).get_data()
		var changed := false
		for i: int in range(0, pixels_base.size(), 4):
			if pixels_other[i + 3] < pixels_base[i + 3]:
				for channel: int in 4:
					pixels_base[i + channel] = pixels_other[i + channel]
				lowered += 1
				changed = true
		if changed:
			var region := Image.create_from_data(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8, pixels_base)
			base.blit_rect(region, Rect2i(Vector2i.ZERO, rect.size), rect.position)
	return lowered


## Píxeles de [param rect] en los que [param b] cubre al menos [param threshold] menos que
## [param a] (las capas del logo no pueden reproducirlos exactamente).
static func count_alpha_loss(a: Image, b: Image, rect: Rect2i, threshold: int = ALPHA_LOSS_WARNING) -> int:
	if not rect.has_area():
		return 0
	var pixels_a := a.get_region(rect).get_data()
	var pixels_b := b.get_region(rect).get_data()
	var count := 0
	for i: int in range(3, pixels_a.size(), 4):
		if pixels_a[i] - pixels_b[i] >= threshold:
			count += 1
	return count


func _diff_rect(a: Image, b: Image, area: Rect2i) -> Rect2i:
	return diff_rect(a, b, area)


## Recortes de las tres capas del logo de un fotograma ([normal, suma, resta], null si no hay), o
## null si el fotograma no cambia.
func _make_logo_layers(base: Image, other: Image, rect: Rect2i) -> Variant:
	if not rect.has_area():
		return null
	var images := logo_layer_images(base, other, rect)
	_alpha_loss_pixels += count_alpha_loss(base, other, rect)
	var pieces: Array = [null, null, null]
	var any := false
	for layer: int in 3:
		var image := images[layer]
		if image != null:
			pieces[layer] = _make_piece(image, image.get_used_rect(), rect.position)
			any = any or pieces[layer] != null
	if not any:
		return null
	return pieces


## Recorte de [param image] en [param used]; [param offset] es la posición de la imagen dentro
## del lienzo.
func _make_piece(image: Image, used: Rect2i, offset: Vector2i = Vector2i.ZERO) -> Piece:
	if not used.has_area():
		return null
	var piece := Piece.new()
	piece.image = image.get_region(used)
	piece.rect = Rect2i(used.position + offset, used.size)
	var hashing := HashingContext.new()
	hashing.start(HashingContext.HASH_MD5)
	hashing.update(piece.image.get_data())
	piece.fingerprint = "%s@%d,%d,%d,%d" % [hashing.finish().hex_encode(), piece.rect.position.x, piece.rect.position.y, piece.rect.size.x, piece.rect.size.y]
	return piece


## Coloca los recortes nuevos en hojas, las guarda y crea su AtlasTexture. Los repetidos usan la
## textura del primero.
func _place_pieces(pieces: Array, sheet_name: String, id_prefix: String, vram_compressed: bool) -> void:
	var new_pieces: Array[Piece] = []
	var sizes: Array[Vector2i] = []
	var pending: Dictionary[String, Piece] = {}
	for item: Variant in pieces:
		var piece := item as Piece
		if piece == null:
			continue
		if _unique_frames.has(piece.fingerprint):
			piece.texture = _unique_frames[piece.fingerprint]
		elif pending.has(piece.fingerprint):
			continue
		else:
			pending[piece.fingerprint] = piece
			new_pieces.append(piece)
			sizes.append(piece.image.get_size())
	if new_pieces.is_empty():
		_resolve_pending(pieces)
		return
	var packer := SpriteSheetPacker.new()
	packer.max_size = max_sheet_size
	if not packer.pack(sizes):
		messages.append("Un fotograma no cabe en una hoja de %d px (%s)." % [max_sheet_size, sheet_name])
		return
	var sheets: Array[Image] = []
	for page_size: Vector2i in packer.page_sizes:
		sheets.append(Image.create_empty(page_size.x, page_size.y, false, Image.FORMAT_RGBA8))
	for i: int in new_pieces.size():
		var piece := new_pieces[i]
		sheets[packer.pages[i]].blit_rect(piece.image, Rect2i(Vector2i.ZERO, piece.image.get_size()), packer.positions[i])
	var textures: Array[CompressedTexture2D] = []
	for page: int in sheets.size():
		var sheet_path := output_dir.path_join("%s_%d.png" % [sheet_name, page])
		var error := sheets[page].save_png(sheet_path)
		if error != OK:
			messages.append("No se pudo guardar %s (error %d)." % [sheet_path, error])
		written_files.append(sheet_path)
		_write_import_settings(sheet_path, IMPORT_VRAM if vram_compressed else IMPORT_LOSSLESS)
		# Referencia a la hoja sin cargarla: Godot la importará al abrir el proyecto.
		var texture := CompressedTexture2D.new()
		texture.take_over_path(sheet_path)
		textures.append(texture)
	for i: int in new_pieces.size():
		var piece := new_pieces[i]
		var atlas := AtlasTexture.new()
		atlas.atlas = textures[packer.pages[i]]
		atlas.region = Rect2(packer.positions[i], piece.image.get_size())
		atlas.margin = Rect2(piece.rect.position, _canvas - piece.rect.size)
		atlas.filter_clip = true
		atlas.resource_scene_unique_id = "%s_%d" % [id_prefix, _unique_frames.size()]
		piece.texture = atlas
		_unique_frames[piece.fingerprint] = atlas
		piece.image = null
	_resolve_pending(pieces)


func _resolve_pending(pieces: Array) -> void:
	for item: Variant in pieces:
		var piece := item as Piece
		if piece != null and piece.texture == null:
			piece.texture = _unique_frames.get(piece.fingerprint) as AtlasTexture


## Crea y guarda los SpriteFrames con las capas del logo de un reloj. Devuelve su ruta, o "".
func _build_logo_frames(watch_id: StringName, pieces_by_animation: Dictionary) -> String:
	var all_pieces: Array = []
	for animation: Variant in pieces_by_animation:
		for frame_layers: Variant in pieces_by_animation[animation]:
			if frame_layers != null:
				all_pieces.append_array(frame_layers as Array)
	_place_pieces(all_pieces, "%s_logo_%s" % [file_prefix, str(watch_id).to_lower()], "logo_%s" % str(watch_id).to_lower(), false)
	var logo_frames := SpriteFrames.new()
	logo_frames.remove_animation(&"default")
	for state: AlienViewSource.State in source.get_unique_states():
		var frames: Array = pieces_by_animation.get(state.label, [])
		for layer: int in AlienViewData.LOGO_LAYER_SUFFIXES.size():
			var animation_name := AlienViewData.logo_animation(state.label, layer)
			logo_frames.add_animation(animation_name)
			logo_frames.set_animation_speed(animation_name, FRAME_RATE)
			logo_frames.set_animation_loop(animation_name, state.loops)
			for frame_layers: Variant in frames:
				var piece: Piece = (frame_layers as Array)[layer] as Piece if frame_layers != null else null
				logo_frames.add_frame(animation_name, piece.texture if piece != null else null)
	var path := output_dir.path_join("%s_logo_%s.tres" % [file_prefix, str(watch_id).to_lower()])
	if not _save(logo_frames, path):
		return ""
	return path


func _save_view(frames_path: String, watch_logo_paths: Dictionary[StringName, String]) -> AlienViewData:
	var view := AlienViewData.new()
	view.frames_path = frames_path
	view.watch_logo_paths = watch_logo_paths
	view.origin = origin
	var labels: Dictionary[StringName, StringName] = {}
	var animations: Array[AlienAnimationData] = []
	for state: AlienViewSource.State in source.states:
		labels[state.label] = state.alias_of if state.alias_of != &"" else state.label
		if state.alias_of != &"":
			continue
		var animation := AlienAnimationData.new()
		animation.name = state.label
		animation.frame_count = state.frame_count
		animation.loops = state.loops
		animation.impact_frames = state.impact_frames
		animation.end_frame = state.end_frame
		animation.end_event = state.end_event
		animation.resource_scene_unique_id = "animation_%s" % state.label
		animations.append(animation)
	view.labels = labels
	view.animations = animations
	var view_path := output_dir.path_join("%s_view.tres" % file_prefix)
	(AlienViewData as Script).set_id_for_path(view_path, "schema_alien_view_data")
	(AlienAnimationData as Script).set_id_for_path(view_path, "schema_alien_animation_data")
	if not _save(view, view_path):
		return null
	return view


## Escribe el .import de una hoja nueva. Si ya existe se respeta (Godot reimporta con él).
func _write_import_settings(sheet_path: String, settings: String) -> void:
	var import_path := sheet_path + ".import"
	if FileAccess.file_exists(import_path):
		return
	var file := FileAccess.open(import_path, FileAccess.WRITE)
	if file == null:
		messages.append("No se pudo escribir %s." % import_path)
		return
	file.store_string(settings)
	file.close()
	written_files.append(import_path)


## Guarda un recurso y le asigna su ruta, para que otros lo referencien como archivo externo.
func _save(resource: Resource, path: String) -> bool:
	resource.take_over_path(path)
	# Ids fijos para las hojas dentro del archivo: el resultado no cambia al repetir.
	if resource is SpriteFrames:
		var frames := resource as SpriteFrames
		for animation: StringName in frames.get_animation_names():
			for i: int in frames.get_frame_count(animation):
				var atlas := frames.get_frame_texture(animation, i) as AtlasTexture
				if atlas != null and atlas.atlas != null:
					atlas.atlas.set_id_for_path(path, atlas.atlas.resource_path.get_file().get_basename())
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		messages.append("No se pudo guardar %s (error %d)." % [path, error])
		return false
	written_files.append(path)
	return true


func _load_image(directory: String, frame_number: int) -> Image:
	var path := directory.path_join("%d.png" % frame_number)
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		messages.append("No se pudo leer el fotograma %s." % path)
		return null
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	return image
