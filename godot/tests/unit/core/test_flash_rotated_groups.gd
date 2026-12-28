extends GutTest
## Grupos de dibujo girados (D-058). Un clip o texto con filtros que está girado o sesgado en la
## pantalla dibuja su propio rectángulo de grupo: el de su contenido más el margen del efecto. Godot
## ajustaba el rectángulo a lo que el grupo ocupa en la pantalla, pero lo dibujaba girado con el
## nodo, así que sus esquinas se salían de la zona preparada para el grupo. Así salían las cuñas
## naranjas junto a la cara de Pyronite en su cartel de ataque. Estas pruebas no dibujan nada; la
## que dibuja está en test_flash_group_render.gd.

const PYRONITE_FACE := "res://assets/sprites/ui/battlehud/art/attack_face/pyronite.tscn"
## Los dos clips del fuego de la cara de Pyronite: tienen un resplandor naranja y están girados 34°
## y 11°.
const PYRONITE_FLAMES: Array[NodePath] = [^"d1_clip163", ^"d60_clip163"]


func before_each() -> void:
	FlashClock.reset(true)


func after_each() -> void:
	await get_tree().process_frame
	FlashClock.reset(false)


#region Ayudas

## Línea de tiempo de un fotograma con un hijo [param path], con la transformación [param transform]
## y, si se da, el efecto [param effect].
static func _timeline(path: String, transform: Transform2D = Transform2D.IDENTITY, effect: FlashEffectData = null) -> FlashTimelineData:
	var timeline := FlashTimelineData.new()
	timeline.slot_paths = [NodePath(path)] as Array[NodePath]
	timeline.slot_flags = PackedInt32Array([0])
	timeline.slot_key_start = PackedInt32Array([0, 1])
	timeline.key_frame = PackedInt32Array([0])
	timeline.key_instance = PackedInt32Array([1])
	timeline.key_transform = PackedFloat32Array([transform.x.x, transform.x.y, transform.y.x, transform.y.y, transform.origin.x, transform.origin.y])
	timeline.key_color = PackedColorArray([Color.WHITE, Color(0, 0, 0, 0)])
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


static func _shape(node_name: String, rect: Rect2) -> FlashShape:
	var image := Image.create_empty(int(rect.size.x), int(rect.size.y), false, Image.FORMAT_RGBA8)
	image.fill(Color.RED)
	var shape := FlashShape.new()
	shape.name = node_name
	shape.texture = ImageTexture.create_from_image(image)
	shape.centered = false
	shape.region_enabled = true
	shape.region_rect = Rect2(Vector2.ZERO, rect.size)
	shape.offset = rect.position
	return shape


static func _glow(blur: float) -> FlashEffectData:
	var filter := FlashFilterData.new()
	filter.type = FlashFilterData.Type.GLOW
	filter.blur = Vector2(blur, blur)
	filter.strength = 2.0
	filter.color = Color.GREEN
	var effect := FlashEffectData.new()
	effect.filters = [filter] as Array[FlashFilterData]
	return effect


## Raíz → «front» (con resplandor, girado [param angle] y en (128, 128)) → cuadrado de 24 × 24
## centrado en su origen.
func _scene(angle: float) -> FlashClip:
	var turned := Transform2D(angle, Vector2.ONE, 0.0, Vector2(128, 128))
	var root := _clip("Root", _timeline("front", turned, _glow(12.0)), false)
	var front := _clip("front", _timeline("a"), true)
	front.add_child(_shape("a", Rect2(-12, -12, 24, 24)))
	root.add_child(front)
	add_child_autofree(root)
	FlashClip.advance_tree(root, 1)
	FlashGroup.update_group_geometry()
	return root


