@tool
class_name FlashFilterData
extends Resource
## Un filtro de Flash sobre un clip o un texto convertido (D-046): desenfoque, resplandor, sombra,
## bisel o matriz de color.
##
## Las distancias y los desenfoques están en unidades del escenario (píxeles de Flash × 2, D-028).
## Como en Flash, no dependen de la escala del clip: se aplican en la pantalla.

enum Type { BLUR, GLOW, DROP_SHADOW, BEVEL, GRADIENT_BEVEL, COLOR_MATRIX, GRADIENT_GLOW }
enum BevelType { INNER, OUTER, FULL }

## Matriz de color que no cambia nada.
const IDENTITY_MATRIX: PackedFloat32Array = [
	1.0, 0.0, 0.0, 0.0, 0.0,
	0.0, 1.0, 0.0, 0.0, 0.0,
	0.0, 0.0, 1.0, 0.0, 0.0,
	0.0, 0.0, 0.0, 1.0, 0.0,
]

@export var type: Type = Type.BLUR
## Desenfoque horizontal y vertical (blurX, blurY), en unidades del escenario.
@export var blur: Vector2 = Vector2.ZERO
## Calidad del desenfoque (número de pasadas).
@export var passes: int = 1
## Intensidad del resplandor, la sombra o el bisel.
@export var strength: float = 1.0
## Color del resplandor o de la sombra (en el bisel, el de la sombra).
@export var color: Color = Color.BLACK
## Color de la luz del bisel.
@export var highlight_color: Color = Color.WHITE
## Dirección de la sombra o del bisel, en radianes (0 = a la derecha, π/2 = hacia abajo).
@export var angle: float = 0.0
## Distancia de la sombra o del bisel, en unidades del escenario.
@export var distance: float = 0.0
## Resplandor o sombra interior.
@export var inner: bool = false
## Solo se ve el efecto, no el contenido.
@export var knockout: bool = false
## Sombra sin el objeto (hideObject).
@export var hide_object: bool = false
@export var bevel_type: BevelType = BevelType.INNER
## Matriz de color de 4 × 5 por filas; los desplazamientos (columna 5) van de 0 a 255.
@export var matrix: PackedFloat32Array = []
## Colores y posiciones (de 0 a 1) del degradado del bisel o resplandor con degradado.
@export var gradient_colors: PackedColorArray = []
@export var gradient_ratios: PackedFloat32Array = []


## true si el filtro no cambia la imagen.
func is_identity() -> bool:
	match type:
		Type.BLUR:
			return blur.x < 1.0 and blur.y < 1.0
		Type.COLOR_MATRIX:
			if matrix.size() != 20:
				return true
			for i: int in 20:
				if absf(matrix[i] - IDENTITY_MATRIX[i]) > 0.0001:
					return false
			return true
		Type.GLOW, Type.DROP_SHADOW:
			return not knockout and not hide_object and (strength <= 0.0 or color.a <= 0.0)
		Type.BEVEL:
			return not knockout and (strength <= 0.0 or (color.a <= 0.0 and highlight_color.a <= 0.0))
		Type.GRADIENT_BEVEL, Type.GRADIENT_GLOW:
			if knockout:
				return false
			if strength <= 0.0:
				return true
			for gradient_color: Color in gradient_colors:
				if gradient_color.a > 0.0:
					return false
			return true
	return false


## true si es una matriz de color que deja la transparencia como está (fila del alfa 0, 0, 0, 1, 0)
## y cuyos colores no dependen de ella (columna del alfa a 0). Todas las del juego original lo son.
func is_alpha_safe() -> bool:
	if type != Type.COLOR_MATRIX or matrix.size() != 20:
		return false
	for i: int in [3, 8, 13, 15, 16, 17, 19]:
		if absf(matrix[i]) > 0.0001:
			return false
	return absf(matrix[18] - 1.0) <= 0.0001


## Hasta dónde llega el efecto fuera del contenido, en unidades del escenario (para el margen del
## grupo que lo dibuja).
func get_extent() -> float:
	var reach := 0.0
	match type:
		Type.BLUR, Type.GLOW, Type.DROP_SHADOW, Type.BEVEL, Type.GRADIENT_BEVEL, Type.GRADIENT_GLOW:
			reach = maxf(blur.x, blur.y) * sqrt(float(maxi(passes, 1))) * 1.5
	if type in [Type.DROP_SHADOW, Type.BEVEL, Type.GRADIENT_BEVEL]:
		reach += distance
	return ceilf(reach)


## Texto que identifica la forma del sombreador (no los valores).
func get_signature() -> String:
	var parts: PackedStringArray = [Type.keys()[type]]
	if type in [Type.GLOW, Type.DROP_SHADOW]:
		parts.append("i" if inner else "o")
		if knockout:
			parts.append("k")
		if hide_object:
			parts.append("h")
	elif type in [Type.BEVEL, Type.GRADIENT_BEVEL]:
		parts.append(BevelType.keys()[bevel_type])
		if knockout:
			parts.append("k")
	return "".join(parts)
