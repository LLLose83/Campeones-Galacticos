extends Control
## Escena de arranque del juego.
##
## Muestra en el encuadre ([StageFrame]) el flujo del juego ([GameFlow], hito 6): pantalla de carga,
## menú principal, mapa… La pantalla de prueba del hito 1 sigue en res://ui/boot/boot_screen.tscn.
##
## Su último hijo es [WindowMode], la pantalla completa con Alt+Enter o F11 (D-057).

const FIRST_SCREEN: PackedScene = preload("res://ui/screens/game_flow.tscn")

@onready var _stage_frame: StageFrame = $StageFrame


func _ready() -> void:
	_stage_frame.show_screen(FIRST_SCREEN)
	# Último hijo: recibe las teclas antes que el resto del juego (ver WindowMode).
	add_child(WindowMode.new())
