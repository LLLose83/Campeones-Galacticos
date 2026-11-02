extends Control
## Ejecuta todas las pruebas del proyecto sin configurar el panel GUT.
##
## Uso: abre esta escena en el editor y pulsa F6 (Ejecutar escena actual). Las pruebas se
## ejecutan solas con la configuración de res://.gutconfig.json. Al terminar, la franja de arriba
## dice cuántas pasaron (en verde si pasan todas, en rojo si falla alguna) y la ventana se queda
## abierta: la lista de la izquierda marca cada prueba y el registro de la derecha tiene el
## detalle (también en el panel Salida del editor). Sirve también en una exportación (Fase 5:
## Android).

const CONFIG_PATH: String = "res://.gutconfig.json"
const GutControlScript: GDScript = preload("res://addons/gut/gui/GutControl.gd")
const PASS_COLOR: Color = Color(0.13, 0.55, 0.2)
const FAIL_COLOR: Color = Color(0.7, 0.12, 0.12)
const RUNNING_COLOR: Color = Color(0.25, 0.25, 0.3)

@onready var _gut_control: GutControlScript = $GutControl
@onready var _banner: ColorRect = %Banner
@onready var _summary: Label = %Summary


func _ready() -> void:
	_show("Ejecutando las pruebas…", RUNNING_COLOR)
	_gut_control.load_config_file(CONFIG_PATH)
	# GutControl termina de prepararse en un paso diferido; las pruebas arrancan después.
	_start.call_deferred()


func _start() -> void:
	var gut: Node = _gut_control.get_gut()
	gut.end_run.connect(_on_end_run.bind(gut))
	_gut_control.run_all()


func _on_end_run(gut: Node) -> void:
	var totals: Dictionary = GutUtils.Summary.new(gut).get_totals(gut)
	var tests: int = totals["tests"]
	var passing: int = totals["passing_tests"]
	var failing_tests: int = totals["failing_tests"]
	var failing_asserts: int = totals["failing"]
	var detail := "%d archivos · %d comprobaciones" % [totals["scripts"], int(totals["passing"]) + failing_asserts]
	if tests > 0 and failing_tests == 0 and failing_asserts == 0:
		_show("✔  %d de %d pruebas superadas   (%s)" % [passing, tests, detail], PASS_COLOR)
	elif tests == 0:
		_show("No se ejecutó ninguna prueba.", FAIL_COLOR)
	else:
		_show("✘  %d de %d pruebas fallan; están en rojo en la lista de abajo   (%s)" % [maxi(failing_tests, 1), tests, detail], FAIL_COLOR)


func _show(text: String, color: Color) -> void:
	_summary.text = text
	_banner.color = color
