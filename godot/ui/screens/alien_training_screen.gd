class_name AlienTrainingScreen
extends ScreenWidget
## Entrenamiento de aliens: porta ui.UIAlienTraining del original (hito 6, parte 2; D-051).
##
## Arriba, los 26 huecos de aliens en el orden de los menús (AlienMenuOption): los tuyos se pueden
## elegir. Abajo, el alien elegido, animado y con el logo de tu reloj, con su nivel, su XP y sus
## stats; con «entrenar» se abre la confirmación ([BuyConfirmationScreen]) para elegir cuántos
## puntos. El entrenamiento lo hace la lógica ([method Training.train]) y se guarda la partida
## (D-052).
##
## Diferencias con el original, a propósito:
## - Los huecos se llenan con el orden de los menús de cada alien ([member AlienData.menu_order]);
##   un alien que no tiene hueco no sale.
## - Las caras y el retrato animado son piezas de arte de sus datos (D-047). El logo del Omnitrix
##   del retrato toma el reloj del jugador al crearse ([FlashOmnitrixLogo]).
## - Al abrir la pantalla queda elegido tu primer alien sin marcar su hueco, como en el original.
## - La insignia «Entrenador» la da la lógica del entrenamiento ([method Training.train], [Badges]).

## Huecos de aliens de la pantalla (TOTAL_ALIENS).
const TOTAL_ALIENS: int = 26
const CLOSE_BUTTON: String = "close_btn"
const PLAY_BUTTON: String = "play_btn"
const CLICK_BLOCKER: StringName = &"clickBlocker"
const ALIEN_OPTIONS: String = "alienOptionsMc"
const SELECTED_INFO: String = "alienSelectedInfo"
const ALIEN_LEVEL: String = SELECTED_INFO + "/alienLevel"
const ALIEN_STATS: String = SELECTED_INFO + "/alienStats"
const ALIEN_PICTURE: String = SELECTED_INFO + "/alienPicture"
const HIT_AREA: StringName = &"hitArea_mc"
## Botón de entrenar de cada stat → stat, con el nombre del original (el trozo «str» de
## train_str_btn).
const TRAIN_BUTTONS: Dictionary[String, StringName] = {
	"train_str_btn": BuyConfirmationScreen.STAT_STRENGTH,
	"train_def_btn": BuyConfirmationScreen.STAT_DEFENSE,
	"train_agl_btn": BuyConfirmationScreen.STAT_AGILITY,
}
## Stat del original → stat de la lógica.
const STATS: Dictionary[StringName, AlienStats.Trainable] = {
	BuyConfirmationScreen.STAT_STRENGTH: AlienStats.Trainable.STRENGTH,
	BuyConfirmationScreen.STAT_DEFENSE: AlienStats.Trainable.DEFENSE,
	BuyConfirmationScreen.STAT_AGILITY: AlienStats.Trainable.AGILITY,
}
## Tiempo que espera el tutorial antes de cerrar la pantalla tras entrenar: 45 fotogramas de Flash
## (_holdTime).
const TUTORIAL_HOLD_SECONDS: float = 45.0 / 30.0

## Alien de cada hueco, desde el primero (vacío si el hueco no tiene alien).
var _aliens: Array[StringName] = []
## Alien elegido (_alienSelected).
var _alien_selected: StringName = &""
## Stat que se va a entrenar (_statTraining).
var _stat_training: StringName = &""
## Zona activa de cada hueco → su clip (alienN).
var _option_areas: Dictionary[FlashButton, FlashClip] = {}


func _construct() -> void:
	_load_aliens_list()
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"
	get_button(PLAY_BUTTON).enable()
	var options := get_clip(ALIEN_OPTIONS)
	for slot: int in range(1, TOTAL_ALIENS + 1):
		var option := options.get_clip(StringName("alien%d" % slot)) if options != null else null
		var area := option.get_child_by_name(HIT_AREA) if option != null else null
		if area != null:
			_option_areas[FlashButton.attach(area)] = option
	# En Flash, el clickBlocker visible tapa el ratón; aquí lo hace un botón sin función.
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null:
		FlashButton.attach(blocker, true)


## Alien de cada hueco según el orden de los menús (LoadAliensList).
func _load_aliens_list() -> void:
	_aliens.clear()
	_aliens.resize(TOTAL_ALIENS)
	_aliens.fill(&"")
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.menu_order >= 1 and alien.menu_order <= TOTAL_ALIENS:
			_aliens[alien.menu_order - 1] = alien.id


func on_fade_out_over() -> void:
	if _flow.tutorial.is_active():
		_flow.tutorial.show_current_step()
	super()


func on_fade_in_over() -> void:
	super()
	_add_listeners_to_buttons()
	if _flow.tutorial.is_active():
		_flow.tutorial.show_current_step()


func _add_listeners_to_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = false
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	add_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_close_button_click)
	for button_name: String in TRAIN_BUTTONS:
		add_listener(get_button(button_name).hit_area.pressed, _on_train_click.bind(TRAIN_BUTTONS[button_name]))


