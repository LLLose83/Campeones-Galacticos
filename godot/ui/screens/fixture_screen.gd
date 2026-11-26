class_name FixtureScreen
extends ScreenWidget
## Cuadro del torneo: porta ui.UIFixture del original (hito 6, parte 3; D-051).
##
## Muestra el cuadro de 2, 3 o 4 rondas del torneo en curso ([TournamentBracket], que sortea la
## lógica: D-053): las rondas ya jugadas con quién siguió (encendido) y quién cayó (apagado), la
## ronda actual con tu equipo marcado y las siguientes vacías. «Jugar» lleva a la pelea
## («FixturePlayClicked»); «Mapa» abandona el torneo («GoBackToMapFromBattle»). Al ganar el torneo
## sale el campeón (tú), se suman sus premios a los pendientes y se guarda la partida (D-052), y
## «Jugar» vuelve al mapa.
##
## Diferencias con el original, a propósito:
## - Las caras y los relojes son piezas de arte de sus datos (D-047).
## - Los premios del torneo se suman una sola vez aunque el cuadro se vuelva a mostrar.
## - Las insignias de ganar el primer torneo y todos las da la lógica al sumar los premios del torneo
##   ([method Rewards.add_tournament_completion], [Badges]).

const CONTAINER: String = "container_mc"
## Cuadros de la vista (fightsfixture2 a fightsfixture4), por número de peleas.
const MIN_FIGHTS: int = 2
const MAX_FIGHTS: int = 4
const LABEL_ON: StringName = &"on"
const LABEL_OFF: StringName = &"off"
const LABEL_EMPTY: StringName = &"empty"
const LABEL_WON: StringName = &"TournamentWon"
const LABEL_NOT_WON: StringName = &"TournamentNotWon"

var _bracket: TournamentBracket = null
var _total_fights: int = 0
var _current_fight: int = 1
var _current_fixture: FlashClip = null


## El torneo que se va a jugar (TournamentCreated): su cuadro ya lo sorteó la lógica.
func tournament_created(game: BattleGame) -> void:
	_bracket = game.bracket
	_total_fights = game.run.get_fight_count()
	_current_fixture = get_clip("%s/fightsfixture%d" % [CONTAINER, clampi(_total_fights, MIN_FIGHTS, MAX_FIGHTS)])


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


## El cuadro en la pelea [param fight_number] (ShowFightInfo).
func _show_fight_info(fight_number: int) -> void:
	var game := _flow.battle_game
	if game == null or _bracket == null or _current_fixture == null:
		return
	var finished := game.is_tournament_won()
	set_text(CONTAINER + "/title/fixtureTitle", tr(game.run.tournament.name_key).to_upper())
	for fights: int in range(MIN_FIGHTS, MAX_FIGHTS + 1):
		view.get_node_by_names("%s/fightsfixture%d" % [CONTAINER, fights]).visible = false
	_current_fixture.visible = true
	var faces := _current_fixture.get_clip(&"facesContainer")
	for round_number: int in range(1, _total_fights + 1):
		var teams := _bracket.get_round(round_number - 1)
		for index: int in teams.size():
			var option := faces.get_clip(StringName("fight%dteam%d" % [round_number, index + 1]))
			if option == null:
				continue
			var team := teams[index]
			var selector := option.get_child_by_name(&"selector")
			if round_number < fight_number:
				_show_team(option, team)
				selector.visible = false
				option.goto_and_stop(LABEL_ON if team.state == TournamentBracket.TeamState.ALIVE else LABEL_OFF)
			elif round_number == fight_number:
				_show_team(option, team)
				selector.visible = team.type == TournamentBracket.TeamType.PLAYER and not finished
				option.goto_and_stop(LABEL_ON)
			else:
				option.goto_and_stop(LABEL_EMPTY)
				selector.visible = false
	var champion := faces.get_clip(&"champion")
	_current_fight = fight_number
	var map_button := _current_fixture.get_child_by_name(&"map_btn")
	if finished:
		_flow.add_tournament_rewards()
		_show_team(champion, _bracket.player_team)
		champion.get_child_by_name(&"selector").visible = true
		champion.goto_and_stop(LABEL_ON)
		map_button.visible = false
		_current_fixture.goto_and_stop(LABEL_WON)
	else:
		champion.goto_and_stop(LABEL_EMPTY)
		champion.get_child_by_name(&"selector").visible = false
		map_button.visible = true
		_current_fixture.goto_and_stop(LABEL_NOT_WON)


## Cara, nombre y reloj del líder de [param team] en [param option].
func _show_team(option: FlashClip, team: TournamentBracket.Team) -> void:
	var alien := AlienRegistry.get_alien(team.leader_id)
	var watch := AlienRegistry.get_watch(team.watch_id)
	FlashArt.set_piece(option.get_child_by_name(&"picture"), alien.get_art(ArtRoles.FIXTURE_FACE) if alien != null else "")
	_set_child_text(option.get_clip(&"alienName"), &"alienName_txt", tr(alien.name_key).to_upper() if alien != null else "")
	FlashArt.set_piece(option.get_child_by_name(&"watch"), watch.get_art(ArtRoles.FIXTURE_WATCH) if watch != null else "")


func _add_buttons_event_listeners() -> void:
	for fights: int in range(MIN_FIGHTS, MAX_FIGHTS + 1):
		var fixture := "%s/fightsfixture%d" % [CONTAINER, fights]
		add_listener(get_button(fixture + "/play_btn").hit_area.pressed, _on_play_button_click)
		var map_button := get_button(fixture + "/map_btn")
		add_listener(map_button.hit_area.pressed, _on_map_button_click)
		map_button.click_sound_id = &"ClickSnd"


func _remove_listeners_from_buttons() -> void:
	for fights: int in range(MIN_FIGHTS, MAX_FIGHTS + 1):
		var fixture := "%s/fightsfixture%d" % [CONTAINER, fights]
		remove_listener(get_button(fixture + "/play_btn").hit_area.pressed, _on_play_button_click)
		remove_listener(get_button(fixture + "/map_btn").hit_area.pressed, _on_map_button_click)


## «Jugar»: la pelea siguiente o, con el torneo ganado, el mapa (OnPlayButtonClick).
func _on_play_button_click() -> void:
	_remove_listeners_from_buttons()
	var game := _flow.battle_game
	if game != null and game.is_tournament_won():
		_flow.on_game_event(&"GoBackToMapFromBattle")
	else:
		_flow.on_game_event(&"FixturePlayClicked")


func _on_map_button_click() -> void:
	_remove_listeners_from_buttons()
	_flow.on_game_event(&"GoBackToMapFromBattle")


func _set_up_screen() -> void:
	if AudioManager.get_current_music() != &"MusicFixture":
		AudioManager.fade_music()
		AudioManager.play_music(&"MusicFixture")
	var game := _flow.battle_game
	_show_fight_info(game.run.get_fight_number() if game != null and game.is_tournament() else 1)
	if _flow.tutorial.is_active() and _current_fixture != null:
		_current_fixture.get_child_by_name(&"map_btn").visible = false


func fade_in() -> void:
	_set_up_screen()
	_blur_back(0.2)
	super()


func show_faded_in() -> void:
	_set_up_screen()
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


## Cuadro que se ve (para las pruebas).
func get_current_fixture() -> FlashClip:
	return _current_fixture


## El teclado y el mando empiezan en «Jugar».
func get_default_focus() -> Control:
	if _current_fixture != null:
		var play_button := _current_fixture.get_node_by_names("play_btn") as FlashRolloutButton
		if play_button != null and play_button.is_visible_in_tree():
			return play_button.hit_area
	return super()
