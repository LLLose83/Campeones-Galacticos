@tool
class_name FontCatalog
extends Resource
## Fuentes del juego (D-019, D-045).
##
## Cada fuente del original se sustituye por una libre (licencia OFL) parecida, elegida por el
## director con la hoja comparativa (res://tools/font_compare/). La herramienta que convierte las
## pantallas del original (hito 5, D-044) y el código que crea textos piden aquí la fuente que va en
## lugar de cada una del original.

## Catálogo del juego.
const DEFAULT_PATH: String = "res://data/config/fonts.tres"

## Nombre de la fuente en el original (el de la SWF, por ejemplo «THURSTON_erc») → fuente que la
## sustituye.
@export var fonts: Dictionary[String, Font] = {}
## Fuente para los nombres que no están en [member fonts].
@export var fallback: Font = null
## Escala del tamaño de letra de cada sustituta (nombre del original → factor; 1 si no está), para
## que los textos ocupen lo mismo que en el original: a igual tamaño, Russo One es mucho más grande
## que THURSTON_erc. Cada factor es la media geométrica de dos proporciones entre la original y la
## sustituta: la anchura media de las mayúsculas y la altura de las mayúsculas (D-045).
@export var size_scales: Dictionary[String, float] = {}


## Fuente que sustituye a [param original_name], o [member fallback] si no está.
func get_font(original_name: String) -> Font:
	return fonts.get(original_name, fallback) as Font


## Factor por el que se multiplica el tamaño de letra del original al usar su sustituta.
func get_size_scale(original_name: String) -> float:
	return size_scales.get(original_name, 1.0)


## true si [param original_name] tiene una fuente propia.
func has_font(original_name: String) -> bool:
	return fonts.has(original_name)


## Carga el catálogo del juego (null si no existe).
static func load_default() -> FontCatalog:
	if not ResourceLoader.exists(DEFAULT_PATH):
		return null
	return ResourceLoader.load(DEFAULT_PATH) as FontCatalog
