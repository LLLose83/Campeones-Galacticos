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


## Un salto pedido con call_after_scripts desde un evento de un script de fotograma se hace cuando
## el script termina, así que el «stop» que viene detrás no lo deshace (la pantalla VS, D-059).
## Saltando enseguida, ese «stop» lo para, como en Flash.
func test_jump_after_the_scripts_is_not_undone_by_their_stop() -> void:
	var waiting := _clip("Waiting", _timeline(6, [], {"end": 3}, {1: ["dispatch:faded_in", "stop"]}), false)
	waiting.add_event_listener(&"faded_in", func() -> void: waiting.call_after_scripts(waiting.goto_and_play.bind(&"end")))
	_start(waiting)
	FlashClip.advance_tree(waiting)
	assert_eq(waiting.get_current_frame(), 4, "saltó a «end» al terminar el script")
	assert_true(waiting.is_playing(), "y sigue reproduciendo")
	FlashClip.advance_tree(waiting)
	assert_eq(waiting.get_current_frame(), 5)
	var direct := _clip("Direct", _timeline(6, [], {"end": 3}, {1: ["dispatch:faded_in", "stop"]}), false)
	direct.add_event_listener(&"faded_in", func() -> void: direct.goto_and_play(&"end"))
	_start(direct)
	FlashClip.advance_tree(direct)
	assert_eq(direct.get_current_frame(), 4, "también salta a «end»…")
	assert_false(direct.is_playing(), "…pero el «stop» del script lo para")
	var calls: Array[int] = []
	waiting.call_after_scripts(func() -> void: calls.append(1))
	assert_eq(calls, [1] as Array[int], "sin scripts en marcha, se hace enseguida")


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
		var expected := FlashGroup.get_projection(FlashGroup.from_mult_add(half, Color(0, 0, 0, 0)))
		assert_eq(group_material.get_shader_parameter(&"group_matrix"), expected)
		assert_eq(group_material.get_shader_parameter(&"group_offset"), Vector4.ZERO)
	assert_eq(inner.modulate, Color.WHITE, "no se usa el modulate heredado de Godot")


## Lo que recorta una máscara cuelga de la forma; también sigue el color de los clips de encima
## (las caras pequeñas de la pantalla VS se ponían con la pantalla aún transparente y no se veían).
func test_masked_content_follows_the_color_of_its_clips() -> void:
	var root := _clip("Root", null, false)
	var mask := _shape("mask")
	mask.is_mask = true
	var content := Node2D.new()
	content.name = "MaskContent"
	mask.add_child(content)
	var masked := _shape("masked")
	content.add_child(masked)
	root.add_child(mask)
	_start(root)
	root.flash_set_color(Color(1, 1, 1, 0), Color(0, 0, 0, 0))
	assert_almost_eq(masked.self_modulate.a, 0.0, 0.001, "transparente con su clip")
	root.flash_set_color(Color.WHITE, Color(0, 0, 0, 0))
	assert_almost_eq(masked.self_modulate.a, 1.0, 0.001, "y se ve cuando el clip aparece")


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


#region Grupos anidados (D-050)

## Matriz de gris del botón de ataque bloqueado del HUD.
const GREY_MATRIX: PackedFloat32Array = [
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.0, 0.0, 0.0, 1.0, 0.0,
]


static func _effect(filter_type: FlashFilterData.Type) -> FlashEffectData:
	var filter := FlashFilterData.new()
	filter.type = filter_type
	match filter_type:
		FlashFilterData.Type.COLOR_MATRIX:
			filter.matrix = GREY_MATRIX
		FlashFilterData.Type.GLOW:
			filter.blur = Vector2(6.0, 6.0)
			filter.strength = 2.0
			filter.color = Color.RED
		FlashFilterData.Type.BLUR:
			filter.blur = Vector2(8.0, 8.0)
	var effect := FlashEffectData.new()
	effect.filters = [filter] as Array[FlashFilterData]
	return effect


