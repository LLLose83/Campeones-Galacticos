class_name NewGameWarningScreen
extends ScreenWidget
## Aviso de que una partida nueva borra la guardada: porta ui.UINewGameWarningScreen del original
## (hito 6, D-051).

const ACCEPT_BUTTON: String = "accept_btn"
const CANCEL_BUTTON: String = "cancel_btn"


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	add_listener(get_button(CANCEL_BUTTON).hit_area.pressed, _on_close_button_click)


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	remove_listener(get_button(CANCEL_BUTTON).hit_area.pressed, _on_close_button_click)


func _on_accept_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()
	_flow.on_game_event(&"NewGameClicked")


func _on_close_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func fade_in() -> void:
	_blur_back(0.2)
	super()


func show_faded_in() -> void:
	_blur_back(0.0)
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


## Con el teclado o el mando, el foco empieza en «Cancelar»: aceptar sin querer borraría la partida.
func get_default_focus() -> Control:
	var cancel := get_button(CANCEL_BUTTON)
	if cancel != null and cancel.is_enabled():
		return cancel.hit_area
	return super()
