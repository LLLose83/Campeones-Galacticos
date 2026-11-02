extends GutTest
## FlashClip y FlashTimelineData (hito 5, D-046): la línea de tiempo se reproduce con las reglas de
## Flash (fotogramas, bucles, scripts, subclips que empiezan al colocarse, eventos) y el color, los
## filtros y los modos de fusión se aplican como explica FlashGroup. Clips hechos aquí, sin assets.

var _texture: ImageTexture


func before_all() -> void:
	var image := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_texture = ImageTexture.create_from_image(image)


func before_each() -> void:
	FlashClock.reset(true)


func after_each() -> void:
	FlashClock.reset(false)


#region Ayudas

## Línea de tiempo: [param slots] = [[ruta, [[fotograma, instancia, x], …]], …]. La posición x va
## en la matriz de cada tramo; [param colors] y [param effects] opcionales por hueco y tramo.
static func _timeline(frame_count: int, slots: Array, labels: Dictionary = {}, scripts: Dictionary = {}) -> FlashTimelineData:
	var timeline := FlashTimelineData.new()
	timeline.frame_count = frame_count
	var typed_labels: Dictionary[StringName, int] = {}
	for label: Variant in labels:
		typed_labels[StringName(label)] = labels[label]
	timeline.labels = typed_labels
	var typed_scripts: Dictionary[int, PackedStringArray] = {}
	for frame: Variant in scripts:
		typed_scripts[int(frame)] = PackedStringArray(scripts[frame])
	timeline.scripts = typed_scripts
	var paths: Array[NodePath] = []
	var starts := PackedInt32Array([0])
	for slot: Array in slots:
		paths.append(NodePath(slot[0]))
		timeline.slot_flags.append(0)
		for key: Array in slot[1]:
			timeline.key_frame.append(key[0])
			timeline.key_instance.append(key[1])
			timeline.key_transform.append_array([1.0, 0.0, 0.0, 1.0, float(key[2]), 0.0])
			var mult: Color = key[3] if key.size() > 3 else Color.WHITE
			var add: Color = key[4] if key.size() > 4 else Color(0, 0, 0, 0)
			timeline.key_color.append(mult)
			timeline.key_color.append(add)
			timeline.key_effect.append(key[5] if key.size() > 5 else -1)
			timeline.key_variant.append(0)
		starts.append(timeline.key_frame.size())
	timeline.slot_paths = paths
	timeline.slot_key_start = starts
	return timeline


func _shape(node_name: String) -> FlashShape:
	var shape := FlashShape.new()
	shape.name = node_name
	shape.texture = _texture
	shape.centered = false
	shape.region_enabled = true
	shape.region_rect = Rect2(0, 0, 4, 4)
	return shape


func _clip(node_name: String, timeline: FlashTimelineData, child: bool) -> FlashClip:
	var clip := FlashClip.new()
	clip.name = node_name
	clip.timeline = timeline
	clip.timeline_child = child
	return clip


## Añade el clip raíz al árbol (empieza solo) y lo devuelve.
func _start(root: FlashClip) -> FlashClip:
	add_child_autofree(root)
	return root

#endregion


func test_timeline_finds_keys_frames_and_labels() -> void:
	var timeline := _timeline(5, [["a", [[0, 1, 0.0], [2, 0, 0.0], [3, 2, 5.0]]]], {"go": 3})
	assert_eq(timeline.key_at(0, 0), 0)
	assert_eq(timeline.key_at(0, 1), 0)
	assert_eq(timeline.key_at(0, 2), 1)
	assert_eq(timeline.key_at(0, 4), 2)
	assert_eq(timeline.find_frame(1), 0, "los fotogramas de la API empiezan en 1")
	assert_eq(timeline.find_frame(99), 4, "se limita al último")
	assert_eq(timeline.find_frame(&"go"), 3)
	assert_eq(timeline.find_frame(&"nada"), -1)
	assert_eq(timeline.get_label_at(2), &"")
	assert_eq(timeline.get_label_at(4), &"go", "currentLabel: la etiqueta anterior más cercana")


func test_commands_are_parsed() -> void:
	var commands := FlashTimelineData.parse_commands(PackedStringArray(["stop", "parent.dispatch:skillFinished", "goto_and_stop:idle", "goto_and_play:3", "visible:false", "otra"]))
	assert_eq(commands.size(), 5, "las órdenes desconocidas se ignoran")
	assert_eq(commands[0], [FlashTimelineData.Target.SELF, FlashTimelineData.Command.STOP, null])
	assert_eq(commands[1], [FlashTimelineData.Target.PARENT, FlashTimelineData.Command.DISPATCH, &"skillFinished"])
	assert_eq(commands[2], [FlashTimelineData.Target.SELF, FlashTimelineData.Command.GOTO_AND_STOP, &"idle"])
	assert_eq(commands[3], [FlashTimelineData.Target.SELF, FlashTimelineData.Command.GOTO_AND_PLAY, 3])
	assert_eq(commands[4], [FlashTimelineData.Target.SELF, FlashTimelineData.Command.SET_VISIBLE, false])


