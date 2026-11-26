class_name TutorialStep
extends RefCounted
## Paso del tutorial en pantalla: porta tutorial.TutorialStep del original (hito 6, parte 4).
##
## Muestra la vista de un paso (un hijo de la escena del tutorial: Ben con su texto, o las flechas
## del entrenamiento) con su animación «fadeIn». Cuando termina de entrar, su botón de aceptar
## responde; al pulsarlo, reproduce «fadeOut». Si la vista avisa de que terminó de salir
## (fadeOutOver), el paso queda hecho y el tutorial pasa al siguiente. Los pasos con flecha (pelea
## rápida, entrenamiento y torneo) no avisan: se quedan con la flecha hasta que pulsas lo que señala.
## Los sonidos de Ben, del texto y de las flechas, y su voz, salen de los eventos de la vista.
##
## Diferencias con el original, a propósito:
## - Mientras se ve un paso con botón de aceptar, nada de debajo responde al ratón y el teclado y el
##   mando solo llegan a ese botón ([method is_blocking]). En el original, la capa oscura del paso
##   tapaba el ratón y el teclado no existía.

## Etiquetas de la vista de cada paso.
const LABEL_FADE_IN: StringName = &"fadeIn"
const LABEL_FADE_OUT: StringName = &"fadeOut"
## Eventos de la vista.
const EVENT_FADE_IN_OVER: StringName = &"fadeInOver"
const EVENT_FADE_OUT_OVER: StringName = &"fadeOutOver"
## Botón de aceptar de la vista.
const ACCEPT_BUTTON: StringName = &"accept_btn"
## Nombre de los pasos sin vista (el original los comparaba con «empty»).
const EMPTY_NAME: StringName = &"empty"
## Evento de la vista → sonido (AddSoundListeners).
const SOUND_EVENTS: Dictionary[StringName, StringName] = {
	&"BenIn": &"TutorialBenIn",
	&"BenOut": &"TutorialBenOut",
	&"ChangeText": &"TutorialTextIn",
	&"ArrowIn": &"TutorialArrowSnd",
}
## Eventos de la vista con la voz de Ben: el sonido de cada uno está en los datos
## ([member GameConfig.tutorial_voices], Tutorial*BenVoice de config.xml).
const VOICE_EVENTS: Array[StringName] = [
	&"TutorialIntroBenVoice", &"TutorialAlienSelectionIntroBenVoice", &"TutorialQuickFightIntroBenVoice",
	&"TutorialTrainingIntroBenVoice", &"TutorialTournamentIntroBenVoice", &"TutorialCongratulationsBenVoice",
]

## Cambió [method is_blocking].
signal blocking_changed
## La vista del paso terminó de salir (onFadeOutOver).
signal fade_out_over

## Vista del paso que se muestra (_view); null si ninguna.
var _view: FlashClip = null
var _accept: FlashRolloutButton = null
var _listening: bool = false
var _blocking: bool = false


## Muestra la vista de un paso (Show). Un paso sin vista (los «empty») no muestra nada.
func show(step_view: FlashClip) -> void:
	_un_set_up()
	_view = step_view
	_accept = null
	if _view == null or is_empty_step(_view):
		_set_blocking(false)
		return
	_accept = _view.get_child_by_name(ACCEPT_BUTTON) as FlashRolloutButton
	_set_up()
	_view.goto_and_play(LABEL_FADE_IN)
	_view.visible = true
	_set_blocking(_accept != null)


## true si [param step_view] es un paso sin vista.
static func is_empty_step(step_view: Node) -> bool:
	return FlashClip.has_instance_name(step_view, EMPTY_NAME)


## Vista del paso que se muestra, o null.
func get_view() -> FlashClip:
	return _view


## true mientras se ve un paso con botón de aceptar que todavía no se ha pulsado: tapa el ratón y el
## teclado de lo de debajo.
func is_blocking() -> bool:
	return _blocking


## Botón de aceptar del paso, cuando ya responde; null si no.
func get_accept_area() -> FlashButton:
	return _accept.hit_area if _accept != null and _listening else null


## Deja de mostrar el paso (las vistas ya están ocultas: HideAll).
func clear() -> void:
	_un_set_up()
	_view = null
	_accept = null
	_set_blocking(false)


func _set_up() -> void:
	_view.add_event_listener(EVENT_FADE_IN_OVER, _on_fade_in_over)
	_view.add_event_listener(EVENT_FADE_OUT_OVER, _on_fade_out_over)
	_add_sound_listeners()


func _un_set_up() -> void:
	if _view == null or not is_instance_valid(_view):
		return
	_view.remove_event_listener(EVENT_FADE_IN_OVER, _on_fade_in_over)
	_view.remove_event_listener(EVENT_FADE_OUT_OVER, _on_fade_out_over)
	_remove_button_listener()
	_remove_sound_listeners()


func _on_fade_in_over() -> void:
	_view.remove_event_listener(EVENT_FADE_IN_OVER, _on_fade_in_over)
	_add_button_listener()


func _add_button_listener() -> void:
	if _accept != null:
		ScreenWidget.add_listener(_accept.hit_area.pressed, _on_continue_click)
		_listening = true
		blocking_changed.emit()


func _remove_button_listener() -> void:
	if _accept != null and is_instance_valid(_accept):
		ScreenWidget.remove_listener(_accept.hit_area.pressed, _on_continue_click)
	_listening = false


func _on_continue_click() -> void:
	_remove_button_listener()
	_set_blocking(false)
	_view.goto_and_play(LABEL_FADE_OUT)


func _add_sound_listeners() -> void:
	for event_name: StringName in SOUND_EVENTS:
		_view.add_event_listener(event_name, _on_sound_event.bind(event_name))
	for event_name: StringName in VOICE_EVENTS:
		_view.add_event_listener(event_name, _on_voice_event.bind(event_name))


func _remove_sound_listeners() -> void:
	for event_name: StringName in SOUND_EVENTS:
		_view.remove_event_listener(event_name, _on_sound_event.bind(event_name))
	for event_name: StringName in VOICE_EVENTS:
		_view.remove_event_listener(event_name, _on_voice_event.bind(event_name))


func _on_sound_event(event_name: StringName) -> void:
	AudioManager.play_sfx(SOUND_EVENTS[event_name])


## La voz de Ben de cada paso sale de los datos (onVoiceEvent).
func _on_voice_event(event_name: StringName) -> void:
	var config := AlienRegistry.config
	var sound_id: StringName = config.tutorial_voices.get(event_name, &"") if config != null else &""
	if not sound_id.is_empty():
		AudioManager.play_sfx(sound_id)


func _on_fade_out_over() -> void:
	_view.remove_event_listener(EVENT_FADE_OUT_OVER, _on_fade_out_over)
	fade_out_over.emit()


func _set_blocking(blocking: bool) -> void:
	if blocking == _blocking:
		return
	_blocking = blocking
	blocking_changed.emit()
