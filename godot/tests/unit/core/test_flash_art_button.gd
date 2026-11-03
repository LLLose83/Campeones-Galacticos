extends GutTest
## Piezas de arte de las pantallas convertidas (FlashArt, D-047), botones sobre los hitArea_mc
## (FlashButton) y textos que empiezan con un texto del juego (FlashText.text_key).


func after_each() -> void:
	# Las piezas que se cambian se liberan al final del fotograma (queue_free). Se espera a que se
	# liberen para que GUT no las cuente como huérfanas.
	await get_tree().process_frame
	await get_tree().process_frame


func test_set_piece_keeps_replaces_and_clears() -> void:
	var container := Node2D.new()
	add_child_autofree(container)
	var path := AlienRegistry.get_alien(&"Pyronite").get_art(ArtRoles.HUD_AVATAR)
	assert_true(ResourceLoader.exists(path), path)
	var piece := FlashArt.set_piece(container, path)
	assert_not_null(piece)
	assert_eq(FlashArt.get_piece_path(container), path)
	assert_same(FlashArt.set_piece(container, path), piece, "la pieza que ya está se deja (gotoAndStop al mismo fotograma)")
	var restarted := FlashArt.set_piece(container, path, true)
	assert_ne(restarted, piece, "con restart vuelve a empezar")
	var other := AlienRegistry.get_alien(&"Tetramand").get_art(ArtRoles.HUD_AVATAR)
	FlashArt.set_piece(container, other)
	assert_eq(FlashArt.get_piece_path(container), other)
	assert_eq(container.get_child_count(), 1, "solo una pieza a la vez")
	assert_null(FlashArt.set_piece(container, ""))
	assert_null(FlashArt.get_piece(container))


func test_button_covers_the_shapes_of_the_hit_area() -> void:
	var area := Node2D.new()
	area.position = Vector2(300.0, 200.0)
	var shape := FlashShape.new()
	shape.region_enabled = true
	shape.region_rect = Rect2(0.0, 0.0, 40.0, 20.0)
	shape.centered = false
	shape.offset = Vector2(-10.0, -5.0)
	shape.position = Vector2(100.0, 50.0)
	area.add_child(shape)
	add_child_autofree(area)
	var button := FlashButton.attach(area)
	assert_eq(button.position, Vector2(90.0, 45.0))
	assert_eq(button.size, Vector2(40.0, 20.0))
	assert_same(FlashButton.attach(area), button, "un solo botón por zona")
	assert_eq(button.focus_mode, Control.FOCUS_ALL)


func test_focus_counts_as_mouse_over() -> void:
	var area := Node2D.new()
	var shape := FlashShape.new()
	shape.region_enabled = true
	shape.region_rect = Rect2(0.0, 0.0, 30.0, 30.0)
	area.add_child(shape)
	add_child_autofree(area)
	var button := FlashButton.attach(area)
	watch_signals(button)
	button.grab_focus()
	assert_signal_emitted(button, "hovered")
	assert_true(button.is_hovered_or_focused())
	button.release_focus()
	assert_signal_emitted(button, "unhovered")


func test_plain_button_takes_no_focus() -> void:
	var area := Node2D.new()
	area.scale = Vector2(-1.0, 1.0)
	add_child_autofree(area)
	var button := FlashButton.attach(area, true)
	assert_eq(button.focus_mode, Control.FOCUS_NONE)
	assert_eq(button.mouse_default_cursor_shape, Control.CURSOR_ARROW)


func test_text_with_key_starts_with_the_game_text() -> void:
	var text := FlashText.new()
	var label := Label.new()
	label.name = "Label"
	text.add_child(label)
	text.initial_text = "ESQUIVADOCK"
	text.text_key = &"MissHit"
	add_child_autofree(text)
	assert_eq(text.text, tr("MissHit"), "ContenedorTextosDinamicos: el texto del juego con esa clave")
	text.text = "otro"
	text.flash_reset()
	assert_eq(text.text, tr("MissHit"), "una instancia nueva vuelve a empezar con él")
	text.text_key = &"clave_que_no_existe"
	assert_eq(text.get_initial_text(), "ESQUIVADOCK", "sin texto con esa clave queda el del original")
