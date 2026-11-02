extends Control
## Tablero de sonidos (hito 4): escucha la música y los efectos del original con su volumen.
##
## Uso: abre sound_board.tscn y pulsa F6. Pulsa un sonido para oírlo, como lo reproduciría el
## juego (AudioManager, con el volumen de config.xml). Abajo se avisa de los sonidos que nombran
## los datos y no existen.

var _music_list: ItemList
var _sfx_list: ItemList
var _info: Label
var _music_ids: PackedStringArray = []
var _sfx_ids: PackedStringArray = []


func _ready() -> void:
	var area := get_viewport_rect().size
	var columns := HBoxContainer.new()
	columns.position = Vector2(16.0, 16.0)
	columns.size = Vector2(area.x - 32.0, area.y - 200.0)
	columns.add_theme_constant_override("separation", 24)
	add_child(columns)
	_music_ids = _ids_in(AudioManager.MUSIC_DIR)
	_sfx_ids = _ids_in(AudioManager.SFX_DIR)
	_music_list = _column(columns, "Música (%d)" % _music_ids.size(), _music_ids, 0.3)
	_sfx_list = _column(columns, "Efectos (%d)" % _sfx_ids.size(), _sfx_ids, 0.7)
	_music_list.item_selected.connect(_on_music_selected)
	_sfx_list.item_selected.connect(_on_sfx_selected)
	var bottom := VBoxContainer.new()
	bottom.position = Vector2(16.0, area.y - 170.0)
	bottom.size = Vector2(area.x - 32.0, 150.0)
	add_child(bottom)
	var stop := Button.new()
	stop.text = "Parar música"
	stop.custom_minimum_size = Vector2(240.0, 48.0)
	stop.pressed.connect(AudioManager.stop_music)
	bottom.add_child(stop)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	bottom.add_child(_info)
	_info.text = _missing_report()


func _column(parent: HBoxContainer, title: String, ids: PackedStringArray, ratio: float) -> ItemList:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_stretch_ratio = ratio
	parent.add_child(column)
	var label := Label.new()
	label.text = title
	column.add_child(label)
	var list := ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.max_columns = 0 if ratio > 0.5 else 1
	list.same_column_width = true
	list.fixed_column_width = 330
	for sound_id: String in ids:
		list.add_item(sound_id)
	column.add_child(list)
	return list


func _on_music_selected(index: int) -> void:
	var sound_id := StringName(_music_ids[index])
	AudioManager.stop_music()
	AudioManager.play_music(sound_id)
	_info.text = "Música %s · volumen %.2f" % [sound_id, AudioManager.get_configured_volume(sound_id)]


func _on_sfx_selected(index: int) -> void:
	var sound_id := StringName(_sfx_ids[index])
	AudioManager.play_sfx(sound_id)
	_info.text = "Efecto %s · volumen %.2f" % [sound_id, AudioManager.get_configured_volume(sound_id)]


## Ids de los sonidos de una carpeta (nombre de archivo sin extensión).
static func _ids_in(directory: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for entry: String in ResourceLoader.list_directory(directory):
		if entry.get_extension() in ["mp3", "ogg", "wav"] and not result.has(entry.get_basename()):
			result.append(entry.get_basename())
	result.sort()
	return result


## Sonidos que nombran los datos (volúmenes, voces del tutorial, habilidades y golpes de los
## aliens) y no existen.
func _missing_report() -> String:
	var known: Dictionary[String, bool] = {}
	for sound_id: String in _music_ids + _sfx_ids:
		known[sound_id] = true
	var missing: PackedStringArray = []
	var referenced: PackedStringArray = []
	if AlienRegistry.config != null:
		for sound_id: StringName in AlienRegistry.config.sound_volumes:
			referenced.append(str(sound_id))
		for voice: StringName in AlienRegistry.config.tutorial_voices.values():
			referenced.append(str(voice))
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.hit_sound != null:
			referenced.append(str(alien.hit_sound.sound_id))
		for skill: SkillData in alien.skills:
			for cue: SoundCueData in skill.sounds:
				referenced.append(str(cue.sound_id))
	for sound_id: String in referenced:
		if not sound_id.is_empty() and not known.has(sound_id) and not missing.has(sound_id):
			missing.append(sound_id)
	if missing.is_empty():
		return "Todos los sonidos que nombran los datos existen (%d archivos)." % known.size()
	return "Faltan %d sonidos que nombran los datos: %s" % [missing.size(), ", ".join(missing)]
