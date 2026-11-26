extends FlowTestCase
## Aviso de los logros (hito 6, parte 4; D-054): arte provisional que baja por arriba con el nombre y
## la descripción del logro, de uno en uno, sin tapar el ratón; y las teclas de prueba del 1 al 6.


func _save_dir() -> String:
	return "user://test_saves_badges"


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


## Todos los Control del aviso dejan pasar el ratón.
static func _all_ignore_mouse(node: Node) -> bool:
	if node is Control and (node as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		return false
	for child: Node in node.get_children():
		if not _all_ignore_mouse(child):
			return false
	return true


func test_each_badge_earned_is_shown_in_turn() -> void:
	var notice := _flow.badge_notice
	assert_false(notice.is_showing())
	var profile := GameState.new_game(false)
	Badges.earn(profile, Badges.WIN_FIRST_TOURNAMENT)
	Badges.earn(profile, Badges.DEFEAT_1_VS_3)
	assert_true(notice.is_showing())
	assert_eq(notice.get_current_badge(), Badges.WIN_FIRST_TOURNAMENT, "el primero")
	assert_eq(notice.get_pending_count(), 1, "el segundo espera")
	var badge := AlienRegistry.get_badge(Badges.WIN_FIRST_TOURNAMENT)
	assert_eq(notice.get_texts(), PackedStringArray([tr(BadgeNotice.TITLE_KEY), tr(badge.name_key), tr(badge.description_key)]))
	assert_eq(tr(BadgeNotice.TITLE_KEY), "¡LOGRO CONSEGUIDO!")
	assert_true(_all_ignore_mouse(notice), "no tapa el ratón")
	Engine.time_scale = 20.0
	await wait_for_signal(notice.notice_finished, 5.0, "primer aviso")
	assert_eq(notice.get_current_badge(), Badges.DEFEAT_1_VS_3, "después, el segundo")
	await wait_for_signal(notice.notice_finished, 5.0, "segundo aviso")
	assert_false(notice.is_showing(), "y ya no hay más")


func test_every_badge_fits_in_the_notice() -> void:
	var notice := _flow.badge_notice
	for badge: BadgeData in AlienRegistry.get_badges():
		_flow.debug_show_badge(AlienRegistry.get_badges().find(badge))
		for label: Label in notice.get_labels():
			assert_true(BadgeNotice.fits(label), "%s: «%s» cabe" % [badge.id, label.text])
		notice._on_notice_done(badge.id)


func test_the_notice_sits_on_top_of_the_tutorial() -> void:
	var layers: Array[StringName] = []
	for child: Node in _flow.get_children():
		layers.append(child.name)
	assert_lt(layers.find(&"TutorialLayer"), layers.find(&"BadgeLayer"), "encima del tutorial")
	assert_lt(layers.find(&"BadgeLayer"), layers.find(&"PreloaderLayer"), "debajo de la pantalla de carga")


func test_debug_keys_show_a_badge_without_earning_it() -> void:
	if not OS.is_debug_build():
		pass_test("las teclas de prueba solo funcionan en compilaciones de depuración")
		return
	var profile := GameState.new_game(false)
	var badges := AlienRegistry.get_badges()
	_flow._unhandled_key_input(_key(KEY_1))
	assert_eq(_flow.badge_notice.get_current_badge(), badges[0].id, "la tecla 1 muestra el primero")
	_flow._unhandled_key_input(_key(KEY_6))
	assert_eq(_flow.badge_notice.get_pending_count(), 1, "la 6, el último, después")
	assert_true(profile.badges.is_empty(), "no se dan")
	assert_true(_saved_profile().badges.is_empty(), "ni se guardan")
	assert_false(_flow.debug_show_badge(badges.size()), "no hay séptimo")
