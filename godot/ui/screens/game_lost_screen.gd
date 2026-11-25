class_name GameLostScreen
extends ScreenWidget
## Pantalla de derrota: porta ui.UIGameLost del original (hito 6, parte 3; D-051).
##
## Se abre al perder una pelea («BattleLost»), con la pelea detrás desenfocada y en blanco y negro.
## En una pelea rápida se puede reintentar («BattleLostPlayClicked»: los mismos rivales) o volver al
## mapa; en un torneo, «Estás fuera del torneo» y solo se puede volver al mapa
## («GoBackToMapFromBattle»). En el tutorial, volver al mapa tras una pelea rápida está desactivado.

const RETRY_BUTTON: String = "q_retry_btn"
const QUICK_MAP_BUTTON: String = "q_map_btn"
const TOURNAMENT_MAP_BUTTON: String = "t_map_btn"
const DESCRIPTION: String = "description/gameLostDescription"


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(RETRY_BUTTON).hit_area.pressed, _on_play_button_click)
	add_listener(get_button(QUICK_MAP_BUTTON).hit_area.pressed, _on_map_button_click)
	add_listener(get_button(TOURNAMENT_MAP_BUTTON).hit_area.pressed, _on_map_button_click)


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(RETRY_BUTTON).hit_area.pressed, _on_play_button_click)
	remove_listener(get_button(QUICK_MAP_BUTTON).hit_area.pressed, _on_map_button_click)
	remove_listener(get_button(TOURNAMENT_MAP_BUTTON).hit_area.pressed, _on_map_button_click)


func _on_play_button_click() -> void:
	_remove_listeners_from_buttons()
	_flow.on_game_event(&"BattleLostPlayClicked")


func _on_map_button_click() -> void:
	_remove_listeners_from_buttons()
	_flow.on_game_event(&"GoBackToMapFromBattle")


func _set_up_screen() -> void:
	var game := _flow.battle_game
	var quick := game == null or not game.is_tournament()
	view.get_child_by_name(RETRY_BUTTON).visible = quick
	view.get_child_by_name(QUICK_MAP_BUTTON).visible = quick
	view.get_child_by_name(TOURNAMENT_MAP_BUTTON).visible = not quick
	set_text(DESCRIPTION, tr(&"gameLostDescriptionQuickBattle" if quick else &"gameLostDescriptionTournament"))
	var map_button := get_button(QUICK_MAP_BUTTON)
	if _flow.tutorial.is_active():
		map_button.disable()
	else:
		map_button.enable()


func fade_in() -> void:
	AudioManager.play_music(&"GameOverFx")
	_set_up_screen()
	_blur_back(0.2)
	super()


func show_faded_in() -> void:
	_set_up_screen()
	_blur_back(0.0)
	super()


func hide() -> void:
	_fade_game_over()
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_fade_game_over()
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


func _fade_game_over() -> void:
	if AudioManager.get_current_music() == &"GameOverFx":
		AudioManager.fade_music()


## Desenfoque y blanco y negro (BlurBack de esta pantalla).
func _blur_back(seconds: float) -> void:
	super(seconds)
	ScreenModifier.bw_bitmap(_blur_bitmap, seconds)


func _un_blur_back(seconds: float) -> void:
	if _blur_bitmap != null:
		ScreenModifier.un_bw_bitmap(_blur_bitmap, seconds)
	super(seconds)


## El teclado y el mando empiezan en «Reintentar» (pelea rápida) o en «Mapa» (torneo).
func get_default_focus() -> Control:
	for button_name: String in [RETRY_BUTTON, TOURNAMENT_MAP_BUTTON, QUICK_MAP_BUTTON]:
		var button := get_button(button_name)
		if button != null and button.is_visible_in_tree() and button.is_enabled():
			return button.hit_area
	return super()
