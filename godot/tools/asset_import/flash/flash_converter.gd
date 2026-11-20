class_name FlashConverter
extends RefCounted
## Convierte clips de una SWF del original en escenas de Godot (hito 5, D-044, D-046).
##
## Pasos:
## 1. JPEXS exporta la SWF a XML y su código (en la carpeta de trabajo; se reutilizan).
## 2. Se leen los clips que alcanzan las clases pedidas ([member roots]) y sus scripts de fotograma.
## 3. Se compila la línea de tiempo de cada clip ([FlashTimelineCompiler]).
## 4. Se renderizan las formas a la escala que necesitan y se colocan en hojas ([FlashLeafAtlas]).
## 5. Se guardan las escenas ([FlashSceneBuilder]): una por clase pedida y por clip que se use en
##    varios sitios; el resto va dentro de la escena que lo contiene.
##
## Repetirla con la misma SWF da los mismos archivos.

## Escala máxima de render de las formas.
const MAX_ZOOM: float = 4.0
## Ampliación a partir de la cual un rectángulo de un solo color se dibuja con su rectángulo
## exacto en vez de con su imagen ([member FlashLeafAtlas.Leaf.is_solid_rectangle]): con más, el
## borde suavizado de la imagen ocupa varios píxeles de pantalla. Es el caso del fundido a negro de
## las transiciones, una forma de 69 × 3 px ampliada hasta tapar el escenario.
const EXACT_RECTANGLE_MIN_SCALE: float = 6.0
## Píxeles que pueden ocupar todos los pasos de un morph. Los morphs grandes suelen ser degradados
## y sombras que no pierden nada a menos escala; sin este límite, uno de 30 pasos llenaría hojas
## enteras.
const MORPH_PIXEL_BUDGET: float = 2048.0 * 2048.0
## Escala mínima de render de un morph.
const MIN_MORPH_ZOOM: float = 0.5
## Clase del original cuyos clips ponen al crearse el texto del juego en sus textos (por la clave
## que es el nombre de cada texto; ver [member FlashText.text_key]).
const DYNAMIC_TEXT_CONTAINER: String = "ContenedorTextosDinamicos"
## Clase del original cuyos clips se quedan al crearse en el fotograma de su idioma (ver
## [member language_frame]).
const LANGUAGE_FRAME_CLASS: String = "MovieClipConFramePorIdioma"

var swf_path: String = ""
## Carpeta de trabajo de esta SWF (C:\GC_Remake\extraccion\assets\flash\<swf>).
var work_dir: String = ""
## Carpeta de las escenas y hojas (res://assets/sprites/…).
var output_dir: String = ""
## Clases que se convierten (BackgroundAsset…).
var roots: PackedStringArray = []
## Clips que eligen su arte por fotograma según el contenido (D-047): clase → papel. Cada fotograma
## con etiqueta se guarda como una pieza (art/<papel>/<etiqueta>.tscn) y, en los clips que lo
## contienen, el clip queda como un contenedor vacío donde el juego pone la pieza (FlashArt).
var selectors: Dictionary[String, String] = {}
## Piezas creadas: papel → (etiqueta → escena). Las etiquetas de fotogramas vacíos no están.
var art_pieces: Dictionary[String, Dictionary] = {}
## Clases del original con comportamiento propio (hito 6, D-051): clase → script que la porta
## (RollOutBtn → res://core/flash/flash_rollout_button.gd). Los clips de esa clase, o de una que
## hereda de ella, llevan ese script (que extiende [FlashClip]) en vez de FlashClip: es lo que hacía
## Flash al enlazar un símbolo de la biblioteca con una clase.
var class_scripts: Dictionary[String, String] = {}
## Etiqueta del fotograma en que se quedan al crearse los clips de la clase
## [constant LANGUAGE_FRAME_CLASS] (en el original, el texto frame_label_default: «esp»). Vacía =
## no se tocan.
var language_frame: String = ""
var jpexs: Jpexs = null
var force: bool = false
## Escena de cada clase pedida.
var root_scenes: Dictionary[String, String] = {}
var messages: PackedStringArray = []
var warnings: PackedStringArray = []
var written_files: PackedStringArray = []

var _model: FlashSwfModel = null
var _results: Dictionary[int, FlashTimelineCompiler.Result] = {}
## Clips de la clase [constant DYNAMIC_TEXT_CONTAINER].
var _text_containers: PackedInt32Array = []
## Script de los clips con comportamiento propio (id del clip → ruta del script).
var _clip_scripts: Dictionary[int, String] = {}
## Mayor ampliación con la que se ve cada forma o clip (la de sus clips padres por la suya).
var _max_scale: Dictionary[int, float] = {}


