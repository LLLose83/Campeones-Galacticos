class_name AssetImporter
extends RefCounted
## Importa los assets del juego original desde sus SWF (hitos 4 y 5; D-008, D-018, D-041, D-042,
## D-046).
##
## - Animaciones de combate de los aliens: [AlienViewImporter], una por SWF de original/aliens/.
## - Sonidos y música de sounds.swf, con su nombre original, a res://assets/audio/ (D-042).
## - Fuentes incrustadas, a la carpeta de trabajo (no entran en el proyecto: son comerciales y
##   solo sirven para la hoja comparativa, D-019).
## - Fondos de combate (background1–3.swf), convertidos en escenas con [FlashConverter] a
##   res://assets/sprites/stages/ y enlazados desde su escenario (StageData.scene_path).
## - HUD de combate (battlehud.swf), convertido a res://assets/sprites/ui/battlehud/. El arte que
##   el original elegía según el alien, la habilidad, el objeto, el efecto o el reloj queda en
##   piezas enlazadas desde los datos de cada uno (ContentData.art, D-047).
##
## - Pantallas (hito 6, D-051): las SWF de [ScreenSources], convertidas a
##   res://assets/sprites/ui/screens/<swf>/, con sus botones ([FlashRolloutButton]) y su arte por
##   contenido enlazado desde los datos, como el del HUD.
##
## Los archivos intermedios van a la carpeta de trabajo, fuera del proyecto (D-008). Repetir la
## importación con los mismos SWF da los mismos archivos.

signal progress(message: String)

## Músicas y bucles (DISEÑO §14.3): van a res://assets/audio/music/; el resto, a sfx/.
const MUSIC_IDS: PackedStringArray = [
	"GameOverFx", "MusicBattle", "MusicFixture", "MusicMap", "MusicScreens", "MusicSilence",
	"MusicSplash", "MusicTournament", "MusicTournamentFinal", "VersusScreenLoop",
]
const SOUNDS_SWF: String = "sounds.swf"
## Fondos de combate: SWF del original (sin extensión) → escenario de res://data/stages/.
const BACKGROUNDS: Dictionary[String, String] = {
	"background1": "background_1", "background2": "background_2", "background3": "background_3",
}
## Clase de cada SWF de fondo que usa el juego (ExternalLoader.GetNewInstance).
const BACKGROUND_CLASS: String = "BackgroundAsset"
## HUD de combate: SWF y clases que usa el juego (BattleHUD, EffectsDisplayer, SkillDisplayer).
const HUD_SWF: String = "battlehud"
const HUD_CLASSES: PackedStringArray = [
	"HUDBattleAsset", "Alien1MarkerAsset", "Alien2MarkerAsset", "SkillDisplayerAsset", "EffectFxInAsset",
]
## Clips del HUD que eligen su arte por fotograma según el contenido (D-047): clase → papel (y
## carpeta de las piezas, art/<papel>/).
const HUD_SELECTORS: Dictionary[String, String] = {
	"battlehud_fla.alien_avatar_container_75": "avatar",
	"battlehud_fla.faceContainercopy_122": "menu_face",
	"battlehud_fla.faceContainer_20": "swap_face",
	"battlehud_fla.carasataque_129": "attack_face",
	"battlehud_fla.carasdefensa_264": "defense_face",
	"battlehud_fla.option_icon_36": "skill_icon",
	"battlehud_fla.item_icon_101": "item_icon",
	"battlehud_fla.FxOnAlien_mc_2": "effect_fx",
	"battlehud_fla.effectSymbolContainer_8": "effect_icon",
	"battlehud_fla.watch2_279": "watch",
}
## Habilidades de cada tipo con icono en los menús del HUD (opciones 1–4).
const HUD_SKILL_SLOTS: int = 4

