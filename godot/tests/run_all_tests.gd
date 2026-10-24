extends Control
## Ejecuta todas las pruebas del proyecto sin configurar el panel GUT.
##
## Uso: abre esta escena en el editor y pulsa F6 (Ejecutar escena actual). Las pruebas se
## ejecutan solas con la configuración de res://.gutconfig.json y el resumen aparece en esta
## ventana y en el panel Salida del editor. Sirve también en una exportación (Fase 5: Android).

const CONFIG_PATH: String = "res://.gutconfig.json"
const GutControlScript: GDScript = preload("res://addons/gut/gui/GutControl.gd")

@onready var _gut_control: GutControlScript = $GutControl


func _ready() -> void:
	_gut_control.load_config_file(CONFIG_PATH)
	# GutControl termina de prepararse en un paso diferido; las pruebas arrancan después.
	_gut_control.run_all.call_deferred()
