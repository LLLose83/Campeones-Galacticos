extends GutTest
## Pantalla completa con Alt+Enter o F11 (D-057): la acción, sus teclas exactas, el cambio de modo
## y que el último nodo del árbol recibe las teclas antes que los demás. Y sus defensas (D-060): un
## cambio repetido enseguida no se hace, y si la ventana pasa sola a pantalla completa queda en el
## registro y el siguiente cambio sale a una ventana normal.


## Cuenta los cambios en lugar de cambiar la ventana de verdad.
class _CountingWindowMode extends WindowMode:
	var toggles: int = 0

	func toggle_fullscreen() -> void:
		toggles += 1


## Ventana de mentira: guarda el modo en lugar de cambiar la ventana de verdad.
class _FakeWindowMode extends WindowMode:
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_MAXIMIZED

	func _get_mode() -> DisplayServer.WindowMode:
		return mode

	func _set_mode(value: DisplayServer.WindowMode) -> void:
		mode = value


## Se queda con cualquier tecla que le llegue, como haría una pantalla con el foco.
class _KeyEater extends Node:
	var seen: int = 0

	func _input(event: InputEvent) -> void:
		if event is InputEventKey:
			seen += 1
			get_viewport().set_input_as_handled()


func after_each() -> void:
	if GameLog.is_capturing():
		GameLog.stop_capture()


func _key(keycode: Key, alt: bool = false, ctrl: bool = false, pressed: bool = true,
		meta: bool = false) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.alt_pressed = alt
	event.ctrl_pressed = ctrl
	event.meta_pressed = meta
	event.pressed = pressed
	return event


func test_the_action_has_alt_enter_f11_and_the_mac_shortcut() -> void:
	assert_true(InputMap.has_action(WindowMode.TOGGLE_ACTION), "La acción está en project.godot.")
	var keys: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(WindowMode.TOGGLE_ACTION):
		var key := event as InputEventKey
		if key != null:
			keys.append(("Ctrl+" if key.ctrl_pressed else "") + ("Cmd+" if key.meta_pressed else "")
					+ ("Alt+" if key.alt_pressed else "") + OS.get_keycode_string(key.physical_keycode))
	keys.sort()
	assert_eq(keys, ["Alt+Enter", "Ctrl+Cmd+F", "F11"] as Array[String])


func test_only_the_exact_keys_toggle() -> void:
	assert_true(WindowMode.is_toggle_event(_key(KEY_ENTER, true)), "Alt+Enter.")
	assert_true(WindowMode.is_toggle_event(_key(KEY_F11)), "F11.")
	assert_true(WindowMode.is_toggle_event(_key(KEY_F, false, true, true, true)), "Control+Comando+F, en Mac.")
	assert_false(WindowMode.is_toggle_event(_key(KEY_F)), "F sola no.")
	assert_false(WindowMode.is_toggle_event(_key(KEY_F, false, true)), "Ctrl+F no.")
	assert_false(WindowMode.is_toggle_event(_key(KEY_ENTER)), "Enter solo sigue siendo aceptar.")
	assert_false(WindowMode.is_toggle_event(_key(KEY_F11, false, true)), "Ctrl+F11 no.")
	assert_false(WindowMode.is_toggle_event(_key(KEY_F11, false, false, false)), "Al soltar, no.")


func test_next_mode() -> void:
	var windowed := DisplayServer.WINDOW_MODE_WINDOWED
	var maximized := DisplayServer.WINDOW_MODE_MAXIMIZED
	var fullscreen := DisplayServer.WINDOW_MODE_FULLSCREEN
	assert_eq(WindowMode.next_mode(windowed, windowed), fullscreen)
	assert_eq(WindowMode.next_mode(maximized, maximized), fullscreen)
	assert_eq(WindowMode.next_mode(fullscreen, maximized), maximized, "Vuelve a la ventana maximizada.")
	assert_eq(WindowMode.next_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN, windowed), windowed)


func test_the_last_node_gets_the_keys_first() -> void:
	var parent := Node.new()
	var eater := _KeyEater.new()
	var window_mode := _CountingWindowMode.new()
	parent.add_child(eater)
	parent.add_child(window_mode)  # último, como en main.gd
	add_child_autofree(parent)
	get_viewport().push_input(_key(KEY_F11))
	assert_eq(window_mode.toggles, 1, "F11 cambia el modo.")
	assert_eq(eater.seen, 0, "Y no llega al nodo de antes.")
	get_viewport().push_input(_key(KEY_ENTER))
	assert_eq(window_mode.toggles, 1, "Enter solo no cambia el modo.")
	assert_eq(eater.seen, 1, "Y sigue su camino.")


