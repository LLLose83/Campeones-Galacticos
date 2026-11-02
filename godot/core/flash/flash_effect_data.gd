@tool
class_name FlashEffectData
extends Resource
## Modo de fusión y filtros de un clip o un texto en un tramo de la línea de tiempo (D-046).
##
## Varios fotogramas comparten el mismo [FlashEffectData] mientras no cambian; así cada clip solo
## rehace su material cuando el efecto cambia.

## Modos de fusión de Flash, con los mismos números que en la SWF menos uno (0 = normal).
enum Blend { NORMAL, LAYER, MULTIPLY, SCREEN, LIGHTEN, DARKEN, DIFFERENCE, ADD, SUBTRACT, INVERT, ALPHA, ERASE, OVERLAY, HARDLIGHT }

@export var blend: Blend = Blend.NORMAL
## Filtros, en el orden en que se aplican.
@export var filters: Array[FlashFilterData] = []


## Filtros que cambian algo.
func get_active_filters() -> Array[FlashFilterData]:
	var result: Array[FlashFilterData] = []
	for filter: FlashFilterData in filters:
		if filter != null and not filter.is_identity():
			result.append(filter)
	return result


## true si hace falta dibujar el clip como un grupo (en una imagen aparte) para aplicar el efecto.
## [param translucent]: el clip es semitransparente (con «layer», la transparencia se aplica al
## conjunto y no a cada parte).
func needs_group(translucent: bool) -> bool:
	if not get_active_filters().is_empty():
		return true
	match blend:
		Blend.NORMAL:
			return false
		Blend.LAYER:
			return translucent
	return true


## Margen que necesitan los filtros fuera del contenido, en unidades del escenario.
func get_extent() -> float:
	var result := 0.0
	for filter: FlashFilterData in get_active_filters():
		result += filter.get_extent()
	return result


## true si algún filtro desenfoca (el grupo necesita mipmaps).
func needs_mipmaps() -> bool:
	for filter: FlashFilterData in get_active_filters():
		if filter.type != FlashFilterData.Type.COLOR_MATRIX and maxf(filter.blur.x, filter.blur.y) * sqrt(float(maxi(filter.passes, 1))) > 6.0:
			return true
	return false
