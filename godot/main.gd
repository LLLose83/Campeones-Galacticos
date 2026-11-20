extends Control
## Escena de arranque del juego.
##
## Muestra en el encuadre ([StageFrame]) el flujo del juego ([GameFlow], hito 6): pantalla de carga,
## menú principal, mapa… La pantalla de prueba del hito 1 sigue en res://ui/boot/boot_screen.tscn.

const FIRST_SCREEN: PackedScene = preload("res://ui/screens/game_flow.tscn")

@onready var _stage_frame: StageFrame = $StageFrame


func _ready() -> void:
	_stage_frame.show_screen(FIRST_SCREEN)
