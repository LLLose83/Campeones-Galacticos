class_name ScreenModifier
extends RefCounted
## Imagen de lo que hay detrás de una ventana, desenfocada: porta view.ScreenModifier del original
## (hito 6, D-051).
##
## El original copiaba el juego a un mapa de bits ([method capture_background]), lo ponía dentro
## de la ventana (en su clip «blurContainer») y animaba sobre él un filtro de desenfoque de 3 px
## ([method blur_bitmap]) y, en la pantalla de derrota, una matriz de color en blanco y negro. Lo
## que se ve detrás de una ventana es, por tanto, una imagen fija.
##
## Aquí la imagen es la última que dibujó la ventana del juego, y el desenfoque es el mismo filtro
## de las pantallas convertidas ([FlashFilterData], D-046), sobre un nodo dibujado como grupo.

## Desenfoque del original (blurX y blurY), en píxeles de Flash, y su calidad.
const BLUR_SIZE: float = 3.0
const BLUR_QUALITY: int = 3
## El desenfoque animado avanza en pasos de este tamaño (píxeles de Flash): así solo hay unos pocos
## efectos distintos, que se reutilizan.
const BLUR_STEP: float = 0.25

## Blanco y negro de la pantalla de derrota: TweenMax con colorMatrixFilter {contrast: 1.2,
## saturation: 0}. El contraste de TweenMax suma 0,01 (1,21) alrededor del gris 128, y la
## saturación 0 deja la luminancia con los pesos de TweenMax. TweenMax interpola cada número de la
## matriz, así que a medio camino el color es la mezcla de los dos.
const BW_CONTRAST: float = 1.21
const BW_LUMINANCE: Vector3 = Vector3(0.212671, 0.71516, 0.072169)

## Efecto de desenfoque de cada paso (ver [constant BLUR_STEP]).
static var _blur_effects: Dictionary[int, FlashEffectData] = {}
static var _bw_shader_cache: Shader = null


## Imagen fija de lo que se ve, lista para añadirla a un clip de la ventana.
class Snapshot:
	extends Node2D

	var _sprite: Sprite2D = null
	var _blur: float = 0.0
	var _step: int = 0
	var _blur_set: bool = false
	var _tween: Tween = null
	var _grouped: bool = false
	var _bw_amount: float = 0.0
	var _bw_tween: Tween = null

	func _init(texture: Texture2D, pixel_to_canvas: Transform2D) -> void:
		name = "BackgroundSnapshot"
		_sprite = Sprite2D.new()
		_sprite.name = "Image"
		_sprite.centered = false
		_sprite.texture = texture
		_sprite.set_meta(&"pixel_to_canvas", pixel_to_canvas)
		add_child(_sprite)

	func _ready() -> void:
		# La imagen ocupa en la pantalla el mismo sitio que cuando se copió.
		_sprite.global_transform = _sprite.get_meta(&"pixel_to_canvas")

	## Desenfoque actual, en píxeles de Flash.
	func get_blur() -> float:
		return _blur

	func set_blur(value: float) -> void:
		var step := roundi(maxf(value, 0.0) / BLUR_STEP)
		if step == _step and _blur_set:
			return
		_blur_set = true
		_step = step
		_blur = step * BLUR_STEP
		var effect := ScreenModifier._blur_effect(step)
		var grouped := effect != null
		if grouped or _grouped:
			FlashGroup.set_grouped(self, effect, grouped)
		_grouped = grouped

	## Lleva el desenfoque hasta [param target] en [param seconds] segundos y después llama a
	## [param on_complete].
	func tween_blur(target: float, seconds: float, on_complete: Callable = Callable()) -> void:
		stop_tween()
		if seconds <= 0.0 or not is_inside_tree():
			set_blur(target)
			if on_complete.is_valid():
				on_complete.call()
			return
		_tween = create_tween()
		_tween.tween_method(set_blur, _blur, target, seconds)
		if on_complete.is_valid():
			_tween.finished.connect(on_complete)

	func stop_tween() -> void:
		if _tween != null:
			_tween.kill()
			_tween = null

	## Cuánto está en blanco y negro (0: nada; 1: del todo).
	func get_black_and_white() -> float:
		return _bw_amount

	func set_black_and_white(value: float) -> void:
		_bw_amount = clampf(value, 0.0, 1.0)
		if _bw_amount <= 0.0:
			_sprite.material = null
			return
		if _sprite.material == null:
			var bw_material := ShaderMaterial.new()
			bw_material.shader = ScreenModifier._bw_shader()
			_sprite.material = bw_material
		(_sprite.material as ShaderMaterial).set_shader_parameter(&"amount", _bw_amount)

	## Lleva el blanco y negro hasta [param target] en [param seconds] segundos.
	func tween_black_and_white(target: float, seconds: float) -> void:
		if _bw_tween != null:
			_bw_tween.kill()
			_bw_tween = null
		if seconds <= 0.0 or not is_inside_tree():
			set_black_and_white(target)
			return
		_bw_tween = create_tween()
		_bw_tween.tween_method(set_black_and_white, _bw_amount, target, seconds)


