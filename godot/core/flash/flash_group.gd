class_name FlashGroup
extends RefCounted
## Transformaciones de color y efectos de grupo de los clips convertidos (D-046, D-050).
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
##
## Grupos anidados (D-050): Godot 4.7.2 no dibuja un grupo dentro de otro. En el renderizador
## Compatibilidad, el de dentro se dibuja mientras se llena la imagen del de fuera y lee una imagen
## blanca: se ve un rectángulo blanco. Por eso:
## - Un clip cuyo efecto solo es una matriz de color ([method FlashEffectData.is_color_only]) y
##   que puede tener grupos dentro no se dibuja como grupo: reparte la matriz en la transformación
##   de color de lo que contiene (formas, textos y grupos de dentro). Es el caso de los botones de
##   ataque y defensa bloqueados del HUD (gris sobre un texto con resplandor).
## - En los demás casos, un clip o texto que está dentro de un grupo no se dibuja como grupo: se
##   dibuja sin sus filtros mientras el de fuera lo sea, y vuelve a tenerlos cuando el de fuera deja
##   de serlo. Pasa en la luz del escenario 2, un instante cada 6,5 s.
##
## Grupos girados (D-058): Godot ajusta el rectángulo de un grupo (fit_empty) a lo que ocupa en la
## pantalla, pero lo dibuja girado con el nodo, así que sus esquinas se salen de la zona que prepara
## para el grupo. Ahí los desenfoques y resplandores leían mipmaps viejos de otros dibujos (las cuñas
## naranjas junto a la cara de Pyronite en su cartel de ataque). Un clip o texto girado o sesgado
## dibuja su propio rectángulo, el de su contenido más el margen del efecto, y Godot prepara la zona
## que ocupa ese rectángulo. Los grupos rectos siguen como antes.

## Margen extra del grupo, en píxeles de pantalla.
const EXTRA_MARGIN: float = 4.0

## Transformación de color que no cambia nada: matriz de 4 × 5 por filas (rojo, verde, azul y alfa;
## la última columna es la suma, de 0 a 1), sobre colores sin premultiplicar. Así son todas las
## transformaciones de color de esta clase.
const IDENTITY: PackedFloat32Array = [
	1.0, 0.0, 0.0, 0.0, 0.0,
	0.0, 1.0, 0.0, 0.0, 0.0,
	0.0, 0.0, 1.0, 0.0, 0.0,
	0.0, 0.0, 0.0, 1.0, 0.0,
]

## Grupos activos (por id de instancia del nodo), para revisar antes de cada fotograma si están
## girados ([method update_group_geometry]).
static var _active: Dictionary[int, GroupGeometry] = {}
## Conexión con RenderingServer.frame_pre_draw (se crea con el primer grupo).
static var _hook: FrameHook = null


## Cómo dibuja su grupo un nodo: con el rectángulo que ajusta Godot o con el suyo (D-058).
class GroupGeometry:
	extends RefCounted

	var node_ref: WeakRef = null
	var effect: FlashEffectData = null
	## Margen del grupo con el que se configuró, en píxeles de pantalla.
	var margin: float = -1.0
	## El grupo dibuja su propio rectángulo ([member rect], en las coordenadas del nodo).
	var own_rect: bool = false
	var rect: Rect2 = Rect2()


## Llama a [method FlashGroup.update_group_geometry] antes de dibujar cada fotograma, cuando ya han
## avanzado todos los clips.
class FrameHook:
	extends RefCounted

	func on_frame_pre_draw() -> void:
		FlashGroup.update_group_geometry()


## Transformación de color combinada de [param node] (con la suya, [param mult] y [param add]) y de
## sus clips padres hasta el primer grupo, con las matrices que reparten los clips de por medio.
static func chain(node: Node, mult: Color, add: Color) -> PackedFloat32Array:
	var colors := chain_diagonal(node, mult, add)
	if not colors.is_empty():
		return from_mult_add(colors[0], colors[1])
	var result := from_mult_add(mult, add)
	var parent := node.get_parent()
	while parent != null:
		if parent is FlashClip:
			var clip := parent as FlashClip
			if clip.is_grouped():
				break
			var spread := clip.get_spread_matrix()
			if not spread.is_empty():
				result = compose(spread, result)
			result = compose(from_mult_add(clip.get_color_mult(), clip.get_color_add()), result)
		elif not (parent is Node2D):
			break
		parent = parent.get_parent()
	return result


