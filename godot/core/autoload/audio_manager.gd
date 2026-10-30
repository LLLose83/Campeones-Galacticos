extends Node
## Música y efectos de sonido (principio 5: un único responsable del audio).
##
## Los sonidos se piden por su nombre en el original (por ejemplo [code]SkillAnnouncement[/code]
## o [code]MusicTournament[/code], DISEÑO §14.3) y se buscan por convención:
## - música: res://assets/audio/music/<nombre>.<ogg|wav|mp3>
## - efectos: res://assets/audio/sfx/<nombre>.<ogg|wav|mp3>
## Añadir un sonido es copiar el archivo con su nombre (hito 4); no hace falta tocar código.
## El silencio del original actúa sobre el bus maestro. La Fase 2 añadirá volúmenes por bus.

const MASTER_BUS: StringName = &"Master"
const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"
const MUSIC_DIR: String = "res://assets/audio/music"
const SFX_DIR: String = "res://assets/audio/sfx"
const EXTENSIONS: PackedStringArray = ["ogg", "wav", "mp3"]
## Efectos que pueden sonar a la vez.
const SFX_VOICES: int = 8

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _next_sfx_player: int = 0
var _current_music: StringName = &""
## Sonidos ya cargados, por ruta.
var _streams: Dictionary[String, AudioStream] = {}
## Sonidos que no se encontraron, para avisar una sola vez de cada uno.
var _missing: Dictionary[String, bool] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(MUSIC_BUS)
	_ensure_bus(SFX_BUS)
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = MUSIC_BUS
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)
	for i: int in SFX_VOICES:
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer%d" % i
		player.bus = SFX_BUS
		add_child(player)
		_sfx_players.append(player)


## Reproduce un efecto de sonido. Devuelve false si no existe.
func play_sfx(sound_id: StringName) -> bool:
	var stream := _find_stream(SFX_DIR, sound_id)
	if stream == null:
		return false
	var player := _sfx_players[_next_sfx_player]
	_next_sfx_player = (_next_sfx_player + 1) % _sfx_players.size()
	player.stream = stream
	player.play()
	return true


## Pone una música en bucle. Si esa música ya está sonando, no la reinicia.
## Devuelve false si no existe.
func play_music(music_id: StringName) -> bool:
	if music_id == _current_music and _music_player.playing:
		return true
	var stream := _find_stream(MUSIC_DIR, music_id)
	if stream == null:
		return false
	_current_music = music_id
	_music_player.stream = stream
	_music_player.play()
	return true


func stop_music() -> void:
	_current_music = &""
	_music_player.stop()


## Nombre de la música actual (vacío si no suena ninguna).
func get_current_music() -> StringName:
	return _current_music


## Activa o desactiva el silencio general. Emite [signal EventBus.mute_changed] si cambia.
func set_muted(muted: bool) -> void:
	var master_index := AudioServer.get_bus_index(MASTER_BUS)
	if AudioServer.is_bus_mute(master_index) == muted:
		return
	AudioServer.set_bus_mute(master_index, muted)
	EventBus.mute_changed.emit(muted)


func is_muted() -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(MASTER_BUS))


func toggle_mute() -> void:
	set_muted(not is_muted())


func _find_stream(directory: String, sound_id: StringName) -> AudioStream:
	for extension: String in EXTENSIONS:
		var path := "%s/%s.%s" % [directory, sound_id, extension]
		if _streams.has(path):
			return _streams[path]
		if ResourceLoader.exists(path):
			var stream := load(path) as AudioStream
			if stream != null:
				_streams[path] = stream
				return stream
	var key := "%s/%s" % [directory, sound_id]
	if not _missing.has(key):
		_missing[key] = true
		GameLog.warning("AudioManager: no existe el sonido \"%s\" en %s." % [sound_id, directory])
	return null


## La música se repite al terminar, sea cual sea el formato del archivo.
func _on_music_finished() -> void:
	if _current_music != &"":
		_music_player.play()


func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, MASTER_BUS)
