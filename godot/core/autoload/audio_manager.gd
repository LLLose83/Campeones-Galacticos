extends Node
## Música y efectos de sonido (principio 5: un único responsable del audio).
##
## Los sonidos se piden por su nombre en el original (por ejemplo [code]SkillAnnouncement[/code]
## o [code]MusicTournament[/code], DISEÑO §14.3) y se buscan por convención:
## - música: res://assets/audio/music/<nombre>.<ogg|wav|mp3>
## - efectos: res://assets/audio/sfx/<nombre>.<ogg|wav|mp3>
## Añadir un sonido es copiar el archivo con su nombre; no hace falta tocar código. Los del
## original los copia la herramienta de assets (hito 4, D-042).
##
## Volumen, como en el original (Sfx): el de config.xml para ese sonido (Volume_<id>, 1 si no
## tiene) o el que se indique al reproducirlo (las habilidades traen el suyo en config.json), por
## el volumen general (master_volume). El silencio actúa sobre el bus maestro. La Fase 2 añadirá
## volúmenes por bus.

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


## Reproduce un efecto de sonido. Con [param volume] negativo usa el volumen configurado para ese
## sonido. Devuelve false si no existe.
func play_sfx(sound_id: StringName, volume: float = -1.0) -> bool:
	var stream := _find_stream(SFX_DIR, sound_id)
	if stream == null:
		return false
	var player := _sfx_players[_next_sfx_player]
	_next_sfx_player = (_next_sfx_player + 1) % _sfx_players.size()
	player.stream = stream
	player.volume_db = _to_db(_final_volume(sound_id, volume))
	player.play()
	return true


## Para todos los efectos de sonido (la música sigue). Sirve al salir de una pantalla y en las
## pruebas: un sonido que sigue sonando al cerrar Godot se queda sin liberar y Godot lo avisa.
func stop_all_sfx() -> void:
	for player: AudioStreamPlayer in _sfx_players:
		player.stop()


## Reproduce un sonido con su volumen de datos (por ejemplo, el de una habilidad).
func play_cue(cue: SoundCueData) -> bool:
	if cue == null or cue.sound_id.is_empty():
		return false
	return play_sfx(cue.sound_id, cue.volume)


## Volumen configurado para un sonido (Volume_<id> de config.xml), sin el volumen general.
func get_configured_volume(sound_id: StringName) -> float:
	var config := _config()
	return config.get_sound_volume(sound_id) if config != null else 1.0


## Pone una música en bucle. Si esa música ya está sonando, no la reinicia.
## Devuelve false si no existe.
func play_music(music_id: StringName) -> bool:
	if music_id == _current_music and _music_player.playing:
		return true
	var stream := _find_stream(MUSIC_DIR, music_id)
	if stream == null:
		return false
	_current_music = music_id
	_set_loop(stream)
	_music_player.stream = stream
	_music_player.volume_db = _to_db(_final_volume(music_id, -1.0))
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


## Volumen lineal final: el indicado (o el configurado si es negativo) por el volumen general.
func _final_volume(sound_id: StringName, volume: float) -> float:
	var base := volume if volume >= 0.0 else get_configured_volume(sound_id)
	var config := _config()
	return base * (config.master_volume if config != null else 1.0)


static func _to_db(linear: float) -> float:
	return linear_to_db(linear) if linear > 0.0 else -80.0


## GameConfig del catálogo (null si no se pudo cargar).
func _config() -> GameConfig:
	return AlienRegistry.config


## La música se repite sin pausa cuando el formato lo permite.
static func _set_loop(stream: AudioStream) -> void:
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true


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


## La música se repite al terminar (para los formatos sin bucle propio, como WAV).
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
