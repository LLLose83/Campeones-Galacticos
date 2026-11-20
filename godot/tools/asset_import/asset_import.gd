extends Control
## Herramienta de importación de assets (hitos 4 a 6; D-008, D-018, D-041, D-042, D-046, D-047,
## D-051).
##
## Uso: abre asset_import.tscn, elige en el Inspector (nodo raíz) qué importar y pulsa F6. El
## registro aparece en la ventana y en el panel Salida. Al terminar, vuelve al editor: Godot
## importará las imágenes nuevas (la primera vez tarda unos minutos).
##
## Necesita JPEXS 26.4.0 instalado (se busca en Archivos de programa) y el juego original en
## C:\GC_Remake\original\. Los archivos intermedios van a C:\GC_Remake\extraccion\assets\ y
## los renders se reutilizan si ya existen. Renderizar los 11 aliens tarda más de una hora.
##
## También se puede ejecutar sin ventana: godot --headless --path <proyecto>
## res://tools/asset_import/asset_import.tscn -- --steps=asfbhp --only=pyronite --screens=map --quit

@export_group("Qué importar")
## Animaciones de combate de los aliens (original/aliens/*.swf).
@export var aliens: bool = true
## Solo estos aliens (por ejemplo "pyronite, insectoid"); vacío = todos.
@export var only_aliens: String = ""
## Sonidos y música (sounds.swf).
@export var sounds: bool = true
## Fuentes, para la hoja comparativa (van a la carpeta de trabajo, no al proyecto).
@export var fonts: bool = true
## Fondos de combate (background1–3.swf), convertidos en escenas (hito 5).
@export var backgrounds: bool = true
## HUD de combate (battlehud.swf), convertido en escenas, con su arte enlazado desde los datos de
## cada alien, objeto, efecto y reloj (hito 5, D-047).
@export var hud: bool = true
## Pantallas del juego (menú, mapa, ventanas…), convertidas en escenas con sus botones y su arte
## enlazado desde los datos (hito 6, D-051). La lista de SWF está en screen_sources.gd.
@export var screens: bool = true
## Solo estas SWF de pantallas (por ejemplo "map, splash"); vacío = todas.
@export var only_screens: String = ""

@export_group("Opciones")
## Carpeta del juego original; vacío = <proyecto>/../original.
@export_global_dir var original_dir: String = ""
## Carpeta de trabajo; vacío = <proyecto>/../extraccion/assets.
@export_global_dir var work_dir: String = ""
## Ruta de JPEXS (ffdec-cli.exe); vacío = buscarlo.
@export_global_file var jpexs_path: String = ""
## Procesos de JPEXS a la vez.
@export_range(1, 8) var threads: int = 2
## Renderizar de nuevo aunque ya existan los renders.
@export var force: bool = false

@onready var _log: TextEdit = %Log

var _thread: Thread = null
var _quit_when_done: bool = false


func _ready() -> void:
	_read_command_line()
	var importer := AssetImporter.new()
	importer.original_dir = original_dir
	importer.work_dir = work_dir
	importer.jpexs_path = jpexs_path
	importer.threads = threads
	importer.force = force
	importer.import_aliens = aliens
	importer.import_sounds = sounds
	importer.import_fonts = fonts
	importer.import_backgrounds = backgrounds
	importer.import_interface = hud
	importer.import_screens = screens
	for alien_id: String in only_aliens.split(",", false):
		importer.only_aliens.append(alien_id.strip_edges())
	for swf_name: String in only_screens.split(",", false):
		importer.only_screens.append(swf_name.strip_edges())
	importer.progress.connect(_on_progress)
	_thread = Thread.new()
	_thread.start(_run.bind(importer))


func _run(importer: AssetImporter) -> bool:
	var ok := importer.run()
	_finish.call_deferred(ok)
	return ok


func _on_progress(message: String) -> void:
	print(message)
	_append.call_deferred(message)


func _append(message: String) -> void:
	_log.text += message + "\n"
	_log.scroll_vertical = _log.get_line_count()


func _finish(ok: bool) -> void:
	_thread.wait_to_finish()
	_append("Importación %s." % ("completa" if ok else "con errores"))
	if _quit_when_done:
		get_tree().quit(0 if ok else 1)


## Opciones por línea de comandos (después de --): --steps=asfbhp (aliens, sonidos, fuentes, fondos,
## HUD y pantallas), --only=a,b (aliens), --screens=a,b (SWF de pantallas), --original=, --work=,
## --jpexs=, --threads=, --force, --quit.
func _read_command_line() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.is_empty():
		return
	for argument: String in arguments:
		var key := argument.get_slice("=", 0)
		var value := argument.substr(key.length() + 1)
		match key:
			"--steps":
				aliens = value.contains("a")
				sounds = value.contains("s")
				fonts = value.contains("f")
				backgrounds = value.contains("b")
				hud = value.contains("h")
				screens = value.contains("p")
			"--only":
				only_aliens = value
			"--screens":
				only_screens = value
			"--original":
				original_dir = value
			"--work":
				work_dir = value
			"--jpexs":
				jpexs_path = value
			"--threads":
				threads = int(value)
			"--force":
				force = true
			"--quit":
				_quit_when_done = true
