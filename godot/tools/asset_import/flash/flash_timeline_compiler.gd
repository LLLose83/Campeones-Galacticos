class_name FlashTimelineCompiler
extends RefCounted
## Convierte la lista de visualización de un clip de Flash en huecos y tramos (hito 5, D-046).
##
## Simula las colocaciones de la línea de tiempo fotograma a fotograma, como Flash: cada
## profundidad tiene a lo sumo un personaje; colocar sin «move» crea una instancia nueva; «move»
## cambia propiedades de la que ya está. Cada combinación de profundidad y personaje es un hueco
## (un nodo de la escena), y sus estados seguidos iguales forman un tramo.
##
## Las medidas pasan a unidades del escenario (píxeles de Flash × [constant STAGE_SCALE], D-028):
## las traslaciones, los desenfoques y las distancias de los filtros.

## Unidades del escenario por píxel de Flash.
const STAGE_SCALE: float = 2.0


## Estado de un hueco en un tramo.
class KeyState:
	extends RefCounted
	var frame: int = 0
	## 0 = hueco vacío.
	var instance: int = 0
	var transform: Transform2D = Transform2D.IDENTITY
	var mult: Color = Color.WHITE
	var add: Color = Color(0, 0, 0, 0)
	## Índice en [member Result.effects], o -1.
	var effect: int = -1
	var ratio: int = 0
	var clip_depth: int = 0
	var visible: bool = true

	func same_state(other: KeyState) -> bool:
		return other != null and instance == other.instance and transform == other.transform \
			and mult == other.mult and add == other.add and effect == other.effect \
			and ratio == other.ratio and clip_depth == other.clip_depth and visible == other.visible


## Un hueco: una profundidad con un personaje.
class Slot:
	extends RefCounted
	var depth: int = 0
	var character: int = -1
	## Nombre de instancia de Flash (el primero que tuvo), o vacío.
	var instance_name: String = ""
	## Nombre del nodo (único en el clip).
	var node_name: String = ""
	var keys: Array[KeyState] = []
	var first_frame: int = 0
	## Máscara que lo recorta (índice de hueco) o -1.
	var mask: int = -1
	## Es una máscara: profundidad máxima que recorta (0 = no).
	var clip_depth: int = 0
	## Algún tramo suma color (información para el informe de la conversión).
	var uses_color_add: bool = false
	## Valores de ratio distintos (formas que se transforman), ordenados.
	var ratios: PackedInt32Array = []


## Resultado de compilar un clip.
class Result:
	extends RefCounted
	var sprite_id: int = 0
	var frame_count: int = 1
	var labels: Dictionary[StringName, int] = {}
	var scripts: Dictionary[int, PackedStringArray] = {}
	## Huecos en orden de dibujo (profundidad y primera aparición).
	var slots: Array[Slot] = []
	var effects: Array[FlashEffectData] = []
	var warnings: PackedStringArray = []


var model: FlashSwfModel = null
var _effect_keys: Dictionary[String, int] = {}


func _init(swf_model: FlashSwfModel) -> void:
	model = swf_model