## Carpeta con las SWF del original (C:\GC_Remake\original).
var original_dir: String = ""
## Carpeta de trabajo (C:\GC_Remake\extraccion\assets).
var work_dir: String = ""
var assets_dir: String = "res://assets"
var data_dir: String = "res://data"
## Ruta de JPEXS; vacío = buscarlo (ver [Jpexs]).
var jpexs_path: String = ""
## Procesos de JPEXS a la vez.
var threads: int = 2
## Repetir los renders aunque ya existan en la carpeta de trabajo.
var force: bool = false
var import_aliens: bool = true
var import_sounds: bool = true
var import_fonts: bool = true
var import_backgrounds: bool = true
var import_interface: bool = true
var import_screens: bool = true
## Solo estos aliens (ids o nombres de archivo); vacío = todos.
var only_aliens: PackedStringArray = []
## Solo estas SWF de pantallas (nombres sin extensión); vacío = todas las de [ScreenSources].
var only_screens: PackedStringArray = []

var messages: PackedStringArray = []
var written_files: PackedStringArray = []
var errors: int = 0


## Carpeta del original junto al proyecto: <proyecto>/../original.
static func default_original_dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../original").simplify_path()


## Carpeta de trabajo junto al proyecto: <proyecto>/../extraccion/assets.
static func default_work_dir() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../extraccion/assets").simplify_path()


## Hace los pasos elegidos. Devuelve true si no hubo errores.
func run() -> bool:
	if original_dir.is_empty():
		original_dir = default_original_dir()
	if work_dir.is_empty():
		work_dir = default_work_dir()
	_report("Original: %s" % original_dir)
	_report("Trabajo: %s" % work_dir)
	var jpexs := Jpexs.find(jpexs_path)
	if not jpexs.is_valid():
		_error("No se encuentra JPEXS. Instálalo (versión 26.4.0) o indica su ruta.")
		return false
	_report("JPEXS: %s" % jpexs.describe())
	DirAccess.make_dir_recursive_absolute(work_dir)
	if import_sounds:
		_import_sounds(jpexs)
	if import_fonts:
		_import_fonts(jpexs)
	if import_aliens:
		_import_aliens()
	if import_backgrounds:
		_import_backgrounds(jpexs)
	if import_interface:
		_import_hud(jpexs)
	if import_screens:
		_import_screens(jpexs)
	_report("Terminado: %d archivos escritos, %d errores." % [written_files.size(), errors])
	return errors == 0


#region Aliens

func _import_aliens() -> void:
	var aliens_dir := original_dir.path_join("aliens")
	var files := DirAccess.get_files_at(aliens_dir)
	if files.is_empty():
		_error("No hay SWF de aliens en %s." % aliens_dir)
		return
	for file_name: String in files:
		if file_name.get_extension().to_lower() != "swf":
			continue
		var file_id := file_name.get_basename().to_lower()
		var alien_path := data_dir.path_join("aliens").path_join(file_id + ".tres")
		var alien_id := StringName(file_id.capitalize().replace(" ", ""))
		var has_alien := FileAccess.file_exists(alien_path)
		if has_alien:
			alien_id = _read_content_id(alien_path, alien_id)
		if not only_aliens.is_empty() and not only_aliens.has(str(alien_id)) and not only_aliens.has(file_id):
			continue
		_report("Alien %s…" % alien_id)
		var started := Time.get_ticks_msec()
		var importer := AlienViewImporter.new()
		importer.alien_id = alien_id
		importer.file_prefix = file_id
		importer.progress = _report
		importer.swf_path = aliens_dir.path_join(file_name)
		importer.work_dir = work_dir
		importer.output_dir = assets_dir.path_join("sprites/aliens").path_join(file_id)
		importer.jpexs_path = jpexs_path
		importer.threads = threads
		importer.force_render = force
		var ok := importer.run()
		for message: String in importer.messages:
			_report("  " + message)
		written_files.append_array(importer.written_files)
		if not ok:
			_error("  No se pudo importar %s." % alien_id)
			continue
		if not has_alien:
			_report("  Aviso: no existe %s; las animaciones no quedan enlazadas a ningún alien." % alien_path)
		else:
			_link_view(alien_path, importer.view.resource_path)
		_report("  Listo en %.0f s." % ((Time.get_ticks_msec() - started) / 1000.0))


