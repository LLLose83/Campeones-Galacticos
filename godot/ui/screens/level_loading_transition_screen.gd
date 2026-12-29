class_name LevelLoadingTransitionScreen
extends SimpleTransitionScreen
## Pantalla VS antes de cada pelea, mientras se carga: porta ui.UILevelLoadingTransition y su base
## ui.UIPreloaderTransition del original (hito 6, parte 3; D-051).
##
## Tapa la pantalla con los dos equipos frente a frente: tu primer alien contra el primero del rival
## en pelea rápida, o contra su líder (el último) en un torneo, con los demás en pequeño, el nombre
## del torneo y el número de pelea. Mientras tanto [GameFlow] carga lo que necesita la pelea (el
## HUD, el escenario y las animaciones de los aliens) y la barra de carga lo muestra; al terminar
## aparece «Participar». Al pulsarlo, la pantalla se destapa y empieza la pelea. «Volver» cancela y
## vuelve al mapa («BackToMapFromPreloader»).
##
## En un torneo, al destaparse se cobra la cuota si toca (UILevelLoadingTransition.FadeOut, D-023).
##
## Diferencias con el original, a propósito:
## - Los retratos y las caras son piezas de arte de sus datos (D-047). El logo del Omnitrix de los
##   retratos se queda en Watch1, como en el original ([FlashOmnitrixLogo]).
## - En lugar de las SWF, se cargan los recursos de Godot de la pelea, en segundo plano.
## - Si «Participar» se pulsa antes de que la pantalla termine de entrar (aquí la carga puede acabar
##   antes que la animación), la salida empieza cuando termina el script del fotograma FadedIn. En
##   el original empezaba dentro de ese script y su «stop» la paraba, así que la pantalla se quedaba
##   trabada; allí casi no se notaba, porque la carga solía tardar más que la animación (D-059).

const CONTINUE_BUTTON: String = "continue_btn"
const BACK_BUTTON: String = "back_btn"
const PRELOADER: String = "preloader_mc"
const PROGRESS_TEXT: String = PRELOADER + "/progress_txt"
const INFO: String = "infoContainer_mc"
const TOURNAMENT_INFO: String = INFO + "/tournamentInfo"
## Aliens pequeños de cada equipo (alien1 a alien3).
const SMALL_ALIENS: int = 3

## Lote que se está cargando: lo pone [GameFlow] (ExternalLoader).
var batch: ResourceBatch = null

var _load_complete: bool = false
var _fade_in_over: bool = false
var _continue_clicked: bool = false


func _construct() -> void:
	set_process(false)


#region UIPreloaderTransition

## Prepara la pantalla para cargar una pelea (PrepareToLoadLevel): «Participar» apagado, la barra
## de carga a la vista y «Volver» atento.
func prepare_to_load_level() -> void:
	_hide_continue_btn()
	set_process(true)
	var back := get_button(BACK_BUTTON)
	add_listener(back.hit_area.pressed, _on_back_btn_clicked)
	back.click_sound_id = &"ClickSnd"


func _process(_delta: float) -> void:
	_update_progress()


## Avance de la carga en la barra y en el número (UpdateProgress).
func _update_progress() -> void:
	var percent := batch.get_percent() if batch != null else 100.0
	var preloader := get_clip(PRELOADER)
	if preloader != null:
		preloader.goto_and_stop(clampi(ceili(percent), 1, preloader.get_total_frames()))
	set_text(PROGRESS_TEXT, "%02d" % ceili(percent))


func _hide_continue_btn() -> void:
	_load_complete = false
	get_button(CONTINUE_BUTTON).disable()
	get_clip(PRELOADER).visible = true


func _show_continue_btn() -> void:
	_load_complete = true
	get_button(CONTINUE_BUTTON).enable()
	get_clip(PRELOADER).visible = false
	set_process(false)


func on_fade_in_over() -> void:
	_fade_in_over = true
	super()
	_flow.on_game_event(&"LevelLoadingTransitionFadeInOver")
	if _load_complete and _continue_clicked:
		# El aviso llega desde el script del fotograma FadedIn, que después hace «stop»: si la salida
		# empezara ya, ese «stop» la pararía (D-059).
		view.call_after_scripts(fade_out)


func fade_in() -> void:
	_fade_in_over = false
	_continue_clicked = false
	super()


func on_fade_in() -> void:
	_set_up()
	super()
	AudioManager.fade_music(0.5)
	AudioManager.play_music(&"VersusScreenLoop")
	AudioManager.play_sfx(&"VersusScreen")


func show_faded_in() -> void:
	_set_up()
	super()