## Lo mismo que [method chain] en el caso habitual, sin ninguna matriz repartida por encima: basta
## con multiplicar y sumar por canal, y es más rápido. Devuelve [multiplicación, suma] (la suma de 0
## a 1) o, si por encima hay una matriz repartida, un arreglo vacío (hay que usar chain).
static func chain_diagonal(node: Node, mult: Color, add: Color) -> PackedColorArray:
	var result_mult := mult
	var result_add := add
	var parent := node.get_parent()
	while parent != null:
		if parent is FlashClip:
			var clip := parent as FlashClip
			if clip.is_grouped():
				break
			if not clip.get_spread_matrix().is_empty():
				return PackedColorArray()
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
## los grupos (su contenido no depende de lo que hay fuera de ellos). También lo que recorta una
## máscara, que cuelga de la forma (en su «MaskContent»): hasta el 2026-11-21 no se entraba, y lo
## enmascarado se quedaba con el color que tenían los clips de encima al crearse (las caras
## pequeñas de la pantalla VS, puestas mientras la pantalla aparecía desde transparente, no se
## veían).
static func refresh_subtree(node: Node) -> void:
	for child: Node in node.get_children():
		if child is FlashShape:
			(child as FlashShape).refresh_color()
			if child.get_child_count() > 0:
				refresh_subtree(child)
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
	var id := node.get_instance_id()
	if grouped:
		var geometry: GroupGeometry = _active.get(id)
		if geometry == null:
			geometry = GroupGeometry.new()
			geometry.node_ref = weakref(node)
			_active[id] = geometry
		geometry.effect = effect
		node.material = FlashShaders.get_group_material(effect)
		_apply_geometry(node, geometry, true)
		# clip_children no funciona con grupos por encima o por debajo (ver FlashShape.is_mask).
		demote_masks_above(node)
		demote_masks_below(node)
		_ensure_hook()
	else:
		_active.erase(id)
		RenderingServer.canvas_item_set_canvas_group_mode(canvas_item, RenderingServer.CANVAS_GROUP_MODE_DISABLED)
		# Godot 4.7.2 deja dibujado el rectángulo que añade fit_empty (se ve un rectángulo blanco).
		# Los nodos de Flash no dibujan nada propio, así que se borran sus órdenes de dibujo (también
		# el rectángulo propio de un grupo girado, D-058).
		RenderingServer.canvas_item_clear(canvas_item)
		node.material = null


## Margen del grupo de un efecto, en píxeles de pantalla: lo que llegan sus filtros fuera del
## contenido, con holgura.
static func group_margin(effect: FlashEffectData) -> float:
	return effect.get_extent() * FlashShaders.px_per_unit * 1.25 + EXTRA_MARGIN


## Pasa al material del grupo de [param node] su transformación de color combinada (la de
## [method chain]).
static func set_group_color(node: CanvasItem, color: PackedFloat32Array) -> void:
	var material := node.material as ShaderMaterial
	if material == null:
		return
	material.set_shader_parameter(&"group_matrix", get_projection(color))
	material.set_shader_parameter(&"group_offset", get_offset(color))


## Multiplicación con la suma de alfa de Flash aplicada (Flash suma el alfa después de
## multiplicar; aquí se aproxima como multiplicación, igual en las zonas opacas).
static func fold_alpha(mult: Color, add: Color) -> Color:
	return Color(mult.r, mult.g, mult.b, clampf(mult.a + add.a, 0.0, 1.0))


static func is_zero_add(color: Color) -> bool:
	return is_zero_approx(color.r) and is_zero_approx(color.g) and is_zero_approx(color.b)


