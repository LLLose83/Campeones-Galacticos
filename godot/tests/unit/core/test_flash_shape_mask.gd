extends GutTest
## Máscaras de FlashShape que recortan con su rectángulo, dibujadas de verdad en un SubViewport.
## Godot borra el recorte de un canvas item cada vez que lo vuelve a dibujar; la máscara lo vuelve a
## poner (antes, las fichas de los aliens en reserva del HUD se veían enteras después de esconderse
## una vez). En headless no se dibuja nada y el script se salta: estas pruebas se pasan desde el
## panel de GUT del editor, que sí dibuja.

const SIZE := Vector2i(64, 64)
## Rectángulo de la máscara en el viewport, y el de su segunda variante.
const MASK_RECT := Rect2(8, 8, 24, 24)
const VARIANT_RECT := Rect2(36, 36, 20, 20)

var _viewport: SubViewport
var _holder: Node2D
var _mask: FlashShape


## Sin renderizador (headless) no se puede ver el recorte. Devuelve bool y no el texto del motivo:
## GDScript puede deducir que el método de GutTest devuelve bool y entonces no deja ampliarlo.
func should_skip_script() -> bool:
	return DisplayServer.get_name() == "headless"


## Un clip (_holder) con una máscara de rectángulo que contiene una imagen roja que llena el viewport.
func before_each() -> void:
	_viewport = SubViewport.new()
	_viewport.size = SIZE
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child_autofree(_viewport)
	_holder = Node2D.new()
	_viewport.add_child(_holder)
	_mask = FlashShape.new()
	_mask.texture = _texture(Color.WHITE)
	_mask.centered = false
	_mask.region_enabled = true
	_mask.region_rect = Rect2(Vector2.ZERO, MASK_RECT.size)
	_mask.offset = MASK_RECT.position
	_mask.variant_regions = [Rect2(Vector2.ZERO, MASK_RECT.size), Rect2(Vector2.ZERO, VARIANT_RECT.size)]
	_mask.variant_offsets = PackedVector2Array([MASK_RECT.position, VARIANT_RECT.position])
	_mask.is_mask = true
	_mask.rect_mask = true
	_holder.add_child(_mask)
	var content := Sprite2D.new()
	content.texture = _texture(Color.RED)
	content.centered = false
	_mask.add_child(content)


static func _texture(color: Color) -> ImageTexture:
	var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)


func _draw_frames(count: int) -> void:
	for i: int in count:
		await RenderingServer.frame_post_draw


## Comprueba que el rojo solo se ve dentro de [param clip_rect].
func _assert_clipped_to(clip_rect: Rect2, outside: Vector2i, context: String) -> void:
	var image := _viewport.get_texture().get_image()
	var inside_color := image.get_pixelv(Vector2i(clip_rect.get_center()))
	var outside_color := image.get_pixelv(outside)
	assert_true(inside_color.r > 0.9 and inside_color.a > 0.9, "%s: se ve dentro de la máscara (%s)" % [context, inside_color])
	assert_true(outside_color.a < 0.1, "%s: no se ve fuera de la máscara (%s)" % [context, outside_color])


func test_rect_mask_clips_its_children() -> void:
	await _draw_frames(3)
	assert_true(_mask.is_rect_clip())
	_assert_clipped_to(MASK_RECT, Vector2i(48, 48), "al empezar")


func test_rect_mask_still_clips_after_its_clip_is_shown_again() -> void:
	await _draw_frames(3)
	_holder.visible = false
	await _draw_frames(2)
	_holder.visible = true
	await _draw_frames(3)
	_assert_clipped_to(MASK_RECT, Vector2i(48, 48), "después de esconder y mostrar el clip")


func test_rect_mask_follows_its_variant() -> void:
	await _draw_frames(3)
	_mask.flash_set_variant(1)
	await _draw_frames(3)
	_assert_clipped_to(VARIANT_RECT, Vector2i(MASK_RECT.get_center()), "con la otra variante")
