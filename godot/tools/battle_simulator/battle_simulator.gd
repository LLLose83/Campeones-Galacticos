extends Control
## Simulador de peleas IA contra IA (hito 3): juega peleas completas con las reglas del juego, sin
## gráficos, y muestra su registro en pantalla y en el panel Salida.
##
## Uso: abre battle_simulator.tscn, ajusta los parámetros en el Inspector (nodo raíz) y pulsa F6.
## El registro también se guarda en user://simulaciones/ (en Windows,
## %APPDATA%\CampeonesGalacticos\simulaciones\) para poder compartirlo.

## Carpeta de los registros guardados.
const LOG_DIR: String = "user://simulaciones"

@export_group("Equipos")
## Equipo del jugador 1: "Alien nivel" separados por comas, por ejemplo "Pyronite 10, Insectoid 5".
## Se acepta el id o el nombre del alien, sin distinguir mayúsculas. Hasta 4 aliens.
@export_multiline var team_1: String = "Pyronite 10, Insectoid 5"
## Equipo del jugador 2, con el mismo formato.
@export_multiline var team_2: String = "Tetramand 10, Splixson 5"
## Los aliens del jugador 2 llevan la reducción de stats de los rivales de la IA.
@export var team_2_are_rivals: bool = true
## En lugar del equipo 2, el jugador 2 lleva rivales de pelea rápida sorteados para el equipo 1,
## como en el juego, y se muestra la recompensa.
@export var quick_battle_rivals: bool = false

@export_group("Simulación")
## Semilla de todo el azar. Con la misma semilla y los mismos parámetros se repite todo igual.
## 0 = una al azar (se muestra en el registro para poder repetirla).
@export var rng_seed: int = 1
## Peleas que se simulan. Con más de una se muestra un resumen al final.
@export_range(1, 1000) var battles: int = 1
## Escribe todos los eventos de la primera pelea.
@export var detailed_log: bool = true
## Guarda el registro en user://simulaciones/.
@export var save_log: bool = true
## Escribe también el registro en el panel Salida del editor.
@export var print_log: bool = true

@onready var _log: TextEdit = %Log


func _ready() -> void:
	var simulation := BattleSimulation.new()
	simulation.team_1_text = team_1
	simulation.team_2_text = team_2
	simulation.team_2_rivals = team_2_are_rivals
	simulation.quick_battle_rivals = quick_battle_rivals
	simulation.rng_seed = rng_seed
	simulation.battles = battles
	simulation.detailed_log = detailed_log
	var report := simulation.run()
	var text := report.text
	if save_log and report.is_ok():
		var path := save_report(text, report.rng_seed)
		if not path.is_empty():
			text += "\n\nRegistro guardado en %s" % ProjectSettings.globalize_path(path)
	_log.text = text
	if print_log:
		print(text)


## Guarda el registro y devuelve su ruta, o "" si no se pudo.
static func save_report(text: String, used_seed: int) -> String:
	DirAccess.make_dir_recursive_absolute(LOG_DIR)
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var path := LOG_DIR.path_join("simulacion_%s_semilla_%d.txt" % [stamp, used_seed])
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		GameLog.warning("Simulador: no se pudo guardar el registro en %s (%s)." % [path, error_string(FileAccess.get_open_error())])
		return ""
	file.store_string(text)
	return path
