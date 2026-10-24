extends Control
## Pantalla de prueba del hito 1: comprueba que el proyecto arranca y que el encuadre es
## correcto (D-022).
##
## Dibuja el borde del escenario de 1700 × 1100, una cuadrícula cada 100 unidades (50 píxeles
## del original) y las posiciones de los aliens en el combate (DISEÑO §6.4). Muestra además la
## versión de Godot, la escala del escenario, el tamaño de la ventana y la carpeta de datos.
## En el hito 6 la sustituye la pantalla de carga.

const BACKGROUND_COLOR: Color = Color("16302a")
const GRID_COLOR: Color = Color(1.0, 1.0, 1.0, 0.07)
const GRID_MAJOR_COLOR: Color = Color(1.0, 1.0, 1.0, 0.18)
const BORDER_COLOR: Color = Color("f2c230")
const MARKER_COLOR: Color = Color("5ad33f")
## Separación de la cuadrícula en unidades del escenario (50 px del original).
const GRID_STEP: float = 100.0
## Cada cuántas líneas se dibuja una línea marcada.
const GRID_MAJOR_EVERY: int = 5
## Posiciones del alien del jugador y del rival en el original (DISEÑO §6.4).
const ALIEN_POSITIONS_ORIGINAL: Array[Vector2] = [Vector2(240.0, 393.0), Vector2(610.0, 393.0)]
const MARKER_RADIUS: float = 40.0
const MARKER_FONT_SIZE: int = 36

@onready var _info_label: Label = %InfoLabel


func _ready() -> void:
	get_viewport().size_changed.connect(_update_info)
	_update_info()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	_draw_grid()
	var center := size / 2.0
	draw_line(center - Vector2(30.0, 0.0), center + Vector2(30.0, 0.0), BORDER_COLOR, 4.0)
	draw_line(center - Vector2(0.0, 30.0), center + Vector2(0.0, 30.0), BORDER_COLOR, 4.0)
	draw_rect(Rect2(Vector2.ZERO, size), BORDER_COLOR, false, 8.0)
	var font := get_theme_default_font()
	for i: int in ALIEN_POSITIONS_ORIGINAL.size():
		var marker := StageFrame.from_original(ALIEN_POSITIONS_ORIGINAL[i])
		draw_circle(marker, MARKER_RADIUS, MARKER_COLOR, false, 6.0, true)
		draw_line(marker - Vector2(MARKER_RADIUS, 0.0), marker + Vector2(MARKER_RADIUS, 0.0), MARKER_COLOR, 3.0)
		draw_string(
			font,
			marker + Vector2(-MARKER_RADIUS, -MARKER_RADIUS - 14.0),
			"Jugador %d" % (i + 1),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			MARKER_FONT_SIZE,
			MARKER_COLOR
		)


func _draw_grid() -> void:
	var columns := int(size.x / GRID_STEP)
	for column: int in range(1, columns + 1):
		var x := column * GRID_STEP
		var color := GRID_MAJOR_COLOR if column % GRID_MAJOR_EVERY == 0 else GRID_COLOR
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), color, 2.0)
	var rows := int(size.y / GRID_STEP)
	for row: int in range(1, rows + 1):
		var y := row * GRID_STEP
		var color := GRID_MAJOR_COLOR if row % GRID_MAJOR_EVERY == 0 else GRID_COLOR
		draw_line(Vector2(0.0, y), Vector2(size.x, y), color, 2.0)


func _update_info() -> void:
	var window_size := DisplayServer.window_get_size()
	var stage_scale := get_global_transform().get_scale().x
	var lines: PackedStringArray = [
		"Godot %s" % str(Engine.get_version_info().get("string", "?")),
		"Versión del juego %s" % str(ProjectSettings.get_setting("application/config/version", "?")),
		"Escenario 1700 × 1100 unidades (original 850 × 550 × 2)",
		"Escala en la pantalla de 1920 × 1080: %.4f" % stage_scale,
		"Ventana: %d × %d píxeles" % [window_size.x, window_size.y],
		"Datos de usuario: %s" % ProjectSettings.globalize_path("user://"),
	]
	_info_label.text = "\n".join(lines)