func test_frames_advance_hide_slots_and_loop() -> void:
	var root := _clip("Root", _timeline(4, [["a", [[0, 1, 0.0], [1, 1, 10.0], [2, 0, 0.0]]]]), false)
	var shape := _shape("a")
	root.add_child(shape)
	_start(root)
	assert_eq(root.get_current_frame(), 1)
	assert_true(shape.visible)
	FlashClip.advance_tree(root)
	assert_eq(root.get_current_frame(), 2)
	assert_eq(shape.position.x, 10.0, "el tramo mueve la forma")
	FlashClip.advance_tree(root)
	assert_false(shape.visible, "el hueco vacío se oculta")
	FlashClip.advance_tree(root, 2)
	assert_eq(root.get_current_frame(), 1, "vuelve al principio")
	assert_true(shape.visible)
	assert_eq(shape.position.x, 0.0)


func test_stop_play_and_goto() -> void:
	var root := _clip("Root", _timeline(6, [], {"middle": 3}, {1: ["stop"]}), false)
	_start(root)
	FlashClip.advance_tree(root, 3)
	assert_eq(root.get_current_frame(), 2, "el script del fotograma 2 lo para")
	assert_false(root.is_playing())
	root.goto_and_play(&"middle")
	assert_eq(root.get_current_frame(), 4)
	FlashClip.advance_tree(root)
	assert_eq(root.get_current_frame(), 5)
	root.goto_and_stop(1)
	FlashClip.advance_tree(root)
	assert_eq(root.get_current_frame(), 1)
	root.play()
	FlashClip.advance_tree(root)
	assert_eq(root.get_current_frame(), 2, "vuelve a pararse en el 2")
	assert_eq(root.get_current_label(), &"")


func test_child_restarts_when_placed_again_but_not_across_a_loop() -> void:
	# El hijo «kept» está en los 4 fotogramas (la misma instancia); «placed» desaparece en el 3 y
	# vuelve en el 4 como instancia nueva.
	var root := _clip("Root", _timeline(4, [["kept", [[0, 1, 0.0]]], ["placed", [[0, 2, 0.0], [2, 0, 0.0], [3, 3, 0.0]]]]), false)
	var kept := _clip("kept", _timeline(10, []), true)
	var placed := _clip("placed", _timeline(10, []), true)
	root.add_child(kept)
	root.add_child(placed)
	_start(root)
	assert_eq([kept.get_current_frame(), placed.get_current_frame()], [1, 1])
	FlashClip.advance_tree(root, 2)
	assert_eq(kept.get_current_frame(), 3)
	assert_false(placed.visible)
	FlashClip.advance_tree(root)
	assert_eq(placed.get_current_frame(), 1, "instancia nueva: empieza de nuevo")
	assert_eq(kept.get_current_frame(), 4)
	FlashClip.advance_tree(root)
	assert_eq(root.get_current_frame(), 1)
	assert_eq(kept.get_current_frame(), 5, "sigue su animación al dar la vuelta el padre")


func test_events_reach_the_clip_and_its_parent() -> void:
	var root := _clip("Root", _timeline(3, [["child", [[0, 1, 0.0]]]], {}, {2: ["dispatch:end"]}), false)
	var child := _clip("child", _timeline(2, [], {}, {1: ["parent.dispatch:hit", "stop"]}), true)
	root.add_child(child)
	watch_signals(root)
	watch_signals(child)
	_start(root)
	FlashClip.advance_tree(root)
	assert_signal_emitted_with_parameters(root, "flash_event", [&"hit"])
	assert_signal_not_emitted(child, "flash_event", "parent.dispatchEvent llega al padre")
	FlashClip.advance_tree(root)
	assert_signal_emit_count(root, "flash_event", 2)
	assert_signal_emitted_with_parameters(root, "flash_event", [&"end"])


func test_code_takes_over_a_moved_child() -> void:
	var root := _clip("Root", _timeline(3, [["a", [[0, 1, 0.0], [1, 1, 10.0], [2, 1, 20.0]]]]), false)
	var shape := _shape("a")
	root.add_child(shape)
	_start(root)
	FlashClip.advance_tree(root)
	assert_eq(shape.position.x, 10.0)
	shape.position = Vector2(99.0, 0.0)
	FlashClip.advance_tree(root)
	assert_eq(shape.position.x, 99.0, "como en Flash, el código manda sobre la línea de tiempo")


