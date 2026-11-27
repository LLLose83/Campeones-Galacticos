extends GutTest
## Botones de las pantallas (hito 6, parte 1): el RollOutBtn y el SoundButton del original, que la
## herramienta pone en los clips de esas clases ([FlashRolloutButton], [FlashSoundButton]). Usa el
## menú principal y el mapa convertidos y el reloj de Flash en modo manual.

const MENU_SCENE := "res://assets/sprites/ui/screens/splash/main_menu_asset.tscn"
const MAP_SCENE := "res://assets/sprites/ui/screens/map/map_asset.tscn"

var _was_muted: bool


func before_each() -> void:
	FlashClock.reset(true)
	_was_muted = AudioManager.is_muted()


func after_each() -> void:
	AudioManager.set_muted(_was_muted)
	AudioManager.stop_all_sfx()
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)


## La escena convertida, en su fotograma «FadedIn» (la pantalla ya abierta).
func _open(path: String) -> FlashClip:
	var view := (load(path) as PackedScene).instantiate() as FlashClip
	add_child_autofree(view)
	assert_true(view.has_label(ScreenWidget.LABEL_FADED_IN), "%s tiene la etiqueta FadedIn" % path.get_file())
	view.goto_and_stop(ScreenWidget.LABEL_FADED_IN)
	return view


func _state(button: FlashRolloutButton, state_name: StringName) -> FlashClip:
	return button.get_clip(state_name)


func test_converted_clips_get_the_original_button_classes() -> void:
	var menu := _open(MENU_SCENE)
	for button_name: String in ["play_btn", "continue_btn", "code_btn"]:
		assert_true(menu.get_node_by_names(button_name) is FlashRolloutButton, button_name)
	var map := _open(MAP_SCENE)
	for button_name: String in ["shop_btn", "quick_fight_btn", "tournament_btn", "aliens_btn"]:
		assert_true(map.get_node_by_names(button_name) is FlashRolloutButton, button_name)
	assert_true(map.get_node_by_names("sound_btn") is FlashSoundButton, "botón de sonido")
	assert_true(map.get_node_by_names("sound_btn/mute") is FlashRolloutButton, "silenciar")
	assert_true(map.get_node_by_names("sound_btn/unmute") is FlashRolloutButton, "quitar el silencio")


func test_enabled_button_shows_its_up_state_and_takes_clicks() -> void:
	var button := _open(MENU_SCENE).get_node_by_names("play_btn") as FlashRolloutButton
	assert_true(button.is_enabled())
	assert_true(_state(button, FlashRolloutButton.UP_NAME).visible, "estado normal")
	assert_false(_state(button, FlashRolloutButton.OVER_NAME).visible)
	var area := button.hit_area
	assert_not_null(area)
	assert_false(area.disabled)
	assert_eq(area.mouse_filter, Control.MOUSE_FILTER_STOP)
	var hit_clip := button.get_child_by_name(FlashRolloutButton.HIT_AREA_NAME) as FlashClip
	assert_almost_eq(hit_clip.flash_get_alpha(), 0.0, 0.001, "la zona activa no se ve")


