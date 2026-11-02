class_name SpriteSheetPacker
extends RefCounted
## Coloca rectángulos en hojas de sprites por filas (hito 4).
##
## Ordena por altura y llena filas de izquierda a derecha. Si una hoja llega al tamaño máximo,
## empieza otra. El ancho de cada hoja se elige para que quede aproximadamente cuadrada.

## Separación entre imágenes, para que el filtrado no mezcle píxeles vecinos.
var padding: int = 2
## Lado máximo de una hoja (4096 funciona en equipos y móviles).
var max_size: int = 4096

## Resultado: posición de cada rectángulo y hoja en la que va.
var positions: Array[Vector2i] = []
var pages: PackedInt32Array = []
## Tamaño de cada hoja.
var page_sizes: Array[Vector2i] = []


## Coloca los rectángulos. Devuelve false si alguno no cabe en una hoja vacía.
func pack(sizes: Array[Vector2i]) -> bool:
	positions.clear()
	pages.clear()
	page_sizes.clear()
	positions.resize(sizes.size())
	pages.resize(sizes.size())
	if sizes.is_empty():
		return true
	var order: Array[int] = []
	var area := 0
	var widest := 0
	for i: int in sizes.size():
		var size := sizes[i]
		if size.x + padding > max_size or size.y + padding > max_size:
			return false
		order.append(i)
		area += (size.x + padding) * (size.y + padding)
		widest = maxi(widest, size.x + padding)
	order.sort_custom(func(a: int, b: int) -> bool:
		if sizes[a].y != sizes[b].y:
			return sizes[a].y > sizes[b].y
		return a < b)
	var width := clampi(_round_up(ceili(sqrt(float(area)) * 1.1), 4), widest, max_size)
	var page := 0
	var x := 0
	var y := 0
	var shelf_height := 0
	var used_width := 0
	for i: int in order:
		var size := sizes[i] + Vector2i(padding, padding)
		if x + size.x > width:
			y += shelf_height
			x = 0
			shelf_height = 0
		if y + size.y > max_size:
			page_sizes.append(Vector2i(used_width, y + shelf_height))
			page += 1
			x = 0
			y = 0
			shelf_height = 0
			used_width = 0
		positions[i] = Vector2i(x + padding, y + padding)
		pages[i] = page
		x += size.x
		shelf_height = maxi(shelf_height, size.y)
		used_width = maxi(used_width, x)
	page_sizes.append(Vector2i(used_width, y + shelf_height))
	# Las hojas terminan con la separación a la derecha y abajo, y miden un múltiplo de 4.
	for p: int in page_sizes.size():
		var page_size := page_sizes[p] + Vector2i(padding, padding)
		page_sizes[p] = Vector2i(mini(_round_up(page_size.x, 4), max_size), mini(_round_up(page_size.y, 4), max_size))
	return true


static func _round_up(value: int, step: int) -> int:
	var remainder := value % step
	return value if remainder == 0 else value + step - remainder
