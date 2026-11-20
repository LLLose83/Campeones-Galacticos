class_name FlashSceneBuilder
extends RefCounted
## Crea las escenas de Godot de los clips convertidos (hito 5, D-046).
##
## Cada clip es un [FlashClip] con su [FlashTimelineData] y un nodo por hueco: [FlashShape] para las
## formas, [FlashText] para los textos dinámicos y un [FlashClip] para los subclips. Los subclips
## que se usan en varios sitios (o los pide el código) tienen su propia escena y se instancian; el
## resto va dentro de la escena del padre. Lo enmascarado cuelga de la máscara (Godot recorta a
## los hijos con clip_children), a través de un nodo «MaskContent» que deshace la transformación
## de la máscara.
##
## El estado inicial de los nodos es el del primer fotograma, para verlos en el editor.

## Clips compilados por id.
var results: Dictionary[int, FlashTimelineCompiler.Result] = {}
## Formas colocadas en hojas.
var atlas: FlashLeafAtlas = null
var model: FlashSwfModel = null
## Escena de cada clip que tiene la suya (id → ruta).
var scene_paths: Dictionary[int, String] = {}
## Clips que eligen su arte por fotograma (D-047): en su lugar va un contenedor vacío.
var selector_ids: PackedInt32Array = []
## Clips de la clase ContenedorTextosDinamicos: sus textos del primer fotograma empiezan con el
## texto del juego cuya clave es su nombre ([member FlashText.text_key]).
var text_containers: PackedInt32Array = []
## Script de los clips cuya clase del original tiene comportamiento propio (id del clip → script
## que extiende [FlashClip]; ver [member FlashConverter.class_scripts]).
var clip_scripts: Dictionary[int, Script] = {}
var fonts: FontCatalog = null
var messages: PackedStringArray = []
var written_files: PackedStringArray = []

var _scene_path: String = ""
var _unique_ids: Dictionary[String, int] = {}


## Construye y guarda la escena del clip [param sprite_id] en [param path]. Las escenas de los
## subclips que tienen la suya deben estar guardadas antes.
func save_scene(sprite_id: int, path: String, root_name: String) -> bool:
	var result := results.get(sprite_id) as FlashTimelineCompiler.Result
	if result == null:
		messages.append("Falta compilar el clip %d." % sprite_id)
		return false
	return save_result_scene(result, path, root_name)


## Igual con un clip ya compilado (por ejemplo, un fotograma de un clip, ver
## [method FlashTimelineCompiler.snapshot]).
func save_result_scene(result: FlashTimelineCompiler.Result, path: String, root_name: String) -> bool:
	_scene_path = path
	_unique_ids.clear()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var root := _build_clip_result(result, root_name)
	if root == null:
		return false
	_set_owner(root, root)
	var packed := PackedScene.new()
	var error := packed.pack(root)
	root.free()
	if error != OK:
		messages.append("No se pudo empaquetar %s (error %d)." % [path, error])
		return false
	_assign_external_ids(path)
	error = ResourceSaver.save(packed, path)
	if error != OK:
		messages.append("No se pudo guardar %s (error %d)." % [path, error])
		return false
	_stabilize_unique_ids(path)
	packed.take_over_path(path)
	written_files.append(path)
	return true


## Godot guarda en cada nodo un unique_id al azar; aquí se cambia por uno que solo depende de la
## escena y de la ruta del nodo, así repetir la conversión da el mismo archivo.
func _stabilize_unique_ids(path: String) -> void:
	var source := FileAccess.get_file_as_string(path)
	if source.is_empty():
		return
	var header := RegEx.create_from_string("^\\[node name=\"([^\"]*)\"(.*?) unique_id=\\d+")
	var parent_pattern := RegEx.create_from_string("parent=\"([^\"]*)\"")
	var lines := source.split("\n")
	var used: Dictionary[int, bool] = {}
	for i: int in lines.size():
		var found := header.search(lines[i])
		if found == null:
			continue
		var node_path := found.get_string(1)
		var parent := parent_pattern.search(found.get_string(2))
		if parent != null and parent.get_string(1) != ".":
			node_path = parent.get_string(1).path_join(node_path)
		elif parent != null:
			node_path = "./" + node_path
		var id := ("%s|%s" % [path.get_file(), node_path]).hash() & 0x7FFFFFFF
		while used.has(id) or id == 0:
			id = (id + 1) & 0x7FFFFFFF
		used[id] = true
		lines[i] = RegEx.create_from_string(" unique_id=\\d+").sub(lines[i], " unique_id=%d" % id)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		messages.append("No se pudo reescribir %s." % path)
		return
	file.store_string("\n".join(lines))
	file.close()