## Terminó la carga (LoadComplete): aparece «Participar».
func load_complete() -> void:
	_show_continue_btn()
	add_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_continue_btn_clicked)


func _on_continue_btn_clicked() -> void:
	_continue_clicked = true
	remove_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_continue_btn_clicked)
	remove_listener(get_button(BACK_BUTTON).hit_area.pressed, _on_back_btn_clicked)
	if _load_complete and _fade_in_over:
		fade_out()


func _on_back_btn_clicked() -> void:
	remove_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_continue_btn_clicked)
	remove_listener(get_button(BACK_BUTTON).hit_area.pressed, _on_back_btn_clicked)
	set_process(false)
	if batch != null:
		batch.cancel()
	_flow.on_game_event(&"BackToMapFromPreloader")

#endregion


func fade_out() -> void:
	super()
	var game := _flow.battle_game
	if game != null and game.is_tournament():
		_flow.charge_tournament_fee()


func on_fade_out() -> void:
	super()
	_flow.on_game_event(&"LevelLoadingTransitionFadeOutBegin")


func on_fade_out_over() -> void:
	super()
	_flow.on_game_event(&"LevelLoadingTransitionFadeOutOver")


## Los dos equipos, el nombre del torneo (o «PELEA RÁPIDA») y el número de pelea (SetUp).
func _set_up() -> void:
	view.get_child_by_name(BACK_BUTTON).visible = not _flow.tutorial.is_active()
	var game := _flow.battle_game
	var battle_setup := game.current_setup if game != null else null
	if battle_setup == null:
		return
	get_clip(TOURNAMENT_INFO).visible = true
	_set_up_player(1, battle_setup.player_1.team)
	var fight_number := get_text(TOURNAMENT_INFO + "/fightNumber")
	if game.is_tournament():
		_set_up_player_tournament_data(2, battle_setup.player_2.team)
		set_text(TOURNAMENT_INFO + "/tournamentName", tr(game.run.tournament.name_key))
		fight_number.visible = true
		fight_number.text = "%s %d" % [tr(&"versusFight"), game.run.get_fight_number()]
	else:
		_set_up_player(2, battle_setup.player_2.team)
		set_text(TOURNAMENT_INFO + "/tournamentName", tr(&"versusQuickFight"))
		fight_number.visible = false


## Equipo de [param player]: el primero en grande y los demás en pequeño (SetUpPlayer).
func _set_up_player(player: int, team: Array[AlienSpec]) -> void:
	if team.is_empty():
		return
	_show_main_alien(player, team[0])
	var others: Array[AlienSpec] = []
	for index: int in range(1, team.size()):
		others.append(team[index])
	_show_small_aliens(player, others)


## Equipo rival de un torneo: su líder (el último) en grande y los demás en pequeño
## (SetUpPlayerTournamentData).
func _set_up_player_tournament_data(player: int, team: Array[AlienSpec]) -> void:
	if team.is_empty():
		return
	_show_main_alien(player, team[team.size() - 1])
	var others: Array[AlienSpec] = []
	for index: int in team.size() - 1:
		others.append(team[index])
	_show_small_aliens(player, others)


func _show_main_alien(player: int, spec: AlienSpec) -> void:
	var alien := spec.alien
	FlashArt.set_piece(get_clip("%s/p%dAlien" % [INFO, player]), alien.get_art(ArtRoles.VERSUS_PICTURE) if alien != null else "")
	var info := "%s/p%dAlienInfo" % [INFO, player]
	set_text(info + "/alienName/alienName_txt", tr(alien.name_key).to_upper() if alien != null else "")
	set_text(info + "/levelInfo/levelNumber", str(spec.level))


func _show_small_aliens(player: int, others: Array[AlienSpec]) -> void:
	var holder := get_clip("%s/p%dAliens" % [INFO, player])
	if holder == null:
		return
	holder.visible = not others.is_empty()
	for slot: int in range(1, SMALL_ALIENS + 1):
		var face := holder.get_clip(StringName("alien%d" % slot))
		if face == null:
			continue
		if slot <= others.size():
			face.visible = true
			var alien := others[slot - 1].alien
			FlashArt.set_piece(face, alien.get_art(ArtRoles.VERSUS_FACE) if alien != null else "")
		else:
			face.visible = false


## El teclado y el mando empiezan en «Participar» cuando ya se puede pulsar.
func get_default_focus() -> Control:
	var continue_button := get_button(CONTINUE_BUTTON)
	if continue_button != null and continue_button.is_enabled() and continue_button.is_visible_in_tree():
		return continue_button.hit_area
	return super()
