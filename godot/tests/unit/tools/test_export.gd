extends GutTest
## Exportación a Windows (D-055), Linux y Mac (D-065), e icono (D-056): los presets, los iconos del
## proyecto y que el juego no use nada de lo que la exportación deja fuera.

const PRESETS_PATH: String = "res://export_presets.cfg"
const PRESET_NAME: String = "Windows Desktop"
const LINUX_PRESET: String = "Linux"
const MAC_PRESET: String = "macOS"
const EXE_NAME: String = "Campeones Galácticos.exe"
const EXCLUDED_FILTERS: Array[String] = ["tools/*", "tests/*", "addons/gut/*"]
## Carpetas que no se exportan, o que no son del juego.
const SKIPPED_DIRS: Array[String] = ["res://tools", "res://tests", "res://addons", "res://.godot"]
const EXCLUDED_PATHS: Array[String] = ["res://tools/", "res://tests/", "res://addons/gut"]
const ICON_SIZES: Array[int] = [16, 24, 32, 48, 256]


func _preset_section(config: ConfigFile, preset: String = PRESET_NAME) -> String:
	for section: String in config.get_sections():
		if not section.ends_with(".options") and config.get_value(section, "name", "") == preset:
			return section
	return ""


func test_the_windows_preset() -> void:
	var config := ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "export_presets.cfg se lee.")
	var section := _preset_section(config)
	assert_ne(section, "", "Hay un preset «%s»." % PRESET_NAME)
	if section.is_empty():
		return
	assert_eq(config.get_value(section, "platform"), "Windows Desktop")
	assert_true(String(config.get_value(section, "export_path")).ends_with(EXE_NAME), "Nombre del .exe.")
	var excluded := String(config.get_value(section, "exclude_filter"))
	for filter: String in EXCLUDED_FILTERS:
		assert_true(excluded.contains(filter), "No exporta %s." % filter)
	var options := section + ".options"
	assert_true(config.get_value(options, "binary_format/embed_pck"), "Un solo .exe.")
	assert_eq(config.get_value(options, "binary_format/architecture"), "x86_64")
	assert_true(config.get_value(options, "application/modify_resources"), "Icono y datos del .exe.")
	assert_eq(config.get_value(options, "application/product_name"),
			ProjectSettings.get_setting("application/config/name"))
	assert_eq(config.get_value(options, "application/file_description"), "Campeones Galácticos")
	var version := String(ProjectSettings.get_setting("application/config/version")) + ".0"
	assert_eq(config.get_value(options, "application/file_version"), version, "Versión del juego.")
	assert_eq(config.get_value(options, "application/product_version"), version)
	assert_eq(config.get_value(options, "application/icon"),
			ProjectSettings.get_setting("application/config/windows_native_icon"))


func test_the_linux_preset() -> void:
	var config := ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "export_presets.cfg se lee.")
	var section := _preset_section(config, LINUX_PRESET)
	assert_ne(section, "", "Hay un preset «%s»." % LINUX_PRESET)
	if section.is_empty():
		return
	assert_eq(config.get_value(section, "platform"), "Linux")
	_assert_excluded(config, section)
	var options := section + ".options"
	assert_true(config.get_value(options, "binary_format/embed_pck"), "Un solo archivo.")
	assert_eq(config.get_value(options, "binary_format/architecture"), "x86_64")
	assert_true(config.get_value(options, "texture_format/s3tc_bptc"))
	assert_false(config.get_value(options, "texture_format/etc2_astc"), "Sin las texturas de Mac.")


func test_the_mac_preset() -> void:
	var config := ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "export_presets.cfg se lee.")
	var section := _preset_section(config, MAC_PRESET)
	assert_ne(section, "", "Hay un preset «%s»." % MAC_PRESET)
	if section.is_empty():
		return
	assert_eq(config.get_value(section, "platform"), "macOS")
	_assert_excluded(config, section)
	var options := section + ".options"
	assert_eq(config.get_value(options, "binary_format/architecture"), "universal", "Intel y Apple Silicon.")
	assert_ne(config.get_value(options, "application/bundle_identifier"), "", "Mac exige un identificador.")
	var version := String(ProjectSettings.get_setting("application/config/version"))
	assert_eq(config.get_value(options, "application/short_version"), version, "Versión del juego.")
	assert_eq(config.get_value(options, "application/version"), version)
	assert_eq(config.get_value(options, "codesign/codesign"), 1, "Firma local: sin ella, Apple Silicon no lo abre.")
	assert_eq(config.get_value(options, "notarization/notarization"), 0, "Sin la certificación de Apple.")
	assert_true(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc"),
			"Godot exige importar las texturas ETC2/ASTC para exportar a Mac.")


func _assert_excluded(config: ConfigFile, section: String) -> void:
	var excluded := String(config.get_value(section, "exclude_filter"))
	for filter: String in EXCLUDED_FILTERS:
		assert_true(excluded.contains(filter), "No exporta %s." % filter)


func test_the_icons() -> void:
	var png := String(ProjectSettings.get_setting("application/config/icon"))
	assert_true(ResourceLoader.exists(png), "Icono de la ventana: %s." % png)
	var ico := String(ProjectSettings.get_setting("application/config/windows_native_icon"))
	var bytes := FileAccess.get_file_as_bytes(ico)
	assert_gt(bytes.size(), 6, "Icono de Windows: %s." % ico)
	if bytes.size() <= 6:
		return
	assert_eq(bytes.decode_u16(0), 0, "Cabecera de .ico.")
	assert_eq(bytes.decode_u16(2), 1, "Tipo icono.")
	var sizes: Array[int] = []
	for index: int in bytes.decode_u16(4):
		var width := bytes[6 + index * 16]
		sizes.append(256 if width == 0 else width)
	for size: int in ICON_SIZES:
		assert_has(sizes, size, "El .ico tiene %d px." % size)


func test_the_game_does_not_use_what_is_not_exported() -> void:
	var found: Array[String] = []
	_scan("res://", found)
	assert_eq(found, [] as Array[String], "El juego no carga nada de tools/, tests/ ni GUT.")


## Busca rutas excluidas en el código de los scripts del juego (sin sus comentarios), y en sus
## escenas y recursos fuera de assets/ (lo que hay en assets/ lo genera la herramienta de
## importación, y solo enlaza el reproductor).
func _scan(dir_path: String, found: Array[String]) -> void:
	for skipped: String in SKIPPED_DIRS:
		if dir_path.begins_with(skipped):
			return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for file: String in dir.get_files():
		var extension := file.get_extension()
		var in_assets := dir_path.begins_with("res://assets")
		if extension == "gd" or (not in_assets and extension in ["tscn", "tres"]):
			var path := dir_path.path_join(file)
			for line: String in FileAccess.get_file_as_string(path).split("\n"):
				if line.strip_edges().begins_with("#"):
					continue  # los comentarios pueden nombrar las herramientas
				for excluded: String in EXCLUDED_PATHS:
					if line.contains(excluded):
						found.append("%s → %s" % [path, excluded])
	for sub: String in dir.get_directories():
		_scan(dir_path.path_join(sub), found)