func _build_clip(sprite_id: int, node_name: String) -> FlashClip:
	var result := results.get(sprite_id) as FlashTimelineCompiler.Result
	if result == null:
		messages.append("Falta compilar el clip %d." % sprite_id)
		return null
	return _build_clip_result(result, node_name)


func _build_clip_result(result: FlashTimelineCompiler.Result, node_name: String) -> FlashClip:
	var sprite_id := result.sprite_id
	var clip := _new_clip(sprite_id)
	clip.name = node_name
	var timeline := FlashTimelineData.new()
	timeline.resource_scene_unique_id = _unique_id("timeline_%d" % sprite_id)
	timeline.frame_count = result.frame_count
	timeline.labels = result.labels
	timeline.scripts = result.scripts
	var nodes: Array[Node2D] = []
	for slot: FlashTimelineCompiler.Slot in result.slots:
		nodes.append(_build_slot(slot))
	if text_containers.has(sprite_id):
		_set_text_keys(result, nodes)
	# Jerarquía: lo enmascarado cuelga de su máscara.
	for i: int in result.slots.size():
		var slot := result.slots[i]
		var parent: Node = clip
		if slot.mask >= 0:
			parent = nodes[slot.mask].get_node(^"MaskContent")
		parent.add_child(nodes[i])
	var paths: Array[NodePath] = []
	var flags := PackedInt32Array()
	var key_start := PackedInt32Array([0])
	var key_frame := PackedInt32Array()
	var key_instance := PackedInt32Array()
	var key_transform := PackedFloat32Array()
	var key_color := PackedColorArray()
	var key_effect := PackedInt32Array()
	var key_variant := PackedInt32Array()
	for i: int in result.slots.size():
		var slot := result.slots[i]
		paths.append(_relative_path(clip, nodes[i]))
		var slot_flags := 0
		if slot.clip_depth > 0:
			slot_flags |= FlashTimelineData.SLOT_MASK
		flags.append(slot_flags)
		for key: FlashTimelineCompiler.KeyState in slot.keys:
			key_frame.append(key.frame)
			key_instance.append(key.instance)
			var t := key.transform
			key_transform.append_array([t.x.x, t.x.y, t.y.x, t.y.y, t.origin.x, t.origin.y])
			key_color.append(key.mult)
			key_color.append(key.add)
			key_effect.append(key.effect)
			key_variant.append(maxi(slot.ratios.find(key.ratio), 0))
		key_start.append(key_frame.size())
	timeline.slot_paths = paths
	timeline.slot_flags = flags
	timeline.slot_key_start = key_start
	timeline.key_frame = key_frame
	timeline.key_instance = key_instance
	timeline.key_transform = key_transform
	timeline.key_color = key_color
	timeline.key_effect = key_effect
	timeline.key_variant = key_variant
	for effect: FlashEffectData in result.effects:
		effect.resource_scene_unique_id = _unique_id("effect_%d" % sprite_id)
		for filter: FlashFilterData in effect.filters:
			filter.resource_scene_unique_id = _unique_id("filter_%d" % sprite_id)
	timeline.effects = result.effects
	clip.timeline = timeline
	# Estado del primer fotograma, para el editor.
	for i: int in result.slots.size():
		_apply_initial_state(nodes[i], result.slots[i])
	return clip


## Un FlashClip, o el nodo de la clase que porta la del clip en el original (botones…).
func _new_clip(sprite_id: int) -> FlashClip:
	var clip_script := clip_scripts.get(sprite_id) as GDScript
	if clip_script != null:
		var clip := clip_script.new() as FlashClip
		if clip != null:
			return clip
		messages.append("El script %s no extiende FlashClip." % clip_script.resource_path)
	return FlashClip.new()


func _build_slot(slot: FlashTimelineCompiler.Slot) -> Node2D:
	var kind := model.get_kind(slot.character)
	var node: Node2D = null
	var shape_character := slot.character
	var mask_shape := mask_shape_of(slot, results, model)
	if mask_shape != null:
		# Máscara hecha con un clip de una sola forma quieta: se usa la forma (Godot recorta con lo
		# que dibuja el nodo, y un clip no dibuja nada).
		shape_character = mask_shape.character
		var shape := _build_shape(mask_shape.character, mask_shape)
		shape.inner_transform = mask_shape.keys[0].transform
		node = shape
	elif selector_ids.has(slot.character):
		# Contenedor del arte que el juego elige según el contenido (D-047, FlashArt).
		var container := FlashClip.new()
		container.timeline_child = true
		node = container
	else:
		match kind:
			FlashSwfModel.Kind.SPRITE:
				if slot.clip_depth > 0:
					messages.append("La máscara %d es un clip con varias formas o animado: no recorta." % slot.character)
				if scene_paths.has(slot.character):
					var packed := ResourceLoader.load(scene_paths[slot.character], "PackedScene", ResourceLoader.CACHE_MODE_REPLACE) as PackedScene
					if packed == null:
						messages.append("No se pudo cargar %s." % scene_paths[slot.character])
						node = Node2D.new()
					else:
						node = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
				else:
					node = _build_clip(slot.character, slot.node_name)
				if node is FlashClip:
					(node as FlashClip).timeline_child = true
			FlashSwfModel.Kind.SHAPE, FlashSwfModel.Kind.MORPH, FlashSwfModel.Kind.STATIC_TEXT:
				node = _build_shape(slot.character, slot)
			FlashSwfModel.Kind.EDIT_TEXT:
				node = _build_text(slot)
			_:
				messages.append("Personaje %d (%s) no soportado; se deja vacío." % [slot.character, model.characters[slot.character].type if model.characters.has(slot.character) else "?"])
				node = Node2D.new()
	if node == null:
		node = Node2D.new()
	node.name = slot.node_name
	if slot.clip_depth > 0:
		node.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		if node is FlashShape:
			var shape := node as FlashShape
			shape.is_mask = true
			shape.rect_mask = _is_rectangle_mask(slot, shape_character, shape.inner_transform)
		var content := Node2D.new()
		content.name = "MaskContent"
		node.add_child(content)
	return node


