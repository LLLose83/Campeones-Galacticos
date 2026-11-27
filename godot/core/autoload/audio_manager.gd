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
## Sonido que reproduce (o reprodujo por última vez) cada reproductor de efectos.
var _sfx_ids: Array[StringName] = []
var _next_sfx_player: int = 0
var _current_music: StringName = &""
## Apagado gradual de la música en curso ([method fade_music]), o null.
var _music_fade: Tween = null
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
		_sfx_ids.append(&"")


## Reproduce un efecto de sonido. Con [param volume] negativo usa el volumen configurado para ese
## sonido. Con [param restart] a false no hace nada si ese sonido ya está sonando (PlaySound con
## restart = false en el original: las barras que suben). Devuelve false si no existe.
func play_sfx(sound_id: StringName, volume: float = -1.0, restart: bool = true) -> bool:
	var stream := _find_stream(SFX_DIR, sound_id)
	if stream == null:
		return false
	if not restart and is_sfx_playing(sound_id):
		return true
	var index := _next_sfx_player
	_next_sfx_player = (_next_sfx_player + 1) % _sfx_players.size()
	var player := _sfx_players[index]
	_sfx_ids[index] = sound_id
	player.stream = stream
	player.volume_db = _to_db(_final_volume(sound_id, volume))
	player.play()
	return true


## Para un efecto de sonido si está sonando (Sfx.StopSound).
func stop_sfx(sound_id: StringName) -> void:
	for index: int in _sfx_players.size():
		if _sfx_ids[index] == sound_id and _sfx_players[index].playing:
			_sfx_players[index].stop()


## true si ese efecto de sonido está sonando (Sfx.IsPlaying).
func is_sfx_playing(sound_id: StringName) -> bool:
	for index: int in _sfx_players.size():
		if _sfx_ids[index] == sound_id and _sfx_players[index].playing:
			return true
	return false


## Para todos los efectos de sonido (la música sigue). Sirve al salir de una pantalla y en las
## pruebas: un sonido que sigue sonando al cerrar Godot se queda sin liberar y Godot lo avisa.
## Al cerrar el juego, para y suelta todos los sonidos. Si la música seguía sonando, Godot avisaba
## al salir de instancias y recursos sin liberar (visto al probar la exportación, H7).
func _exit_tree() -> void:
	_cancel_music_fade()
	var players: Array[AudioStreamPlayer] = _sfx_players.duplicate()
	players.append(_music_player)
	for player: AudioStreamPlayer in players:
		if player != null:
			player.stop()
			player.stream = null
	_streams.clear()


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
	_cancel_music_fade()
	_current_music = music_id
	_set_loop(stream)
	_music_player.stream = stream
	_music_player.volume_db = _to_db(_final_volume(music_id, -1.0))
	_music_player.play()
	return true


func stop_music() -> void:
	_cancel_music_fade()
	_current_music = &""
	_music_player.stop()


## Apaga poco a poco la música en curso, en [param seconds] segundos (Sfx.FadeSound con la música
## actual). Desde este momento ya no cuenta como la música actual, igual que en el original: si se
## vuelve a pedir, empieza de nuevo.
func fade_music(seconds: float = 1.0) -> void:
	_current_music = &""
	if not _music_player.playing or _music_fade != null:
		return
	if seconds <= 0.0:
		_music_player.stop()
		return
	_music_fade = create_tween()
	_music_fade.tween_method(_set_music_volume, db_to_linear(_music_player.volume_db), 0.0, seconds)
	_music_fade.finished.connect(_on_music_fade_finished)


## true si suena alguna música (también mientras se apaga).
func is_music_playing() -> bool:
	return _music_player.playing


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


func _set_music_volume(linear: float) -> void:
	_music_player.volume_db = _to_db(linear)


func _on_music_fade_finished() -> void:
	_music_fade = null
	_music_player.stop()


func _cancel_music_fade() -> void:
	if _music_fade != null:
		_music_fade.kill()
		_music_fade = null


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
	if _current_music != &"" or _music_fade != null:
		_music_player.play()


func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, MASTER_BUS)
