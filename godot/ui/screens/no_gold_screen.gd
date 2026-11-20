class_name NoGoldScreen
extends ScreenWidget
## Aviso «Necesitas más oro»: porta ui.UINoGoldScreen del original (hito 6, parte 2; D-051).
##
## Lo abre la confirmación de compra si se acepta sin oro suficiente ([BuyConfirmationScreen]).
## Como en el original, no llega a salir: la confirmación desactiva «aceptar» cuando no alcanza
## el oro. Se porta igual, para que la ventana esté si algún día otra pantalla la usa.

const ACCEPT_BUTTON: String = "accept_btn"
const CLOSE_BUTTON: String = "close_btn"


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _on_accept_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func _on_close_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


## El teclado y el mando empiezan en «aceptar».
func get_default_focus() -> Control:
	return get_button(ACCEPT_BUTTON).hit_area


func fade_in() -> void:
	_blur_back(0.0)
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
