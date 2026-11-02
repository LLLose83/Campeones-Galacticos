class_name FlashShape
extends Sprite2D
## Forma de Flash convertida (D-046): una imagen de una hoja con su desplazamiento.
##
## La herramienta de importación renderiza cada forma a la escala que necesita (2 = una unidad del
## escenario por píxel; más si algún clip la amplía) y [member texture_scale] la devuelve a su tamaño.
## Las formas que se transforman (morph) tienen una variante por cada paso que usa la línea de
## tiempo. Las formas no tienen filtros (Flash no lo permite); sí modo de fusión, cuando un clip de
## una sola forma le pasa el suyo (ver [FlashClip]).
##
## El color es el combinado con el de sus clips padres ([FlashGroup]): va en self_modulate (la
## multiplicación) y en el material (la suma y los modos de fusión que leen lo que hay detrás).

## Escala de la imagen respecto a las unidades del escenario (2 / zoom del render).
@export var texture_scale: float = 1.0
## Variantes (formas que se transforman): rectángulo en la hoja y desplazamiento de cada una.
@export var variant_regions: Array[Rect2] = []
@export var variant_offsets: PackedVector2Array = []
## La forma es una máscara: solo recorta a sus hijos y su color no cuenta (como en Flash).
@export var is_mask: bool = false

var _own_mult: Color = Color.WHITE
var _own_add: Color = Color(0, 0, 0, 0)
var _own_blend: FlashEffectData.Blend = FlashEffectData.Blend.NORMAL
var _parent_blend: FlashEffectData.Blend = FlashEffectData.Blend.NORMAL
var _blend: FlashEffectData.Blend = FlashEffectData.Blend.NORMAL
var _back_buffer: BackBufferCopy = null


func _ready() -> void:
	refresh_color()


func _notification(what: int) -> void:
	# La copia de pantalla se añade en diferido: si la forma se borra antes, se borra con ella.
	if what == NOTIFICATION_PREDELETE and _back_buffer != null and not _back_buffer.is_inside_tree():
		_back_buffer.free()
		_back_buffer = null


func flash_set_transform(value: Transform2D) -> void:
	transform = value * Transform2D(0.0, Vector2(texture_scale, texture_scale), 0.0, Vector2.ZERO)


## Transformación de color propia (la suma de 0 a 1; la de alfa se aplica como multiplicación).
func flash_set_color(mult: Color, add: Color) -> void:
	var new_mult := FlashGroup.fold_alpha(mult, add)
	var new_add := Color(add.r, add.g, add.b, 0.0)
	if new_mult == _own_mult and new_add == _own_add:
		return
	_own_mult = new_mult
	_own_add = new_add
	refresh_color()


func flash_set_effect(effect: FlashEffectData) -> void:
	var blend := effect.blend if effect != null else FlashEffectData.Blend.NORMAL
	if blend == _own_blend:
		return
	_own_blend = blend
	_update_blend()


## Modo de fusión que le pasa su clip padre cuando la forma es lo único que contiene.
func flash_set_parent_blend(blend: FlashEffectData.Blend) -> void:
	if blend == _parent_blend:
		return
	_parent_blend = blend
	_update_blend()


func flash_set_variant(variant: int) -> void:
	if variant < 0 or variant >= variant_regions.size():
		return
	region_rect = variant_regions[variant]
	offset = variant_offsets[variant]


## Recalcula el color con el de sus clips padres.
func refresh_color() -> void:
	if is_mask:
		self_modulate = Color.WHITE
		material = null
		return
	var colors := FlashGroup.chain(self, _own_mult, _own_add)
	self_modulate = colors[0]
	material = FlashShaders.get_leaf_material(_blend, colors[1])


func _update_blend() -> void:
	var blend := _own_blend if _own_blend != FlashEffectData.Blend.NORMAL else _parent_blend
	if blend == FlashEffectData.Blend.LAYER:
		blend = FlashEffectData.Blend.NORMAL
	if blend == _blend:
		return
	_blend = blend
	_update_back_buffer()
	refresh_color()


## Los modos que leen lo que hay detrás necesitan una copia de la pantalla justo antes de la forma
## (si no, leerían la copia que hace Godot antes de la primera forma que lee la pantalla). Se copia
## la pantalla entera: la copia de un rectángulo no funciona en el renderizador Compatibilidad
## (comprobado en Godot 4.7.2). La copia solo se hace mientras la forma está visible.
func _update_back_buffer() -> void:
	var reads := FlashShaders.leaf_blend_reads_screen(_blend)
	if reads and _back_buffer == null:
		_back_buffer = BackBufferCopy.new()
		_back_buffer.name = "%s_copy" % name
		_back_buffer.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		_back_buffer.visible = visible
		if is_inside_tree():
			_insert_back_buffer.call_deferred(_back_buffer)
		else:
			_insert_back_buffer(_back_buffer)
	elif not reads and _back_buffer != null:
		_back_buffer.queue_free()
		_back_buffer = null


func _insert_back_buffer(back_buffer: BackBufferCopy) -> void:
	var parent := get_parent()
	if parent == null or back_buffer != _back_buffer:
		return
	parent.add_child(back_buffer)
	parent.move_child(back_buffer, get_index())
	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)


func _on_visibility_changed() -> void:
	if _back_buffer != null:
		_back_buffer.visible = visible