## Compila el clip [param sprite_id] (0 = línea de tiempo principal) con las órdenes de sus scripts
## de fotograma (fotograma desde 0 → órdenes).
func compile(sprite_id: int, scripts: Dictionary[int, PackedStringArray] = {}) -> Result:
	var sprite: FlashSwfModel.Sprite = model.main if sprite_id == 0 else model.sprites.get(sprite_id)
	var result := Result.new()
	result.sprite_id = sprite_id
	if sprite == null:
		result.warnings.append("No existe el clip %d." % sprite_id)
		return result
	_effect_keys.clear()
	result.frame_count = maxi(sprite.frame_count, 1)
	for label: String in sprite.labels:
		result.labels[StringName(label)] = clampi(sprite.labels[label], 0, result.frame_count - 1)
	result.scripts = scripts.duplicate()
	var states: Dictionary[int, Dictionary] = {}
	var next_instance := 1
	var slots_by_key: Dictionary[String, Slot] = {}
	var order: Array[Slot] = []
	for frame: int in result.frame_count:
		var operations: Array = sprite.frames[frame] if frame < sprite.frames.size() else []
		for place: FlashSwfModel.Place in operations:
			if place.remove:
				states.erase(place.depth)
				continue
			var current: Dictionary = states.get(place.depth, {})
			if place.character >= 0 and (not place.move or current.is_empty()):
				current = _new_state(place.character, next_instance)
				next_instance += 1
			elif place.character >= 0:
				current = current.duplicate()
				if int(current["character"]) != place.character:
					current["character"] = place.character
					current["instance"] = next_instance
					next_instance += 1
			elif current.is_empty():
				result.warnings.append("Clip %d, fotograma %d: se mueve la profundidad %d, que está vacía." % [sprite_id, frame + 1, place.depth])
				continue
			else:
				current = current.duplicate()
			_apply_place(current, place)
			states[place.depth] = current
		# Estado de cada hueco en este fotograma.
		var present: Dictionary[String, bool] = {}
		for depth: int in states:
			var state: Dictionary = states[depth]
			var slot_key := "%d:%d" % [depth, state["character"]]
			present[slot_key] = true
			var slot: Slot = slots_by_key.get(slot_key)
			if slot == null:
				slot = Slot.new()
				slot.depth = depth
				slot.character = state["character"]
				slot.first_frame = frame
				slots_by_key[slot_key] = slot
				order.append(slot)
			if slot.instance_name.is_empty():
				slot.instance_name = state["name"]
			_add_key(slot, _key_from_state(state, frame, result))
		for slot_key: String in slots_by_key:
			if not present.has(slot_key):
				var slot := slots_by_key[slot_key]
				var empty := KeyState.new()
				empty.frame = frame
				_add_key(slot, empty)
	order.sort_custom(func(a: Slot, b: Slot) -> bool: return a.depth < b.depth or (a.depth == b.depth and a.first_frame < b.first_frame))
	result.slots = order
	_finish_slots(result)
	return result


## El clip compilado [param result] en el fotograma [param frame] (desde 0), como un clip de un
## solo fotograma: cada objeto presente con su estado en ese fotograma. Sirve para separar en piezas
## los clips que eligen su arte por fotograma (D-047).
func snapshot(result: Result, frame: int) -> Result:
	var snap := Result.new()
	snap.sprite_id = result.sprite_id
	snap.frame_count = 1
	snap.effects = result.effects
	var mapping: Dictionary[int, int] = {}
	for i: int in result.slots.size():
		var slot := result.slots[i]
		var key := _key_at(slot, frame)
		if key == null or key.instance == 0:
			continue
		var copy := Slot.new()
		copy.depth = slot.depth
		copy.character = slot.character
		copy.instance_name = slot.instance_name
		copy.node_name = slot.node_name
		copy.clip_depth = key.clip_depth
		copy.uses_color_add = slot.uses_color_add
		var first := _copy_key(key)
		first.frame = 0
		copy.keys = [first]
		copy.ratios = PackedInt32Array([first.ratio])
		mapping[i] = snap.slots.size()
		snap.slots.append(copy)
	for i: int in mapping:
		var mask := result.slots[i].mask
		snap.slots[mapping[i]].mask = mapping.get(mask, -1) if mask >= 0 else -1
	return snap


## Tramo de [param slot] en el fotograma [param frame], o null si aún no ha aparecido.
static func _key_at(slot: Slot, frame: int) -> KeyState:
	var found: KeyState = null
	for key: KeyState in slot.keys:
		if key.frame > frame:
			break
		found = key
	return found


func _new_state(character: int, instance: int) -> Dictionary:
	return {
		"character": character, "instance": instance, "matrix": Transform2D.IDENTITY,
		"mult": Color.WHITE, "add": Color(0, 0, 0, 0), "ratio": 0, "clip": 0, "blend": 0,
		"filters": [], "name": "", "visible": true,
	}


