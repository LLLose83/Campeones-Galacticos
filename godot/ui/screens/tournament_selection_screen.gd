class_name TournamentSelectionScreen
extends ScreenWidget
## Selección de torneo: porta ui.UITournamentSelection del original (hito 6, parte 3; D-051).
##
## Muestra un torneo cada vez, con sus flechas para pasar al anterior y al siguiente: su nombre, su
## fondo, su jefe, si ya lo ganaste, sus requisitos (nivel, alien y cuota) y sus premios (oro,
## objeto y alien). Empieza en el primero cuya carta no tienes. «Aceptar» se activa si tienes el
## nivel y el alien; si no te alcanza el oro de la cuota, avisa con «Necesitas más oro»
## ([NoGoldScreen]). Al aceptar se abre la selección de equipo para ese torneo
## ([TeamSelectionScreen]).
##
## Diferencias con el original, a propósito:
## - La cuota no se cobra aquí: la cobra la lógica del torneo al empezar la pelea, una sola vez
##   (D-023, [method BattleGame.charge_fee]).
## - El fondo, el jefe, las caras y los iconos son piezas de arte de sus datos (D-047). El logo del
##   Omnitrix del jefe se queda en Watch1, como en el original ([FlashOmnitrixLogo]).
## - Teclado y mando: empiezan en «Aceptar» si se puede pulsar; si no, en la flecha que haya.

enum Option {
	NONE = -1,
	CLOSE = 0,
	ACCEPT = 1,
}

const ACCEPT_BUTTON: String = "playContainer/accept_btn"
const CLOSE_BUTTON: String = "close_btn"
const LEFT_SCROLL: String = "scrollLeft"
const RIGHT_SCROLL: String = "scrollRight"
const REQUIREMENTS: String = "requirements"
const REWARDS: String = "rewards"
## Fotograma de los aliens de los requisitos que se pueden ver.
const LABEL_ON: StringName = &"on"

## Torneo que se ve (_currentTournamentData).
var _tournament: TournamentData = null
## Número del torneo que se ve, desde 1 (_currentTournament).
var _current: int = 1
var _option_selected: Option = Option.NONE


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(LEFT_SCROLL).hit_area.pressed, _on_left_click)
	add_listener(get_button(RIGHT_SCROLL).hit_area.pressed, _on_right_click)
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(LEFT_SCROLL).hit_area.pressed, _on_left_click)
	remove_listener(get_button(RIGHT_SCROLL).hit_area.pressed, _on_right_click)
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


## «Aceptar»: si te alcanza el oro de la cuota, se cierra para abrir la selección de equipo; si no,
## avisa (OnAcceptButtonClick).
func _on_accept_button_click() -> void:
	if GameState.profile != null and _tournament != null and GameState.profile.gold >= _tournament.entry_fee:
		_option_selected = Option.ACCEPT
		fade_out()
	else:
		_factory.no_gold_warning.fade_in()


func _on_close_button_click() -> void:
	_option_selected = Option.CLOSE
	fade_out()


func on_fade_out_over() -> void:
	super()
	if _option_selected == Option.ACCEPT:
		var team_selection := _factory.team_selection
		team_selection.set_up_tournament(_tournament)
		team_selection.fade_in()


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


## Empieza en el primer torneo que no has ganado (ResetScreen).
func _reset_screen() -> void:
	var tournaments := AlienRegistry.get_tournaments()
	var next := TournamentRules.next_tournament(GameState.profile) if GameState.profile != null else null
	_current = maxi(tournaments.find(next) + 1, 1)
	_option_selected = Option.NONE
	_show_tournament_info()
	var tutorial_active := _flow.tutorial.is_active()
	view.get_child_by_name(CLOSE_BUTTON).visible = not tutorial_active
	if tutorial_active:
		view.get_child_by_name(LEFT_SCROLL).visible = false
		view.get_child_by_name(RIGHT_SCROLL).visible = false


func _on_left_click() -> void:
	_current = maxi(_current - 1, 1)
	_show_tournament_info()


func _on_right_click() -> void:
	_current = mini(_current + 1, AlienRegistry.get_tournaments().size())
	_show_tournament_info()


func _check_scroll_buttons() -> void:
	view.get_child_by_name(LEFT_SCROLL).visible = _current > 1
	view.get_child_by_name(RIGHT_SCROLL).visible = _current < AlienRegistry.get_tournaments().size()


## El torneo que toca: nombre, fondo, jefe, si ya lo ganaste, requisitos y premios
## (ShowTournamentInfo).
func _show_tournament_info() -> void:
	var tournaments := AlienRegistry.get_tournaments()
	if tournaments.is_empty():
		return
	_tournament = tournaments[clampi(_current - 1, 0, tournaments.size() - 1)]
	set_text("title/title_txt", tr(_tournament.name_key))
	var base_piece := _tournament.get_art(ArtRoles.TOURNAMENT_SELECTION_BASE)
	for base: Node2D in view.get_children_by_name(&"base"):
		FlashArt.set_piece(base, base_piece)
	FlashArt.set_piece(get_clip("boss_mc"), _tournament.get_art(ArtRoles.TOURNAMENT_SELECTION_BOSS))
	view.get_child_by_name(&"tournamentWon").visible = GameState.profile != null and GameState.profile.has_medal(_tournament.card_id)
	_set_up_requirements()
	_set_up_rewards()
	_check_scroll_buttons()


