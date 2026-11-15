class_name FlashText
extends Node2D
## Texto dinámico de Flash convertido (TextField; D-046): un Label con la fuente que sustituye a la
## del original (D-045), colocado en la caja del texto.
##
## El código cambia el texto con [member text], como TextField.text. Una instancia nueva vuelve al
## texto inicial. Los filtros (resplandor, sombra…) se aplican al texto como en los clips: el nodo
## se dibuja como grupo. El color combinado con el de sus clips padres ([FlashGroup]) va en el
## Label o, si el texto es un grupo, en el material del grupo.
##
## En el original, algunos clips (los de la clase ContenedorTextosDinamicos) ponían al crearse en
## cada texto suyo el texto del juego cuya clave es el nombre del texto («ActionsMenuAttack» →
## «ATAQUE»). Esos textos guardan la clave en [member text_key] y empiezan con su traducción.

## Texto con el que empieza (el del original).
@export var initial_text: String = ""
## Clave del texto del juego con que empieza, si tiene (vacía si no). Si no hay texto con esa
## clave se usa [member initial_text], como en el original.
@export var text_key: StringName = &""

var text: String:
	get:
		return label.text if label != null else ""
	set(value):
		if label != null:
			label.text = value

var label: Label:
	get:
		if _label == null:
			_label = get_node_or_null(^"Label") as Label
		return _label

var _label: Label = null
var _own_mult: Color = Color.WHITE
var _own_add: Color = Color(0, 0, 0, 0)
var _effect: FlashEffectData = null
var _grouped: bool = false
## El efecto pide dibujar el texto como grupo (aunque no lo sea dentro de otro grupo; ver
## [FlashGroup]).
var _wants_group: bool = false


func _ready() -> void:
	if not text_key.is_empty():
		flash_reset()
	refresh_color()


func flash_reset() -> void:
	text = get_initial_text()


## Texto con el que empieza una instancia nueva: el del juego con la clave [member text_key] o, si
## no hay, el del original.
func get_initial_text() -> String:
	if not text_key.is_empty():
		var translated := tr(text_key)
		if translated != String(text_key):
			return translated
	return initial_text


func flash_set_transform(value: Transform2D) -> void:
	transform = value


func flash_set_color(mult: Color, add: Color) -> void:
	var new_mult := FlashGroup.fold_alpha(mult, add)
	var new_add := Color(add.r, add.g, add.b, 0.0)
	if new_mult == _own_mult and new_add == _own_add:
		return
	var translucency_changed := (new_mult.a < 0.999) != (_own_mult.a < 0.999)
	_own_mult = new_mult
	_own_add = new_add
	if translucency_changed and _effect != null:
		_update_group()
	refresh_color()


func flash_set_effect(effect: FlashEffectData) -> void:
	if effect == _effect:
		return
	_effect = effect
	_update_group()
	refresh_color()


func is_grouped() -> bool:
	return _grouped


## Recalcula el color con el de sus clips padres.
func refresh_color() -> void:
	if label == null:
		return
	if _grouped:
		FlashGroup.set_group_color(self, FlashGroup.chain(self, _own_mult, _own_add))
		label.self_modulate = Color.WHITE
		label.material = null
		return
	var colors := FlashGroup.chain_diagonal(self, _own_mult, _own_add)
	if not colors.is_empty():
		label.self_modulate = colors[0]
		label.material = FlashShaders.get_leaf_material(FlashEffectData.Blend.NORMAL, colors[1])
	else:
		# Un clip de encima reparte una matriz de color (ver FlashGroup).
		label.self_modulate = Color.WHITE
		label.material = FlashShaders.get_leaf_matrix_material(FlashEffectData.Blend.NORMAL, FlashGroup.chain(self, _own_mult, _own_add))


## Vuelve a decidir si se dibuja como grupo, cuando un clip de encima empieza o deja de serlo
## (dentro de un grupo no puede serlo; ver [FlashGroup]).
func flash_refresh_group() -> void:
	var grouped := _wants_group and FlashGroup.get_group_ancestor(self) == null
	if grouped == _grouped:
		return
	_grouped = grouped
	FlashGroup.set_grouped(self, _effect, grouped)
	refresh_color()


func _update_group() -> void:
	_wants_group = _effect != null and _effect.needs_group(_own_mult.a < 0.999)
	var grouped := _wants_group and FlashGroup.get_group_ancestor(self) == null
	if grouped == _grouped and not grouped:
		return
	_grouped = grouped
	FlashGroup.set_grouped(self, _effect, grouped)