## Raíz → «outer» → «inner» → forma «a», con «b» como otra forma de «outer». [param outer_keys] y
## [param inner_keys] son los tramos de cada clip en la línea de tiempo de su padre; los efectos
## (índice 0) son [param outer_effect] e [param inner_effect].
func _nested(outer_keys: Array, outer_effect: FlashEffectData, inner_keys: Array, inner_effect: FlashEffectData) -> Dictionary:
	var root_timeline := _timeline(4, [["outer", outer_keys]])
	root_timeline.effects = [outer_effect] as Array[FlashEffectData]
	var outer_timeline := _timeline(4, [["inner", inner_keys], ["b", [[0, 1, 0.0]]]])
	outer_timeline.effects = [inner_effect] as Array[FlashEffectData]
	var root := _clip("Root", root_timeline, false)
	var outer := _clip("outer", outer_timeline, true)
	var inner := _clip("inner", _timeline(1, [["a", [[0, 1, 0.0]]]]), true)
	var shape := _shape("a")
	var other := _shape("b")
	inner.add_child(shape)
	outer.add_child(inner)
	outer.add_child(other)
	root.add_child(outer)
	_start(root)
	return {"root": root, "outer": outer, "inner": inner, "shape": shape, "other": other}


func test_color_transforms_combine_like_flash() -> void:
	var mult := Color(0.5, 0.25, 1.0, 0.8)
	var add := Color(0.1, 0.2, 0.0, 0.0)
	var parent_mult := Color(0.5, 0.5, 0.5, 0.5)
	var parent_add := Color(0.0, 0.0, 0.3, 0.0)
	var combined := FlashGroup.compose(FlashGroup.from_mult_add(parent_mult, parent_add), FlashGroup.from_mult_add(mult, add))
	assert_true(FlashGroup.is_diagonal(combined))
	assert_eq(FlashGroup.get_mult(combined), mult * parent_mult)
	var expected_add := Color(add.r * parent_mult.r + parent_add.r, add.g * parent_mult.g + parent_add.g, add.b * parent_mult.b + parent_add.b, 0.0)
	assert_true(FlashGroup.get_add(combined).is_equal_approx(expected_add))
	var grey := FlashGroup.compose(FlashGroup.from_filter_matrix(GREY_MATRIX), FlashGroup.from_mult_add(Color.WHITE, Color(0, 0, 0, 0)))
	assert_false(FlashGroup.is_diagonal(grey), "el gris mezcla los canales")
	var red := FlashGroup.get_projection(grey) * Vector4(1.0, 0.0, 0.0, 1.0) + FlashGroup.get_offset(grey)
	assert_true(red.is_equal_approx(Vector4(0.3086, 0.3086, 0.3086, 1.0)), "rojo puro en gris: %s" % red)
	var filter := FlashFilterData.new()
	filter.type = FlashFilterData.Type.COLOR_MATRIX
	filter.matrix = GREY_MATRIX
	assert_true(filter.is_alpha_safe())
	var alpha_matrix := GREY_MATRIX.duplicate()
	alpha_matrix[18] = 0.5
	filter.matrix = alpha_matrix
	assert_false(filter.is_alpha_safe(), "cambia la transparencia")


