class_name FlashGroup
extends RefCounted
## Transformaciones de color y efectos de grupo de los clips convertidos (D-046).
##
## Color: Flash aplica a cada objeto su transformación de color (multiplicación y suma) y después
## las de sus clips padres, de dentro afuera. Aquí no se usa el modulate heredado de Godot (los
## nodos de Flash lo dejan en blanco): cada hoja (forma o texto) recibe la transformación combinada
## de ella y de sus clips padres hasta el primer clip dibujado como grupo, y el grupo aplica la suya
## y la de sus padres a la imagen de su contenido. Así un grupo dentro de un clip semitransparente
## no aplica la transparencia dos veces (Godot la aplicaría a los hijos y otra vez al grupo). El
## modulate de los nodos del juego que contienen los clips (por ejemplo, un fundido de pantalla) sí
## se hereda, una sola vez.
##
## Grupo: un clip o texto con filtros o con un modo de fusión se dibuja primero en una imagen
## aparte (el mecanismo de CanvasGroup, activado en el propio nodo con RenderingServer) y un
## sombreador la compone. Así no hacen falta nodos extra y se activa o desactiva según el fotograma.

## Margen extra del grupo, en píxeles de pantalla.
const EXTRA_MARGIN: float = 4.0


## Transformación de color combinada de [param node] (con la suya, [param mult] y [param add]) y de
## sus clips padres hasta el primer grupo. Devuelve [multiplicación, suma]; la suma de 0 a 1.
static func chain(node: Node, mult: Color, add: Color) -> PackedColorArray:
	var result_mult := mult
	var result_add := add
	var parent := node.get_parent()
	while parent != null:
		if parent is FlashClip:
			var clip := parent as FlashClip
			if clip.is_grouped():
				break
			var parent_mult := clip.get_color_mult()
			var parent_add := clip.get_color_add()
			result_add = Color(
				result_add.r * parent_mult.r + parent_add.r,
				result_add.g * parent_mult.g + parent_add.g,
				result_add.b * parent_mult.b + parent_add.b, 0.0)
			result_mult = result_mult * parent_mult
		elif not (parent is Node2D):
			break
		parent = parent.get_parent()
	return PackedColorArray([result_mult, result_add])


## Actualiza el color de lo que hay bajo [param node]: las hojas y los grupos, sin entrar en
## los grupos (su contenido no depende de lo que hay fuera de ellos).
static func refresh_subtree(node: Node) -> void:
	for child: Node in node.get_children():
		if child is FlashShape:
			(child as FlashShape).refresh_color()
		elif child is FlashText:
			(child as FlashText).refresh_color()
		elif child is FlashClip:
			var clip := child as FlashClip
			clip.refresh_color()
			if not clip.is_grouped():
				refresh_subtree(clip)
		elif child is Node2D:
			refresh_subtree(child)


## Activa o desactiva el dibujo como grupo de [param node] con el efecto [param effect].
static func set_grouped(node: CanvasItem, effect: FlashEffectData, grouped: bool) -> void:
	var canvas_item := node.get_canvas_item()
	if grouped:
		var margin := effect.get_extent() * FlashShaders.px_per_unit * 1.25 + EXTRA_MARGIN
		# fit_empty: un Node2D no dibuja nada propio; sin esto Godot no hace el grupo.
		RenderingServer.canvas_item_set_canvas_group_mode(canvas_item, RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, margin, true, margin, effect.needs_mipmaps())
		node.material = FlashShaders.get_group_material(effect)
		# clip_children no funciona con grupos por encima o por debajo (ver FlashShape.is_mask).
		demote_masks_above(node)
		demote_masks_below(node)
	else:
		RenderingServer.canvas_item_set_canvas_group_mode(canvas_item, RenderingServer.CANVAS_GROUP_MODE_DISABLED)
		# Godot 4.7.2 deja dibujado el rectángulo que añade fit_empty (se ve un rectángulo blanco).
		# Los nodos de Flash no dibujan nada propio, así que se borran sus órdenes de dibujo.
		RenderingServer.canvas_item_clear(canvas_item)
		node.material = null


## Pasa al material del grupo de [param node] su transformación de color combinada.
static func set_group_color(node: CanvasItem, colors: PackedColorArray) -> void:
	var material := node.material as ShaderMaterial
	if material == null:
		return
	material.set_shader_parameter(&"group_mult", colors[0])
	material.set_shader_parameter(&"group_add", colors[1])


## Multiplicación con la suma de alfa de Flash aplicada (Flash suma el alfa después de
## multiplicar; aquí se aproxima como multiplicación, igual en las zonas opacas).
static func fold_alpha(mult: Color, add: Color) -> Color:
	return Color(mult.r, mult.g, mult.b, clampf(mult.a + add.a, 0.0, 1.0))


static func is_zero_add(color: Color) -> bool:
	return is_zero_approx(color.r) and is_zero_approx(color.g) and is_zero_approx(color.b)


## true si algún antecesor de [param node] se dibuja como grupo.
static func is_inside_group(node: Node) -> bool:
	var current := node.get_parent()
	while current != null:
		if current is FlashClip and (current as FlashClip).is_grouped():
			return true
		if current is FlashText and (current as FlashText).is_grouped():
			return true
		current = current.get_parent()
	return false


## Las máscaras que recortan con clip_children por encima de [param node] pasan a recortar con su
## rectángulo (ver FlashShape.is_mask).
static func demote_masks_above(node: Node) -> void:
	var current := node.get_parent()
	while current != null:
		if current is FlashShape and (current as FlashShape).uses_clip_children():
			(current as FlashShape).demote_mask()
		current = current.get_parent()


## Lo mismo con las máscaras que hay debajo de [param node].
static func demote_masks_below(node: Node) -> void:
	for child: Node in node.get_children():
		if child is FlashShape and (child as FlashShape).uses_clip_children():
			(child as FlashShape).demote_mask()
		demote_masks_below(child)