## Requisitos: nivel siempre; alien y cuota si los pide. «Aceptar» se activa si tienes el nivel y el
## alien (SetUpRequirements).
func _set_up_requirements() -> void:
	var profile := GameState.profile
	var requirements := get_clip(REQUIREMENTS)
	var count := 1
	var slot := _hide_all(requirements.get_clip(&"req1"))
	var level := slot.get_clip(&"lvl")
	level.visible = true
	_set_child_text(level, &"level", str(_tournament.required_player_level))
	var can_enter := profile != null
	if profile != null and Progression.player_level(profile, AlienRegistry.formulas) < _tournament.required_player_level:
		can_enter = false
	var alien := _tournament.required_alien
	if alien != null:
		count += 1
		var alien_clip := _hide_all(requirements.get_clip(StringName("req%d" % count))).get_clip(&"alien")
		alien_clip.visible = true
		alien_clip.goto_and_stop(LABEL_ON)
		FlashArt.set_piece(alien_clip.get_child_by_name(&"face"), alien.get_art(ArtRoles.TOURNAMENT_SELECTION_FACE))
		_set_child_text(alien_clip.get_clip(&"descriptionMc"), &"description", tr(alien.name_key).to_upper())
		if profile != null and not profile.has_alien(alien.id):
			can_enter = false
	if _tournament.entry_fee > 0:
		count += 1
		var gold := _hide_all(requirements.get_clip(StringName("req%d" % count))).get_clip(&"gold")
		gold.visible = true
		_set_child_text(gold.get_clip(&"descriptionMc"), &"description", str(_tournament.entry_fee))
	_set_child_text(requirements.get_clip(&"requiremenstTitle"), &"requirementsText", tr(&"tournamentRequirements" if count > 1 else &"tournamentRequirement"))
	requirements.goto_and_stop(StringName("Requirements%d" % count))
	var accept := get_button(ACCEPT_BUTTON)
	if can_enter:
		accept.enable()
	else:
		accept.disable()


## Premios: oro, objeto y alien, los que tenga (SetUpRewards).
func _set_up_rewards() -> void:
	var rewards := get_clip(REWARDS)
	var count := 0
	if _tournament.reward_gold > 0:
		count += 1
		var gold := _hide_all(rewards.get_clip(StringName("reward%d" % count))).get_clip(&"gold")
		gold.visible = true
		_set_child_text(gold.get_clip(&"descriptionMc"), &"description", str(_tournament.reward_gold))
	var item := _tournament.reward_item
	if item != null:
		count += 1
		var item_clip := _hide_all(rewards.get_clip(StringName("reward%d" % count))).get_clip(&"item")
		item_clip.visible = true
		FlashArt.set_piece(item_clip.get_child_by_name(&"icon"), item.get_art(ArtRoles.TOURNAMENT_SELECTION_ICON))
		_set_child_text(item_clip.get_clip(&"descriptionMc"), &"description", tr(item.name_key).to_upper())
	var alien := _tournament.reward_alien
	if alien != null:
		count += 1
		var alien_clip := _hide_all(rewards.get_clip(StringName("reward%d" % count))).get_clip(&"alien")
		alien_clip.visible = true
		FlashArt.set_piece(alien_clip.get_child_by_name(&"face"), alien.get_art(ArtRoles.TOURNAMENT_SELECTION_FACE))
		_set_child_text(alien_clip.get_clip(&"descriptionMc"), &"description", tr(alien.name_key).to_upper())
	_set_child_text(rewards.get_clip(&"rewardTitle"), &"title", tr(&"tournamentRewards" if count > 1 else &"tournamentReward"))
	rewards.goto_and_stop(StringName("Rewards%d" % maxi(count, 1)))


## Oculta todo lo que hay en [param clip] (HideAll) y lo devuelve.
static func _hide_all(clip: FlashClip) -> FlashClip:
	for child: Node2D in clip.get_timeline_children():
		child.visible = false
	return clip


func fade_in() -> void:
	_reset_screen()
	_factory.map.pop_up_open()
	super()


func show_faded_in() -> void:
	_reset_screen()
	_factory.map.pop_up_open()
	super()


func hide() -> void:
	if _option_selected == Option.CLOSE:
		_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	if _option_selected == Option.CLOSE:
		_factory.map.pop_up_close()
		_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


## Torneo que se ve (para las pruebas).
func get_tournament() -> TournamentData:
	return _tournament


## El teclado y el mando empiezan en «Aceptar» si se puede pulsar; si no, en una flecha.
func get_default_focus() -> Control:
	for button_name: String in [ACCEPT_BUTTON, RIGHT_SCROLL, LEFT_SCROLL, CLOSE_BUTTON]:
		var button := get_button(button_name)
		if button != null and button.is_visible_in_tree() and button.is_enabled():
			return button.hit_area
	return super()