func test_a_toggle_right_after_another_is_ignored() -> void:
	var window_mode := _CountingWindowMode.new()
	add_child_autofree(window_mode)
	GameLog.start_capture()
	get_viewport().push_input(_key(KEY_F11))
	get_viewport().push_input(_key(KEY_F11))
	var entries := GameLog.stop_capture()
	assert_eq(window_mode.toggles, 1, "El segundo F11, pegado al primero, no cambia nada.")
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING, "repetido"), 1, "Queda en el registro.")
	window_mode._last_toggle_msec -= WindowMode.TOGGLE_COOLDOWN_MSEC
	get_viewport().push_input(_key(KEY_F11))
	assert_eq(window_mode.toggles, 2, "Pasado el medio segundo, sí.")


func test_too_soon_and_unrequested_fullscreen() -> void:
	var windowed := DisplayServer.WINDOW_MODE_WINDOWED
	var maximized := DisplayServer.WINDOW_MODE_MAXIMIZED
	var fullscreen := DisplayServer.WINDOW_MODE_FULLSCREEN
	assert_false(WindowMode.is_too_soon(-1, 100), "El primer cambio siempre vale.")
	assert_true(WindowMode.is_too_soon(1000, 1000 + WindowMode.TOGGLE_COOLDOWN_MSEC - 1))
	assert_false(WindowMode.is_too_soon(1000, 1000 + WindowMode.TOGGLE_COOLDOWN_MSEC))
	assert_true(WindowMode.is_unrequested_fullscreen(maximized, fullscreen), "Pasó sola a pantalla completa.")
	assert_true(WindowMode.is_unrequested_fullscreen(windowed, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN))
	assert_false(WindowMode.is_unrequested_fullscreen(windowed, maximized), "Maximizar con la barra de título no cuenta.")
	assert_false(WindowMode.is_unrequested_fullscreen(fullscreen, fullscreen))
	assert_eq(WindowMode.windowed_after_unrequested(maximized, fullscreen, maximized), windowed, "Después, a una ventana normal.")
	assert_eq(WindowMode.windowed_after_unrequested(windowed, maximized, maximized), maximized, "Si no, como antes.")


func test_window_back_in_fullscreen_on_its_own_is_logged_and_the_next_toggle_leaves_a_normal_window() -> void:
	var window_mode := _FakeWindowMode.new()
	add_child_autofree(window_mode)
	GameLog.start_capture()
	window_mode.toggle_fullscreen()
	assert_eq(window_mode.mode, DisplayServer.WINDOW_MODE_FULLSCREEN, "Desde la ventana maximizada.")
	window_mode.toggle_fullscreen()
	assert_eq(window_mode.mode, DisplayServer.WINDOW_MODE_MAXIMIZED, "Vuelve a la ventana maximizada.")
	# Como en tu equipo: Windows o Godot la vuelven a poner en pantalla completa.
	window_mode.mode = DisplayServer.WINDOW_MODE_FULLSCREEN
	window_mode._check_mode()
	window_mode.toggle_fullscreen()
	var entries := GameLog.stop_capture()
	assert_eq(window_mode.mode, DisplayServer.WINDOW_MODE_WINDOWED, "El siguiente F11 la deja en una ventana normal.")
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING, "sola a pantalla completa"), 1, "Queda un aviso en el registro.")
	assert_eq(GameLog.count_entries(entries, GameLog.Level.INFO, "WindowMode:"), 3, "Y una nota por cada cambio pedido.")


func test_minimizing_and_coming_back_is_not_an_unrequested_change() -> void:
	var window_mode := _FakeWindowMode.new()
	add_child_autofree(window_mode)
	window_mode.toggle_fullscreen()
	GameLog.start_capture()
	window_mode.mode = DisplayServer.WINDOW_MODE_MINIMIZED
	window_mode._check_mode()
	window_mode._check_mode()
	window_mode.mode = DisplayServer.WINDOW_MODE_FULLSCREEN
	window_mode._check_mode()
	var entries := GameLog.stop_capture()
	assert_eq(GameLog.count_entries(entries, GameLog.Level.WARNING), 0, "Volver de minimizada a pantalla completa no es pasar sola.")
	assert_eq(GameLog.count_entries(entries, GameLog.Level.INFO, "minimiz"), 2, "Una nota al minimizar y otra al volver.")
	window_mode.toggle_fullscreen()
	assert_eq(window_mode.mode, DisplayServer.WINDOW_MODE_MAXIMIZED, "Sale a la ventana maximizada, como estaba.")