func _remove_listeners_from_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = true
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	remove_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_close_button_click)
	for button_name: String in TRAIN_BUTTONS:
		remove_listener(get_button(button_name).hit_area.pressed, _on_train_click.bind(TRAIN_BUTTONS[button_name]))


## «Entrenar» un stat: abre la confirmación con los puntos que quedan por entrenar (OnTrainClick).
func _on_train_click(stat: StringName) -> void:
	var tutorial := _flow.tutorial
	if tutorial.is_active():
		tutorial.step_complete(TutorialManager.STEP_TRAINING)
		tutorial.show_current_step()
	_stat_training = stat
	var points := Training.max_points(GameState.profile, _alien_selected, STATS[stat], AlienRegistry.formulas)
	if tutorial.is_active():
		view.get_child_by_name(CLICK_BLOCKER).visible = true
		for button_name: String in TRAIN_BUTTONS:
			get_button(button_name).disable()
	var confirmation := _factory.buy_confirmation
	confirmation.on_confirmation = _training_confirmed
	confirmation.set_up_buy_stat(_stat_training, points)
	confirmation.fade_in()


## La confirmación aceptó [param points] puntos: se entrenan, se muestra la mejora y se guarda la
## partida (TrainingConfirmed).
func _training_confirmed(points: int) -> void:
	var profile := GameState.profile
	var formulas := AlienRegistry.formulas
	var stat := STATS[_stat_training]
	var result := Training.train(profile, _alien_selected, stat, points, formulas)
	if result != Training.Result.OK:
		GameLog.warning("AlienTrainingScreen: entrenamiento rechazado (%s, %s × %d): %s." % [_alien_selected, _stat_training, points, Training.Result.find_key(result)])
		return
	_update_gold()
	var owned := profile.get_alien(_alien_selected)
	var stats := Progression.alien_stats(owned, formulas)
	var stats_clip := get_clip(ALIEN_STATS)
	stats_clip.get_clip(StringName("%sFxMc" % _stat_training)).goto_and_play(&"good")
	update_stat_bar(stats.get_base(stat) + stats.get_max_trained(stat), stats.get_base(stat) + owned.get_trained(stat),
		stats_clip.get_clip(StringName("%s_value" % _stat_training)), stats_clip.get_clip(StringName("%sBar" % _stat_training)),
		true, _on_bar_update_complete)
	var delta := stats_clip.get_clip(StringName("delta_%s" % _stat_training))
	var delta_text := delta.get_node_by_names("container/value") as FlashText
	if delta_text != null:
		delta_text.text = "+%d" % points
	delta.visible = true
	delta.goto_and_play(2)
	GameState.save_game()
	if _flow.tutorial.is_active():
		_flow.tutorial.step_complete(TutorialManager.STEP_TRAINING)
	else:
		_enable_buttons(_alien_selected)
	AudioManager.play_sfx(&"TrainingStatSnd")


## En el tutorial, al terminar de subir la barra, la pantalla se cierra sola (onBarUpdateComplete).
func _on_bar_update_complete() -> void:
	if _flow.tutorial.is_active():
		_flow.tutorial.step_complete(TutorialManager.STEP_TRAINING_EMPTY)
		get_tree().create_timer(TUTORIAL_HOLD_SECONDS).timeout.connect(fade_out)


func _update_gold() -> void:
	if GameState.profile != null:
		set_text("gold/value_mc/value", str(GameState.profile.gold))


## Activa «entrenar» en los stats que todavía se pueden entrenar (EnableButtons).
func _enable_buttons(alien_id: StringName) -> void:
	for button_name: String in TRAIN_BUTTONS:
		var button := get_button(button_name)
		if Training.max_points(GameState.profile, alien_id, STATS[TRAIN_BUTTONS[button_name]], AlienRegistry.formulas) > 0:
			button.enable()
		else:
			button.disable()


func _on_close_button_click() -> void:
	fade_out()


func show_faded_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	super()


func fade_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_factory.map.pop_up_close()
	_factory.map.update_player_gold()
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


func _set_up_screen() -> void:
	var stats_clip := get_clip(ALIEN_STATS)
	for stat: StringName in STATS:
		stats_clip.get_child_by_name(StringName("delta_%s" % stat)).visible = false
	_update_gold()
	_set_up_options()
	_mark_first_available_alien()
	var tutorial_active := _flow.tutorial.is_active()
	view.get_child_by_name(CLOSE_BUTTON).visible = not tutorial_active
	view.get_child_by_name(PLAY_BUTTON).visible = not tutorial_active


