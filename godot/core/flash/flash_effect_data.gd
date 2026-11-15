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


## true si el efecto solo cambia los colores con matrices de color que no tocan la transparencia
## (ver [method FlashFilterData.is_alpha_safe]) y sin modo de fusión. Aplicarlo a cada parte del clip
## da lo mismo que aplicarlo al conjunto (salvo, con el clip semitransparente, en las zonas donde sus
## partes se solapan), así que el clip puede repartirlo en vez de dibujarse como grupo
## ([FlashGroup], D-050).
func is_color_only() -> bool:
	if blend != Blend.NORMAL and blend != Blend.LAYER:
		return false
	var active := get_active_filters()
	if active.is_empty():
		return false
	for filter: FlashFilterData in active:
		if filter.type != FlashFilterData.Type.COLOR_MATRIX or not filter.is_alpha_safe():
			return false
	return true


## Las matrices de color de los filtros encadenadas, como transformación de color de [FlashGroup]
## (4 × 5 por filas, sumas de 0 a 1). Solo tiene sentido si [method is_color_only].
func get_color_matrix() -> PackedFloat32Array:
	var result := FlashGroup.IDENTITY
	for filter: FlashFilterData in get_active_filters():
		if filter.type == FlashFilterData.Type.COLOR_MATRIX:
			result = FlashGroup.compose(FlashGroup.from_filter_matrix(filter.matrix), result)
	return result


## true si algún filtro desenfoca (el grupo necesita mipmaps).
func needs_mipmaps() -> bool:
	for filter: FlashFilterData in get_active_filters():
		if filter.type != FlashFilterData.Type.COLOR_MATRIX and maxf(filter.blur.x, filter.blur.y) * sqrt(float(maxi(filter.passes, 1))) > 6.0:
			return true
	return false