func test_grey_clip_with_a_group_inside_spreads_its_matrix() -> void:
	var nodes := _nested([[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.COLOR_MATRIX),
		[[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.GLOW))
	var outer := nodes["outer"] as FlashClip
	var inner := nodes["inner"] as FlashClip
	assert_false(outer.is_grouped(), "no se dibuja como grupo: tiene otro grupo dentro")
	assert_eq(outer.get_spread_matrix(), FlashGroup.from_filter_matrix(GREY_MATRIX))
	assert_true(inner.is_grouped(), "el de dentro sí, con su resplandor")
	assert_true(FlashGroup.find_nested_groups(nodes["root"] as Node).is_empty(), "ningún grupo dentro de otro")
	var group_material := inner.material as ShaderMaterial
	assert_not_null(group_material)
	if group_material != null:
		assert_eq(group_material.get_shader_parameter(&"group_matrix"), FlashGroup.get_projection(FlashGroup.from_filter_matrix(GREY_MATRIX)), "el grupo de dentro aplica el gris")
	var other := nodes["other"] as FlashShape
	var leaf_material := other.material as ShaderMaterial
	assert_not_null(leaf_material, "la otra forma lleva el gris en su material")
	if leaf_material != null:
		assert_eq(leaf_material.get_shader_parameter(&"color_matrix"), FlashGroup.get_projection(FlashGroup.from_filter_matrix(GREY_MATRIX)))
	assert_eq(other.self_modulate, Color.WHITE)


func test_grey_clip_without_groups_inside_is_still_a_group() -> void:
	var nodes := _nested([[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.COLOR_MATRIX),
		[[0, 1, 0.0]], _effect(FlashFilterData.Type.GLOW))
	# La línea de tiempo de «outer» tiene un resplandor (aunque no lo use): su contenido puede tener
	# grupos, así que reparte el gris. Sin efectos en la línea de tiempo, es un grupo.
	assert_false((nodes["outer"] as FlashClip).is_grouped())
	var root_timeline := _timeline(1, [["outer", [[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]]]])
	root_timeline.effects = [_effect(FlashFilterData.Type.COLOR_MATRIX)] as Array[FlashEffectData]
	var root := _clip("Root2", root_timeline, false)
	var outer := _clip("outer", _timeline(1, [["a", [[0, 1, 0.0]]]]), true)
	outer.add_child(_shape("a"))
	root.add_child(outer)
	_start(root)
	assert_true(outer.is_grouped(), "solo con formas, el gris se aplica al conjunto")
	assert_true(outer.get_spread_matrix().is_empty())


func test_group_inside_a_group_waits_until_the_outer_one_ends() -> void:
	# «outer» tiene desenfoque en los fotogramas 1 y 2; «inner», resplandor siempre.
	var nodes := _nested([[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0], [2, 1, 0.0]], _effect(FlashFilterData.Type.BLUR),
		[[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.GLOW))
	var root := nodes["root"] as FlashClip
	var outer := nodes["outer"] as FlashClip
	var inner := nodes["inner"] as FlashClip
	assert_true(outer.is_grouped())
	assert_false(inner.is_grouped(), "dentro de un grupo se dibuja sin su resplandor")
	assert_true(FlashGroup.find_nested_groups(root).is_empty(), "ningún grupo dentro de otro")
	FlashClip.advance_tree(root, 2)
	assert_false(outer.is_grouped(), "el de fuera ya no tiene efecto")
	assert_true(inner.is_grouped(), "el de dentro recupera su resplandor")
	assert_eq(inner.material.get_shader_parameter(&"group_matrix"), FlashGroup.get_projection(FlashGroup.IDENTITY))


func test_outer_group_that_starts_later_takes_the_inner_effect_away() -> void:
	# «outer» empieza sin efecto y tiene desenfoque desde el fotograma 2.
	var nodes := _nested([[0, 1, 0.0], [1, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.BLUR),
		[[0, 1, 0.0, Color.WHITE, Color(0, 0, 0, 0), 0]], _effect(FlashFilterData.Type.GLOW))
	var root := nodes["root"] as FlashClip
	var inner := nodes["inner"] as FlashClip
	assert_true(inner.is_grouped())
	FlashClip.advance_tree(root)
	assert_true((nodes["outer"] as FlashClip).is_grouped())
	assert_false(inner.is_grouped())
	assert_true(FlashGroup.find_nested_groups(root).is_empty(), "ningún grupo dentro de otro")
	var shape := nodes["shape"] as FlashShape
	assert_eq(shape.self_modulate, Color.WHITE)

#endregion