## true si algún antecesor de [param node] se dibuja como grupo.
static func is_inside_group(node: Node) -> bool:
	return get_group_ancestor(node) != null


## El clip o texto más cercano por encima de [param node] que se dibuja como grupo, o null.
static func get_group_ancestor(node: Node) -> Node2D:
	var current := node.get_parent()
	while current != null:
		if current is FlashClip and (current as FlashClip).is_grouped():
			return current as Node2D
		if current is FlashText and (current as FlashText).is_grouped():
			return current as Node2D
		current = current.get_parent()
	return null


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

#region Grupos girados (D-058)

## Revisa los grupos activos antes de dibujar el fotograma, cuando ya han avanzado todos los clips:
## un grupo que empieza o deja de estar girado cambia de rectángulo, y uno girado ajusta el suyo a
## lo que dibuja ahora su contenido. Lo llama [FrameHook]; las pruebas pueden llamarlo directamente.
static func update_group_geometry() -> void:
	var gone: Array[int] = []
	for id: int in _active:
		var geometry := _active[id]
		var node := geometry.node_ref.get_ref() as CanvasItem
		if node == null:
			gone.append(id)
			continue
		if not node.is_inside_tree() or not node.is_visible_in_tree():
			continue
		_apply_geometry(node, geometry, false)
	for id: int in gone:
		_active.erase(id)


## true si el grupo de [param node] dibuja su propio rectángulo (está girado o sesgado).
static func uses_own_rect(node: CanvasItem) -> bool:
	var geometry: GroupGeometry = _active.get(node.get_instance_id())
	return geometry != null and geometry.own_rect


## Rectángulo propio del grupo de [param node], en sus coordenadas (vacío si no tiene).
static func get_own_rect(node: CanvasItem) -> Rect2:
	var geometry: GroupGeometry = _active.get(node.get_instance_id())
	return geometry.rect if geometry != null and geometry.own_rect else Rect2()


## Dibuja el rectángulo propio del grupo de [param node], si lo tiene. Godot borra las órdenes de
## dibujo de un nodo cada vez que lo vuelve a dibujar (por ejemplo, al mostrarlo otra vez); los
## _draw de [FlashClip] y [FlashText] lo reponen con esto.
static func draw_own_rect(node: CanvasItem) -> void:
	var geometry: GroupGeometry = _active.get(node.get_instance_id())
	if geometry != null and geometry.own_rect and geometry.rect.has_area():
		node.draw_rect(geometry.rect, Color.WHITE)


## true si [param transform] no gira ni sesga: solo escala, voltea y traslada.
static func is_axis_aligned(transform: Transform2D) -> bool:
	var tolerance := 0.0001 * maxf(transform.x.length(), transform.y.length())
	return absf(transform.x.y) <= tolerance and absf(transform.y.x) <= tolerance


## Transformación de [param node] a píxeles de la ventana: la de su lienzo por el estiramiento de
## la ventana (canvas_items).
static func screen_transform(node: CanvasItem) -> Transform2D:
	var result := node.get_global_transform_with_canvas()
	var viewport := node.get_viewport()
	if viewport != null:
		result = viewport.get_stretch_transform() * result
	return result


## [param margin] píxeles de pantalla en las unidades de un nodo con la transformación
## [param screen]. Si la escala no es igual en todas las direcciones, cuenta la más pequeña (o algo
## menos), para que el margen no se quede corto.
static func local_margin(screen: Transform2D, margin: float) -> float:
	var area := absf(screen.determinant())
	var size := sqrt(screen.x.length_squared() + screen.y.length_squared())
	if area < 0.000001 or size < 0.000001:
		return margin
	# area / size no pasa de la escala más pequeña de la transformación.
	return margin * size / area


## Rectángulo, en las coordenadas de [param root], de lo que dibujan los nodos visibles que tiene
## debajo: formas e imágenes (Sprite2D) y textos (Control). Vacío si no dibujan nada.
static func content_rect(root: CanvasItem) -> Rect2:
	var to_root := root.get_global_transform().affine_inverse()
	var result := Rect2()
	var found := false
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var node: Node = pending.pop_back()
		for child: Node in node.get_children():
			var item := child as CanvasItem
			if item == null or not item.visible:
				continue
			var own := _drawn_rect(item)
			if own.has_area():
				var in_root := (to_root * item.get_global_transform()) * own
				result = result.merge(in_root) if found else in_root
				found = true
			pending.append(item)
	return result