## Forma (o morph, o texto estático) [param character]; [param slot] da los pasos que usa un morph.
func _build_shape(character: int, slot: FlashTimelineCompiler.Slot) -> FlashShape:
	var shape := FlashShape.new()
	shape.centered = false
	var leaf := atlas.leaves.get(character) as FlashLeafAtlas.Leaf if atlas != null else null
	if leaf == null:
		messages.append("Falta la imagen de la forma %d." % character)
		return shape
	shape.texture = atlas.page_textures[leaf.page]
	shape.region_enabled = true
	shape.region_rect = leaf.region
	shape.offset = leaf.offset
	shape.texture_scale = FlashTimelineCompiler.STAGE_SCALE / leaf.zoom
	if not leaf.ratios.is_empty():
		# Una variante por cada paso del hueco, en el orden de slot.ratios (key_variant).
		for ratio: int in slot.ratios:
			var variant := maxi(leaf.ratios.find(ratio), 0)
			shape.variant_regions.append(leaf.variant_regions[variant])
			shape.variant_offsets.append(leaf.variant_offsets[variant])
		if not shape.variant_regions.is_empty():
			shape.region_rect = shape.variant_regions[0]
			shape.offset = shape.variant_offsets[0]
	elif leaf.is_solid_rectangle:
		_fit_exact_rectangle(shape, leaf)
	return shape


## Rectángulo de un solo color muy ampliado: usa un trozo del interior de su imagen, con las mismas
## proporciones que la forma, estirado hasta sus límites exactos. Así los bordes quedan nítidos,
## como en Flash, en vez de una franja medio transparente (el borde suavizado de la imagen,
## ampliado).
static func _fit_exact_rectangle(shape: FlashShape, leaf: FlashLeafAtlas.Leaf) -> void:
	var exact := leaf.bounds.size * leaf.zoom
	var inner := leaf.region.grow(-1.0)
	if exact.x <= 0.0 or exact.y <= 0.0 or inner.size.x <= 0.0 or inner.size.y <= 0.0:
		return
	var fit := minf(minf(inner.size.x / exact.x, inner.size.y / exact.y), 1.0)
	var size := exact * fit
	shape.region_rect = Rect2(inner.get_center() - size / 2.0, size)
	shape.offset = leaf.bounds.position * leaf.zoom * fit
	shape.texture_scale = FlashTimelineCompiler.STAGE_SCALE / (leaf.zoom * fit)


## true si la máscara es una forma rectangular que nunca se gira ni se inclina: puede recortar con
## un rectángulo (ver [FlashShape]).
func _is_rectangle_mask(slot: FlashTimelineCompiler.Slot, character: int, inner: Transform2D) -> bool:
	var leaf := atlas.leaves.get(character) as FlashLeafAtlas.Leaf if atlas != null else null
	if leaf == null or not leaf.is_rectangle or not _axis_aligned(inner):
		return false
	for key: FlashTimelineCompiler.KeyState in slot.keys:
		if key.instance != 0 and not _axis_aligned(key.transform):
			return false
	return true


static func _axis_aligned(transform: Transform2D) -> bool:
	return is_zero_approx(transform.x.y) and is_zero_approx(transform.y.x)