## Id del contenido en su archivo de datos (la propiedad id de la sección [resource]).
static func _read_content_id(alien_path: String, fallback: StringName) -> StringName:
	return _read_string_name(alien_path, "id", fallback)


## Valor de una propiedad de tipo StringName del recurso de un .tres (id, card_id…).
static func _read_string_name(data_path: String, property: String, fallback: StringName) -> StringName:
	var text := FileAccess.get_file_as_string(data_path)
	var section := text.find("\n[resource]")
	if section < 0:
		return fallback
	var found := RegEx.create_from_string("(?m)^" + property + " = &\"([^\"]+)\"").search(text, section)
	return StringName(found.get_string(1)) if found != null else fallback


## Enlaza el alien con sus animaciones (campo view_path). Cambia solo esa línea del archivo.
func _link_view(alien_path: String, view_path: String) -> void:
	# Va justo después de skills, en el orden en que Godot guarda las propiedades de AlienData.
	_link_property(alien_path, "view_path", view_path, "(?m)^skills = .*$")


## Pone [param property] = [param value] en un .tres de datos: cambia la línea si existe o la
## añade tras la que encaja con [param after_pattern] (o al final del archivo si está vacío).
func _link_property(data_path: String, property: String, value: String, after_pattern: String = "") -> void:
	var text := FileAccess.get_file_as_string(data_path)
	var line := "%s = \"%s\"" % [property, value]
	var existing := RegEx.create_from_string("(?m)^%s = \"[^\"]*\"$" % property)
	var updated := text
	if existing.search(text) != null:
		updated = existing.sub(text, line)
	elif after_pattern.is_empty():
		updated = text.strip_edges(false, true) + "\n" + line + "\n"
	else:
		var anchor := RegEx.create_from_string(after_pattern).search(text)
		if anchor == null:
			_error("  No se encuentra dónde poner %s en %s." % [property, data_path])
			return
		updated = text.insert(anchor.get_end(), "\n" + line)
	if updated == text:
		return
	var file := FileAccess.open(data_path, FileAccess.WRITE)
	if file == null:
		_error("  No se pudo escribir %s." % data_path)
		return
	file.store_string(updated)
	file.close()
	written_files.append(data_path)

#endregion

#region Fondos

## Convierte los fondos de combate en escenas (D-044, D-046) y los enlaza desde su escenario.
func _import_backgrounds(jpexs: Jpexs) -> void:
	for swf_name: String in BACKGROUNDS:
		var swf := original_dir.path_join(swf_name + ".swf")
		if not FileAccess.file_exists(swf):
			_error("No existe %s." % swf)
			continue
		_report("Fondo %s…" % swf_name)
		var started := Time.get_ticks_msec()
		var converter := FlashConverter.new()
		converter.swf_path = swf
		converter.roots = [BACKGROUND_CLASS]
		converter.work_dir = work_dir.path_join("flash").path_join(swf_name)
		converter.output_dir = assets_dir.path_join("sprites/stages").path_join(swf_name)
		converter.jpexs = jpexs
		converter.force = force
		var ok := converter.run()
		for message: String in converter.messages:
			_report("  " + message)
		for warning: String in converter.warnings:
			_report("  Aviso: " + warning)
		written_files.append_array(converter.written_files)
		if not ok or not converter.root_scenes.has(BACKGROUND_CLASS):
			_error("  No se pudo convertir %s." % swf_name)
			continue
		var stage_path := data_dir.path_join("stages").path_join(BACKGROUNDS[swf_name] + ".tres")
		if FileAccess.file_exists(stage_path):
			_link_property(stage_path, "scene_path", converter.root_scenes[BACKGROUND_CLASS])
		else:
			_report("  Aviso: no existe %s; el fondo no queda enlazado a ningún escenario." % stage_path)
		_report("  Listo en %.0f s." % ((Time.get_ticks_msec() - started) / 1000.0))