func _apply_place(state: Dictionary, place: FlashSwfModel.Place) -> void:
	if place.has_matrix:
		state["matrix"] = place.matrix
	if place.has_color:
		state["mult"] = place.color_mult
		state["add"] = place.color_add
	if place.has_ratio:
		state["ratio"] = place.ratio
	if place.has_clip_depth:
		state["clip"] = place.clip_depth
	if place.has_blend:
		state["blend"] = place.blend
	if place.has_filters:
		state["filters"] = place.filters
	if place.has_name:
		state["name"] = place.instance_name
	if place.has_visible:
		state["visible"] = place.visible


func _key_from_state(state: Dictionary, frame: int, result: Result) -> KeyState:
	var key := KeyState.new()
	key.frame = frame
	key.instance = state["instance"]
	var matrix: Transform2D = state["matrix"]
	key.transform = Transform2D(matrix.x, matrix.y, matrix.origin * STAGE_SCALE)
	key.mult = state["mult"]
	key.add = state["add"]
	key.ratio = state["ratio"] if model.get_kind(state["character"]) == FlashSwfModel.Kind.MORPH else 0
	key.clip_depth = state["clip"]
	key.visible = state["visible"]
	key.effect = _effect_index(int(state["blend"]), state["filters"] as Array, result)
	return key


func _add_key(slot: Slot, key: KeyState) -> void:
	var last: KeyState = slot.keys.back() if not slot.keys.is_empty() else null
	if last == null and key.instance == 0:
		return
	if last != null and last.same_state(key):
		return
	slot.keys.append(key)


## Índice del efecto (modo de fusión y filtros), o -1 si no hay ninguno.
func _effect_index(blend: int, filters: Array, result: Result) -> int:
	var effect := FlashEffectData.new()
	effect.blend = (clampi(blend - 1, 0, FlashEffectData.Blend.size() - 1) as FlashEffectData.Blend) if blend > 0 else FlashEffectData.Blend.NORMAL
	for filter_attributes: Variant in filters:
		var filter := _filter_from(filter_attributes as Dictionary, result)
		if filter != null:
			effect.filters.append(filter)
	if effect.blend == FlashEffectData.Blend.NORMAL and effect.filters.is_empty():
		return -1
	var signature := _effect_signature(effect)
	if _effect_keys.has(signature):
		return _effect_keys[signature]
	_effect_keys[signature] = result.effects.size()
	result.effects.append(effect)
	return result.effects.size() - 1


func _filter_from(attributes: Dictionary, result: Result) -> FlashFilterData:
	var filter := FlashFilterData.new()
	var type: String = attributes.get("type", "")
	match type:
		"BLURFILTER":
			filter.type = FlashFilterData.Type.BLUR
		"GLOWFILTER":
			filter.type = FlashFilterData.Type.GLOW
		"DROPSHADOWFILTER":
			filter.type = FlashFilterData.Type.DROP_SHADOW
		"BEVELFILTER":
			filter.type = FlashFilterData.Type.BEVEL
		"GRADIENTBEVELFILTER":
			filter.type = FlashFilterData.Type.GRADIENT_BEVEL
		"GRADIENTGLOWFILTER":
			filter.type = FlashFilterData.Type.GRADIENT_GLOW
		"COLORMATRIXFILTER":
			filter.type = FlashFilterData.Type.COLOR_MATRIX
		_:
			result.warnings.append("Filtro no soportado: %s." % type)
			return null
	filter.blur = Vector2(float(attributes.get("blurX", "0")), float(attributes.get("blurY", "0"))) * STAGE_SCALE
	filter.passes = maxi(int(attributes.get("passes", "1")), 1)
	filter.strength = float(attributes.get("strength", "1"))
	filter.angle = float(attributes.get("angle", "0"))
	filter.distance = float(attributes.get("distance", "0")) * STAGE_SCALE
	filter.inner = attributes.get("innerGlow", attributes.get("innerShadow", "false")) == "true"
	filter.knockout = attributes.get("knockout", "false") == "true"
	filter.hide_object = attributes.get("compositeSource", "true") == "false" and filter.type == FlashFilterData.Type.DROP_SHADOW
	if attributes.has("color"):
		filter.color = attributes["color"]
	if attributes.has("highlight"):
		filter.highlight_color = attributes["highlight"]
	if filter.type in [FlashFilterData.Type.BEVEL, FlashFilterData.Type.GRADIENT_BEVEL]:
		if attributes.get("onTop", "false") == "true":
			filter.bevel_type = FlashFilterData.BevelType.FULL
		elif filter.inner:
			filter.bevel_type = FlashFilterData.BevelType.INNER
		else:
			filter.bevel_type = FlashFilterData.BevelType.OUTER
	var matrix: Array = attributes.get("matrix", [])
	if filter.type == FlashFilterData.Type.COLOR_MATRIX:
		var values := PackedFloat32Array()
		for value: Variant in matrix:
			values.append(float(value))
		filter.matrix = values
	var colors: Array = attributes.get("colors", [])
	for gradient_color: Variant in colors:
		filter.gradient_colors.append(gradient_color as Color)
	var ratios: Array = attributes.get("ratios", [])
	for ratio: Variant in ratios:
		filter.gradient_ratios.append(float(ratio) / 255.0)
	return filter


