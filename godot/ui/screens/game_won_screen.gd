class_name GameWonScreen
extends ScreenWidget
## Pantalla de victoria: porta ui.UIGameWon del original (hito 6, parte 3; D-051).
##
## Se abre al ganar una pelea («BattleWon»), con la pelea detrás desenfocada. Cuando ya se ve, la
## ficha de cada alien del equipo muestra la XP que ganó y, si subió de nivel, el aviso de mejora:
## sus barras se llenan, vuelven a empezar y suben hasta los valores nuevos. «Continuar» sigue
## ([method GameFlow.check_next_battle]): al mapa tras una pelea rápida, al cuadro tras una de
## torneo.
##
## Las recompensas ya las aplicó [GameFlow] al ganar (D-052): la XP del jugador y el oro quedan
## pendientes para el mapa y la XP de aliens se repartió entre el equipo
## ([member BattleGame.last_gains]). Esta pantalla solo lo muestra.
##
## Diferencias con el original, a propósito:
## - El retrato de cada alien es una pieza de arte de sus datos (D-047).
## - Las fichas se preparan con lo que ganó cada alien en la lógica, no con una copia de sus datos
##   de antes y después.

const CONTINUE_BUTTON: String = "continueBtn"
const ALIENS: String = "aliensInfos"
## Fichas de aliens de la pantalla.
const PANELS: int = 4
## Duración de las barras de esta pantalla (TweenLite de 1 s).
const SECONDS: float = 1.0
## Fotograma hasta el que se llenan las barras al subir de nivel.
const FULL_FRAME: int = 100
## Stats de las fichas: nombre en la vista → stat de la lógica.
const STATS: Dictionary[StringName, AlienStats.Trainable] = {
	&"str": AlienStats.Trainable.STRENGTH,
	&"def": AlienStats.Trainable.DEFENSE,
	&"agl": AlienStats.Trainable.AGILITY,
}

## Barras que faltan por llenarse antes de la segunda animación (_activeAnimations).
var _active_animations: int = 0
## Lo que ganó cada alien del equipo, en orden.
var _gains: Array[Rewards.AlienXpGain] = []


func on_fade_in_over() -> void:
	super()
	_animate_changes()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	var button := get_button(CONTINUE_BUTTON)
	add_listener(button.hit_area.pressed, _on_play_button_click)
	button.enable()


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(CONTINUE_BUTTON).hit_area.pressed, _on_play_button_click)


func _on_play_button_click() -> void:
	_remove_listeners_from_buttons()
	_flow.check_next_battle()


## Las fichas con los valores de antes de la pelea (SetUpScreen).
func set_up_screen() -> void:
	var game := _flow.battle_game
	_gains.clear()
	if game != null:
		_gains.assign(game.last_gains)
	for index: int in PANELS:
		var panel := _panel(index)
		if panel == null:
			continue
		if index >= _gains.size():
			panel.goto_and_stop(&"off")
			continue
		var gain := _gains[index]
		var alien := AlienRegistry.get_alien(gain.alien_id)
		panel.goto_and_stop(&"on")
		for code: StringName in [&"xp", &"str", &"def", &"agl"]:
			panel.get_child_by_name(StringName("delta_%s" % code)).visible = false
		FlashArt.set_piece(panel.get_child_by_name(&"alienPicture"), alien.get_art(ArtRoles.GAME_WON_PICTURE) if alien != null else "")
		_set_child_text(panel.get_clip(&"levelInfo"), &"levelNumber", str(gain.level_before))
		_set_child_text(panel.get_clip(&"alienName"), &"alienName", tr(alien.name_key).to_upper() if alien != null else String(gain.alien_id))
		_show_stats(panel, gain.alien_id, gain.level_before, false)
		_show_xp(panel, gain.level_before, gain.xp_before, true, false)
	AudioManager.play_sfx(&"MapOpenTournamentSnd")