func test_disabled_button_shows_its_disabled_state_and_lets_the_mouse_through() -> void:
	var button := _open(MENU_SCENE).get_node_by_names("code_btn") as FlashRolloutButton
	button.disable()
	assert_false(button.is_enabled())
	assert_true(_state(button, FlashRolloutButton.DISABLED_NAME).visible, "estado desactivado")
	assert_false(_state(button, FlashRolloutButton.UP_NAME).visible)
	assert_true(button.hit_area.disabled)
	assert_eq(button.hit_area.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(button.hit_area.focus_mode, Control.FOCUS_NONE, "no recibe el foco")
	button.enable()
	assert_true(_state(button, FlashRolloutButton.UP_NAME).visible)
	assert_false(_state(button, FlashRolloutButton.DISABLED_NAME).visible)
	assert_false(button.hit_area.disabled)


func test_disabled_button_ignores_the_hover() -> void:
	var button := _open(MENU_SCENE).get_node_by_names("code_btn") as FlashRolloutButton
	button.disable()
	button.hit_area.hovered.emit()
	assert_true(_state(button, FlashRolloutButton.DISABLED_NAME).visible)
	assert_false(_state(button, FlashRolloutButton.OVER_NAME).visible)


func test_hover_plays_over_and_leaving_plays_out() -> void:
	var view := _open(MENU_SCENE)
	var button := view.get_node_by_names("play_btn") as FlashRolloutButton
	button.hit_area.hovered.emit()
	assert_true(_state(button, FlashRolloutButton.OVER_NAME).visible, "por encima")
	assert_false(_state(button, FlashRolloutButton.UP_NAME).visible)
	FlashClip.advance_tree(view, 3)
	button.hit_area.unhovered.emit()
	assert_false(_state(button, FlashRolloutButton.OVER_NAME).visible, "deja de estar por encima")
	var leaving := _state(button, FlashRolloutButton.OUT_NAME).visible or _state(button, FlashRolloutButton.UP_NAME).visible
	assert_true(leaving, "sale con su animación o vuelve al estado normal")


func test_the_first_hover_plays_the_over_animation() -> void:
	# En el original, el primer paso por encima reproduce la animación del clip «over» desde el
	# principio. Hasta el hito 7 se quedaba parada en su primer fotograma (visto en tu equipo).
	var view := _open(MAP_SCENE)
	var button := view.get_node_by_names("quick_fight_btn") as FlashRolloutButton
	var over := _state(button, FlashRolloutButton.OVER_NAME)
	assert_gt(over.get_total_frames(), 1, "«over» es una animación")
	button.hit_area.hovered.emit()
	assert_true(over.is_playing(), "se reproduce")
	assert_eq(over.get_current_frame(), 1, "desde el principio")
	FlashClip.advance_tree(view, 3)
	assert_gt(over.get_current_frame(), 1, "y avanza")


func test_hovering_again_after_a_click_plays_the_over_animation() -> void:
	# Pulsar deja el clip «over» en su primer fotograma, como al habilitar el botón.
	var view := _open(MENU_SCENE)
	var button := view.get_node_by_names("play_btn") as FlashRolloutButton
	var over := _state(button, FlashRolloutButton.OVER_NAME)
	button.hit_area.hovered.emit()
	button.hit_area.button_down.emit()
	button.hit_area.button_up.emit()
	button.hit_area.unhovered.emit()
	FlashClip.advance_tree(view, 60)
	button.hit_area.hovered.emit()
	assert_true(over.visible and over.is_playing(), "vuelve a animarse")
	assert_eq(over.get_current_frame(), 1, "desde el principio")


func test_every_screen_button_animates_on_the_first_hover() -> void:
	var checked: int = 0
	for path: String in ScreenFactory.get_scene_paths():
		var view := (load(path) as PackedScene).instantiate() as FlashClip
		add_child_autofree(view)
		if view.has_label(ScreenWidget.LABEL_FADED_IN):
			view.goto_and_stop(ScreenWidget.LABEL_FADED_IN)
		for button: FlashRolloutButton in _rollout_buttons(view):
			var over := _state(button, FlashRolloutButton.OVER_NAME)
			if not button.is_enabled() or over == null or over.get_total_frames() < 2:
				continue
			button.hit_area.hovered.emit()
			assert_true(over.is_playing() and over.get_current_frame() == 1,
					"%s: %s se anima" % [path.get_file(), button.name])
			button.hit_area.unhovered.emit()
			checked += 1
	gut.p("Botones comprobados: %d" % checked)
	assert_gt(checked, 20, "Botones comprobados: %d." % checked)


## Los botones RollOutBtn de [param node] y sus descendientes.
func _rollout_buttons(node: Node) -> Array[FlashRolloutButton]:
	var found: Array[FlashRolloutButton] = []
	if node is FlashRolloutButton:
		found.append(node as FlashRolloutButton)
	for child: Node in node.get_children():
		found.append_array(_rollout_buttons(child))
	return found


func test_pressing_shows_the_down_state() -> void:
	var button := _open(MENU_SCENE).get_node_by_names("play_btn") as FlashRolloutButton
	button.hit_area.hovered.emit()
	button.hit_area.button_down.emit()
	assert_true(_state(button, FlashRolloutButton.DOWN_NAME).visible, "pulsado")
	button.hit_area.button_up.emit()
	assert_false(_state(button, FlashRolloutButton.DOWN_NAME).visible)


func test_sound_button_follows_and_changes_the_mute_state() -> void:
	AudioManager.set_muted(false)
	var map := _open(MAP_SCENE)
	var mute := map.get_node_by_names("sound_btn/mute") as FlashRolloutButton
	var unmute := map.get_node_by_names("sound_btn/unmute") as FlashRolloutButton
	assert_true(mute.visible, "con sonido se ve «silenciar»")
	assert_false(unmute.visible)
	mute.hit_area.pressed.emit()
	assert_true(AudioManager.is_muted())
	assert_false(mute.visible)
	assert_true(unmute.visible, "sin sonido se ve «quitar el silencio»")
	unmute.hit_area.pressed.emit()
	assert_false(AudioManager.is_muted())
	assert_true(mute.visible)
	# Otro botón de sonido (o una tecla) que cambie el silencio también se refleja.
	AudioManager.set_muted(true)
	assert_true(unmute.visible)
