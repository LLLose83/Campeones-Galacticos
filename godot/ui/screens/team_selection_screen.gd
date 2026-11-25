class_name TeamSelectionScreen
extends ScreenWidget
## Selección de equipo: porta ui.UITeamSelection del original (hito 6, parte 3; D-051).
##
## Arriba, los 26 huecos de aliens en el orden de los menús (AlienMenuOption): los tuyos se pueden
## elegir. Abajo, los huecos del equipo (hasta 4; los que no caben en esta pelea salen apagados) y
## la ficha del alien que miras, animado y con el logo de tu reloj. Al pulsar un alien entra en el
## hueco marcado; la cruz de un hueco lo quita y los de detrás se adelantan. «Participar» se activa
## con el mínimo de aliens y avisa a [GameFlow] («TeamForQuickBattleSelected» o
## «TeamForTournamentSelected») con el equipo en [member GameFlow.aliens_chosen].
##
## Equipo: en pelea rápida, de 1 a 4 (1 en el tutorial); en un torneo, su mínimo y su máximo, y si
## pide un alien, ese va fijo en el primer hueco.
##
## Diferencias con el original, a propósito:
## - Los huecos de más (más allá del máximo de la pelea) no responden. En el original seguían
##   respondiendo si antes se había abierto la pantalla con más huecos, y se podía armar un equipo
##   más grande que el máximo del torneo.
## - Las caras y el retrato animado son piezas de arte de sus datos (D-047).
## - Teclado y mando: empiezan en el primer alien que se puede elegir.

const TOTAL_ALIENS: int = 26
## Huecos del equipo en la pantalla.
const TEAM_SLOTS: int = 4
const PLAY_BUTTON: String = "play_btn"
const CLOSE_BUTTON: String = "close_btn"
const CLICK_BLOCKER: StringName = &"clickBlocker"
const ALIEN_OPTIONS: String = "alienOptionsMc"
const TEAM: String = "aliensSelectedMc"
const SELECTED_INFO: String = "alienSelectedInfo"
const ALIEN_LEVEL: String = SELECTED_INFO + "/alienLevel"
const ALIEN_STATS: String = SELECTED_INFO + "/alienStats"
const ALIEN_PICTURE: String = SELECTED_INFO + "/alienPicture"
const HIT_AREA: StringName = &"hitArea_mc"
const LABEL_SELECTED: StringName = &"AlienSelected"
const LABEL_NOT_SELECTED: StringName = &"AlienNotSelected"
## Alpha de los huecos que no caben en esta pelea.
const UNUSED_SLOT_ALPHA: float = 0.6
## Stats de la ficha: nombre en la vista → stat de la lógica.
const STATS: Dictionary[StringName, AlienStats.Trainable] = {
	&"str": AlienStats.Trainable.STRENGTH,
	&"def": AlienStats.Trainable.DEFENSE,
	&"agl": AlienStats.Trainable.AGILITY,
}

## Tipo de pelea para la que se arma el equipo (gameType).
var game_type: BattleGame.Type = BattleGame.Type.QUICK_BATTLE
## Alien que el torneo pone fijo en el primer hueco (alienPreChosen; vacío si ninguno).
var alien_pre_chosen: StringName = &""
## Torneo elegido, para sus límites de equipo.
var tournament: TournamentData = null

## Alien de cada hueco de la lista, desde el primero (vacío si el hueco no tiene alien).
var _aliens: Array[StringName] = []
## Alien de cada hueco del equipo (vacío si no tiene).
var _aliens_chosen: Array[StringName] = []
var _aliens_chosen_count: int = 0
## Hueco del equipo marcado, desde 1 (_selectionTarget).
var _selection_target: int = 1
var _min_aliens: int = 1
var _max_aliens: int = QuickBattle.MAX_TEAM_SIZE
## Zona activa de cada hueco de la lista → su clip (alienN).
var _option_areas: Dictionary[FlashButton, FlashClip] = {}
## Zona activa de cada hueco del equipo → su número (desde 1), y lo mismo para sus cruces.
var _slot_areas: Dictionary[FlashButton, int] = {}
var _cross_areas: Dictionary[FlashButton, int] = {}


func _construct() -> void:
	_load_aliens_list()
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"
	var options := get_clip(ALIEN_OPTIONS)
	for slot: int in range(1, TOTAL_ALIENS + 1):
		var option := options.get_clip(StringName("alien%d" % slot)) if options != null else null
		var area := option.get_child_by_name(HIT_AREA) if option != null else null
		if area != null:
			_option_areas[FlashButton.attach(area)] = option
	for slot: int in range(1, TEAM_SLOTS + 1):
		var team_slot := _team_slot(slot)
		if team_slot == null:
			continue
		var area := team_slot.get_child_by_name(HIT_AREA)
		if area != null:
			_slot_areas[FlashButton.attach(area)] = slot
		var cross := team_slot.get_clip(&"cross_mc")
		var cross_area := cross.get_child_by_name(HIT_AREA) if cross != null else null
		if cross_area != null:
			_cross_areas[FlashButton.attach(cross_area)] = slot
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