## Huecos: los aliens que tienes se pueden elegir; los demás quedan bloqueados (SetUpOptions).
func _set_up_options() -> void:
	var profile := GameState.profile
	for area: FlashButton in _option_areas:
		var option := _option_areas[area]
		var alien_id := _alien_of(option)
		option.get_child_by_name(&"selector").visible = false
		if profile != null and not alien_id.is_empty() and profile.has_alien(alien_id):
			option.goto_and_stop(&"unlocked")
			area.get_parent().visible = true
			set_area_active(area, true)
			add_listener(area.pressed, _on_alien_chosen.bind(area))
			add_listener(area.hovered, _on_alien_roll_over.bind(area))
			add_listener(area.unhovered, _on_alien_roll_out.bind(area))
			var alien := AlienRegistry.get_alien(alien_id)
			FlashArt.set_piece(option.get_child_by_name(&"picture"), alien.get_art(ArtRoles.TRAINING_FACE) if alien != null else "")
		else:
			option.goto_and_stop(&"locked")
			area.get_parent().visible = false


## Elige tu primer alien, en el orden de los huecos, y lo muestra (MarkFirstAvailableAlien).
func _mark_first_available_alien() -> void:
	var profile := GameState.profile
	if profile == null:
		return
	for alien_id: StringName in _aliens:
		if not alien_id.is_empty() and profile.has_alien(alien_id):
			_alien_selected = alien_id
			_show_alien_info(_alien_selected)
			return


func _on_alien_chosen(area: FlashButton) -> void:
	var option := _option_areas[area]
	AudioManager.play_sfx(&"AlienSelected")
	_deselect_alien(_alien_selected)
	_alien_selected = _alien_of(option)
	option.get_child_by_name(&"selector").visible = true


func _deselect_alien(alien_id: StringName) -> void:
	if alien_id.is_empty():
		return
	var slot := _aliens.find(alien_id)
	var options := get_clip(ALIEN_OPTIONS)
	var option := options.get_clip(StringName("alien%d" % (slot + 1))) if slot >= 0 and options != null else null
	if option != null:
		option.get_child_by_name(&"selector").visible = false


func _on_alien_roll_over(area: FlashButton) -> void:
	var option := _option_areas[area]
	AudioManager.stop_sfx(&"AlienRollOver")
	AudioManager.play_sfx(&"AlienRollOver")
	option.goto_and_play(&"over")
	_show_alien_info(_alien_of(option))


func _on_alien_roll_out(area: FlashButton) -> void:
	_option_areas[area].goto_and_play(&"out")
	if not _alien_selected.is_empty():
		_show_alien_info(_alien_selected)


## Ficha del alien: nombre, nivel y XP, stats con lo entrenado, y su retrato con tu reloj
## (ShowAlienInfo).
func _show_alien_info(alien_id: StringName) -> void:
	var profile := GameState.profile
	var owned := profile.get_alien(alien_id) if profile != null else null
	var alien := AlienRegistry.get_alien(alien_id)
	if owned == null or alien == null:
		return
	var formulas := AlienRegistry.formulas
	set_text("alienName/alienName", tr(alien.name_key).to_upper())
	var level := Progression.alien_level(owned, formulas)
	set_text(ALIEN_LEVEL + "/levelInfo/levelNumber", str(level))
	update_xp_bar(formulas.alien_level_xp(level - 1), formulas.alien_level_xp(level), owned.xp,
		get_clip(ALIEN_LEVEL + "/lvl_value"), get_clip(ALIEN_LEVEL + "/lvl_bar"))
	var stats := Progression.alien_stats(owned, formulas)
	var stats_clip := get_clip(ALIEN_STATS)
	for code: StringName in STATS:
		var stat := STATS[code]
		update_stat_bar(stats.get_base(stat) + stats.get_max_trained(stat), stats.get_base(stat) + owned.get_trained(stat),
			stats_clip.get_clip(StringName("%s_value" % code)), stats_clip.get_clip(StringName("%sBar" % code)))
	# setOmnitrixIndex, gotoAndStop("clear") y gotoAndStop(alien): el retrato vuelve a empezar y su
	# logo toma el reloj del jugador.
	var picture := get_clip(ALIEN_PICTURE)
	FlashOmnitrixLogo.set_watch(picture, profile.watch_id)
	FlashArt.set_piece(picture, alien.get_art(ArtRoles.TRAINING_PICTURE), true)
	get_clip(SELECTED_INFO).visible = true
	_enable_buttons(alien_id)


## El teclado y el mando empiezan en el primer «entrenar» activo. Sin nada que pulsar
## (clickBlocker visible), no enfocan nada.
func get_default_focus() -> Control:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null and blocker.visible:
		return null
	for button_name: String in TRAIN_BUTTONS:
		var button := get_button(button_name)
		if button.is_enabled() and button.is_visible_in_tree():
			return button.hit_area
	return super()


## Alien elegido (para las pruebas).
func get_selected_alien() -> StringName:
	return _alien_selected


## Alien del hueco de un clip alienN.
func _alien_of(option: FlashClip) -> StringName:
	var slot := String(option.name).trim_prefix("alien").to_int()
	return _aliens[slot - 1] if slot >= 1 and slot <= _aliens.size() else &""
