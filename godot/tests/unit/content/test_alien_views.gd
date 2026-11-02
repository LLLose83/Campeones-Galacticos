extends GutTest
## Animaciones de los 11 aliens con arte (hito 4) contra la tabla de DISEÑO §14.2: duración de
## cada estado, fotogramas de impacto, qué ataques comparten animación y logos de los 8 relojes.
## Solo lee los AlienViewData (ligeros); los fotogramas se cargan en una prueba aparte con un
## solo alien.

const LABEL_COLUMNS: Array[StringName] = [
	&"enter", &"out", &"idle", &"idlePoison", &"defenseIdle", &"defend", &"hitted",
	&"poisonHitted", &"miss", &"killed",
]
## DISEÑO §14.2: entrada, salida, reposo, reposo afectado, guardia, bloqueo, golpe, golpe por
## efecto, esquivar y derrota; luego ataque A y B (fotogramas e impactos) y qué etiquetas usan A.
## Esquivar de Vaxasauriano dura 47: su clip tiene 52 fotogramas pero se para (y avisa) en el 47.
const EXPECTED: Dictionary[StringName, Array] = {
	&"Aracnochimpance": [[45, 17, 55, 38, 55, 16, 18, 18, 35, 57], [62, [38, 56]], [45, [16, 37]], [&"attack1", &"attack3"]],
	&"Conductoid": [[49, 17, 70, 36, 27, 18, 20, 18, 36, 51], [73, [33]], [27, [13]], [&"attack1", &"attack2"]],
	&"Gourmand": [[49, 17, 70, 36, 27, 17, 20, 18, 36, 51], [73, [33]], [27, [13]], [&"attack1", &"attack3"]],
	&"Insectoid": [[49, 17, 70, 36, 27, 17, 20, 18, 36, 51], [73, [33]], [37, [22]], [&"attack1", &"attack3"]],
	&"Necrofriggiano": [[49, 20, 70, 36, 27, 17, 20, 18, 36, 51], [78, [38]], [47, [25]], [&"attack1", &"attack2"]],
	&"Nosedeenian": [[49, 17, 70, 36, 27, 17, 20, 18, 36, 51], [73, [33]], [27, [13]], [&"attack1", &"attack3"]],
	&"Pyronite": [[49, 21, 70, 47, 29, 17, 21, 18, 36, 51], [58, [21]], [45, [20]], [&"attack1", &"attack3"]],
	&"Splixson": [[49, 17, 70, 36, 27, 17, 20, 18, 36, 51], [73, [33]], [43, [24]], [&"attack1", &"attack3"]],
	&"Tetramand": [[49, 17, 101, 40, 35, 17, 20, 18, 36, 55], [73, [33]], [40, [18]], [&"attack1", &"attack3"]],
	&"Transylian": [[49, 24, 69, 39, 32, 17, 18, 18, 36, 51], [86, [37]], [45, [22]], [&"attack1", &"attack2"]],
	&"Vaxasauriano": [[48, 19, 70, 60, 27, 17, 20, 18, 47, 51], [70, [26]], [48, [20]], [&"attack1", &"attack2"]],
}
const END_EVENTS: Dictionary[StringName, StringName] = {
	&"enter": &"enterEnd", &"out": &"outEnd", &"defend": &"hitEnd", &"hitted": &"hitEnd",
	&"poisonHitted": &"hitEnd", &"miss": &"missEnd", &"killed": &"killEnd",
}
const LOOPING: Array[StringName] = [&"idle", &"idlePoison", &"defenseIdle"]


func test_aliens_with_art_have_views_and_the_rest_do_not() -> void:
	var with_view: Array[StringName] = []
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.has_view():
			with_view.append(alien.id)
			assert_true(ResourceLoader.exists(alien.view_path), "existe %s" % alien.view_path)
		else:
			assert_false(alien.available, "%s es jugable y no tiene animaciones" % alien.id)
	with_view.sort()
	var expected: Array[StringName] = []
	for alien_id: StringName in EXPECTED:
		expected.append(alien_id)
	expected.sort()
	assert_eq(with_view, expected)


