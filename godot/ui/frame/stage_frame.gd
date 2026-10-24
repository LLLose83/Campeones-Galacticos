class_name StageFrame
extends Control
## Encuadre del escenario original dentro de la pantalla de 1920 × 1080 (D-017, D-022).
##
## Todas las pantallas del juego se construyen en un escenario de 1700 × 1100 unidades: el lienzo
## original de 850 × 550 multiplicado por 2, la misma escala a la que se exporta el arte
## vectorial. Así las coordenadas del original (DISEÑO.md) se usan multiplicadas por 2 y los
## sprites se colocan a tamaño 1:1. El escenario se escala para ocupar toda la altura disponible
## y se centra; las franjas que sobran a los lados llevan un marco decorativo.
## Lo que sale del escenario se recorta, como en la ventana del juego original.

## Se mostró una pantalla nueva en el escenario.
signal screen_shown(screen: Node)

## Tamaño del escenario en unidades del juego.
const STAGE_SIZE: Vector2 = Vector2(1700.0, 1100.0)
## Factor entre las coordenadas del original (850 × 550) y las del escenario.
const ORIGINAL_TO_STAGE: float = 2.0
## Las franjas se meten 1 píxel bajo el escenario para que no quede una línea sin pintar
## cuando el borde del escenario cae en medio de un píxel.
const FRAME_OVERLAP: float = 1.0

var _current_screen: Node = null

@onready var _stage: Control = %Stage
@onready var _left_frame: Control = %LeftFrame
@onready var _right_frame: Control = %RightFrame


## Rectángulo que ocupa el escenario, ya escalado, dentro de un área de [param area_size]:
## mantiene la proporción y queda centrado.
static func compute_stage_rect(area_size: Vector2) -> Rect2:
	var stage_scale: float = minf(area_size.x / STAGE_SIZE.x, area_size.y / STAGE_SIZE.y)
	var scaled_size: Vector2 = STAGE_SIZE * stage_scale
	return Rect2((area_size - scaled_size) / 2.0, scaled_size)


## Convierte una posición del original (850 × 550) a coordenadas del escenario.
static func from_original(original_position: Vector2) -> Vector2:
	return original_position * ORIGINAL_TO_STAGE


func _ready() -> void:
	resized.connect(_update_layout)
	_update_layout()


## Muestra una pantalla en el escenario y libera la anterior.
func show_screen(scene: PackedScene) -> Node:
	if _current_screen != null:
		_current_screen.queue_free()
	_current_screen = scene.instantiate()
	_stage.add_child(_current_screen)
	screen_shown.emit(_current_screen)
	EventBus.screen_changed.emit(_current_screen.name)
	return _current_screen


func get_current_screen() -> Node:
	return _current_screen


## Escala actual del escenario: píxeles de la pantalla de 1920 × 1080 por unidad del escenario.
func get_stage_scale() -> float:
	return _stage.scale.x


func _update_layout() -> void:
	var stage_rect := compute_stage_rect(size)
	_stage.position = stage_rect.position
	_stage.size = STAGE_SIZE
	_stage.scale = Vector2.ONE * (stage_rect.size.x / STAGE_SIZE.x)
	_left_frame.position = Vector2.ZERO
	_left_frame.size = Vector2(stage_rect.position.x + FRAME_OVERLAP, size.y)
	_right_frame.position = Vector2(stage_rect.end.x - FRAME_OVERLAP, 0.0)
	_right_frame.size = Vector2(size.x - stage_rect.end.x + FRAME_OVERLAP, size.y)
