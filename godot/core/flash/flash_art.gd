class_name FlashArt
extends RefCounted
## Piezas de arte de las pantallas convertidas (D-047).
##
## El original elegía parte de su arte por fotograma según el contenido: el retrato de cada alien,
## el icono de cada habilidad u objeto, el efecto que se ve sobre el alien, el reloj del marcador…
## Al convertir, cada uno de esos fotogramas es una escena aparte (una pieza) y el clip que los
## elegía queda como un contenedor vacío. Los datos del contenido dicen qué pieza le toca
## ([member ContentData.art]) y el código la pone en el contenedor con [method set_piece], igual que
## el original hacía gotoAndStop con el id del contenido.

const _PATH_META: StringName = &"flash_art_path"


## Pone en [param container] la pieza [param scene_path] (vacío = ninguna) y la devuelve. Si esa
## pieza ya está puesta, la deja como está (como gotoAndStop al fotograma en el que ya está), salvo
## que [param restart] pida volver a empezarla.
static func set_piece(container: Node, scene_path: String, restart: bool = false) -> Node:
	if container == null:
		return null
	var current := get_piece(container)
	if current != null and not restart and current.get_meta(_PATH_META, "") == scene_path:
		return current
	if current != null:
		container.remove_child(current)
		current.queue_free()
	if scene_path.is_empty():
		return null
	var packed := ResourceLoader.load(scene_path) as PackedScene
	if packed == null:
		GameLog.warning("FlashArt: no se pudo cargar la pieza %s." % scene_path)
		return null
	var piece := packed.instantiate()
	piece.set_meta(_PATH_META, scene_path)
	container.add_child(piece)
	return piece


## Pieza puesta en [param container], o null.
static func get_piece(container: Node) -> Node:
	if container == null:
		return null
	for child: Node in container.get_children():
		if child.has_meta(_PATH_META):
			return child
	return null


## Ruta de la pieza puesta en [param container], o "".
static func get_piece_path(container: Node) -> String:
	var piece := get_piece(container)
	return piece.get_meta(_PATH_META, "") if piece != null else ""