func test_child_lookup_by_instance_name_and_path() -> void:
	var root := _clip("Root", _timeline(1, [["menu", [[0, 1, 0.0]]]]), false)
	var menu := _clip("menu", _timeline(1, [["button", [[0, 1, 0.0]]]]), true)
	var button := _clip("button", _timeline(1, []), true)
	menu.add_child(button)
	root.add_child(menu)
	_start(root)
	assert_eq(root.get_clip(&"menu"), menu)
	assert_eq(root.get_clip_path("menu/button"), button)
	assert_null(root.get_child_by_name(&"nada"))


func test_hidden_children_stop_processing() -> void:
	var root := _clip("Root", _timeline(3, [["child", [[0, 1, 0.0], [1, 0, 0.0]]]]), false)
	var child := _clip("child", _timeline(5, []), true)
	root.add_child(child)
	_start(root)
	FlashClip.advance_tree(root)
	assert_false(child.visible)
	assert_false(child.can_process(), "un hijo que no está en el fotograma no se procesa")


func test_colors_combine_from_the_leaf_to_the_first_group() -> void:
	var half := Color(0.5, 0.5, 0.5, 0.5)
	var red_add := Color(0.2, 0.0, 0.0, 0.0)
	var blur := FlashFilterData.new()
	blur.type = FlashFilterData.Type.BLUR
	blur.blur = Vector2(8.0, 8.0)
	var effect := FlashEffectData.new()
	effect.filters = [blur] as Array[FlashFilterData]
	var outer_timeline := _timeline(2, [["inner", [[0, 1, 0.0, half, Color(0, 0, 0, 0)], [1, 1, 0.0, half, Color(0, 0, 0, 0), 0]]]])
	outer_timeline.effects = [effect] as Array[FlashEffectData]
	var root := _clip("Root", outer_timeline, false)
	var inner := _clip("inner", _timeline(1, [["a", [[0, 1, 0.0, Color.WHITE, red_add]]]]), true)
	var shape := _shape("a")
	inner.add_child(shape)
	root.add_child(inner)
	_start(root)
	# Sin grupo: la forma lleva su color y el de su clip (la suma también se multiplica).
	assert_false(inner.is_grouped())
	assert_eq(shape.self_modulate, half)
	var leaf_material := shape.material as ShaderMaterial
	assert_not_null(leaf_material, "la suma de color necesita material")
	if leaf_material != null:
		assert_eq(leaf_material.get_shader_parameter(&"color_add"), Color(0.1, 0.0, 0.0, 0.0))
	# Con un filtro el clip es un grupo: su color va al grupo y la forma solo lleva el suyo.
	FlashClip.advance_tree(root)
	assert_true(inner.is_grouped())
	assert_eq(shape.self_modulate, Color.WHITE)
	var group_material := inner.material as ShaderMaterial
	assert_not_null(group_material)
	if group_material != null:
		assert_eq(group_material.get_shader_parameter(&"group_mult"), half)
	assert_eq(inner.modulate, Color.WHITE, "no se usa el modulate heredado de Godot")


func test_blend_of_a_single_shape_clip_goes_to_the_shape() -> void:
	var effect := FlashEffectData.new()
	effect.blend = FlashEffectData.Blend.MULTIPLY
	var outer_timeline := _timeline(1, [["inner", [[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]]]])
	outer_timeline.effects = [effect] as Array[FlashEffectData]
	var root := _clip("Root", outer_timeline, false)
	var inner := _clip("inner", _timeline(1, [["a", [[0, 1, 0.0]]]]), true)
	var shape := _shape("a")
	inner.add_child(shape)
	root.add_child(inner)
	_start(root)
	assert_false(inner.is_grouped(), "no hace falta grupo")
	var material := shape.material as ShaderMaterial
	assert_not_null(material)
	if material != null:
		assert_string_contains(material.shader.code, "blend_mul")


func test_layer_blend_groups_only_when_translucent() -> void:
	var effect := FlashEffectData.new()
	effect.blend = FlashEffectData.Blend.LAYER
	assert_false(effect.needs_group(false))
	assert_true(effect.needs_group(true))
	var blur := FlashFilterData.new()
	blur.type = FlashFilterData.Type.BLUR
	blur.blur = Vector2(0.5, 0.5)
	assert_true(blur.is_identity(), "un desenfoque de menos de 1 no cambia nada")
	assert_almost_eq(FlashShaders.box_blur_sigma(10.0, 3), sqrt(3.0 * 99.0 / 12.0), 0.0001)