## Prepara la pantalla para una pelea rápida.
func set_up_quick_battle() -> void:
	game_type = BattleGame.Type.QUICK_BATTLE
	alien_pre_chosen = &""
	tournament = null


## Prepara la pantalla para el torneo [param tournament_data] (UITournamentSelection.OnFadeOutOver).
func set_up_tournament(tournament_data: TournamentData) -> void:
	game_type = BattleGame.Type.TOURNAMENT
	tournament = tournament_data
	alien_pre_chosen = tournament_data.required_alien.id if tournament_data != null and tournament_data.required_alien != null else &""


func on_fade_in_over() -> void:
	super()
	_flow.on_game_event(&"TeamSelectionFadeInOver")
	_add_listeners_to_buttons()


func _add_listeners_to_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = false
	add_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_play_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _remove_listeners_from_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = true
	remove_listener(get_button(PLAY_BUTTON).hit_area.pressed, _on_play_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _on_close_button_click() -> void:
	_factory.map.pop_up_close()
	fade_out()


## «Participar»: guarda el equipo y avisa del tipo de pelea (OnPlayButtonClick).
func _on_play_button_click() -> void:
	var team: Array[StringName] = []
	for alien_id: StringName in _aliens_chosen:
		if not alien_id.is_empty():
			team.append(alien_id)
	_flow.aliens_chosen = team
	if game_type == BattleGame.Type.QUICK_BATTLE:
		_flow.on_game_event(&"TeamForQuickBattleSelected")
	else:
		_flow.on_game_event(&"TeamForTournamentSelected")


func show_faded_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	super()


func fade_in() -> void:
	AudioManager.play_sfx(&"MapOpenFightSnd")
	if game_type == BattleGame.Type.QUICK_BATTLE:
		_factory.map.pop_up_open()
	_set_up_screen()
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


func _set_up_screen() -> void:
	view.get_child_by_name(CLOSE_BUTTON).visible = not _flow.tutorial.is_active()
	_set_up_team_limits()
	_selection_target = 1
	_aliens_chosen_count = 0
	_aliens_chosen.clear()
	_aliens_chosen.resize(TEAM_SLOTS)
	_aliens_chosen.fill(&"")
	get_clip(SELECTED_INFO).visible = false
	_set_up_options()
	_reset_team()
	var profile := GameState.profile
	if profile != null and profile.aliens.size() == 1:
		_aliens_chosen[0] = profile.aliens[0].alien_id
		_aliens_chosen_count = 1
		_show_alien_info(_aliens_chosen[0])
		_update_team()
	elif not alien_pre_chosen.is_empty():
		_aliens_chosen[0] = alien_pre_chosen
		_aliens_chosen_count = 1
		_selection_target = mini(_aliens_chosen_count + 1, _max_aliens)
		_show_alien_info(_aliens_chosen[0])
		_update_team()
	else:
		_update_team()
		_mark_first_available_alien()


## Mínimo y máximo del equipo (SetUpTeamLimits).
func _set_up_team_limits() -> void:
	if game_type == BattleGame.Type.QUICK_BATTLE:
		_min_aliens = 1
		_max_aliens = 1 if _flow.tutorial.is_active() else QuickBattle.MAX_TEAM_SIZE
	elif tournament != null:
		_min_aliens = tournament.min_team_size
		_max_aliens = mini(tournament.max_team_size, TEAM_SLOTS)


## Huecos del equipo vacíos; los que no caben en esta pelea, apagados (ResetTeam).
func _reset_team() -> void:
	for slot: int in range(1, TEAM_SLOTS + 1):
		var team_slot := _team_slot(slot)
		if team_slot == null:
			continue
		team_slot.goto_and_stop(LABEL_NOT_SELECTED)
		team_slot.visible = true
		team_slot.flash_set_alpha(1.0 if slot <= _max_aliens else UNUSED_SLOT_ALPHA)
		_set_child_text(team_slot.get_clip(&"optionNumber1"), &"optionNumber", str(slot))
		_set_child_text(team_slot.get_clip(&"optionNumber2"), &"optionNumber", str(slot))
		team_slot.get_child_by_name(&"selector_mc").visible = false
		var usable := slot <= _max_aliens
		for area: FlashButton in _slot_areas:
			if _slot_areas[area] == slot:
				set_area_active(area, usable)
				if usable:
					add_listener(area.pressed, _on_team_alien_selected.bind(slot))
					add_listener(area.hovered, _on_team_alien_roll_over.bind(slot))
				else:
					remove_listener(area.pressed, _on_team_alien_selected.bind(slot))
					remove_listener(area.hovered, _on_team_alien_roll_over.bind(slot))
		for area: FlashButton in _cross_areas:
			if _cross_areas[area] == slot:
				if usable:
					add_listener(area.hovered, _on_team_alien_cross_roll_over.bind(slot))
					add_listener(area.unhovered, _on_team_alien_cross_roll_out.bind(slot))
					add_listener(area.pressed, _on_team_alien_cross_click.bind(slot))
				else:
					remove_listener(area.hovered, _on_team_alien_cross_roll_over.bind(slot))
					remove_listener(area.unhovered, _on_team_alien_cross_roll_out.bind(slot))
					remove_listener(area.pressed, _on_team_alien_cross_click.bind(slot))


func _on_team_alien_cross_roll_over(slot: int) -> void:
	_team_slot(slot).get_clip(&"cross_mc").goto_and_play(&"over")


func _on_team_alien_cross_roll_out(slot: int) -> void:
	_team_slot(slot).get_clip(&"cross_mc").goto_and_play(&"out")


## La cruz de un hueco: lo vacía y adelanta los de detrás (OnTeamAlienCrossClick).
func _on_team_alien_cross_click(slot: int) -> void:
	var index := slot - 1
	_aliens_chosen[index] = &""
	for position: int in range(index, _aliens_chosen.size() - 1):
		var next := _aliens_chosen[position + 1]
		_aliens_chosen[position + 1] = _aliens_chosen[position]
		_aliens_chosen[position] = next
	_aliens_chosen_count -= 1
	_selection_target = mini(_aliens_chosen_count + 1, _max_aliens)
	_update_team()
	AudioManager.play_sfx(&"TeamSelectionDeleteSnd")


## Huecos de la lista: los aliens que tienes se pueden elegir; los demás, bloqueados
## (SetUpOptions).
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
			FlashArt.set_piece(option.get_child_by_name(&"picture"), alien.get_art(ArtRoles.TEAM_OPTION_FACE) if alien != null else "")
		else:
			option.goto_and_stop(&"locked")
			area.get_parent().visible = false
			set_area_active(area, false)


## Un hueco del equipo: si tiene alien, lo marca para cambiarlo y muestra su ficha; si es el
## siguiente libre, lo marca (onTeamAlienSelected). El primero no se toca si el torneo lo fija.
func _on_team_alien_selected(slot: int) -> void:
	if game_type == BattleGame.Type.TOURNAMENT and not alien_pre_chosen.is_empty() and slot == 1:
		return
	if not _aliens_chosen[slot - 1].is_empty():
		_selection_target = slot
		_show_alien_info(_aliens_chosen[slot - 1])
		_show_selector_on_team()
	elif slot == _aliens_chosen_count + 1:
		_selection_target = slot
		_show_selector_on_team()


func _show_selector_on_team() -> void:
	for slot: int in range(1, TEAM_SLOTS + 1):
		var team_slot := _team_slot(slot)
		if team_slot != null:
			team_slot.get_child_by_name(&"selector_mc").visible = slot == _selection_target


## Huecos del equipo con sus aliens, cruces, selectores y «Participar» (UpdateTeam).
func _update_team() -> void:
	var profile := GameState.profile
	for slot: int in range(1, TEAM_SLOTS + 1):
		var team_slot := _team_slot(slot)
		if team_slot == null:
			continue
		var cross := team_slot.get_clip(&"cross_mc")
		var alien_id := _aliens_chosen[slot - 1]
		var slot_area := _area_of(_slot_areas, slot)
		var cross_area := _area_of(_cross_areas, slot)
		if not alien_id.is_empty():
			var alien := AlienRegistry.get_alien(alien_id)
			team_slot.goto_and_stop(LABEL_SELECTED)
			_set_child_text(team_slot.get_clip(&"alienNameMc"), &"alienNameTxt", tr(alien.name_key).to_upper() if alien != null else String(alien_id))
			FlashArt.set_piece(team_slot.get_child_by_name(&"alienPicture"), alien.get_art(ArtRoles.TEAM_SLOT_FACE) if alien != null else "")
			var cross_visible := true
			var button_mode := true
			if slot == 1:
				if not alien_pre_chosen.is_empty():
					cross_visible = false
					button_mode = false
				else:
					cross_visible = not _aliens_chosen[1].is_empty()
			cross.visible = cross_visible
			_set_button_mode(slot_area, button_mode)
			set_area_active(cross_area, cross_visible and slot <= _max_aliens)
		else:
			team_slot.goto_and_stop(LABEL_NOT_SELECTED)
			cross.visible = false
			set_area_active(cross_area, false)
			_set_button_mode(slot_area, _selection_target == slot)
	_show_aliens_selectors()
	_show_selector_on_team()
	var play_button := get_button(PLAY_BUTTON)
	if _aliens_chosen_count >= _min_aliens and profile != null:
		play_button.enable()
	else:
		play_button.disable()


## Elige tu primer alien, en el orden de los huecos, y muestra su ficha (MarkFirstAvailableAlien).
func _mark_first_available_alien() -> void:
	var profile := GameState.profile
	if profile == null:
		return
	for alien_id: StringName in _aliens:
		if not alien_id.is_empty() and profile.has_alien(alien_id):
			_show_alien_info(alien_id)
			return


## Un alien de la lista: entra en el hueco marcado si no está ya en el equipo (OnAlienChosen).
func _on_alien_chosen(area: FlashButton) -> void:
	var alien_id := _alien_of(_option_areas[area])
	if _aliens_chosen.has(alien_id):
		return
	AudioManager.play_sfx(&"AlienSelected")
	if _aliens_chosen[_selection_target - 1].is_empty():
		_aliens_chosen[_selection_target - 1] = alien_id
		_aliens_chosen_count += 1
		_selection_target = mini(mini(_aliens_chosen_count + 1, TEAM_SLOTS), _max_aliens)
	else:
		_aliens_chosen[_selection_target - 1] = alien_id
	_update_team()


func _on_alien_roll_over(area: FlashButton) -> void:
	var option := _option_areas[area]
	AudioManager.stop_sfx(&"AlienRollOver")
	AudioManager.play_sfx(&"AlienRollOver")
	option.goto_and_play(&"over")
	_show_alien_info(_alien_of(option))


func _on_alien_roll_out(area: FlashButton) -> void:
	_option_areas[area].goto_and_play(&"out")
	var chosen := _aliens_chosen[_selection_target - 1]
	if not chosen.is_empty():
		_show_alien_info(chosen)


## El número del hueco del equipo sobre cada alien elegido de la lista (ShowAliensSelectors).
func _show_aliens_selectors() -> void:
	for area: FlashButton in _option_areas:
		var option := _option_areas[area]
		var selector := option.get_clip(&"selector")
		var position := _aliens_chosen.find(_alien_of(option))
		if position >= 0 and not _alien_of(option).is_empty():
			var number := selector.get_clip(&"selectorNumber")
			if number != null:
				number.visible = true
				_set_child_text(number, &"selectorNumber_txt", str(position + 1))
			selector.visible = true
		else:
			selector.visible = false


func _on_team_alien_roll_over(slot: int) -> void:
	if _team_slot(slot).get_current_label() == LABEL_SELECTED:
		_show_alien_info(_aliens_chosen[slot - 1])


## Ficha del alien: nombre, nivel y XP, stats con lo entrenado, y su retrato con tu reloj
## (ShowAlienInfo).
func _show_alien_info(alien_id: StringName) -> void:
	var profile := GameState.profile
	var owned := profile.get_alien(alien_id) if profile != null else null
	var alien := AlienRegistry.get_alien(alien_id)
	if owned == null or alien == null:
		return
	var formulas := AlienRegistry.formulas
	set_text(SELECTED_INFO + "/alienName/alienName", tr(alien.name_key).to_upper())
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
	FlashArt.set_piece(picture, alien.get_art(ArtRoles.TEAM_PICTURE), true)
	get_clip(SELECTED_INFO).visible = true


func _team_slot(slot: int) -> FlashClip:
	var team := get_clip(TEAM)
	return team.get_clip(StringName("alien%d" % slot)) if team != null else null


func _alien_of(option: FlashClip) -> StringName:
	var slot := String(option.name).trim_prefix("alien").to_int()
	return _aliens[slot - 1] if slot >= 1 and slot <= _aliens.size() else &""


static func _area_of(areas: Dictionary[FlashButton, int], slot: int) -> FlashButton:
	for area: FlashButton in areas:
		if areas[area] == slot:
			return area
	return null


## buttonMode de Flash: solo cambia el cursor; la zona sigue respondiendo.
static func _set_button_mode(area: FlashButton, on: bool) -> void:
	if area != null:
		area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW


## Equipo elegido, en orden (para las pruebas).
func get_team() -> Array[StringName]:
	var team: Array[StringName] = []
	for alien_id: StringName in _aliens_chosen:
		if not alien_id.is_empty():
			team.append(alien_id)
	return team


## Hueco del equipo marcado, desde 1 (para las pruebas).
func get_selection_target() -> int:
	return _selection_target


## El teclado y el mando empiezan en el primer alien que se puede elegir.
func get_default_focus() -> Control:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null and blocker.visible:
		return null
	for slot: int in range(1, TOTAL_ALIENS + 1):
		for area: FlashButton in _option_areas:
			var option := _option_areas[area]
			if option.name == StringName("alien%d" % slot) and area.is_visible_in_tree() and not area.disabled:
				return area
	return super()
