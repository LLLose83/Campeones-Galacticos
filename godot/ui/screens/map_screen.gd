class_name MapScreen
extends ScreenWidget
## Mapa del juego: porta ui.UIMap del original (hito 6, D-051).
##
## Muestra el nivel, el oro, las cartas y el reloj del jugador, abre las demás pantallas y, al
## llegar, entrega uno a uno los premios pendientes en su ventana ([MapRewardScreen]).
##
## Diferencias con el original, a propósito:
## - Qué premio toca y cómo cambia la partida lo decide la lógica ([method Rewards.deliver_next]);
##   el original lo hacía aquí (CheckNewRewards). Tras cada premio se guarda la partida (D-052).
## - El reloj es una pieza de arte de sus datos (D-047).
## - Hito 6, parte 1: las pantallas que abre el mapa llegan en las partes 2 y 3. Hasta entonces sus
##   botones no hacen nada.

const SHOP_BUTTON: String = "shop_btn"
const QUICK_FIGHT_BUTTON: String = "quick_fight_btn"
const TOURNAMENT_BUTTON: String = "tournament_btn"
const ALIENS_BUTTON: String = "aliens_btn"
const AREA_BUTTONS: PackedStringArray = [SHOP_BUTTON, QUICK_FIGHT_BUTTON, TOURNAMENT_BUTTON, ALIENS_BUTTON]
const CLICK_BLOCKER: StringName = &"clickBlocker"
const WATCH: StringName = &"watch"
const LEVEL_INFO: String = "player_lvl_info"
const MEDALS_INFO: String = "player_medals_info"
const LABEL_POP_UP_IN: StringName = &"PopUpIN"
const LABEL_POP_UP_OUT: StringName = &"PopUpOUT"
const EVENT_OMNITRIX_TURN_ON: StringName = &"OmnitrixTurnOn"

var _previous_player_level: int = 0
## Reloj del mapa: el clip con el arte del reloj y su zona activa.
var _watch: FlashClip = null
var _watch_area: FlashButton = null
var _medals_area: FlashButton = null


func _construct() -> void:
	_watch = view.get_clip_path("watch/watch/watch")
	for button_name: String in AREA_BUTTONS:
		get_button(button_name).over_sound_id = &"MapRollOverAreaSnd"
	add_clip_listener(view, &"PlayFadeInSnd", _on_play_fade_in_snd)
	add_clip_listener(view, &"PlayMapMusic", _on_play_map_music)
	_watch_area = FlashButton.attach(_watch.get_child_by_name(&"hitArea_mc")) if _watch != null else null
	_medals_area = get_hit_area(MEDALS_INFO + "/hitArea_mc")
	# En Flash, el clickBlocker visible tapa el ratón; aquí lo hace un botón sin función.
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null:
		FlashButton.attach(blocker, true)
	_set_area_active(_watch_area, false)
	_set_area_active(_medals_area, false)


func on_fade_in_over() -> void:
	super()
	_flow.hide_hud(true)
	_previous_player_level = _player_level()
	check_new_rewards()


## Una ventana se abre sobre el mapa.
func pop_up_open() -> void:
	view.goto_and_play(LABEL_POP_UP_IN)


## La ventana que había sobre el mapa se cierra.
func pop_up_close() -> void:
	AudioManager.play_sfx(&"MapPopUpCloseSnd")
	_check_watch_tutorial_visibility()
	view.goto_and_play(LABEL_POP_UP_OUT)
	var watch_clip := view.get_clip(WATCH)
	if watch_clip != null:
		watch_clip.goto_and_play(&"intro2")
		add_clip_listener(watch_clip, EVENT_OMNITRIX_TURN_ON, _on_omnitrix_turn_on)


func hide() -> void:
	_remove_listeners_from_buttons()
	super()


## Pone en el mapa el reloj del jugador.
func update_player_watch() -> void:
	if _watch == null or GameState.profile == null:
		return
	var watch_data := AlienRegistry.get_watch(GameState.profile.watch_id)
	FlashArt.set_piece(_watch.get_child_by_name(&"base"), watch_data.get_art(ArtRoles.MAP_WATCH) if watch_data != null else "")


