@tool
class_name AlienViewData
extends Resource
## Animaciones de un alien en combate (D-018, D-041).
##
## Equivale a la clase AlienView de cada SWF del original. Los fotogramas están renderizados a
## escala 2 (1 píxel = 1 unidad del escenario de 1700 × 1100, D-028) con la sombra y los efectos
## incluidos, en un lienzo común a todas las animaciones del alien. [member origin] es el punto del
## lienzo que se coloca en la posición del alien (sus pies).
##
## El logo del Omnitrix del pecho cambia con el reloj. Los fotogramas se renderizan sin logo, y cada
## reloj (Watch1–Watch8) tiene un SpriteFrames con tres capas por animación (ver
## [constant LOGO_LAYER_SUFFIXES]) que AlienView dibuja encima del fotograma para añadir su logo,
## también donde es semitransparente (estelas, fundidos de entrada y salida):
## - mezcla normal, donde el logo cubre lo que había detrás;
## - suma y resta (mezcla aditiva y sustractiva), donde solo cambia el color.
## Las capas solo pueden añadir cobertura: en los pocos píxeles del borde del logo en los que algún
## reloj cubre menos que sin logo, el fotograma toma el de ese reloj. Así el resultado es exacto con
## todos los relojes.
##
## Los SpriteFrames se indican por ruta y se cargan al usarlos: este archivo es ligero y se puede
## leer sin cargar las imágenes (por ejemplo, para saber cuánto dura un ataque).

## Reloj de un jugador nuevo y de los rivales si no se indica otro.
const DEFAULT_WATCH: StringName = &"Watch1"
## Velocidad de las animaciones del original (fotogramas por segundo).
const FRAME_RATE: float = 30.0
## Capas del logo de un reloj: sufijo que se añade al nombre de la animación del cuerpo, en el
## orden en que se dibujan (normal, suma y resta).
const LOGO_LAYER_SUFFIXES: PackedStringArray = ["", "+", "-"]

## SpriteFrames con todas las animaciones, sin el logo del Omnitrix.
@export_file("*.tres") var frames_path: String = ""
## SpriteFrames con las capas del logo de cada reloj: id del reloj → ruta. Mismos fotogramas que el
## cuerpo; vacíos donde no se ve el logo.
@export var watch_logo_paths: Dictionary[StringName, String] = {}
## Punto del lienzo (en píxeles) que va en la posición del alien.
@export var origin: Vector2 = Vector2.ZERO
## Etiqueta del original → animación. Varias etiquetas pueden usar la misma animación (por
## ejemplo attack3 → attack1: cada alien solo tiene dos animaciones de ataque).
@export var labels: Dictionary[StringName, StringName] = {}
## Datos de cada animación (duración, repetición y eventos).
@export var animations: Array[AlienAnimationData] = []


## Animación de una etiqueta del original, o vacío si no existe.
func get_animation_name(label: StringName) -> StringName:
	return labels.get(label, &"")


## Datos de una animación por su nombre, o null.
func get_animation(animation_name: StringName) -> AlienAnimationData:
	for animation: AlienAnimationData in animations:
		if animation.name == animation_name:
			return animation
	return null


## Datos de la animación de una etiqueta del original, o null.
func get_animation_for_label(label: StringName) -> AlienAnimationData:
	return get_animation(get_animation_name(label))


## Carga los fotogramas (null si no se pueden cargar).
func load_frames() -> SpriteFrames:
	return _load_frames(frames_path)


## Carga las capas del logo de un reloj, o null si no existen.
func load_watch_logo(watch_id: StringName) -> SpriteFrames:
	return _load_frames(watch_logo_paths.get(watch_id, ""))


## Nombre de la animación de una capa del logo (índice en [constant LOGO_LAYER_SUFFIXES]).
static func logo_animation(animation_name: StringName, layer: int) -> StringName:
	return StringName(str(animation_name) + LOGO_LAYER_SUFFIXES[layer])


static func _load_frames(path: String) -> SpriteFrames:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as SpriteFrames
