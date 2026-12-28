extends GutTest
## Grupos de dibujo de los clips de Flash, dibujados de verdad en un SubViewport (D-046, D-050,
## D-058): un grupo dentro de otro ya no deja un rectángulo blanco, el gris de un clip llega al grupo
## que tiene dentro, las formas con suma de color no se oscurecen y un resplandor girado no deja
## cuñas de su color alrededor. Incluye los botones de ataque y
## defensa bloqueados del HUD (Paralizado e Indefenso), donde se veía el rectángulo blanco. En
## headless no se dibuja nada y el script se salta: estas pruebas se pasan con run_all_tests desde
## el editor o en el panel de GUT, que sí dibujan.

const Helpers := preload("res://tests/unit/logic/battle_test_helpers.gd")

const SIZE := Vector2i(96, 96)
## Forma roja de 16 × 16 en el centro del viewport.
const SHAPE_RECT := Rect2(40, 40, 16, 16)
## Un punto dentro del rectángulo del grupo de dentro pero lejos del resplandor: debe quedar vacío.
const EMPTY_POINT := Vector2i(31, 31)
## Matriz de gris de los botones bloqueados del HUD.
const GREY_MATRIX: PackedFloat32Array = [
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.3086, 0.6094, 0.082, 0.0, 0.0,
	0.0, 0.0, 0.0, 1.0, 0.0,
]

var _viewport: SubViewport


## Sin renderizador (headless) no se ve nada. Devuelve bool y no el texto del motivo: GDScript puede
## deducir que el método de GutTest devuelve bool y entonces no deja ampliarlo.
func should_skip_script() -> bool:
	return DisplayServer.get_name() == "headless"


func before_each() -> void:
	FlashClock.reset(true)


func after_each() -> void:
	AudioManager.stop_all_sfx()
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)


#region Ayudas

func _make_viewport(size: Vector2i) -> void:
	_viewport = SubViewport.new()
	_viewport.size = size
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child_autofree(_viewport)


## Línea de tiempo de un fotograma con un hijo [param path] y, si se da, [param effect].
static func _timeline(path: String, effect: FlashEffectData = null, mult: Color = Color.WHITE, add: Color = Color(0, 0, 0, 0)) -> FlashTimelineData:
	var timeline := FlashTimelineData.new()
	timeline.slot_paths = [NodePath(path)] as Array[NodePath]
	timeline.slot_flags = PackedInt32Array([0])
	timeline.slot_key_start = PackedInt32Array([0, 1])
	timeline.key_frame = PackedInt32Array([0])
	timeline.key_instance = PackedInt32Array([1])
	timeline.key_transform = PackedFloat32Array([1.0, 0.0, 0.0, 1.0, 0.0, 0.0])
	timeline.key_color = PackedColorArray([mult, add])
	timeline.key_effect = PackedInt32Array([0 if effect != null else -1])
	timeline.key_variant = PackedInt32Array([0])
	if effect != null:
		timeline.effects = [effect] as Array[FlashEffectData]
	return timeline


static func _clip(node_name: String, timeline: FlashTimelineData, child: bool) -> FlashClip:
	var clip := FlashClip.new()
	clip.name = node_name
	clip.timeline = timeline
	clip.timeline_child = child
	return clip


static func _shape(node_name: String, color: Color, rect: Rect2) -> FlashShape:
	var image := Image.create_empty(int(rect.size.x), int(rect.size.y), false, Image.FORMAT_RGBA8)
	image.fill(color)
	var shape := FlashShape.new()
	shape.name = node_name
	shape.texture = ImageTexture.create_from_image(image)
	shape.centered = false
	shape.region_enabled = true
	shape.region_rect = Rect2(Vector2.ZERO, rect.size)
	shape.offset = rect.position
	return shape


static func _effect(filter_type: FlashFilterData.Type, blur: float = 4.0) -> FlashEffectData:
	var filter := FlashFilterData.new()
	filter.type = filter_type
	match filter_type:
		FlashFilterData.Type.COLOR_MATRIX:
			filter.matrix = GREY_MATRIX
		FlashFilterData.Type.GLOW:
			filter.blur = Vector2(blur, blur)
			filter.strength = 2.0
			filter.color = Color.GREEN
		FlashFilterData.Type.BLUR:
			filter.blur = Vector2(blur, blur)
	var effect := FlashEffectData.new()
	effect.filters = [filter] as Array[FlashFilterData]
	return effect


## Raíz → «outer» (con [param outer_effect]) → «inner» (con resplandor) → forma roja.
func _nested(outer_effect: FlashEffectData) -> FlashClip:
	_make_viewport(SIZE)
	var root := _clip("Root", _timeline("outer", outer_effect), false)
	var outer := _clip("outer", _timeline("inner", _effect(FlashFilterData.Type.GLOW)), true)
	var inner := _clip("inner", _timeline("a"), true)
	inner.add_child(_shape("a", Color.RED, SHAPE_RECT))
	outer.add_child(inner)
	root.add_child(outer)
	_viewport.add_child(root)
	return root