func test_state_durations_and_events_match_the_original() -> void:
	for alien_id: StringName in EXPECTED:
		var view := _view(alien_id)
		if view == null:
			continue
		var row: Array = EXPECTED[alien_id]
		var durations: Array = row[0]
		for i: int in LABEL_COLUMNS.size():
			var label := LABEL_COLUMNS[i]
			var animation := view.get_animation_for_label(label)
			assert_not_null(animation, "%s.%s" % [alien_id, label])
			if animation == null:
				continue
			assert_eq(animation.frame_count, int(durations[i]), "%s.%s fotogramas" % [alien_id, label])
			assert_eq(animation.loops, LOOPING.has(label), "%s.%s se repite" % [alien_id, label])
			if not animation.loops:
				assert_eq(animation.end_frame, animation.frame_count, "%s.%s avisa del fin en su último fotograma" % [alien_id, label])
				assert_eq(animation.end_event, END_EVENTS[label], "%s.%s evento de fin" % [alien_id, label])


func test_attacks_share_two_animations() -> void:
	for alien_id: StringName in EXPECTED:
		var view := _view(alien_id)
		if view == null:
			continue
		var row: Array = EXPECTED[alien_id]
		var a_labels: Array = row[3]
		for label: StringName in [&"attack1", &"attack2", &"attack3", &"attack4"]:
			var expected: Array = row[1] if a_labels.has(label) else row[2]
			var animation := view.get_animation_for_label(label)
			assert_not_null(animation, "%s.%s" % [alien_id, label])
			if animation == null:
				continue
			assert_eq(animation.frame_count, int(expected[0]), "%s.%s fotogramas" % [alien_id, label])
			assert_eq(animation.impact_frames, PackedInt32Array(expected[1]), "%s.%s impactos" % [alien_id, label])
			assert_eq(animation.end_event, &"attackEnd")


func test_every_label_and_watch_is_available() -> void:
	for alien_id: StringName in EXPECTED:
		var view := _view(alien_id)
		if view == null:
			continue
		for label: StringName in AlienView.LABELS:
			assert_ne(view.get_animation_name(label), &"", "%s.%s" % [alien_id, label])
		assert_true(ResourceLoader.exists(view.frames_path), "%s fotogramas" % alien_id)
		# Los fotogramas van sin logo: los ocho relojes tienen sus capas.
		for watch: int in range(1, 9):
			var watch_id := StringName("Watch%d" % watch)
			assert_true(view.watch_logo_paths.has(watch_id), "%s %s" % [alien_id, watch_id])
			assert_true(ResourceLoader.exists(view.watch_logo_paths.get(watch_id, "")), "%s logo %s" % [alien_id, watch_id])
		assert_eq(view.watch_logo_paths.size(), 8, "%s: solo los relojes del original" % alien_id)
		assert_gt(view.origin.x, 0.0)
		assert_gt(view.origin.y, 0.0)


## Carga los fotogramas de un alien (el más ligero) y comprueba que coinciden con sus datos.
func test_frames_match_the_animation_data() -> void:
	var view := _view(&"Gourmand")
	if view == null:
		return
	var frames := view.load_frames()
	assert_not_null(frames)
	if frames == null:
		return
	var logo := view.load_watch_logo(&"Watch5")
	assert_not_null(logo)
	for animation: AlienAnimationData in view.animations:
		assert_true(frames.has_animation(animation.name), str(animation.name))
		assert_eq(frames.get_frame_count(animation.name), animation.frame_count, str(animation.name))
		assert_eq(frames.get_animation_loop(animation.name), animation.loops, str(animation.name))
		assert_eq(frames.get_animation_speed(animation.name), 30.0)
		if logo != null:
			for layer: int in AlienViewData.LOGO_LAYER_SUFFIXES.size():
				var layer_name := AlienViewData.logo_animation(animation.name, layer)
				assert_true(logo.has_animation(layer_name), "capa del logo %s" % layer_name)
				assert_eq(logo.get_frame_count(layer_name), animation.frame_count, "capa del logo %s" % layer_name)
	var first := frames.get_frame_texture(&"idle", 0)
	assert_not_null(first)
	if first != null:
		var expected_size := Vector2(first.get_size())
		for animation: AlienAnimationData in view.animations:
			for i: int in animation.frame_count:
				var texture := frames.get_frame_texture(animation.name, i)
				if texture != null:
					assert_eq(Vector2(texture.get_size()), expected_size, "todos los fotogramas comparten lienzo")


func _view(alien_id: StringName) -> AlienViewData:
	var alien := AlienRegistry.get_alien(alien_id)
	assert_not_null(alien, str(alien_id))
	if alien == null:
		return null
	var view := alien.load_view()
	assert_not_null(view, "%s tiene animaciones" % alien_id)
	return view