func _add_listeners_to_buttons() -> void:
	_set_click_blocker(false)
	add_listener(get_button(SHOP_BUTTON).hit_area.pressed, _on_shop_button_click)
	add_listener(get_button(QUICK_FIGHT_BUTTON).hit_area.pressed, _on_quick_fight_button_click)
	add_listener(get_button(TOURNAMENT_BUTTON).hit_area.pressed, _on_tournament_click)
	add_listener(get_button(ALIENS_BUTTON).hit_area.pressed, _on_aliens_button_click)
	if _medals_area != null:
		_set_area_active(_medals_area, true)
		add_listener(_medals_area.pressed, _on_medals_click)
		add_listener(_medals_area.hovered, _on_medals_over)
		add_listener(_medals_area.unhovered, _on_medals_out)
	if _watch_area != null:
		_set_area_active(_watch_area, true)
		add_listener(_watch_area.pressed, _on_watch_click)
		add_listener(_watch_area.hovered, _on_watch_over)
		add_listener(_watch_area.unhovered, _on_watch_out)


func _on_medals_over() -> void:
	AudioManager.play_sfx(&"MapRollOverCardsSnd")
	get_clip(MEDALS_INFO).goto_and_play(&"over")


func _on_medals_out() -> void:
	get_clip(MEDALS_INFO).goto_and_play(&"out")


func _on_medals_click() -> void:
	if not ScreenFactory.has_screen(&"CardsScreen"):
		return # Las cartas llegan en la parte 2 del hito 6.
	AudioManager.play_sfx(&"ClickSnd")
	_factory.get_screen(&"CardsScreen").fade_in()


func _on_watch_over() -> void:
	AudioManager.play_sfx(&"RollOverOmnitrix")
	_watch.goto_and_play(&"over")


func _on_watch_out() -> void:
	_watch.goto_and_play(&"out")


func _on_watch_click() -> void:
	if not ScreenFactory.has_screen(&"WatchSelection"):
		return # La selección de reloj llega en la parte 2 del hito 6.
	AudioManager.play_sfx(&"ClickOmnitrix")
	_factory.get_screen(&"WatchSelection").fade_in()


func _remove_listeners_from_buttons() -> void:
	_set_click_blocker(true)
	remove_listener(get_button(SHOP_BUTTON).hit_area.pressed, _on_shop_button_click)
	remove_listener(get_button(QUICK_FIGHT_BUTTON).hit_area.pressed, _on_quick_fight_button_click)
	remove_listener(get_button(TOURNAMENT_BUTTON).hit_area.pressed, _on_tournament_click)
	remove_listener(get_button(ALIENS_BUTTON).hit_area.pressed, _on_aliens_button_click)
	if _medals_area != null:
		_set_area_active(_medals_area, false)
		remove_listener(_medals_area.pressed, _on_medals_click)
		remove_listener(_medals_area.hovered, _on_medals_over)
		remove_listener(_medals_area.unhovered, _on_medals_out)
	if _watch_area != null:
		_set_area_active(_watch_area, false)
		remove_listener(_watch_area.pressed, _on_watch_click)
		remove_listener(_watch_area.hovered, _on_watch_over)
		remove_listener(_watch_area.unhovered, _on_watch_out)


func _on_shop_button_click() -> void:
	if not ScreenFactory.has_screen(&"Shop"):
		return # La tienda llega en la parte 2 del hito 6.
	AudioManager.play_sfx(&"MapOpenShopSnd")
	_factory.get_screen(&"Shop").fade_in()


func _on_tournament_click() -> void:
	if not ScreenFactory.has_screen(&"TournamentSelection"):
		return # Los torneos llegan en la parte 3 del hito 6.
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		tutorial.step_complete(TutorialManager.STEP_TOURNAMENT_INTRO)
		_enable_area_buttons()
		tutorial.hide_all()
	AudioManager.play_sfx(&"MapOpenTournamentSnd")
	_factory.get_screen(&"TournamentSelection").fade_in()