## Rectángulo que dibuja [param item] en sus coordenadas, sin sus hijos (vacío si no dibuja nada).
static func _drawn_rect(item: CanvasItem) -> Rect2:
	if item is Sprite2D:
		return (item as Sprite2D).get_rect()
	if item is Control:
		return Rect2(Vector2.ZERO, (item as Control).size)
	return Rect2()


## Elige el rectángulo del grupo de [param node] y lo configura en Godot. [param force]: vuelve a
## configurarlo aunque no haya cambiado (al activar el grupo o cambiar su efecto).
static func _apply_geometry(node: CanvasItem, geometry: GroupGeometry, force: bool) -> void:
	var canvas_item := node.get_canvas_item()
	var margin := group_margin(geometry.effect)
	var margin_changed := absf(margin - geometry.margin) > 0.5
	var own := false
	var screen := Transform2D.IDENTITY
	# Solo los clips y textos de Flash reponen su rectángulo al volver a dibujarse (su _draw).
	if node.is_inside_tree() and (node is FlashClip or node is FlashText):
		screen = screen_transform(node)
		own = not is_axis_aligned(screen)
	if own:
		var content := content_rect(node)
		var rect := content.grow(local_margin(screen, margin)) if content.has_area() else Rect2()
		if force or margin_changed or not geometry.own_rect:
			# Sin fit_empty, Godot usa lo que dibuja el nodo (el rectángulo de abajo) y prepara para el
			# grupo la zona que ocupa en la pantalla, más clear_margin.
			RenderingServer.canvas_item_set_canvas_group_mode(canvas_item, RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, margin, false, margin, geometry.effect.needs_mipmaps())
		if force or not geometry.own_rect or not rect.is_equal_approx(geometry.rect):
			RenderingServer.canvas_item_clear(canvas_item)
			if rect.has_area():
				RenderingServer.canvas_item_add_rect(canvas_item, rect, Color.WHITE)
		geometry.own_rect = true
		geometry.rect = rect
		geometry.margin = margin
	elif force or margin_changed or geometry.own_rect:
		if geometry.own_rect:
			# Se quita el rectángulo propio; Godot vuelve a poner el suyo.
			RenderingServer.canvas_item_clear(canvas_item)
		# fit_empty: un Node2D no dibuja nada propio; sin esto Godot no hace el grupo.
		RenderingServer.canvas_item_set_canvas_group_mode(canvas_item, RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, margin, true, margin, geometry.effect.needs_mipmaps())
		geometry.own_rect = false
		geometry.rect = Rect2()
		geometry.margin = margin


static func _ensure_hook() -> void:
	if _hook != null:
		return
	_hook = FrameHook.new()
	RenderingServer.frame_pre_draw.connect(_hook.on_frame_pre_draw)

#endregion

#region Grupos anidados (D-050)

## true si dentro de [param node] algún nodo puede llegar a dibujarse como grupo: lo deciden los
## efectos de su línea de tiempo y de las de los clips que contiene (los efectos de una línea de
## tiempo son los de los hijos del clip).
static func subtree_may_group(node: Node) -> bool:
	if node is FlashClip:
		var timeline := (node as FlashClip).timeline
		if timeline != null:
			for effect: FlashEffectData in timeline.effects:
				if effect != null and effect.needs_group(true):
					return true
	for child: Node in node.get_children():
		if subtree_may_group(child):
			return true
	return false


## Los grupos que hay debajo de [param node], que acaba de dibujarse como grupo, dejan de serlo
## mientras lo sea (ver arriba).
static func suppress_groups_below(node: Node) -> void:
	for child: Node in node.get_children():
		if child is FlashClip and (child as FlashClip).is_grouped():
			(child as FlashClip).flash_refresh_group()
		elif child is FlashText and (child as FlashText).is_grouped():
			(child as FlashText).flash_refresh_group()
		suppress_groups_below(child)


