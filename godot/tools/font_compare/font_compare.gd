extends Control
## Hoja comparativa de fuentes (hito 4, D-019).
##
## Uso: abre font_compare.tscn y pulsa F6. Para cada fuente del original que usan los textos que
## cambia el juego (nombres, números, botones, avisos) muestra el original y, debajo, las
## alternativas libres (licencia OFL) con una letra. La elegida por el director (D-045), la que
## indica el catálogo de fuentes (FontCatalog), aparece marcada.
##
## Las fuentes originales se leen de la carpeta de trabajo de la importación
## (C:\GC_Remake\extraccion\assets\fuentes\): son comerciales y no entran en el proyecto. Solo
## tienen los caracteres que usaba el juego, así que en el original pueden faltar letras.

const CANDIDATES_DIR: String = "res://tools/font_compare/candidates"
const SAMPLE_SIZE: int = 48

## Fuente del original → [textos de ejemplo, uso en el juego, archivos de las alternativas].
const FAMILIES: Array[Dictionary] = [
	{
		"name": "DIN Next LT Pro Black Condensed",
		"use": "Menús, botones del mapa y números (64 textos)",
		"sample": "NUEVO JUEGO · PELEA RÁPIDA · TORNEO 1234567890",
		"candidates": ["BarlowCondensed-Black.ttf", "BarlowCondensed-ExtraBold.ttf", "SairaCondensed-Black.ttf", "SairaCondensed-ExtraBold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Heavy Condensed",
		"use": "Nombres y niveles de los aliens (24 textos)",
		"sample": "PYRONITE · NIVEL 12 · PV 64/64 · MP 54",
		"candidates": ["BarlowCondensed-ExtraBold.ttf", "BarlowCondensed-Bold.ttf", "SairaCondensed-ExtraBold.ttf", "SairaCondensed-Bold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Bold Condensed",
		"use": "Stats y valores (16 textos)",
		"sample": "FUERZA 54 · DEFENSA 50 · AGILIDAD 57",
		"candidates": ["BarlowCondensed-Bold.ttf", "BarlowCondensed-SemiBold.ttf", "SairaCondensed-Bold.ttf", "SairaCondensed-SemiBold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Medium Condensed",
		"use": "Mensajes de las ventanas (7 textos)",
		"sample": "¿Seguro que quieres empezar una partida nueva? Perderás tu avance.",
		"candidates": ["BarlowCondensed-Medium.ttf", "BarlowCondensed-Regular.ttf", "SairaCondensed-Medium.ttf", "SairaCondensed-Regular.ttf"],
	},
	{
		"name": "DIN Next LT Pro Condensed",
		"use": "Textos del HUD de combate (2 textos)",
		"sample": "Ataque · Defensa · Objetos · Cambiar 1234567890",
		"candidates": ["BarlowCondensed-Regular.ttf", "SairaCondensed-Regular.ttf"],
	},
	{
		"name": "DIN Next LT Pro Black",
		"use": "Cifras de premios y cartas (16 textos)",
		"sample": "1500 · 250 · 99 · 12345",
		"candidates": ["Barlow-Black.ttf", "Barlow-ExtraBold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Heavy",
		"use": "Oro, XP y precios (15 textos)",
		"sample": "ORO 1250 · XP 3400 · PRECIO 900",
		"candidates": ["Barlow-ExtraBold.ttf", "Barlow-Bold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Bold",
		"use": "Textos del tutorial (8 textos)",
		"sample": "¡Hola! Soy Ben. Elige tu primer alien para empezar a pelear.",
		"candidates": ["Barlow-Bold.ttf", "Barlow-SemiBold.ttf"],
	},
	{
		"name": "DIN Next LT Pro Italic",
		"use": "Descripciones pequeñas (5 textos)",
		"sample": "Recupera 30 PV del alien activo durante el combate.",
		"candidates": ["Barlow-Italic.ttf", "Barlow-MediumItalic.ttf"],
	},
	{
		"name": "THURSTON_erc",
		"use": "Títulos y avisos («¡ESQUIVADO!», nombres en grande; 59 textos)",
		"sample": "¡ESQUIVADO! · ¡GOLPE CRÍTICO! · SELECCIONA UN ALIEN · TIENDA",
		"candidates": ["RubikDirt-Regular.ttf", "RussoOne-Regular.ttf"],
	},
	{
		"name": "Aldo the Apache",
		"use": "Botones de las ventanas (26 textos)",
		"sample": "ACEPTAR · CANCELAR · PARTICIPAR · 1234567890",
		"candidates": ["SquadaOne-Regular.ttf", "BebasNeue-Regular.ttf"],
	},
	{
		"name": "Arial",
		"use": "Pausa y textos de prueba (3 textos)",
		"sample": "PAUSED · abcdefghijklmnñopqrstuvwxyz · ÁÉÍÓÚ",
		"candidates": ["LiberationSans-Regular.ttf"],
	},
	{
		"name": "Arial Black",
		"use": "Menú principal (1 texto)",
		"sample": "BEN ALIENTRAINER",
		"candidates": ["ArchivoBlack-Regular.ttf", "LiberationSans-Bold.ttf"],
	},
	{
		"name": "Helvetica",
		"use": "Pantalla de códigos (1 texto)",
		"sample": "codigo · Escribe tu código",
		"candidates": ["LiberationSans-Regular.ttf"],
	},
	{
		"name": "Stroke Regular",
		"use": "Botón ENVIAR de los códigos (2 textos)",
		"sample": "ENVIAR",
		"candidates": ["LiberationSans-Regular.ttf"],
	},
]

var _fonts_dir: String = ""
var _catalog: FontCatalog = null


func _ready() -> void:
	_fonts_dir = AssetImporter.default_work_dir().path_join("fuentes")
	_catalog = FontCatalog.load_default()
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	scroll.add_child(rows)
	var intro := Label.new()
	intro.text = "Alternativas de cada fuente del original; la elegida (D-045) aparece marcada en verde. Originales en: %s" % _fonts_dir
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	rows.add_child(intro)
	for family: Dictionary in FAMILIES:
		_add_family(rows, family)


func _add_family(rows: VBoxContainer, family: Dictionary) -> void:
	rows.add_child(HSeparator.new())
	var header := Label.new()
	header.text = "%s — %s" % [family["name"], family["use"]]
	header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	rows.add_child(header)
	var sample: String = family["sample"]
	var original := _load_original(family["name"])
	rows.add_child(_sample_row("Original", original, sample, "(no se encuentra la fuente original)"))
	var chosen := _chosen_file(family["name"])
	var letter := 0
	for file_name: String in family["candidates"]:
		var tag := "%s. %s" % [char(65 + letter), file_name.get_basename()]
		letter += 1
		if file_name == chosen:
			tag += " (elegida)"
		rows.add_child(_sample_row(tag, _load_candidate(file_name), sample, "(falta %s)" % file_name, file_name == chosen))


func _sample_row(title: String, font: Font, sample: String, missing_text: String, highlighted: bool = false) -> HBoxContainer:
	var row := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = title
	name_label.custom_minimum_size = Vector2(420.0, 0.0)
	if highlighted:
		name_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.45))
	row.add_child(name_label)
	var text := Label.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.autowrap_mode = TextServer.AUTOWRAP_WORD
	if font == null:
		text.text = missing_text
		text.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		text.text = sample
		text.add_theme_font_override("font", font)
		text.add_theme_font_size_override("font_size", SAMPLE_SIZE)
	row.add_child(text)
	return row


## Archivo de la alternativa elegida para una fuente del original, o "" si no hay catálogo.
func _chosen_file(family_name: String) -> String:
	if _catalog == null or not _catalog.has_font(family_name):
		return ""
	return _catalog.get_font(family_name).resource_path.get_file()


func _load_original(family_name: String) -> Font:
	var path := _fonts_dir.path_join(family_name + ".ttf")
	if not FileAccess.file_exists(path):
		return null
	var font := FontFile.new()
	if font.load_dynamic_font(path) != OK:
		return null
	return font


func _load_candidate(file_name: String) -> Font:
	var path := CANDIDATES_DIR.path_join(file_name)
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Font