## Lo que ganó cada alien (AnimateChanges): la XP y, si subió de nivel, el aviso y las barras
## llenándose.
func _animate_changes() -> void:
	_active_animations = PANELS * 4
	for index: int in PANELS:
		var panel := _panel(index)
		if panel == null or index >= _gains.size():
			_active_animations -= 4
			continue
		var gain := _gains[index]
		if gain.level_after != gain.level_before:
			panel.get_clip(&"levelUpFx").goto_and_play(&"animation")
			var before := _stat_totals(gain.alien_id, gain.level_before)
			var after := _stat_totals(gain.alien_id, gain.level_after)
			for code: StringName in STATS:
				var delta := panel.get_clip(StringName("delta_%s" % code))
				delta.visible = true
				_set_delta_text(delta, after[code] - before[code])
				delta.goto_and_play(2)
			_set_child_text(panel.get_clip(&"levelInfo"), &"levelNumber", str(gain.level_after))
			for bar_name: StringName in [&"strBar", &"defBar", &"aglBar", &"lvl_bar"]:
				tween_frame(panel.get_clip(bar_name), SECONDS, FULL_FRAME, _on_bar_to_100)
			_show_stats(panel, gain.alien_id, gain.level_after, false, false)
			var delta_xp := panel.get_clip(&"delta_xp")
			delta_xp.visible = true
			_set_delta_text(delta_xp, gain.xp_after - gain.xp_before)
			delta_xp.goto_and_play(2)
			_show_xp(panel, gain.level_after, gain.xp_after, false, false)
		else:
			_active_animations -= 4
			if gain.xp_after != gain.xp_before:
				var delta_xp := panel.get_clip(&"delta_xp")
				delta_xp.visible = true
				_set_delta_text(delta_xp, gain.xp_after - gain.xp_before)
				delta_xp.goto_and_play(2)
				_show_xp(panel, gain.level_after, gain.xp_after, true, true)


func _on_bar_to_100() -> void:
	_active_animations -= 1
	if _active_animations == 0:
		_re_animate_changes()


## Tras llenarse, las barras de los que subieron de nivel vuelven a empezar y suben hasta sus
## valores nuevos (ReAnimateChanges).
func _re_animate_changes() -> void:
	for index: int in mini(PANELS, _gains.size()):
		var gain := _gains[index]
		if gain.level_after == gain.level_before:
			continue
		var panel := _panel(index)
		for fx: StringName in [&"xpFxMc", &"strFxMc", &"defFxMc", &"aglFxMc"]:
			panel.get_clip(fx).goto_and_play(&"good")
		for bar_name: StringName in [&"strBar", &"defBar", &"aglBar", &"lvl_bar"]:
			panel.get_clip(bar_name).goto_and_stop(1)
		_show_stats(panel, gain.alien_id, gain.level_after, true, true)
		_show_xp(panel, gain.level_after, gain.xp_after, true, true)


## Stats de un alien del jugador al nivel [param level]: texto y, con [param with_bars], barras.
func _show_stats(panel: FlashClip, alien_id: StringName, level: int, animate: bool, with_bars: bool = true) -> void:
	var owned := GameState.profile.get_alien(alien_id) if GameState.profile != null else null
	var alien := AlienRegistry.get_alien(alien_id)
	if owned == null or alien == null:
		return
	var stats := AlienRegistry.formulas.alien_stats(alien, level, false)
	for code: StringName in STATS:
		var stat := STATS[code]
		update_stat_bar(stats.get_base(stat) + stats.get_max_trained(stat), stats.get_base(stat) + owned.get_trained(stat),
			panel.get_clip(StringName("%s_value" % code)), panel.get_clip(StringName("%sBar" % code)) if with_bars else null,
			animate, Callable(), SECONDS)


func _show_xp(panel: FlashClip, level: int, xp: int, with_bar: bool, animate: bool) -> void:
	var formulas := AlienRegistry.formulas
	update_xp_bar(formulas.alien_level_xp(level - 1), formulas.alien_level_xp(level), xp,
		panel.get_clip(&"lvl_value"), panel.get_clip(&"lvl_bar") if with_bar else null, animate, Callable(), SECONDS)


## Valor total de cada stat (base + entrenado) de un alien del jugador al nivel [param level].
func _stat_totals(alien_id: StringName, level: int) -> Dictionary[StringName, int]:
	var totals: Dictionary[StringName, int] = {}
	var owned := GameState.profile.get_alien(alien_id) if GameState.profile != null else null
	var alien := AlienRegistry.get_alien(alien_id)
	for code: StringName in STATS:
		totals[code] = 0
	if owned == null or alien == null:
		return totals
	var stats := AlienRegistry.formulas.alien_stats(alien, level, false)
	for code: StringName in STATS:
		totals[code] = stats.get_base(STATS[code]) + owned.get_trained(STATS[code])
	return totals


static func _set_delta_text(delta: FlashClip, value: int) -> void:
	var text := delta.get_node_by_names("container/value") as FlashText
	if text != null:
		text.text = "+%d" % value


func _panel(index: int) -> FlashClip:
	var aliens := get_clip(ALIENS)
	return aliens.get_clip(StringName("alien%dinfo" % (index + 1))) if aliens != null else null


func fade_in() -> void:
	_blur_back(0.2)
	set_up_screen()
	super()


func show_faded_in() -> void:
	_blur_back(0.0)
	set_up_screen()
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


## El teclado y el mando empiezan en «Continuar».
func get_default_focus() -> Control:
	var button := get_button(CONTINUE_BUTTON)
	if button != null and button.is_visible_in_tree() and button.is_enabled():
		return button.hit_area
	return super()