static func _sprite(size: Vector2) -> Sprite2D:
	var image := Image.create_empty(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	return sprite

#endregion


func test_axis_aligned_transforms() -> void:
	assert_true(FlashGroup.is_axis_aligned(Transform2D.IDENTITY), "sin transformación")
	assert_true(FlashGroup.is_axis_aligned(Transform2D(0.0, Vector2(3.0, 0.5), 0.0, Vector2(10, 20))), "escalado")
	assert_true(FlashGroup.is_axis_aligned(Transform2D(0.0, Vector2(-1.0, 1.0), 0.0, Vector2.ZERO)), "volteado")
	assert_false(FlashGroup.is_axis_aligned(Transform2D(deg_to_rad(34.0), Vector2(3.39, 3.39), 0.0, Vector2.ZERO)), "girado (el fuego de Pyronite)")
	assert_false(FlashGroup.is_axis_aligned(Transform2D(deg_to_rad(-1.2), Vector2.ONE, 0.0, Vector2.ZERO)), "girado un poco (textos del HUD)")
	assert_false(FlashGroup.is_axis_aligned(Transform2D(0.0, Vector2.ONE, 0.3, Vector2.ZERO)), "sesgado")


func test_local_margin_reaches_the_margin_on_screen() -> void:
	var turned := Transform2D(deg_to_rad(34.0), Vector2(3.39, 3.39), 0.0, Vector2(100, 50))
	var margin := FlashGroup.local_margin(turned, 20.0)
	assert_gte(margin * 3.39, 20.0, "en la pantalla llega a los 20 px")
	assert_lt(margin * 3.39, 30.0, "sin pasarse mucho")
	var squashed := Transform2D(0.0, Vector2(4.0, 1.0), 0.0, Vector2.ZERO)
	assert_gte(FlashGroup.local_margin(squashed, 8.0), 8.0, "cuenta la escala más pequeña")


func test_content_rect_covers_what_is_drawn() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var holder := Node2D.new()
	holder.position = Vector2(50, 40)
	holder.rotation = deg_to_rad(30.0)
	root.add_child(holder)
	holder.add_child(_sprite(Vector2(20, 10)))
	var hidden := _sprite(Vector2(500, 500))
	hidden.visible = false
	holder.add_child(hidden)
	var label := Label.new()
	label.position = Vector2(-30, 0)
	label.size = Vector2(10, 10)
	root.add_child(label)
	var expected := (holder.transform * Rect2(0, 0, 20, 10)).merge(Rect2(label.position, label.size))
	var rect := FlashGroup.content_rect(root)
	assert_almost_eq(rect.position, expected.position, Vector2(0.01, 0.01), "la forma girada y el texto")
	assert_almost_eq(rect.size, expected.size, Vector2(0.01, 0.01), "lo oculto no cuenta")


func test_rotated_glowing_clip_draws_its_own_rect() -> void:
	var root := _scene(deg_to_rad(34.0))
	var front := root.get_node(^"front") as FlashClip
	assert_true(front.is_grouped(), "el resplandor lo dibuja como grupo")
	assert_true(FlashGroup.uses_own_rect(front), "girado: dibuja su propio rectángulo")
	var content := FlashGroup.content_rect(front)
	assert_almost_eq(content.size, Vector2(24, 24), Vector2(0.01, 0.01), "su contenido es el cuadrado")
	var margin := FlashGroup.local_margin(FlashGroup.screen_transform(front), FlashGroup.group_margin(_glow(12.0)))
	var own := FlashGroup.get_own_rect(front)
	assert_almost_eq(own.position, content.grow(margin).position, Vector2(0.01, 0.01), "el cuadrado más el margen del resplandor")
	assert_almost_eq(own.size, content.grow(margin).size, Vector2(0.01, 0.01), "el cuadrado más el margen del resplandor")


func test_straight_glowing_clip_keeps_the_rect_of_godot() -> void:
	var root := _scene(0.0)
	var front := root.get_node(^"front") as FlashClip
	assert_true(front.is_grouped(), "el resplandor lo dibuja como grupo")
	assert_false(FlashGroup.uses_own_rect(front), "recto: como antes, Godot ajusta el rectángulo")
	assert_eq(FlashGroup.get_own_rect(front), Rect2())


func test_group_follows_the_turn_of_its_parents() -> void:
	var root := _scene(0.0)
	var front := root.get_node(^"front") as FlashClip
	root.rotation = deg_to_rad(20.0)
	FlashGroup.update_group_geometry()
	assert_true(FlashGroup.uses_own_rect(front), "su padre lo gira: dibuja su rectángulo")
	root.rotation = 0.0
	FlashGroup.update_group_geometry()
	assert_false(FlashGroup.uses_own_rect(front), "recto otra vez: vuelve al de Godot")


func test_ungrouping_forgets_the_own_rect() -> void:
	var root := _scene(deg_to_rad(34.0))
	var front := root.get_node(^"front") as FlashClip
	assert_true(FlashGroup.uses_own_rect(front))
	FlashGroup.set_grouped(front, _glow(12.0), false)
	assert_false(FlashGroup.uses_own_rect(front), "sin grupo no hay rectángulo propio")
	assert_eq(FlashGroup.get_own_rect(front), Rect2())


func test_rotated_glowing_text_draws_its_own_rect() -> void:
	var text := FlashText.new()
	text.name = "Text"
	var label := Label.new()
	label.name = "Label"
	label.text = "PYRONITE"
	label.size = Vector2(200, 40)
	text.add_child(label)
	text.rotation = deg_to_rad(-2.5)
	add_child_autofree(text)
	text.flash_set_effect(_glow(6.0))
	FlashGroup.update_group_geometry()
	assert_true(text.is_grouped(), "el texto con resplandor es un grupo")
	assert_true(FlashGroup.uses_own_rect(text), "girado: dibuja su propio rectángulo")
	assert_true(FlashGroup.get_own_rect(text).encloses(Rect2(label.position, label.size)), "cubre el texto")


func test_pyronite_attack_face_flames_draw_their_own_rect() -> void:
	var face := (load(PYRONITE_FACE) as PackedScene).instantiate() as FlashClip
	add_child_autofree(face)
	FlashClip.advance_tree(face, 1)
	FlashGroup.update_group_geometry()
	for path: NodePath in PYRONITE_FLAMES:
		var flame := face.get_node(path) as FlashClip
		assert_true(flame.is_grouped(), "%s: el fuego tiene su resplandor naranja" % path)
		assert_true(FlashGroup.uses_own_rect(flame), "%s: está girado y dibuja su propio rectángulo" % path)
		var content := FlashGroup.content_rect(flame)
		assert_true(content.has_area(), "%s: dibuja el fuego" % path)
		assert_true(FlashGroup.get_own_rect(flame).encloses(content), "%s: su rectángulo cubre el fuego" % path)