func run() -> bool:
	var swf_name := swf_path.get_file().get_basename()
	DirAccess.make_dir_recursive_absolute(work_dir)
	var xml_path := work_dir.path_join(swf_name + ".xml")
	if force or not FileAccess.file_exists(xml_path):
		if not jpexs.swf_to_xml(swf_path, xml_path):
			messages.append("JPEXS no pudo convertir %s a XML: %s" % [swf_path, jpexs.last_output.right(400)])
			return false
	var scripts_dir := work_dir.path_join("codigo")
	if force or not DirAccess.dir_exists_absolute(scripts_dir.path_join("scripts")):
		if not jpexs.export_items("script", "as", swf_path, scripts_dir):
			messages.append("JPEXS no pudo exportar el código de %s." % swf_path)
			return false
	_model = FlashSwfModel.load_file(xml_path)
	if _model == null:
		messages.append("No se pudo leer %s." % xml_path)
		return false
	var root_ids: PackedInt32Array = []
	for root: String in roots:
		var root_id := _model.find_class(root)
		if root_id < 0:
			messages.append("%s no tiene la clase %s." % [swf_name, root])
			return false
		root_ids.append(root_id)
	var sprite_ids := _model.reachable_sprites(root_ids)
	_compile(sprite_ids, scripts_dir.path_join("scripts"))
	var selector_roles: Dictionary[int, String] = {}
	for selector_class: String in selectors:
		var selector_id := _model.find_class(selector_class)
		if selector_id < 0 or not _results.has(selector_id):
			messages.append("%s no tiene el clip %s (o no lo usan las clases pedidas)." % [swf_name, selector_class])
			return false
		selector_roles[selector_id] = selectors[selector_class]
	var variants := _morph_ratios()
	var zooms := _compute_zooms(root_ids, sprite_ids, variants)
	var atlas := FlashLeafAtlas.new()
	atlas.model = _model
	atlas.jpexs = jpexs
	atlas.swf_path = swf_path
	atlas.xml_path = xml_path
	atlas.work_dir = work_dir
	atlas.variants = variants
	atlas.output_dir = output_dir
	atlas.file_prefix = swf_name
	atlas.force = force
	atlas.zooms = zooms
	for character: int in zooms:
		if _max_scale.get(character, 0.0) >= EXACT_RECTANGLE_MIN_SCALE and _model.get_kind(character) == FlashSwfModel.Kind.SHAPE:
			atlas.magnified[character] = true
	var atlas_ok := atlas.build()
	messages.append_array(atlas.messages)
	written_files.append_array(atlas.written_files)
	if not atlas_ok:
		return false
	return _save_scenes(root_ids, sprite_ids, atlas, selector_roles)


func _compile(sprite_ids: PackedInt32Array, scripts_dir: String) -> void:
	var compiler := FlashTimelineCompiler.new(_model)
	for sprite_id: int in sprite_ids:
		var commands: Dictionary[int, PackedStringArray] = {}
		var class_name_text: String = _model.class_names.get(sprite_id, "")
		if not class_name_text.is_empty():
			var scripts := FrameScripts.load_class(scripts_dir, class_name_text)
			commands = scripts.get_commands()
			for statement: String in scripts.get_unknown():
				warnings.append("%s, fotograma %s (instrucción no traducida)" % [class_name_text, statement])
			if FrameScripts.class_extends(scripts_dir, class_name_text, DYNAMIC_TEXT_CONTAINER):
				_text_containers.append(sprite_id)
			var simple_name := class_name_text.get_slice(".", class_name_text.get_slice_count(".") - 1)
			for base: String in class_scripts:
				if simple_name == base or FrameScripts.class_extends(scripts_dir, class_name_text, base):
					_clip_scripts[sprite_id] = class_scripts[base]
			if _stops_at_language_frame(sprite_id, scripts_dir, class_name_text):
				# El constructor de la clase va al fotograma del idioma antes de cualquier script.
				var first: PackedStringArray = ["goto_and_stop:" + language_frame]
				first.append_array(commands.get(0, PackedStringArray()))
				commands[0] = first
		var result := compiler.compile(sprite_id, commands)
		for warning: String in result.warnings:
			warnings.append(warning)
		_results[sprite_id] = result


## true si el clip es de la clase [constant LANGUAGE_FRAME_CLASS] y tiene el fotograma del idioma.
func _stops_at_language_frame(sprite_id: int, scripts_dir: String, class_name_text: String) -> bool:
	if language_frame.is_empty() or not FrameScripts.class_extends(scripts_dir, class_name_text, LANGUAGE_FRAME_CLASS):
		return false
	var sprite := _model.sprites.get(sprite_id) as FlashSwfModel.Sprite
	if sprite == null or not sprite.labels.has(language_frame):
		warnings.append("%s no tiene el fotograma del idioma «%s»." % [class_name_text, language_frame])
		return false
	return true


