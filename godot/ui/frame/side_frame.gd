class_name SideFrame
extends Control
## Marco decorativo provisional para las franjas laterales del encuadre (D-022).
##
## Formas y colores simples hasta tener el arte definitivo: fondo oscuro, una línea verde en el
## borde que toca el escenario y una fila de remaches.

const BACKGROUND_COLOR: Color = Color("0b1410")
const EDGE_COLOR: Color = Color("5ad33f")
const EDGE_SHADOW_COLOR: Color = Color("040806")
const RIVET_COLOR: Color = Color("1e3a2c")
const EDGE_WIDTH: float = 6.0
const RIVET_RADIUS: float = 7.0
const RIVET_SPACING: float = 120.0

## true si el escenario queda a la izquierda de esta franja (franja derecha).
@export var stage_on_left: bool = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x < 1.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	var edge_x: float = EDGE_WIDTH / 2.0 if stage_on_left else size.x - EDGE_WIDTH / 2.0
	var shadow_offset: float = EDGE_WIDTH if stage_on_left else -EDGE_WIDTH
	draw_line(Vector2(edge_x + shadow_offset, 0.0), Vector2(edge_x + shadow_offset, size.y), EDGE_SHADOW_COLOR, EDGE_WIDTH)
	draw_line(Vector2(edge_x, 0.0), Vector2(edge_x, size.y), EDGE_COLOR, EDGE_WIDTH)
	var rivet_x: float = size.x / 2.0
	var rivet_y: float = RIVET_SPACING / 2.0
	while rivet_y < size.y:
		draw_circle(Vector2(rivet_x, rivet_y), RIVET_RADIUS, RIVET_COLOR)
		rivet_y += RIVET_SPACING
