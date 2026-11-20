class_name FlashButton
extends BaseButton
## Zona activa de un botón de las pantallas convertidas (D-046): el «hitArea_mc» del original.
##
## En Flash, los botones eran clips con una forma invisible (hitArea_mc) que recibía el ratón. Aquí
## un botón transparente del tamaño de esa forma, hijo del clip, recibe el ratón, el teclado y el
## mando (principio 3: la interfaz traduce el uso de cada dispositivo en la misma acción). El foco
## hace de «ratón encima» y aceptar (ui_accept) de clic. Funciona mientras el clip se ve: el
## original ocultaba el hitArea_mc para desactivar el botón, y un nodo oculto no recibe nada.

## El ratón entra en el botón o el botón recibe el foco (MOUSE_OVER / ROLL_OVER del original).
signal hovered
## El ratón sale y el botón no tiene el foco, o al revés (MOUSE_OUT / ROLL_OUT).
signal unhovered

## Grupo de los nodos que deciden si los botones que contienen pueden recibir el foco: la vista de
## cada pantalla ([ScreenWidget]), que lo impide mientras tiene otra encima. El nodo del grupo lo
## indica con el metadato [constant FOCUS_BLOCKED_META].
const FOCUS_SCOPE_GROUP: StringName = &"flash_focus_scope"
const FOCUS_BLOCKED_META: StringName = &"flash_focus_blocked"

## El botón puede recibir el foco (teclado y mando) cuando nada lo impide. Los botones desactivados
## o que solo informan lo ponen a false.
var focusable: bool = true:
	set(value):
		focusable = value
		_apply_focus_mode()
## Algo de fuera impide que el botón reciba el foco (su pantalla tiene otra encima).
var focus_blocked: bool = false:
	set(value):
		focus_blocked = value
		_apply_focus_mode()

var _mouse_inside: bool = false
var _hover: bool = false


## Pone un botón en el hitArea_mc [param area] (un clip con formas) del tamaño de sus formas y lo
## devuelve. Si ya tiene uno, devuelve ese. Con [param plain] el botón no recibe el foco y deja el
## cursor normal (los botones que solo informan al pasar el ratón, o el fondo que cierra un menú).
static func attach(area: Node2D, plain: bool = false) -> FlashButton:
	for child: Node in area.get_children():
		if child is FlashButton:
			return child as FlashButton
	var button := FlashButton.new()
	button.name = "Button"
	var rect := local_rect(area)
	button.position = rect.position
	button.size = rect.size
	# Antes de entrar en el árbol: dentro de un clip volteado (escala negativa), Godot avisa de un
	# rectángulo negativo si se cambia el cursor con el botón ya colocado.
	if plain:
		button.focusable = false
		button.mouse_default_cursor_shape = Control.CURSOR_ARROW
	var scope := find_focus_scope(area)
	if scope != null:
		button.focus_blocked = scope.get_meta(FOCUS_BLOCKED_META, false)
	area.add_child(button)
	return button


## Nodo del grupo [constant FOCUS_SCOPE_GROUP] que contiene a [param node], o null.
static func find_focus_scope(node: Node) -> Node:
	var current := node
	while current != null:
		if current.is_in_group(FOCUS_SCOPE_GROUP):
			return current
		current = current.get_parent()
	return null


## Impide o permite el foco en todos los botones de [param scope] (un nodo que se añade al grupo
## [constant FOCUS_SCOPE_GROUP]); los botones que se creen después dentro de él nacen igual.
static func set_scope_blocked(scope: Node, blocked: bool) -> void:
	if not scope.is_in_group(FOCUS_SCOPE_GROUP):
		scope.add_to_group(FOCUS_SCOPE_GROUP)
	scope.set_meta(FOCUS_BLOCKED_META, blocked)
	_set_blocked_below(scope, blocked)


static func _set_blocked_below(node: Node, blocked: bool) -> void:
	if node is FlashButton:
		(node as FlashButton).focus_blocked = blocked
	for child: Node in node.get_children():
		_set_blocked_below(child, blocked)


## Rectángulo que ocupan las formas de [param area], en su espacio.
static func local_rect(area: Node2D) -> Rect2:
	var result := Rect2()
	var first := true
	for shape: FlashShape in _shapes(area):
		var to_area := area.get_global_transform().affine_inverse() * shape.get_global_transform() if area.is_inside_tree() else _relative_transform(area, shape)
		var box := to_area * Rect2(shape.offset, shape.region_rect.size)
		result = box if first else result.merge(box)
		first = false
	return result


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_update_hover)
	focus_exited.connect(_update_hover)
	visibility_changed.connect(_on_visibility_changed)


## true si el ratón está encima o el botón tiene el foco.
func is_hovered_or_focused() -> bool:
	return _hover


func _apply_focus_mode() -> void:
	var mode := Control.FOCUS_ALL if focusable and not focus_blocked else Control.FOCUS_NONE
	if mode == Control.FOCUS_NONE and is_inside_tree() and has_focus():
		release_focus()
	focus_mode = mode


func _on_mouse_entered() -> void:
	_mouse_inside = true
	_update_hover()


func _on_mouse_exited() -> void:
	_mouse_inside = false
	_update_hover()


func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		_mouse_inside = false
		_update_hover()


func _update_hover() -> void:
	var hover := is_visible_in_tree() and (_mouse_inside or has_focus())
	if hover == _hover:
		return
	_hover = hover
	if hover:
		hovered.emit()
	else:
		unhovered.emit()


static func _shapes(node: Node) -> Array[FlashShape]:
	var result: Array[FlashShape] = []
	for child: Node in node.get_children():
		if child is FlashShape:
			result.append(child as FlashShape)
		elif child is Node2D and not (child is FlashButton):
			result.append_array(_shapes(child))
	return result


## Transformación de [param node] respecto a su antecesor [param ancestor] (fuera del árbol).
static func _relative_transform(ancestor: Node2D, node: Node2D) -> Transform2D:
	var result := Transform2D.IDENTITY
	var current: Node = node
	while current != null and current != ancestor:
		if current is Node2D:
			result = (current as Node2D).transform * result
		current = current.get_parent()
	return result