#endregion

#region HUD de combate

## Convierte el HUD de combate (D-044, D-046) y enlaza sus piezas de arte desde los datos (D-047).
func _import_hud(jpexs: Jpexs) -> void:
	var swf := original_dir.path_join(HUD_SWF + ".swf")
	if not FileAccess.file_exists(swf):
		_error("No existe %s." % swf)
		return
	_report("HUD de combate…")
	var started := Time.get_ticks_msec()
	var converter := FlashConverter.new()
	converter.swf_path = swf
	converter.roots = HUD_CLASSES
	converter.selectors = HUD_SELECTORS
	converter.work_dir = work_dir.path_join("flash").path_join(HUD_SWF)
	converter.output_dir = assets_dir.path_join("sprites/ui").path_join(HUD_SWF)
	converter.jpexs = jpexs
	converter.force = force
	var ok := converter.run()
	for message: String in converter.messages:
		_report("  " + message)
	for warning: String in converter.warnings:
		_report("  Aviso: " + warning)
	written_files.append_array(converter.written_files)
	if not ok:
		_error("  No se pudo convertir el HUD.")
		return
	_link_hud_art(converter.art_pieces)
	_report("  Listo en %.0f s." % ((Time.get_ticks_msec() - started) / 1000.0))


## Enlaza cada pieza del HUD con su contenido, por la etiqueta del fotograma, que es el id del
## original: retratos y caras (aliens), iconos de habilidades (aliens, por posición en el menú),
## iconos de objetos, efectos sobre el alien e iconos de estado (efectos) y relojes.
func _link_hud_art(pieces: Dictionary[String, Dictionary]) -> void:
	var used: Dictionary[String, bool] = {}
	var linked := 0
	for alien_path: String in _data_files("aliens"):
		var alien_id := _read_content_id(alien_path, &"")
		var values: Dictionary[StringName, String] = {}
		_take_piece(pieces, "avatar", alien_id, ArtRoles.HUD_AVATAR, values, used)
		_take_piece(pieces, "menu_face", alien_id, ArtRoles.HUD_MENU_FACE, values, used)
		_take_piece(pieces, "swap_face", alien_id, ArtRoles.HUD_SWAP_FACE, values, used)
		_take_piece(pieces, "attack_face", alien_id, ArtRoles.HUD_ATTACK_FACE, values, used)
		_take_piece(pieces, "defense_face", alien_id, ArtRoles.HUD_DEFENSE_FACE, values, used)
		for slot: int in range(1, HUD_SKILL_SLOTS + 1):
			_take_piece(pieces, "skill_icon", "%sAttack%d" % [alien_id, slot], ArtRoles.hud_attack_icon(slot), values, used)
			_take_piece(pieces, "skill_icon", "%sDefense%d" % [alien_id, slot], ArtRoles.hud_defense_icon(slot), values, used)
		linked += _link_art(alien_path, values)
	for item_path: String in _data_files("items"):
		var values: Dictionary[StringName, String] = {}
		_take_piece(pieces, "item_icon", _read_content_id(item_path, &""), ArtRoles.HUD_ICON, values, used)
		linked += _link_art(item_path, values)
	for effect_path: String in _data_files("effects"):
		var effect_id := _read_content_id(effect_path, &"")
		var values: Dictionary[StringName, String] = {}
		_take_piece(pieces, "effect_fx", effect_id, ArtRoles.HUD_FX, values, used)
		_take_piece(pieces, "effect_icon", effect_id, ArtRoles.HUD_ICON, values, used)
		linked += _link_art(effect_path, values)
	for watch_path: String in _data_files("watches"):
		var values: Dictionary[StringName, String] = {}
		_take_piece(pieces, "watch", _read_content_id(watch_path, &""), ArtRoles.HUD_MARKER, values, used)
		linked += _link_art(watch_path, values)
	var unused: PackedStringArray = []
	for role: String in pieces:
		for label: String in pieces[role]:
			if not used.has("%s/%s" % [role, label]):
				unused.append("%s/%s" % [role, label])
	_report("  Arte enlazado en %d archivos de datos." % linked)
	if not unused.is_empty():
		_report("  Piezas sin contenido que las use (%d): %s" % [unused.size(), ", ".join(unused)])