## Escala de render de cada forma: 2 (una unidad del escenario por píxel) o más si algún clip la
## amplía, hasta [constant MAX_ZOOM] y sin pasar de 4096 px. Los morphs bajan la escala si sus
## pasos no caben en [constant MORPH_PIXEL_BUDGET].
func _compute_zooms(root_ids: PackedInt32Array, _sprite_ids: PackedInt32Array, variants: Dictionary[int, PackedInt32Array]) -> Dictionary[int, float]:
	var order := _topological_order(root_ids)
	var max_scale := _max_scale
	max_scale.clear()
	for root: int in root_ids:
		max_scale[root] = 1.0
	for sprite_id: int in order:
		var result := _results[sprite_id]
		var own: float = max_scale.get(sprite_id, 1.0)
		for slot: FlashTimelineCompiler.Slot in result.slots:
			var largest := 0.0
			for key: FlashTimelineCompiler.KeyState in slot.keys:
				if key.instance != 0:
					largest = maxf(largest, maxf(key.transform.x.length(), key.transform.y.length()))
			max_scale[slot.character] = maxf(max_scale.get(slot.character, 0.0), own * largest)
	var zooms: Dictionary[int, float] = {}
	for character: int in max_scale:
		var kind := _model.get_kind(character)
		if kind not in [FlashSwfModel.Kind.SHAPE, FlashSwfModel.Kind.MORPH, FlashSwfModel.Kind.STATIC_TEXT]:
			continue
		var scale := max_scale[character]
		var zoom := 2.0
		if scale > 1.6:
			zoom = 4.0
		elif scale > 1.15:
			zoom = 3.0
		var bounds := (_model.characters[character] as FlashSwfModel.Character).bounds
		var longest := maxf(bounds.size.x, bounds.size.y)
		if longest > 0.0:
			zoom = minf(zoom, floorf((FlashLeafAtlas.MAX_PAGE_SIZE - 8) / longest * 4.0) / 4.0)
		var steps: int = variants.get(character, PackedInt32Array()).size()
		var area := bounds.size.x * bounds.size.y * steps
		if kind == FlashSwfModel.Kind.MORPH and area > 0.0:
			var fitting := floorf(sqrt(MORPH_PIXEL_BUDGET / area) * 4.0) / 4.0
			zoom = maxf(minf(zoom, fitting), MIN_MORPH_ZOOM)
		zooms[character] = clampf(zoom, 0.25, MAX_ZOOM)
	return zooms


## Pasos (ratio) que usa cada morph, ordenados.
func _morph_ratios() -> Dictionary[int, PackedInt32Array]:
	var found: Dictionary[int, Dictionary] = {}
	for sprite_id: int in _results:
		for slot: FlashTimelineCompiler.Slot in _results[sprite_id].slots:
			if _model.get_kind(slot.character) != FlashSwfModel.Kind.MORPH:
				continue
			if not found.has(slot.character):
				found[slot.character] = {}
			for ratio: int in slot.ratios:
				found[slot.character][ratio] = true
	var result: Dictionary[int, PackedInt32Array] = {}
	var characters := found.keys()
	characters.sort()
	for character: int in characters:
		var ratios := PackedInt32Array(found[character].keys())
		ratios.sort()
		result[character] = ratios
	return result


## Clips en orden: cada uno después de todos los que lo contienen.
func _topological_order(root_ids: PackedInt32Array) -> PackedInt32Array:
	var visited: Dictionary[int, bool] = {}
	var post_order: PackedInt32Array = []
	for root: int in root_ids:
		_visit(root, visited, post_order)
	post_order.reverse()
	return post_order


func _visit(sprite_id: int, visited: Dictionary[int, bool], post_order: PackedInt32Array) -> void:
	if visited.has(sprite_id) or not _results.has(sprite_id):
		return
	visited[sprite_id] = true
	for slot: FlashTimelineCompiler.Slot in _results[sprite_id].slots:
		if _model.get_kind(slot.character) == FlashSwfModel.Kind.SPRITE:
			_visit(slot.character, visited, post_order)
	post_order.append(sprite_id)