## Efecto con un desenfoque de [param step] pasos, o null si no llega a desenfocar nada.
static func _blur_effect(step: int) -> FlashEffectData:
	if _blur_effects.has(step):
		return _blur_effects[step]
	var filter := FlashFilterData.new()
	filter.type = FlashFilterData.Type.BLUR
	filter.blur = Vector2.ONE * step * BLUR_STEP * StageFrame.ORIGINAL_TO_STAGE
	filter.passes = BLUR_QUALITY
	var effect: FlashEffectData = null
	if not filter.is_identity():
		effect = FlashEffectData.new()
		effect.filters = [filter]
	_blur_effects[step] = effect
	return effect


## Copia lo que se ve ahora en la ventana de [param node] (CaptureBackground). Devuelve null si no
## hay imagen (por ejemplo, sin pantalla, en las pruebas, o en un viewport que no se dibuja).
static func capture_background(node: Node) -> Snapshot:
	if node == null or not node.is_inside_tree():
		return null
	var viewport := node.get_viewport()
	if viewport == null or DisplayServer.get_name() == "headless":
		return null
	if viewport is SubViewport and (viewport as SubViewport).render_target_update_mode == SubViewport.UPDATE_DISABLED:
		return null
	var image := viewport.get_texture().get_image()
	if image == null or image.is_empty():
		return null
	var texture := ImageTexture.create_from_image(image)
	# Un píxel de la imagen es un píxel de la ventana: se deshace el estiramiento del lienzo.
	return Snapshot.new(texture, viewport.get_stretch_transform().affine_inverse())


## Sombreador del blanco y negro (ver [constant BW_CONTRAST]).
static func _bw_shader() -> Shader:
	if _bw_shader_cache == null:
		_bw_shader_cache = Shader.new()
		_bw_shader_cache.code = """shader_type canvas_item;
uniform float amount = 0.0;
void fragment() {
	float luminance = dot(COLOR.rgb, vec3(%f, %f, %f));
	vec3 grey = vec3(clamp(%f * luminance + %f, 0.0, 1.0));
	COLOR.rgb = mix(COLOR.rgb, grey, amount);
}
""" % [BW_LUMINANCE.x, BW_LUMINANCE.y, BW_LUMINANCE.z, BW_CONTRAST, 128.0 * (1.0 - BW_CONTRAST) / 255.0]
	return _bw_shader_cache


## Pone la imagen en blanco y negro, con más contraste, en [param seconds] segundos (BWBitmap).
static func bw_bitmap(snapshot: Snapshot, seconds: float = 1.0) -> void:
	if snapshot != null:
		snapshot.tween_black_and_white(1.0, seconds)


## Le devuelve el color en [param seconds] segundos (UnBWBitmap).
static func un_bw_bitmap(snapshot: Snapshot, seconds: float = 0.6) -> void:
	if snapshot != null:
		snapshot.tween_black_and_white(0.0, seconds)


## Desenfoca la imagen en [param seconds] segundos (BlurBitmap).
static func blur_bitmap(snapshot: Snapshot, seconds: float = 1.0) -> void:
	if snapshot != null:
		snapshot.tween_blur(BLUR_SIZE, seconds)


## Quita el desenfoque en [param seconds] segundos, llama a [param extra_function] y oculta la
## imagen (UnBlurBitmap y HideBitmap).
static func un_blur_bitmap(snapshot: Snapshot, seconds: float = 0.6, extra_function: Callable = Callable()) -> void:
	if snapshot == null:
		return
	snapshot.tween_blur(0.0, seconds, _hide_bitmap.bind(snapshot, extra_function))


static func _hide_bitmap(snapshot: Snapshot, extra_function: Callable) -> void:
	if is_instance_valid(snapshot):
		snapshot.visible = false
	if extra_function.is_valid():
		extra_function.call()
