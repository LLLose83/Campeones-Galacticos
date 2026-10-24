extends Control
## Escena de arranque del juego.
##
## Hito 1: muestra la pantalla de prueba del encuadre. En el hito 6 arrancará el flujo real del
## juego (pantalla de carga → menú principal).

const FIRST_SCREEN: PackedScene = preload("res://ui/boot/boot_screen.tscn")

@onready var _stage_frame: StageFrame = $StageFrame


func _ready() -> void:
	_stage_frame.show_screen(FIRST_SCREEN)
