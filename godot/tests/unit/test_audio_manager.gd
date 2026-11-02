extends GutTest
## Pruebas de AudioManager: buses, silencio y sonidos que faltan.

var _was_muted: bool


func before_each() -> void:
	_was_muted = AudioManager.is_muted()
	AudioManager.set_muted(false)


func after_each() -> void:
	AudioManager.set_muted(_was_muted)


func test_music_and_sfx_buses_exist() -> void:
	assert_ne(AudioServer.get_bus_index(AudioManager.MUSIC_BUS), -1)
	assert_ne(AudioServer.get_bus_index(AudioManager.SFX_BUS), -1)


func test_mute_silences_master_bus_and_notifies() -> void:
	watch_signals(EventBus)
	AudioManager.set_muted(true)
	assert_true(AudioManager.is_muted())
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(AudioManager.MASTER_BUS)))
	assert_signal_emitted_with_parameters(EventBus, "mute_changed", [true])


func test_setting_same_mute_state_does_not_notify() -> void:
	watch_signals(EventBus)
	AudioManager.set_muted(false)
	assert_signal_not_emitted(EventBus, "mute_changed")


func test_toggle_mute_flips_state() -> void:
	AudioManager.toggle_mute()
	assert_true(AudioManager.is_muted())
	AudioManager.toggle_mute()
	assert_false(AudioManager.is_muted())


func test_missing_sound_returns_false_and_warns_once() -> void:
	# Un nombre distinto en cada ejecución: AudioManager avisa una sola vez por sonido.
	var sound_id := StringName("SonidoQueNoExiste%d" % Time.get_ticks_usec())
	GameLog.start_capture()
	assert_false(AudioManager.play_sfx(sound_id))
	assert_false(AudioManager.play_sfx(sound_id))
	var logged := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, String(sound_id)), 1)


func test_missing_music_does_not_change_current_music() -> void:
	var music_id := StringName("MusicaQueNoExiste%d" % Time.get_ticks_usec())
	GameLog.start_capture()
	assert_false(AudioManager.play_music(music_id))
	var logged := GameLog.stop_capture()
	assert_eq(AudioManager.get_current_music(), &"")
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, String(music_id)), 1)


#region Sonidos del original (hito 4)

## Los 105 sonidos de sounds.swf, con su nombre original: 10 músicas y bucles, y 95 efectos.
func test_original_sounds_are_imported() -> void:
	var music := _sound_ids(AudioManager.MUSIC_DIR)
	var effects := _sound_ids(AudioManager.SFX_DIR)
	assert_eq(music.size(), 10)
	assert_eq(effects.size(), 95)
	for music_id: String in AssetImporter.MUSIC_IDS:
		assert_true(music.has(music_id), "música %s" % music_id)


## Todo sonido que nombran los datos existe: volúmenes de config.xml, voces del tutorial, golpes
## y habilidades de los aliens.
func test_every_sound_named_by_data_exists() -> void:
	var known := _sound_ids(AudioManager.MUSIC_DIR) + _sound_ids(AudioManager.SFX_DIR)
	var named: PackedStringArray = []
	for sound_id: StringName in AlienRegistry.config.sound_volumes:
		named.append(str(sound_id))
	for voice: StringName in AlienRegistry.config.tutorial_voices.values():
		named.append(str(voice))
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.hit_sound != null and not alien.hit_sound.sound_id.is_empty():
			named.append(str(alien.hit_sound.sound_id))
		for skill: SkillData in alien.skills:
			for cue: SoundCueData in skill.sounds:
				if not cue.sound_id.is_empty():
					named.append(str(cue.sound_id))
	assert_gt(named.size(), 100)
	for sound_id: String in named:
		assert_true(known.has(sound_id), "existe %s" % sound_id)


func test_sfx_uses_configured_or_given_volume() -> void:
	assert_true(AudioManager.play_sfx(&"BarDownSnd"))
	var player := _last_sfx_player()
	assert_almost_eq(player.volume_db, linear_to_db(0.4), 0.01, "Volume_BarDownSnd = 0.4")
	assert_true(AudioManager.play_sfx(&"BarDownSnd", 0.45))
	assert_almost_eq(_last_sfx_player().volume_db, linear_to_db(0.45), 0.01, "volumen indicado")
	assert_true(AudioManager.play_sfx(&"ClickOmnitrix"))
	assert_eq(_last_sfx_player().volume_db, -80.0, "volumen 0: silencio")
	for audio_player: Node in AudioManager.get_children():
		(audio_player as AudioStreamPlayer).stop()


func test_music_loops_with_its_volume() -> void:
	assert_true(AudioManager.play_music(&"MusicBattle"))
	var music_player := AudioManager.get_node("MusicPlayer") as AudioStreamPlayer
	assert_almost_eq(music_player.volume_db, linear_to_db(0.35), 0.01, "Volume_MusicBattle = 0.35")
	var stream := music_player.stream as AudioStreamMP3
	assert_not_null(stream)
	if stream != null:
		assert_true(stream.loop)
	AudioManager.stop_music()


static func _sound_ids(directory: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for entry: String in ResourceLoader.list_directory(directory):
		if entry.get_extension() in ["mp3", "ogg", "wav"]:
			result.append(entry.get_basename())
	return result


## Último reproductor de efectos usado (AudioManager los usa en rueda).
static func _last_sfx_player() -> AudioStreamPlayer:
	var index := wrapi(AudioManager._next_sfx_player - 1, 0, AudioManager.SFX_VOICES)
	return AudioManager.get_node("SfxPlayer%d" % index) as AudioStreamPlayer

#endregion
