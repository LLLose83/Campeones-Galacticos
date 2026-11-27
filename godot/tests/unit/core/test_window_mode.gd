extends GutTest
## Pantalla completa con Alt+Enter o F11 (D-057): la acción, sus teclas exactas, el cambio de modo
## y que el último nodo del árbol recibe las teclas antes que los demás.


## Cuenta los cambios en lugar de cambiar la ventana de verdad.
class _CountingWindowMode extends WindowMode:
	var toggles: int = 0

	func toggle_fullscreen() -> void:
		toggles += 1


## Se queda con cualquier tecla que le llegue, como haría una pantalla con el foco.
class _KeyEater extends Node:
	var seen: int = 0

	func _input(event: InputEvent) -> void:
		if event is InputEventKey:
			seen += 1
			get_viewport().set_input_as_handled()


func _key(keycode: Key, alt: bool = false, ctrl: bool = false, pressed: bool = true) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.alt_pressed = alt
	event.ctrl_pressed = ctrl
	event.pressed = pressed
	return event


func test_the_action_has_alt_enter_and_f11() -> void:
	assert_true(InputMap.has_action(WindowMode.TOGGLE_ACTION), "La acción está en project.godot.")
	var keys: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(WindowMode.TOGGLE_ACTION):
		var key := event as InputEventKey
		if key != null:
			keys.append(("Alt+" if key.alt_pressed else "") + OS.get_keycode_string(key.physical_keycode))
	keys.sort()
	assert_eq(keys, ["Alt+Enter", "F11"] as Array[String])


func test_only_the_exact_keys_toggle() -> void:
	assert_true(WindowMode.is_toggle_event(_key(KEY_ENTER, true)), "Alt+Enter.")
	assert_true(WindowMode.is_toggle_event(_key(KEY_F11)), "F11.")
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
