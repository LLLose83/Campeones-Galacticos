class_name CardsScreen
extends ScreenWidget
## Cartas de héroe: porta ui.UICardsScreen del original (hito 6, parte 2; D-051).
##
## Una carta por torneo, con su número. Las de los torneos ganados se ven y se mueven al pasar el
## ratón; las demás salen bloqueadas.
##
## Diferencias con el original, a propósito:
## - Cada hueco muestra la carta del torneo de los datos que le toca por orden
##   ([method AlienRegistry.get_tournaments]); el original usaba Card1…Card8. El arte de cada carta
##   es una pieza de sus datos (D-047).
## - Las cartas solo reaccionan al ratón, como en el original: no reciben el foco del teclado.

const CLOSE_BUTTON: String = "close_btn"
const ACCEPT_BUTTON: String = "accept_btn"
const CARDS_CONTAINER: String = "cardsContainer"
const HIT_AREA: StringName = &"hitArea_mc"

## Hueco (clip CardN) → torneo de su carta, en orden.
var _slot_tournaments: Dictionary[FlashClip, TournamentData] = {}
## Zona activa de cada hueco → su clip.
var _slot_areas: Dictionary[FlashButton, FlashClip] = {}


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"
	var container := get_clip(CARDS_CONTAINER)
	var tournaments := AlienRegistry.get_tournaments()
	var slot := 1
	var slot_clip := container.get_clip(StringName("Card%d" % slot)) if container != null else null
	while slot_clip != null:
		if slot <= tournaments.size():
			_slot_tournaments[slot_clip] = tournaments[slot - 1]
			var area := slot_clip.get_child_by_name(HIT_AREA)
			if area != null:
				var button := FlashButton.attach(area, true)
				button.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_slot_areas[button] = slot_clip
		else:
			slot_clip.visible = false
		slot += 1
		slot_clip = container.get_clip(StringName("Card%d" % slot))


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


## Aceptar y cerrar, y el paso del ratón por las cartas ganadas (las que están en «idle»).
func _add_buttons_event_listeners() -> void:
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	for area: FlashButton in _slot_areas:
		var slot_clip := _slot_areas[area]
		if slot_clip.get_current_label() == &"idle":
			area.mouse_filter = Control.MOUSE_FILTER_STOP
			add_listener(area.hovered, _on_over_card.bind(slot_clip))
			add_listener(area.unhovered, _on_out_card.bind(slot_clip))


func _on_out_card(slot_clip: FlashClip) -> void:
	slot_clip.goto_and_play(&"out")


func _on_over_card(slot_clip: FlashClip) -> void:
	slot_clip.goto_and_play(&"over")
	AudioManager.play_sfx(&"RollOverCardSnd")


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	for area: FlashButton in _slot_areas:
		var slot_clip := _slot_areas[area]
		area.mouse_filter = Control.MOUSE_FILTER_IGNORE
		remove_listener(area.hovered, _on_over_card.bind(slot_clip))
		remove_listener(area.unhovered, _on_out_card.bind(slot_clip))


func _on_accept_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func _on_close_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


## El teclado y el mando empiezan en «aceptar» (las cartas no reciben el foco).
func get_default_focus() -> Control:
	return get_button(ACCEPT_BUTTON).hit_area


func fade_in() -> void:
	_set_up()
	_factory.map.pop_up_open()
	super()


func show_faded_in() -> void:
	_set_up()
	_factory.map.pop_up_open()
	super()


## Cada carta ganada o bloqueada, con su arte, su número y su nombre (SetUp).
func _set_up() -> void:
	var profile := GameState.profile
	var number := 1
	for slot_clip: FlashClip in _slot_tournaments:
		var tournament := _slot_tournaments[slot_clip]
		var won := profile != null and profile.has_medal(tournament.card_id)
		slot_clip.goto_and_stop(&"idle" if won else &"locked")
		var card := FlashArt.set_piece(slot_clip.get_child_by_name(&"base"), tournament.get_art(ArtRoles.CARDS_SCREEN_CARD)) as FlashClip
		var block_number := slot_clip.get_node_by_names("blockNumber/blockNumber") as FlashText
		if block_number != null:
			block_number.text = str(number)
		var card_name := card.get_text(&"cardName") if card != null else null
		if card_name != null:
			card_name.text = tr(tournament.card_name_key).to_upper()
		number += 1


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_factory.map.pop_up_close()
	_remove_listeners_from_buttons()
	super()
