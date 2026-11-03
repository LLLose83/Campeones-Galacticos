class_name Jpexs
extends RefCounted
## Ejecuta JPEXS Free Flash Decompiler por línea de comandos (D-008, hito 4).
##
## Busca JPEXS en la instalación habitual de Windows. También acepta una ruta propia: el
## ejecutable ffdec-cli.exe, ffdec.bat, ffdec.sh o el archivo ffdec.jar (que se lanza con java).

## Rutas donde lo instala el instalador de Windows.
const WINDOWS_PATHS: PackedStringArray = [
	"C:/Program Files/FFDec/ffdec-cli.exe",
	"C:/Program Files (x86)/FFDec/ffdec-cli.exe",
	"C:/Program Files/FFDec/ffdec.bat",
	"C:/Program Files (x86)/FFDec/ffdec.bat",
]
## Variable de entorno con una ruta propia (la usa el equipo de desarrollo, en Linux).
const ENVIRONMENT_VARIABLE: String = "GC_JPEXS"

var _program: String = ""
var _base_arguments: PackedStringArray = []
## Salida de la última orden, para el registro.
var last_output: String = ""


## Devuelve un Jpexs listo para usar, o uno no válido (ver [method is_valid]) si no se encuentra.
## [param custom_path] tiene prioridad; si está vacío se mira la variable de entorno y las rutas
## habituales de Windows.
static func find(custom_path: String = "") -> Jpexs:
	var jpexs := Jpexs.new()
	var candidates: PackedStringArray = []
	if not custom_path.is_empty():
		candidates.append(custom_path)
	var from_environment := OS.get_environment(ENVIRONMENT_VARIABLE)
	if not from_environment.is_empty():
		candidates.append(from_environment)
	if OS.get_name() == "Windows":
		candidates.append_array(WINDOWS_PATHS)
	for candidate: String in candidates:
		if FileAccess.file_exists(candidate):
			jpexs._configure(candidate)
			return jpexs
	return jpexs


## true si se encontró JPEXS.
func is_valid() -> bool:
	return not _program.is_empty()


## Orden que se ejecuta, para el registro.
func describe() -> String:
	if not is_valid():
		return "(JPEXS no encontrado)"
	return " ".join(PackedStringArray([_program]) + _base_arguments)


## Ejecuta JPEXS con estos argumentos y devuelve true si terminó bien.
func run(arguments: PackedStringArray) -> bool:
	if not is_valid():
		last_output = "JPEXS no encontrado."
		return false
	var output: Array = []
	var exit_code := OS.execute(_program, _base_arguments + arguments, output, true)
	last_output = "\n".join(PackedStringArray(output))
	# JPEXS termina con 0 y escribe "OK" cuando todo fue bien.
	return exit_code == 0


## Convierte una SWF en XML (-swf2xml).
func swf_to_xml(swf_path: String, xml_path: String) -> bool:
	return run(["-swf2xml", swf_path, xml_path])


## Convierte un XML en SWF (-xml2swf).
func xml_to_swf(xml_path: String, swf_path: String) -> bool:
	return run(["-xml2swf", xml_path, swf_path])


## Exporta los fotogramas de la línea de tiempo principal como PNG (1.png, 2.png…).
## [param frames] limita la exportación (formato de -select, por ejemplo "1-5,9"); vacío = todos.
## Con [param transparent], sin el color de fondo de la SWF.
func export_frames(swf_path: String, output_dir: String, zoom: float, frames: String = "", transparent: bool = false) -> bool:
	var arguments: PackedStringArray = ["-zoom", _number(zoom)]
	if not frames.is_empty():
		arguments.append_array(["-select", frames])
	if transparent:
		arguments.append("-ignorebackground")
	arguments.append_array(["-format", "frame:png", "-export", "frame", output_dir, swf_path])
	return run(arguments)


## Exporta un tipo de elemento (script, sound, font, image…) con el formato indicado.
func export_items(item_type: String, item_format: String, swf_path: String, output_dir: String) -> bool:
	return run(["-format", "%s:%s" % [item_type, item_format], "-export", item_type, output_dir, swf_path])


func _configure(path: String) -> void:
	if path.get_extension().to_lower() == "jar":
		_program = "java"
		_base_arguments = ["-jar", path]
	else:
		_program = path
		_base_arguments = []


## Número con punto decimal sea cual sea el idioma del sistema.
static func _number(value: float) -> String:
	return String.num(value, 4)
