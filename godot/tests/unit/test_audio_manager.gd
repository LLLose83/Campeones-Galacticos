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