func _save_scenes(root_ids: PackedInt32Array, sprite_ids: PackedInt32Array, atlas: FlashLeafAtlas, selector_roles: Dictionary[int, String]) -> bool:
	# Clips con escena propia: las clases pedidas y los que aparecen en más de un hueco (salvo los
	# que eligen su arte por fotograma, que se guardan en piezas).
	var uses: Dictionary[int, int] = {}
	for sprite_id: int in sprite_ids:
		for slot: FlashTimelineCompiler.Slot in _results[sprite_id].slots:
			if _model.get_kind(slot.character) != FlashSwfModel.Kind.SPRITE:
				continue
			# Las máscaras de una sola forma se convierten en esa forma (no instancian el clip).
			if FlashSceneBuilder.mask_shape_of(slot, _results, _model) != null:
				continue
			uses[slot.character] = uses.get(slot.character, 0) + 1
	var own_scene: Dictionary[int, String] = {}
	for sprite_id: int in sprite_ids:
		if selector_roles.has(sprite_id):
			continue
		if root_ids.has(sprite_id) or uses.get(sprite_id, 0) > 1:
			own_scene[sprite_id] = output_dir.path_join(_scene_file_name(sprite_id))
	var builder := FlashSceneBuilder.new()
	builder.results = _results
	builder.atlas = atlas
	builder.model = _model
	builder.fonts = FontCatalog.load_default()
	builder.selector_ids = PackedInt32Array(selector_roles.keys())
	builder.text_containers = _text_containers
	for sprite_id: int in _clip_scripts:
		var clip_script := ResourceLoader.load(_clip_scripts[sprite_id], "Script") as Script
		if clip_script == null:
			messages.append("No se pudo cargar el script %s." % _clip_scripts[sprite_id])
			return false
		builder.clip_scripts[sprite_id] = clip_script
	# De abajo arriba: una escena se guarda después de las que instancia.
	var order := _topological_order(root_ids)
	order.reverse()
	var ok := true
	for sprite_id: int in order:
		if not own_scene.has(sprite_id):
			continue
		if not builder.save_scene(sprite_id, own_scene[sprite_id], _node_name(sprite_id)):
			ok = false
			break
		builder.scene_paths[sprite_id] = own_scene[sprite_id]
	if ok:
		ok = _save_art_pieces(builder, selector_roles)
	messages.append_array(builder.messages)
	written_files.append_array(builder.written_files)
	for root: String in roots:
		var root_id := _model.find_class(root)
		if own_scene.has(root_id):
			root_scenes[root] = own_scene[root_id]
	messages.append("%s: %d clips, %d escenas, %d formas en %d hojas." % [swf_path.get_file(), sprite_ids.size(), own_scene.size(), atlas.leaves.size(), atlas.page_textures.size()])
	return ok


## Una pieza por fotograma con etiqueta de cada clip que elige su arte por fotograma (D-047).
## Las etiquetas del mismo fotograma comparten pieza, que se llama como la más larga (la más
## concreta: InsectoidAttack1 y no Insectoid); los fotogramas vacíos no tienen.
func _save_art_pieces(builder: FlashSceneBuilder, selector_roles: Dictionary[int, String]) -> bool:
	var compiler := FlashTimelineCompiler.new(_model)
	var selector_ids := selector_roles.keys()
	selector_ids.sort()
	for selector_id: int in selector_ids:
		var role := selector_roles[selector_id]
		var result := _results[selector_id]
		var labels_by_frame: Dictionary[int, PackedStringArray] = {}
		for label: StringName in result.labels:
			var frame: int = result.labels[label]
			if not labels_by_frame.has(frame):
				labels_by_frame[frame] = PackedStringArray()
			labels_by_frame[frame].append(String(label))
		var frames := labels_by_frame.keys()
		frames.sort()
		var pieces: Dictionary = {}
		for frame: int in frames:
			var labels := labels_by_frame[frame]
			labels.sort()
			var snapshot := compiler.snapshot(result, frame)
			if snapshot.slots.is_empty():
				continue
			var name_label := labels[0]
			for label: String in labels:
				if label.length() > name_label.length():
					name_label = label
			var path := output_dir.path_join("art").path_join(role).path_join(name_label.to_snake_case() + ".tscn")
			if not builder.save_result_scene(snapshot, path, FlashTimelineCompiler.sanitize_node_name(name_label)):
				return false
			for label: String in labels:
				pieces[label] = path
		art_pieces[role] = pieces
		messages.append("%s: %d piezas de «%s»." % [swf_path.get_file(), pieces.size(), role])
	return true


## Nombre del archivo de la escena de un clip: el de su clase en minúsculas con guiones bajos, o
## clip_<id>.
func _scene_file_name(sprite_id: int) -> String:
	var name_text: String = _model.class_names.get(sprite_id, "")
	if name_text.is_empty():
		return "clip_%d.tscn" % sprite_id
	return name_text.get_slice(".", name_text.get_slice_count(".") - 1).to_snake_case() + ".tscn"


func _node_name(sprite_id: int) -> String:
	var name_text: String = _model.class_names.get(sprite_id, "")
	if name_text.is_empty():
		return "Clip%d" % sprite_id
	return name_text.get_slice(".", name_text.get_slice_count(".") - 1)