## [param node] ha dejado de ser un grupo: los clips y textos de debajo que quieren serlo vuelven a
## serlo (en cada rama, el primero; los de dentro de ese siguen sin serlo).
static func restore_groups_below(node: Node) -> void:
	for child: Node in node.get_children():
		if child is FlashClip:
			var clip := child as FlashClip
			clip.flash_refresh_group()
			if clip.is_grouped():
				continue
		elif child is FlashText:
			(child as FlashText).flash_refresh_group()
			continue
		restore_groups_below(child)


## Nodos que se dibujan como grupo dentro de otro grupo bajo [param root] (deberían ser ninguno; las
## pruebas lo comprueban).
static func find_nested_groups(root: Node) -> Array[Node2D]:
	var result: Array[Node2D] = []
	_find_nested(root, false, result)
	return result


static func _find_nested(node: Node, inside: bool, result: Array[Node2D]) -> void:
	var grouped := (node is FlashClip and (node as FlashClip).is_grouped()) or (node is FlashText and (node as FlashText).is_grouped())
	if grouped and inside:
		result.append(node as Node2D)
	for child: Node in node.get_children():
		_find_nested(child, inside or grouped, result)

#endregion

#region Transformación de color

## Transformación de color de Flash (multiplicación y suma; la suma de 0 a 1) como matriz.
static func from_mult_add(mult: Color, add: Color) -> PackedFloat32Array:
	return PackedFloat32Array([
		mult.r, 0.0, 0.0, 0.0, add.r,
		0.0, mult.g, 0.0, 0.0, add.g,
		0.0, 0.0, mult.b, 0.0, add.b,
		0.0, 0.0, 0.0, mult.a, add.a,
	])


## Matriz de un filtro de matriz de color de Flash (sumas de 0 a 255) en esta forma.
static func from_filter_matrix(matrix: PackedFloat32Array) -> PackedFloat32Array:
	if matrix.size() != 20:
		return IDENTITY
	var result := matrix.duplicate()
	for row: int in 4:
		result[row * 5 + 4] = matrix[row * 5 + 4] / 255.0
	return result


## La transformación [param outer] aplicada después de [param inner].
static func compose(outer: PackedFloat32Array, inner: PackedFloat32Array) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	result.resize(20)
	for row: int in 4:
		for column: int in 5:
			var value := outer[row * 5 + 4] if column == 4 else 0.0
			for k: int in 4:
				value += outer[row * 5 + k] * inner[k * 5 + column]
			result[row * 5 + column] = value
	return result


## true si solo multiplica y suma cada canal por separado (sin mezclar canales ni sumar al alfa):
## basta con self_modulate y una suma.
static func is_diagonal(color: PackedFloat32Array) -> bool:
	for row: int in 4:
		for column: int in 4:
			if row != column and absf(color[row * 5 + column]) > 0.00001:
				return false
	return absf(color[19]) <= 0.00001


## Multiplicación de cada canal (la diagonal).
static func get_mult(color: PackedFloat32Array) -> Color:
	return Color(color[0], color[6], color[12], color[18])


## Suma de rojo, verde y azul (alfa 0).
static func get_add(color: PackedFloat32Array) -> Color:
	return Color(color[4], color[9], color[14], 0.0)


## La parte de 4 × 4 para un mat4 de los sombreadores (la columna j es lo que aporta el canal j).
static func get_projection(color: PackedFloat32Array) -> Projection:
	return Projection(
		Vector4(color[0], color[5], color[10], color[15]),
		Vector4(color[1], color[6], color[11], color[16]),
		Vector4(color[2], color[7], color[12], color[17]),
		Vector4(color[3], color[8], color[13], color[18]))


## Las sumas, para un vec4 de los sombreadores.
static func get_offset(color: PackedFloat32Array) -> Vector4:
	return Vector4(color[4], color[9], color[14], color[19])

#endregion
