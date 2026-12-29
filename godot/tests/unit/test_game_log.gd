extends GutTest
## Pruebas de GameLog (D-036, D-060): la captura guarda los mensajes y no los manda al depurador.
## Si GameLog mandara un error al depurador durante la captura, GUT daría la prueba por fallida.


func after_each() -> void:
	if GameLog.is_capturing():
		GameLog.stop_capture()


func test_capture_collects_errors_and_warnings_in_order() -> void:
	GameLog.start_capture()
	GameLog.warning("Prueba: aviso")
	GameLog.error("Prueba: error")
	var entries := GameLog.stop_capture()
	assert_eq(entries.size(), 2)
	assert_eq(entries[0]["level"], GameLog.Level.WARNING)
	assert_eq(entries[0]["message"], "Prueba: aviso")
	assert_eq(entries[1]["level"], GameLog.Level.ERROR)


func test_stop_capture_ends_capture_and_clears() -> void:
	GameLog.start_capture()
	GameLog.error("Prueba: uno")
	assert_true(GameLog.is_capturing())
	GameLog.stop_capture()
	assert_false(GameLog.is_capturing())
	GameLog.start_capture()
	assert_eq(GameLog.get_captured().size(), 0, "cada captura empieza vacía")
	GameLog.stop_capture()


func test_count_entries_filters_by_level_and_text() -> void:
	GameLog.start_capture()
	GameLog.warning("SaveManager: copia de seguridad")
	GameLog.warning("AudioManager: falta un sonido")
	GameLog.error("SaveManager: no se pudo guardar")
	var entries := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING), 2)
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING, "SaveManager"), 1)
	assert_eq(GameLog.count_entries(entries, GameLog.Level.ERROR, "SaveManager"), 1)
	assert_eq(GameLog.count_entries(entries, GameLog.Level.ERROR, "AudioManager"), 0)


func test_notes_are_captured_apart_from_warnings() -> void:
	GameLog.start_capture()
	GameLog.info("WindowMode: ventana → pantalla completa")
	GameLog.warning("WindowMode: se ignora un cambio repetido")
	var entries := GameLog.stop_capture()
	assert_eq(entries.size(), 2)
	assert_eq(entries[0]["level"], GameLog.Level.INFO)
	assert_eq(GameLog.count_entries(entries, GameLog.Level.INFO, "WindowMode"), 1)
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING, "WindowMode"), 1, "una nota no cuenta como aviso")
