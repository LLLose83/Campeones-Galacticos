class_name MainMenuScreen
extends ScreenWidget
## Menú principal: porta ui.UIMainMenu del original (hito 6, D-051).
##
## Diferencias con el original, a propósito:
## - «Continuar» se activa si hay una partida guardada ([method GameState.has_saved_game]); el
##   original miraba si su guardado tenía el dato tutorialSection, que es lo mismo.
## - «Código» queda desactivado hasta la Fase 3 (D-020): en este build ningún código funciona
##   (DISEÑO §11).

const PLAY_BUTTON: String = "play_btn"
const CONTINUE_BUTTON: String = "continue_btn"
const CODE_BUTTON: String = "code_btn"


func on_fade_in() -> void:
	super()


func on_fade_in_over() -> void:
	super()
	_flow.on_game_event(&"MainMenuFadeInOver")
	_add_listeners_to_buttons()
	_flow.hide_hud(true)


func _add_listeners_to_buttons() -> void:
	add_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_play_button_click)
	add_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_continue_button_click)
	add_listener(get_button(CODE_BUTTON).hit_area.pressed, _on_code_button_click)


## El original la define pero no la llama nunca.
func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_play_button_click)
	remove_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_continue_button_click)
	remove_listener(get_button(CODE_BUTTON).hit_area.pressed, _on_code_button_click)


func _on_play_button_click() -> void:
	if GameState.has_saved_game():
		_factory.new_game_warning.fade_in()
	else:
		_flow.on_game_event(&"NewGameClicked")


func _on_continue_button_click() -> void:
	_flow.on_game_event(&"ContinueClicked")


## UIFactory.Instance.Code.FadeIn(): la pantalla de códigos llega en la Fase 3.
func _on_code_button_click() -> void:
	pass


func show_faded_in() -> void:
	super()
	_check_enabled_buttons()


func _check_enabled_buttons() -> void:
	if GameState.has_saved_game():
		get_button(CONTINUE_BUTTON).enable()
	else:
		get_button(CONTINUE_BUTTON).disable()
	# Config.use_codes: desactivado hasta la Fase 3.
	get_button(CODE_BUTTON).disable()


func fade_in() -> void:
	super()
	add_clip_listener(view, &"PlayMusic", _on_play_music)
	add_clip_listener(view, &"PlayFx", _on_play_fx)
	_check_enabled_buttons()


func _on_play_fx() -> void:
	remove_clip_listener(view, &"PlayFx", _on_play_fx)
	AudioManager.play_sfx(&"IntroSplash")


func _on_play_music() -> void:
	remove_clip_listener(view, &"PlayMusic", _on_play_music)
	AudioManager.play_music(&"MusicSplash")