static func _effect_signature(effect: FlashEffectData) -> String:
	var parts: PackedStringArray = [str(effect.blend)]
	for filter: FlashFilterData in effect.filters:
		parts.append(var_to_str([filter.type, filter.blur, filter.passes, filter.strength, filter.color, filter.highlight_color,
			filter.angle, filter.distance, filter.inner, filter.knockout, filter.hide_object, filter.bevel_type, filter.matrix,
			filter.gradient_colors, filter.gradient_ratios]))
	return "|".join(parts)


## Nombres de nodo, máscaras, banderas y ratios de los huecos.
func _finish_slots(result: Result) -> void:
	for slot: Slot in result.slots:
		for key: KeyState in slot.keys:
			if key.instance != 0:
				slot.clip_depth = maxi(slot.clip_depth, key.clip_depth)
	_assign_masks(result)
	var used_names: Dictionary[String, int] = {}
	for slot: Slot in result.slots:
		var base := sanitize_node_name(slot.instance_name)
		if base.is_empty():
			base = "d%d_%s%d" % [slot.depth, _kind_prefix(model.get_kind(slot.character)), slot.character]
		var node_name := base
		var count: int = used_names.get(base, 0)
		if count > 0:
			node_name = "%s_%d" % [base, count + 1]
		used_names[base] = count + 1
		slot.node_name = node_name
		var ratios: Dictionary[int, bool] = {}
		for key: KeyState in slot.keys:
			if key.instance == 0:
				continue
			if not (is_zero_approx(key.add.r) and is_zero_approx(key.add.g) and is_zero_approx(key.add.b)):
				slot.uses_color_add = true
			ratios[key.ratio] = true
		var sorted_ratios := PackedInt32Array(ratios.keys())
		sorted_ratios.sort()
		slot.ratios = sorted_ratios


## Cada hueco cuelga de la máscara que lo recorta: la de mayor profundidad entre las que cubren su
## profundidad en ese fotograma. Flash decide en cada fotograma: si la máscara desaparece y el
## objeto sigue, se ve entero. Como aquí lo enmascarado es hijo del nodo de la máscara, un hueco que
## en unos fotogramas está bajo una máscara y en otros no (o bajo otra) se parte en un hueco por
## máscara.
func _assign_masks(result: Result) -> void:
	var masks: PackedInt32Array = []
	for i: int in result.slots.size():
		result.slots[i].mask = -1
		if result.slots[i].clip_depth > 0:
			masks.append(i)
	if masks.is_empty():
		return
	var frame_count := result.frame_count
	var presence: Array[PackedByteArray] = []
	for slot: Slot in result.slots:
		presence.append(_presence(slot, frame_count))
	var parts: Array[Slot] = []
	var part_origin: PackedInt32Array = []
	var part_cover: PackedInt32Array = []
	for i: int in result.slots.size():
		var slot := result.slots[i]
		var cover := PackedInt32Array()
		cover.resize(frame_count)
		var groups: PackedInt32Array = []
		for frame: int in frame_count:
			var best := -1
			if presence[i][frame] == 1:
				for j: int in masks:
					var mask := result.slots[j]
					if j == i or presence[j][frame] == 0 or slot.depth <= mask.depth or slot.depth > mask.clip_depth:
						continue
					if best < 0 or mask.depth > result.slots[best].depth:
						best = j
				if not groups.has(best):
					groups.append(best)
			cover[frame] = best
		if groups.size() <= 1:
			parts.append(slot)
			part_origin.append(i)
			part_cover.append(groups[0] if not groups.is_empty() else -1)
			continue
		for group: int in groups:
			parts.append(_slot_part(slot, cover, group, presence[i]))
			part_origin.append(i)
			part_cover.append(group)
	# Índice de la máscara en la lista nueva (si la máscara también se partió, la parte que coincide).
	for n: int in parts.size():
		if part_cover[n] < 0:
			continue
		for m: int in parts.size():
			if part_origin[m] == part_cover[n] and _overlaps(parts[n], parts[m]):
				parts[n].mask = m
				break
	result.slots = parts


