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

var swf_path: String = ""
## Carpeta de trabajo de esta SWF (C:\GC_Remake\extraccion\assets\flash\<swf>).
var work_dir: String = ""
## Carpeta de las escenas y hojas (res://assets/sprites/…).
var output_dir: String = ""
## Clases que se convierten (BackgroundAsset…).
var roots: PackedStringArray = []
var jpexs: Jpexs = null
var force: bool = false
## Escena de cada clase pedida.
var root_scenes: Dictionary[String, String] = {}
var messages: PackedStringArray = []
var warnings: PackedStringArray = []
var written_files: PackedStringArray = []

var _model: FlashSwfModel = null
var _results: Dictionary[int, FlashTimelineCompiler.Result] = {}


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
	var zooms := _compute_zooms(root_ids, sprite_ids)
	var atlas := FlashLeafAtlas.new()
	atlas.model = _model
	atlas.jpexs = jpexs
	atlas.swf_path = swf_path
	atlas.work_dir = work_dir
	atlas.output_dir = output_dir
	atlas.file_prefix = swf_name
	atlas.force = force
	atlas.zooms = zooms
	var atlas_ok := atlas.build()
	messages.append_array(atlas.messages)
	written_files.append_array(atlas.written_files)
	if not atlas_ok:
		return false
	return _save_scenes(root_ids, sprite_ids, atlas)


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
		var result := compiler.compile(sprite_id, commands)
		for warning: String in result.warnings:
			warnings.append(warning)
		_results[sprite_id] = result


## Escala de render de cada forma: 2 (una unidad del escenario por píxel) o más si algún clip la
## amplía, hasta [constant MAX_ZOOM] y sin pasar de 4096 px.
func _compute_zooms(root_ids: PackedInt32Array, sprite_ids: PackedInt32Array) -> Dictionary[int, float]:
	var order := _topological_order(root_ids)
	var max_scale: Dictionary[int, float] = {}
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
		if kind != FlashSwfModel.Kind.SHAPE:
			if kind in [FlashSwfModel.Kind.MORPH, FlashSwfModel.Kind.STATIC_TEXT]:
				warnings.append("El personaje %d (%s) aún no se puede renderizar." % [character, _model.characters[character].type])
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
		zooms[character] = clampf(zoom, 0.25, MAX_ZOOM)
	return zooms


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


func _save_scenes(root_ids: PackedInt32Array, sprite_ids: PackedInt32Array, atlas: FlashLeafAtlas) -> bool:
	# Clips con escena propia: las clases pedidas y los que aparecen en más de un hueco.
	var uses: Dictionary[int, int] = {}
	for sprite_id: int in sprite_ids:
		for slot: FlashTimelineCompiler.Slot in _results[sprite_id].slots:
			if _model.get_kind(slot.character) == FlashSwfModel.Kind.SPRITE:
				uses[slot.character] = uses.get(slot.character, 0) + 1
	var own_scene: Dictionary[int, String] = {}
	for sprite_id: int in sprite_ids:
		if root_ids.has(sprite_id) or uses.get(sprite_id, 0) > 1:
			own_scene[sprite_id] = output_dir.path_join(_scene_file_name(sprite_id))
	var builder := FlashSceneBuilder.new()
	builder.results = _results
	builder.atlas = atlas
	builder.model = _model
	builder.fonts = FontCatalog.load_default()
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
	messages.append_array(builder.messages)
	written_files.append_array(builder.written_files)
	for root: String in roots:
		var root_id := _model.find_class(root)
		if own_scene.has(root_id):
			root_scenes[root] = own_scene[root_id]
	messages.append("%s: %d clips, %d escenas, %d formas en %d hojas." % [swf_path.get_file(), sprite_ids.size(), own_scene.size(), atlas.leaves.size(), atlas.page_textures.size()])
	return ok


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