func _draw_frames(count: int) -> void:
	for i: int in count:
		await RenderingServer.frame_post_draw


## Proporción de píxeles casi blancos y opacos en [param rect] de [param image].
static func _white_ratio(image: Image, rect: Rect2) -> float:
	var area := Rect2i(rect).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	var white := 0
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			var pixel := image.get_pixel(x, y)
			if pixel.r > 0.93 and pixel.g > 0.93 and pixel.b > 0.93 and pixel.a > 0.9:
				white += 1
	return float(white) / float(maxi(area.get_area(), 1))


## Saturación media (máximo menos mínimo de los canales) de los píxeles opacos de [param rect].
static func _mean_saturation(image: Image, rect: Rect2) -> float:
	var area := Rect2i(rect).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	var total := 0.0
	var count := 0
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.9:
				total += maxf(pixel.r, maxf(pixel.g, pixel.b)) - minf(pixel.r, minf(pixel.g, pixel.b))
				count += 1
	return total / float(maxi(count, 1))

#endregion


func test_grey_clip_over_a_glowing_one_has_no_white_box() -> void:
	var root := _nested(_effect(FlashFilterData.Type.COLOR_MATRIX))
	await _draw_frames(4)
	assert_true(FlashGroup.find_nested_groups(root).is_empty())
	var image := _viewport.get_texture().get_image()
	var center := image.get_pixelv(Vector2i(SHAPE_RECT.get_center()))
	assert_almost_eq(center.r, 0.31, 0.06, "la forma roja se ve gris (%s)" % center)
	assert_almost_eq(center.g, center.r, 0.03, "gris: %s" % center)
	var empty := image.get_pixelv(EMPTY_POINT)
	assert_lt(empty.a, 0.1, "fuera de la forma y del resplandor no se ve nada (antes, blanco): %s" % empty)


func test_glowing_clip_inside_a_blurred_one_has_no_white_box() -> void:
	var root := _nested(_effect(FlashFilterData.Type.BLUR, 2.0))
	await _draw_frames(4)
	assert_true(FlashGroup.find_nested_groups(root).is_empty())
	var image := _viewport.get_texture().get_image()
	var center := image.get_pixelv(Vector2i(SHAPE_RECT.get_center()))
	assert_gt(center.r, 0.8, "la forma sigue roja: %s" % center)
	assert_lt(center.b, 0.2, "la forma sigue roja: %s" % center)
	var empty := image.get_pixelv(EMPTY_POINT)
	assert_lt(empty.a, 0.1, "fuera de la forma no se ve nada (antes, blanco): %s" % empty)


func test_color_add_does_not_darken_the_shape() -> void:
	_make_viewport(SIZE)
	var root := _clip("Root", _timeline("a", null, Color.WHITE, Color(0.1, 0.0, 0.0, 0.0)), false)
	root.add_child(_shape("a", Color(0.5, 0.5, 0.5, 1.0), SHAPE_RECT))
	_viewport.add_child(root)
	await _draw_frames(4)
	var center := _viewport.get_texture().get_image().get_pixelv(Vector2i(SHAPE_RECT.get_center()))
	assert_almost_eq(center.g, 0.5, 0.03, "el gris sigue al 50 %% (antes salía al 25 %%): %s" % center)
	assert_almost_eq(center.r, 0.6, 0.03, "con la suma de rojo: %s" % center)