## Parte de [param slot] con los fotogramas en que lo recorta la máscara [param group] (vacía en el
## resto).
func _slot_part(slot: Slot, cover: PackedInt32Array, group: int, presence: PackedByteArray) -> Slot:
	var part := Slot.new()
	part.depth = slot.depth
	part.character = slot.character
	part.instance_name = slot.instance_name
	part.clip_depth = slot.clip_depth
	part.first_frame = -1
	var key_index := -1
	for frame: int in cover.size():
		while key_index + 1 < slot.keys.size() and slot.keys[key_index + 1].frame <= frame:
			key_index += 1
		var key := KeyState.new()
		if presence[frame] == 1 and cover[frame] == group and key_index >= 0:
			key = _copy_key(slot.keys[key_index])
			if part.first_frame < 0:
				part.first_frame = frame
		key.frame = frame
		_add_key(part, key)
	return part


static func _copy_key(source: KeyState) -> KeyState:
	var key := KeyState.new()
	key.frame = source.frame
	key.instance = source.instance
	key.transform = source.transform
	key.mult = source.mult
	key.add = source.add
	key.effect = source.effect
	key.ratio = source.ratio
	key.clip_depth = source.clip_depth
	key.visible = source.visible
	return key


## 1 en los fotogramas en que el hueco tiene un objeto.
static func _presence(slot: Slot, frame_count: int) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(frame_count)
	var key_index := -1
	for frame: int in frame_count:
		while key_index + 1 < slot.keys.size() and slot.keys[key_index + 1].frame <= frame:
			key_index += 1
		result[frame] = 1 if key_index >= 0 and slot.keys[key_index].instance != 0 else 0
	return result


## true si dos huecos están presentes en algún fotograma común.
func _overlaps(a: Slot, b: Slot) -> bool:
	for i: int in a.keys.size():
		if a.keys[i].instance == 0:
			continue
		var start := a.keys[i].frame
		var end := a.keys[i + 1].frame if i + 1 < a.keys.size() else 1 << 30
		for j: int in b.keys.size():
			if b.keys[j].instance == 0:
				continue
			var other_start := b.keys[j].frame
			var other_end := b.keys[j + 1].frame if j + 1 < b.keys.size() else 1 << 30
			if start < other_end and other_start < end:
				return true
	return false


static func _kind_prefix(kind: FlashSwfModel.Kind) -> String:
	match kind:
		FlashSwfModel.Kind.SHAPE:
			return "shape"
		FlashSwfModel.Kind.MORPH:
			return "morph"
		FlashSwfModel.Kind.SPRITE:
			return "clip"
		FlashSwfModel.Kind.EDIT_TEXT:
			return "text"
		FlashSwfModel.Kind.STATIC_TEXT:
			return "label"
	return "item"


## Nombre válido para un nodo (Godot no admite . : @ / " %).
static func sanitize_node_name(text: String) -> String:
	var result := text
	for character: String in [".", ":", "@", "/", "\"", "%"]:
		result = result.replace(character, "_")
	return result.strip_edges()