## Si [param slot] es una máscara hecha con un clip de una sola forma quieta, el hueco de esa forma
## dentro del clip; si no, null.
static func mask_shape_of(slot: FlashTimelineCompiler.Slot, compiled: Dictionary[int, FlashTimelineCompiler.Result], swf: FlashSwfModel) -> FlashTimelineCompiler.Slot:
	if slot.clip_depth <= 0 or swf.get_kind(slot.character) != FlashSwfModel.Kind.SPRITE:
		return null
	var result := compiled.get(slot.character) as FlashTimelineCompiler.Result
	if result == null or result.slots.size() != 1:
		return null
	var inner := result.slots[0]
	if swf.get_kind(inner.character) != FlashSwfModel.Kind.SHAPE or inner.keys.size() != 1:
		return null
	if inner.keys[0].frame != 0 or inner.keys[0].instance == 0:
		return null
	return inner


## Clave del texto del juego de los textos con nombre que están en el primer fotograma de un clip
## de la clase ContenedorTextosDinamicos (el constructor de esa clase solo veía esos).
static func _set_text_keys(result: FlashTimelineCompiler.Result, nodes: Array[Node2D]) -> void:
	for i: int in result.slots.size():
		var slot := result.slots[i]
		var text := nodes[i] as FlashText
		if text == null or slot.instance_name.is_empty() or slot.keys.is_empty():
			continue
		if slot.keys[0].frame == 0 and slot.keys[0].instance != 0:
			text.text_key = StringName(slot.instance_name)


func _build_text(slot: FlashTimelineCompiler.Slot) -> FlashText:
	var text := FlashText.new()
	var character := model.characters.get(slot.character) as FlashSwfModel.Character
	var label := Label.new()
	label.name = "Label"
	# Los textos de Flash no se traducen solos: el código pone el texto que toca.
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	text.add_child(label)
	if character == null:
		return text
	var format := FlashTextFormat.from_edit_text(character, model)
	text.initial_text = format.text
	format.configure_label(label, fonts, _unique_id("label_%d" % slot.character))
	return text


func _apply_initial_state(node: Node2D, slot: FlashTimelineCompiler.Slot) -> void:
	var key: FlashTimelineCompiler.KeyState = slot.keys[0] if not slot.keys.is_empty() else null
	var present := key != null and key.frame == 0 and key.instance != 0
	node.visible = present
	if key == null:
		return
	if node is FlashShape:
		(node as FlashShape).flash_set_transform(key.transform)
	else:
		node.transform = key.transform
	# El color no se guarda: lo calcula FlashGroup al reproducir (modulate debe quedar en blanco).
	if slot.clip_depth > 0:
		var content := node.get_node(^"MaskContent") as Node2D
		content.transform = node.transform.affine_inverse()


## Ruta desde el clip hasta un nodo, por nombres (sirve antes de entrar en el árbol).
static func _relative_path(clip: Node, node: Node) -> NodePath:
	var names: PackedStringArray = []
	var current := node
	while current != null and current != clip:
		names.insert(0, current.name)
		current = current.get_parent()
	return NodePath("/".join(names))


## Pone [param owner] como dueño de los nodos propios de la escena: los que no tienen dueño, también
## los añadidos dentro de una escena instanciada (como el «MaskContent» de una máscara). Los nodos
## de las escenas instanciadas ya tienen el suyo.
static func _set_owner(node: Node, owner: Node) -> void:
	for child: Node in node.get_children():
		if child.owner == null:
			child.owner = owner
		_set_owner(child, owner)


func _unique_id(base: String) -> String:
	var count: int = _unique_ids.get(base, 0)
	_unique_ids[base] = count + 1
	return base if count == 0 else "%s_%d" % [base, count]


## Ids fijos para los recursos externos de la escena, así el archivo no cambia al repetir.
func _assign_external_ids(path: String) -> void:
	(FlashClip as Script).set_id_for_path(path, "flash_clip")
	(FlashShape as Script).set_id_for_path(path, "flash_shape")
	(FlashText as Script).set_id_for_path(path, "flash_text")
	(FlashTimelineData as Script).set_id_for_path(path, "flash_timeline_data")
	(FlashEffectData as Script).set_id_for_path(path, "flash_effect_data")
	(FlashFilterData as Script).set_id_for_path(path, "flash_filter_data")
	for clip_script: Script in clip_scripts.values():
		clip_script.set_id_for_path(path, clip_script.resource_path.get_file().get_basename())
	if atlas != null:
		for page: int in atlas.page_textures.size():
			atlas.page_textures[page].set_id_for_path(path, "page_%d" % page)
	for sprite_id: int in scene_paths:
		var packed := ResourceLoader.load(scene_paths[sprite_id], "PackedScene") as PackedScene
		if packed != null:
			packed.set_id_for_path(path, "clip_%s" % scene_paths[sprite_id].get_file().get_basename())
	if fonts != null:
		for font: Font in fonts.fonts.values():
			if font != null:
				font.set_id_for_path(path, "font_%s" % font.resource_path.get_file().get_basename())
		if fonts.fallback != null:
			fonts.fallback.set_id_for_path(path, "font_%s" % fonts.fallback.resource_path.get_file().get_basename())
