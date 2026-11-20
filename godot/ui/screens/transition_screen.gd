class_name TransitionScreen
extends ScreenWidget
## Base de las transiciones entre pantallas: porta ui.UITransition del original (hito 6, D-051).
## Los textos no hacen nada aquí; cada transición pone los suyos.

## Texto de la transición (Text).
var text: String = "":
	set = set_text_value
## Texto con formato de la transición (HtmlText).
var html_text: String = "":
	set = set_html_text
## Segundo texto con formato (HtmlText2).
var html_text2: String = "":
	set = set_html_text2


func set_text_value(value: String) -> void:
	text = value


func set_html_text(value: String) -> void:
	html_text = value


func set_html_text2(value: String) -> void:
	html_text2 = value