func _on_quick_fight_button_click() -> void:
	if not ScreenFactory.has_screen(&"TeamSelection"):
		return # La selección de equipo llega en la parte 3 del hito 6.
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		tutorial.step_complete(TutorialManager.STEP_FIGHT_INTRO)
		_enable_area_buttons()
		tutorial.show_current_step()
	# Parte 3: tipo de pelea (pelea rápida) y alien elegido de antemano («none») de TeamSelection.
	_factory.get_screen(&"TeamSelection").fade_in()


func _on_aliens_button_click() -> void:
	if not ScreenFactory.has_screen(&"AlienTraining"):
		return # El entrenamiento llega en la parte 2 del hito 6.
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		tutorial.step_complete(TutorialManager.STEP_TRAINING_INTRO)
		_enable_area_buttons()
		tutorial.hide_all()
	_factory.get_screen(&"AlienTraining").fade_in()
	AudioManager.play_sfx(&"MapOpenTrainingSnd")


func show_faded_in() -> void:
	_set_up_player_info()
	super()


func on_fade_out() -> void:
	_remove_listeners_from_buttons()
	super()


func fade_in() -> void:
	AudioManager.fade_music()
	var watch_clip := view.get_clip(WATCH)
	if watch_clip != null:
		watch_clip.goto_and_play(&"intro")
		add_clip_listener(watch_clip, EVENT_OMNITRIX_TURN_ON, _on_omnitrix_turn_on)
	_set_up_player_info()
	super()


func _on_play_fade_in_snd() -> void:
	AudioManager.play_sfx(&"MapFadeInSnd")


func _on_play_map_music() -> void:
	AudioManager.play_music(&"MusicMap")


func _on_omnitrix_turn_on() -> void:
	var watch_clip := view.get_clip(WATCH)
	remove_clip_listener(watch_clip, EVENT_OMNITRIX_TURN_ON, _on_omnitrix_turn_on)
	if watch_clip != null and watch_clip.visible:
		AudioManager.play_sfx(&"OmnitrixStartUp")


## Tutorial: solo se puede entrar en la pelea rápida.
func enable_quick_battle() -> void:
	_add_listeners_to_buttons()
	_enable_only(QUICK_FIGHT_BUTTON)


## Tutorial: solo se puede entrar en el entrenamiento.
func enable_training() -> void:
	_add_listeners_to_buttons()
	_enable_only(ALIENS_BUTTON)


## Tutorial: solo se puede entrar en los torneos.
func enable_tournament() -> void:
	_add_listeners_to_buttons()
	_enable_only(TOURNAMENT_BUTTON)


func update_player_gold() -> void:
	if GameState.profile != null:
		set_text("player_gold_info/gold_number", str(GameState.profile.gold))


func update_player_medals() -> void:
	if GameState.profile == null:
		return
	set_text(MEDALS_INFO + "/medals/current", str(GameState.profile.medals.size()))
	set_text(MEDALS_INFO + "/medals/max", str(AlienRegistry.get_tournaments().size()))


## Nivel y barra de XP del jugador. Con [param animate], la barra se mueve hasta su sitio; si el
## jugador subió de nivel, primero se llena.
func update_player_xp(animate: bool = true) -> void:
	if GameState.profile == null:
		return
	var level := _player_level()
	set_text(LEVEL_INFO + "/level/level_number", str(level))
	var bar := get_clip(LEVEL_INFO + "/lvl_bar")
	if not animate:
		_update_player_xp_bar(false)
	elif _previous_player_level != level:
		tween_frame(bar, 1.0, 100, _on_bar_to_100)
	else:
		_update_player_xp_bar(true)


func _on_bar_to_100() -> void:
	get_clip(LEVEL_INFO + "/lvl_bar").goto_and_stop(1)
	_update_player_xp_bar(true)


## La llamada a UpdateXPBar de UpdatePlayerXP y onBarTo100, con los datos del jugador.
func _update_player_xp_bar(animate: bool) -> void:
	var formulas := AlienRegistry.formulas
	var level := _player_level()
	_update_xp_bar(formulas.player_level_xp(level - 1), formulas.player_level_xp(level), GameState.profile.xp,
		get_clip(LEVEL_INFO + "/lvl_value"), get_clip(LEVEL_INFO + "/lvl_bar"), animate)