func test_blocked_attack_and_defense_buttons_are_grey() -> void:
	_make_viewport(Vector2i(1920, 1080))
	var team_1: Array[AlienSpec] = [Helpers.player_alien(&"Pyronite", 6), Helpers.player_alien(&"Tetramand", 5)]
	var team_2: Array[AlienSpec] = [Helpers.rival_alien(&"Methanosian", 5)]
	var state := BattleEngine.new(Helpers.setup(team_1, team_2)).state
	var alien := state.side_1.get_active_alien()
	for effect_id: StringName in [&"Paralyze", &"Taunt"]:
		alien.effects.append(BattleEffect.create(AlienRegistry.get_effect(effect_id), 100, 100, 2, 2, BattleEffect.Source.SKILL, state))
	var provider := LocalInputProvider.new()
	var hud := BattleHud.new()
	_viewport.add_child(hud)
	hud.setup(state, provider)
	hud.battle_intro()
	var options: Array[PlayerAction] = [PlayerAction.use_item(&"Heal_1", 0), PlayerAction.swap(1)]
	provider.request_action(ActionRequest.new(ActionRequest.Kind.CHOOSE_ACTION, 1, options))
	FlashClip.advance_tree(hud, 30)
	await _draw_frames(4)
	assert_true(FlashGroup.find_nested_groups(hud).is_empty(), "ningún grupo dentro de otro")
	var image := _viewport.get_texture().get_image()
	for button: String in ["attack_btn", "defend_btn"]:
		var button_clip := hud.view.get_node_by_names("ActionsButtons/" + button) as FlashClip
		assert_eq(button_clip.get_current_label(), &"blocked", button)
		var shape := hud.view.get_node_by_names("ActionsButtons/%s/hitArea_mc" % button).get_child(0) as FlashShape
		var rect := shape.get_global_transform() * Rect2(shape.offset, shape.region_rect.size)
		assert_lt(_white_ratio(image, rect), 0.25, "%s: sin rectángulo blanco" % button)
		assert_lt(_mean_saturation(image, rect), 0.1, "%s: se ve gris" % button)
	var item_shape := hud.view.get_node_by_names("ActionsButtons/item_btn/hitArea_mc").get_child(0) as FlashShape
	var item_rect := item_shape.get_global_transform() * Rect2(item_shape.offset, item_shape.region_rect.size)
	assert_gt(_mean_saturation(image, item_rect), 0.2, "el botón de objetos sigue en color")


## Un clip con resplandor girado 34°, como el fuego de la cara de Pyronite en su cartel de ataque,
## delante de un fondo con desenfoque. Antes de D-058, Godot dibujaba el grupo con un rectángulo
## girado cuyas esquinas se salían de la zona preparada para él: allí el resplandor leía los mipmaps
## que dejó el fondo y pintaba cuñas de su color. Los cuatro puntos están en esas esquinas, lejos
## del resplandor de verdad.
func test_rotated_glow_leaves_no_wedges_around_it() -> void:
	_make_viewport(Vector2i(256, 256))
	# Las cuentas de los puntos usan el margen con 1 px por unidad, el de este viewport.
	FlashShaders.set_px_per_unit(1.0)
	var turned := Transform2D(deg_to_rad(34.0), Vector2.ONE, 0.0, Vector2(128, 128))
	var timeline := FlashTimelineData.new()
	timeline.slot_paths = [^"back", ^"front"] as Array[NodePath]
	timeline.slot_flags = PackedInt32Array([0, 0])
	timeline.slot_key_start = PackedInt32Array([0, 1, 2])
	timeline.key_frame = PackedInt32Array([0, 0])
	timeline.key_instance = PackedInt32Array([1, 2])
	timeline.key_transform = PackedFloat32Array([1.0, 0.0, 0.0, 1.0, 0.0, 0.0, turned.x.x, turned.x.y, turned.y.x, turned.y.y, turned.origin.x, turned.origin.y])
	timeline.key_color = PackedColorArray([Color.WHITE, Color(0, 0, 0, 0), Color.WHITE, Color(0, 0, 0, 0)])
	timeline.key_effect = PackedInt32Array([0, 1])
	timeline.key_variant = PackedInt32Array([0, 0])
	timeline.effects = [_effect(FlashFilterData.Type.BLUR, 12.0), _effect(FlashFilterData.Type.GLOW, 12.0)] as Array[FlashEffectData]
	var root := _clip("Root", timeline, false)
	var back := _clip("back", _timeline("bg"), true)
	back.add_child(_shape("bg", Color.BLUE, Rect2(0, 0, 256, 256)))
	var front := _clip("front", _timeline("a"), true)
	front.add_child(_shape("a", Color.RED, Rect2(-12, -12, 24, 24)))
	root.add_child(back)
	root.add_child(front)
	_viewport.add_child(root)
	await _draw_frames(4)
	assert_true(front.is_grouped() and back.is_grouped(), "los dos son grupos")
	assert_true(FlashGroup.uses_own_rect(front), "el clip girado dibuja su propio rectángulo")
	assert_false(FlashGroup.uses_own_rect(back), "el fondo, recto, usa el de Godot")
	var image := _viewport.get_texture().get_image()
	var center := image.get_pixel(128, 128)
	assert_gt(center.r, 0.8, "el cuadrado rojo se ve: %s" % center)
	var glow := image.get_pixelv(Vector2i((turned * Vector2(14, 0)).round()))
	assert_gt(glow.g, 0.25, "su resplandor verde se ve junto al borde: %s" % glow)
	for point: Vector2i in [Vector2i(52, 144), Vector2i(204, 112), Vector2i(112, 52), Vector2i(144, 204)]:
		var pixel := image.get_pixelv(point)
		assert_lt(pixel.g, 0.15, "en %s no hay cuña verde: %s" % [point, pixel])
		assert_gt(pixel.b, 0.8, "en %s se ve el fondo azul: %s" % [point, pixel])