static func _take_piece(pieces: Dictionary[String, Dictionary], role: String, label: String, art_role: StringName, values: Dictionary[StringName, String], used: Dictionary[String, bool]) -> void:
	var by_label: Dictionary = pieces.get(role, {})
	if by_label.has(label):
		values[art_role] = by_label[label]
		used["%s/%s" % [role, label]] = true


## .tres de una carpeta de datos, ordenados.
func _data_files(folder: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var directory := data_dir.path_join(folder)
	for file_name: String in DirAccess.get_files_at(directory):
		if file_name.get_extension() == "tres":
			result.append(directory.path_join(file_name))
	result.sort()
	return result


## Añade estos papeles al arte de un contenido (ContentData.art), conservando los que ya tenía.
## Devuelve 1 si el archivo cambió.
func _link_art(data_path: String, values: Dictionary[StringName, String]) -> int:
	if values.is_empty():
		return 0
	var text := FileAccess.get_file_as_string(data_path)
	var updated := with_art(text, values)
	if updated == text:
		return 0
	var file := FileAccess.open(data_path, FileAccess.WRITE)
	if file == null:
		_error("  No se pudo escribir %s." % data_path)
		return 0
	file.store_string(updated)
	file.close()
	written_files.append(data_path)
	return 1


## El texto de un .tres de contenido con [param values] añadidos a su propiedad art. Lo escribe
## como Godot (claves ordenadas, al final del recurso, que es donde Godot guarda las propiedades
## de ContentData), así que el archivo es el mismo que si se guardara desde el editor; el resto
## del archivo no cambia.
static func with_art(text: String, values: Dictionary[StringName, String]) -> String:
	var merged: Dictionary[StringName, String] = {}
	var block := RegEx.create_from_string("(?ms)^art = Dictionary\\[StringName, String\\]\\(\\{\\n(.*?)\\n\\}\\)\\n?")
	var found := block.search(text)
	var body := text
	if found != null:
		for entry: RegExMatch in RegEx.create_from_string("&\"([^\"]*)\": \"([^\"]*)\"").search_all(found.get_string(1)):
			merged[StringName(entry.get_string(1))] = entry.get_string(2)
		body = text.substr(0, found.get_start()) + text.substr(found.get_end())
	merged.merge(values, true)
	var keys := merged.keys()
	keys.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	var lines: PackedStringArray = []
	for key: StringName in keys:
		lines.append("&\"%s\": \"%s\"" % [key, merged[key]])
	return body.strip_edges(false, true) + "\nart = Dictionary[StringName, String]({\n%s\n})\n" % ",\n".join(lines)

#endregion

#region Pantallas

## Convierte las SWF de pantallas de [ScreenSources] (D-051) y enlaza su arte por contenido desde
## los datos (D-047).
func _import_screens(jpexs: Jpexs) -> void:
	for source: ScreenSources.Source in ScreenSources.all():
		if not only_screens.is_empty() and not only_screens.has(source.swf):
			continue
		var swf := original_dir.path_join(source.swf + ".swf")
		if not FileAccess.file_exists(swf):
			_error("No existe %s." % swf)
			continue
		_report("Pantallas de %s…" % source.swf)
		var started := Time.get_ticks_msec()
		var converter := FlashConverter.new()
		converter.swf_path = swf
		converter.roots = source.roots
		converter.selectors = source.selectors
		converter.class_scripts = ScreenSources.CLASS_SCRIPTS
		converter.language_frame = ScreenSources.LANGUAGE_FRAME
		converter.work_dir = work_dir.path_join("flash").path_join(source.swf)
		converter.output_dir = assets_dir.path_join(ScreenSources.OUTPUT_DIR).path_join(source.swf)
		converter.jpexs = jpexs
		converter.force = force
		var ok := converter.run()
		for message: String in converter.messages:
			_report("  " + message)
		for warning: String in converter.warnings:
			_report("  Aviso: " + warning)
		written_files.append_array(converter.written_files)
		if not ok:
			_error("  No se pudo convertir %s." % source.swf)
			continue
		_link_screen_art(source, converter.art_pieces)
		_report("  Listo en %.0f s." % ((Time.get_ticks_msec() - started) / 1000.0))


## Enlaza las piezas de una SWF de pantallas con su contenido, según su tabla: la etiqueta del
## fotograma es el id del contenido (o la propiedad que indique el enlace).
func _link_screen_art(source: ScreenSources.Source, pieces: Dictionary[String, Dictionary]) -> void:
	var used: Dictionary[String, bool] = {}
	var linked := 0
	for link: ScreenSources.ArtLink in source.links:
		for data_path: String in _data_files(link.data_folder):
			var label := String(_read_string_name(data_path, link.id_property, &""))
			if label.is_empty():
				continue
			var values: Dictionary[StringName, String] = {}
			_take_piece(pieces, link.piece_role, label, link.art_role, values, used)
			linked += _link_art(data_path, values)
	var unused: PackedStringArray = []
	for role: String in pieces:
		for label: String in pieces[role]:
			if not used.has("%s/%s" % [role, label]):
				unused.append("%s/%s" % [role, label])
	if not source.links.is_empty():
		_report("  Arte enlazado en %d archivos de datos." % linked)
	if not unused.is_empty():
		_report("  Piezas sin contenido que las use (%d): %s" % [unused.size(), ", ".join(unused)])

#endregion

#region Sonidos

func _import_sounds(jpexs: Jpexs) -> void:
	var swf := original_dir.path_join(SOUNDS_SWF)
	if not FileAccess.file_exists(swf):
		_error("No existe %s." % swf)
		return
	_report("Sonidos…")
	var export_dir := work_dir.path_join("sonidos")
	_clear_dir(export_dir)
	if not jpexs.export_items("sound", "mp3_wav", swf, export_dir):
		_error("JPEXS no pudo exportar los sonidos: %s" % jpexs.last_output)
		return
	# Los nombres se toman de la tabla de clases de la SWF y no del nombre de archivo, que JPEXS
	# puede estropear si el sistema no usa UTF-8 (Goudaño → Gouda?o).
	var symbols_dir := work_dir.path_join("sonidos_clases")
	_clear_dir(symbols_dir)
	if not jpexs.export_items("symbolClass", "csv", swf, symbols_dir):
		_error("JPEXS no pudo exportar la tabla de clases de los sonidos: %s" % jpexs.last_output)
		return
	var names := read_symbol_classes(symbols_dir.path_join("symbols.csv"))
	if names.is_empty():
		_error("La tabla de clases de %s está vacía." % SOUNDS_SWF)
		return
	var count := 0
	for file_name: String in _files_recursive(export_dir):
		# JPEXS los llama <id>_<NombreDeClase>.mp3; el sonido sin nombre (-1) es la línea de
		# tiempo de la SWF, vacía.
		var base := file_name.get_file().get_basename()
		var separator := base.find("_")
		if separator < 0:
			continue
		var character_id := base.substr(0, separator)
		if not character_id.is_valid_int() or not names.has(int(character_id)):
			_error("Sonido sin clase en la SWF: %s." % file_name.get_file())
			continue
		var sound_id: String = names[int(character_id)]
		var folder := "music" if MUSIC_IDS.has(sound_id) else "sfx"
		var target_dir := assets_dir.path_join("audio").path_join(folder)
		DirAccess.make_dir_recursive_absolute(target_dir)
		var target := target_dir.path_join("%s.%s" % [sound_id, file_name.get_extension().to_lower()])
		if not _copy_if_changed(file_name, target):
			_error("No se pudo copiar %s." % target)
			continue
		count += 1
	_report("  %d sonidos." % count)

#endregion

#region Fuentes

## Exporta las fuentes de todas las SWF a <trabajo>/fuentes/<Familia>.ttf, quedándose con la
## versión con más glifos de cada una.
func _import_fonts(jpexs: Jpexs) -> void:
	_report("Fuentes…")
	var export_dir := work_dir.path_join("fuentes_swf")
	_clear_dir(export_dir)
	if not jpexs.export_items("font", "ttf", original_dir, export_dir):
		_error("JPEXS no pudo exportar las fuentes: %s" % jpexs.last_output)
		return
	var best: Dictionary[String, String] = {}
	var best_size: Dictionary[String, int] = {}
	for file_name: String in _files_recursive(export_dir):
		if file_name.get_extension().to_lower() != "ttf":
			continue
		var base := file_name.get_file().get_basename()
		var family := base.substr(base.find("_") + 1)
		var size := FileAccess.get_file_as_bytes(file_name).size()
		if not best.has(family) or size > best_size[family]:
			best[family] = file_name
			best_size[family] = size
	var fonts_dir := work_dir.path_join("fuentes")
	DirAccess.make_dir_recursive_absolute(fonts_dir)
	for family: String in best:
		_copy_if_changed(best[family], fonts_dir.path_join(family + ".ttf"))
	_report("  %d familias en %s." % [best.size(), fonts_dir])

#endregion

#region Utilidades

## Lee la tabla de clases que exporta JPEXS (-export symbolClass): líneas «id;"Nombre"».
## Devuelve id → nombre.
static func read_symbol_classes(csv_path: String) -> Dictionary[int, String]:
	var result: Dictionary[int, String] = {}
	if not FileAccess.file_exists(csv_path):
		return result
	for line: String in FileAccess.get_file_as_string(csv_path).split("\n", false):
		var separator := line.find(";")
		if separator < 0:
			continue
		var character_id := line.substr(0, separator).strip_edges()
		var class_name_text := line.substr(separator + 1).strip_edges()
		if not character_id.is_valid_int() or class_name_text.length() < 2:
			continue
		if class_name_text.begins_with("\"") and class_name_text.ends_with("\""):
			class_name_text = class_name_text.substr(1, class_name_text.length() - 2).replace("\"\"", "\"")
		result[int(character_id)] = class_name_text
	return result


func _report(message: String) -> void:
	messages.append(message)
	progress.emit(message)


func _error(message: String) -> void:
	errors += 1
	_report(message)


## Copia solo si el contenido cambia (así repetir no marca archivos como modificados).
func _copy_if_changed(from: String, to: String) -> bool:
	var content := FileAccess.get_file_as_bytes(from)
	if FileAccess.file_exists(to) and FileAccess.get_file_as_bytes(to) == content:
		return true
	var file := FileAccess.open(to, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(content)
	file.close()
	written_files.append(to)
	return true


static func _files_recursive(directory: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for file_name: String in DirAccess.get_files_at(directory):
		result.append(directory.path_join(file_name))
	for sub_dir: String in DirAccess.get_directories_at(directory):
		result.append_array(_files_recursive(directory.path_join(sub_dir)))
	result.sort()
	return result


static func _clear_dir(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path)
	for file_name: String in _files_recursive(path):
		DirAccess.remove_absolute(file_name)

#endregion