func _set_up_player_info() -> void:
	_check_watch_tutorial_visibility()
	update_player_xp(false)
	update_player_gold()
	update_player_medals()
	update_player_watch()


## Durante el tutorial, el reloj y el nivel no se ven hasta elegir reloj.
func _check_watch_tutorial_visibility() -> void:
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		var shown := tutorial.get_step() >= TutorialManager.STEP_WATCH_SELECTION
		view.get_child_by_name(WATCH).visible = shown
		get_clip(LEVEL_INFO).visible = shown


## Barra de XP: fotograma 1 vacía y 101 llena (UpdateXPBar).
func _update_xp_bar(min_xp: int, max_xp: int, current_xp: int, value: FlashClip, bar: FlashClip,
		animate: bool = false, on_complete: Callable = Callable()) -> void:
	var frame := 101
	if min_xp < max_xp:
		frame = mini(ceili(float(current_xp - min_xp) / float(max_xp - min_xp) * 100.0) + 1, 101)
	if value != null:
		var current_text := value.get_text(&"current")
		var max_text := value.get_text(&"max")
		if current_text != null:
			current_text.text = str(current_xp - min_xp)
		if max_text != null:
			max_text.text = str(max_xp - min_xp)
	if bar == null:
		return
	if not animate:
		bar.goto_and_stop(frame)
	elif frame != bar.get_current_frame():
		AudioManager.play_sfx(&"BarUpSnd" if frame > bar.get_current_frame() else &"BarDownSnd", -1.0, false)
		tween_frame(bar, 0.5, frame, on_complete)
	elif on_complete.is_valid():
		on_complete.call()


## Entrega el siguiente premio pendiente en su ventana; cuando no quedan, deja usar el mapa.
func check_new_rewards() -> void:
	var profile := GameState.profile
	var delivery := Rewards.deliver_next(profile) if profile != null else null
	if delivery == null:
		_check_rewards_complete()
		return
	var reward := _factory.map_reward
	match delivery.kind:
		Rewards.Kind.XP:
			reward.set_up_xp_won(delivery.amount)
		Rewards.Kind.GOLD:
			reward.set_up_gold_won(delivery.amount)
		Rewards.Kind.MEDAL:
			reward.set_up_medal_won(delivery.id)
		Rewards.Kind.ALIEN:
			reward.set_up_alien_won(delivery.id)
		Rewards.Kind.ITEM:
			reward.set_up_item_won(delivery.id)
	_remove_listeners_from_buttons()
	_set_click_blocker(false)
	reward.on_confirmation = check_new_rewards
	reward.fade_in()
	GameState.save_game()


func _check_rewards_complete() -> void:
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		_set_click_blocker(false)
		tutorial.show_current_step()
	else:
		_add_listeners_to_buttons()


## Sin nada que pulsar (clickBlocker visible), el teclado y el mando no enfocan nada del mapa.
func get_default_focus() -> Control:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null and blocker.visible:
		return null
	return super()


func _player_level() -> int:
	if GameState.profile == null:
		return 1
	return Progression.player_level(GameState.profile, AlienRegistry.formulas)


func _set_click_blocker(shown: bool) -> void:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null:
		blocker.visible = shown


## Activa los cuatro botones de zona (lo que hace el original al salir de un paso del tutorial).
func _enable_area_buttons() -> void:
	for button_name: String in AREA_BUTTONS:
		get_button(button_name).enable()


func _enable_only(enabled_button: String) -> void:
	for button_name: String in AREA_BUTTONS:
		if button_name == enabled_button:
			get_button(button_name).enable()
		else:
			get_button(button_name).disable()


## buttonMode de las zonas activas que no son botones (reloj y cartas): con false no responden.
static func _set_area_active(area: FlashButton, active: bool) -> void:
	if area == null:
		return
	area.disabled = not active
	area.focusable = active
	area.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
