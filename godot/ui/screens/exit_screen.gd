class_name ExitScreen
extends ScreenWidget
## Ventana «¿Estás seguro de que quieres dejar la pelea?»: porta ui.UIExit del original (hito 6,
## parte 3; D-051).
##
## La abre [GameFlow] con la pelea en pausa («OnExitBtnClick»). «No» avisa con «ExitNoBtnClick» y la
## pelea sigue; «Sí», con «ExitYesBtnClick», y se vuelve al mapa sin premios.

const POPUP: String = "popup_mc"
const NO_BUTTON: String = POPUP + "/no_btn"
const YES_BUTTON: String = POPUP + "/yes_btn"


func on_fade_in_over() -> void:
	super()
	_flow.on_game_event(&"ExitFadeInOver")
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(NO_BUTTON).hit_area.pressed, _on_no_btn_click)
	add_listener(get_button(YES_BUTTON).hit_area.pressed, _on_yes_btn_click)


func _remove_buttons_event_listeners() -> void:
	remove_listener(get_button(NO_BUTTON).hit_area.pressed, _on_no_btn_click)
	remove_listener(get_button(YES_BUTTON).hit_area.pressed, _on_yes_btn_click)


func _on_no_btn_click() -> void:
	_flow.on_game_event(&"ExitNoBtnClick")
	_remove_buttons_event_listeners()


func _on_yes_btn_click() -> void:
	_flow.on_game_event(&"ExitYesBtnClick")
	_remove_buttons_event_listeners()


func on_fade_out_over() -> void:
	super()
	_flow.on_game_event(&"ExitFadeOutOver")


func fade_out() -> void:
	super()
	_flow.hud_manager.show_hud()


## El teclado y el mando empiezan en «No».
func get_default_focus() -> Control:
	var no := get_button(NO_BUTTON)
	if no != null and no.is_visible_in_tree():
		return no.hit_area
	return super()
