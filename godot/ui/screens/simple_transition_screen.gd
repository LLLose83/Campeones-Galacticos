class_name SimpleTransitionScreen
extends TransitionScreen
## Transición sencilla entre pantallas (la cortina): porta ui.UISimpleTransition del original
## (hito 6, D-051).
##
## Su línea de tiempo no se para: tapa la pantalla (OnFadeInOver), empieza a destaparla
## (OnFadeOut) y termina (OnFadeOutOver). [GameFlow] cambia de pantalla en esos tres momentos
## ([method GameFlow.play_transition]).

const TEXT_CONTAINER: StringName = &"textContainer_mc"
const TEXT_FIELD: StringName = &"text_txt"


func set_text_value(value: String) -> void:
	super(value)
	_set_field(value)


func set_html_text(value: String) -> void:
	super(value)
	_set_field(value)


func on_fade_in() -> void:
	super()


func on_fade_in_over() -> void:
	super()
	_flow.on_game_event(&"SimpleTransitionFadeInOver")


func on_fade_out() -> void:
	super()
	_flow.on_game_event(&"SimpleTransitionFadeOutBegin")


func on_fade_out_over() -> void:
	super()
	_flow.on_game_event(&"SimpleTransitionFadeOutOver")


## Pone el texto en textContainer_mc.text_txt si la vista lo tiene (la de la cortina no).
func _set_field(value: String) -> void:
	if view == null:
		return
	var container := view.get_clip(TEXT_CONTAINER)
	if container == null:
		return
	var field := container.get_text(TEXT_FIELD)
	if field != null:
		field.text = value
