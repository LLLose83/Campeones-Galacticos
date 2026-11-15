extends Control
## Lanzador de peleas de depuración (hito 5, D-049).
##
## Uso: abre battle_launcher.tscn y pulsa F6. Eliges el equipo de cada lado (hasta 3 aliens de los
## que tienen arte, con su nivel), el reloj de cada uno, el escenario, la música, si llevas objetos
## de prueba y la semilla. «Empezar pelea» abre la pantalla de combate en el encuadre del juego y
## juegas contra la IA con ratón, teclado o mando. Al terminar puedes repetir la misma pelea
## (misma semilla), jugar otra o volver aquí. «Abandonar», arriba a la izquierda, corta la pelea.
##
## Recuerda la última elección en user://battle_launcher.cfg.

const CONFIG_PATH: String = "user://battle_launcher.cfg"
const STAGE_FRAME_SCENE: String = "res://ui/frame/stage_frame.tscn"
const TEAM_SIZE: int = 3
const DEFAULT_LEVELS: Array[int] = [6, 5, 4]
const RIVAL_LEVEL: int = 5
## Música de cada tipo de pelea (QuickBattle y Tournament).
const MUSIC_OPTIONS: Array[Array] = [
	["Pelea rápida", &"MusicBattle"],
	["Torneo", &"MusicTournament"],
	["Final de torneo", &"MusicTournamentFinal"],
]
## Objetos del jugador con «Objetos de prueba».
const TEST_INVENTORY: Dictionary[StringName, int] = {
	&"Heal_1": 3, &"Recharge_1": 2, &"Courage_1": 2, &"Hardness_1": 1, &"Purify": 1, &"Revive": 1,
	&"Switch": 1, &"SwitchE": 1, &"Invulnerability": 1, &"Doubleaction": 1,
}

var _aliens: Array[AlienData] = []
var _watches: Array[WatchData] = []
var _stages: Array[StageData] = []
## Por jugador: las opciones de alien y los niveles de sus 3 puestos.
var _alien_options: Array[Array] = [[], []]
var _level_boxes: Array[Array] = [[], []]
var _watch_options: Array[OptionButton] = []
var _stage_option: OptionButton
var _music_option: OptionButton
var _items_check: CheckBox
var _seed_box: SpinBox
var _status: Label
var _form: Control
var _rng := RandomNumberGenerator.new()
## Letra más grande para el formulario y los paneles (no para la pantalla de combate).
var _theme: Theme

## Pelea en curso.
var _stage_frame: StageFrame = null
var _overlay: CanvasLayer = null
var _last_seed: int = 0


func _ready() -> void:
	_rng.randomize()
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.available and alien.has_view():
			_aliens.append(alien)
	_aliens.sort_custom(func(a: AlienData, b: AlienData) -> bool: return a.menu_order < b.menu_order)
	_watches = AlienRegistry.get_watches()
	_stages = AlienRegistry.get_stages()
	_build_form()
	_load_config()


#region Formulario

func _build_form() -> void:
	_theme = Theme.new()
	_theme.default_font_size = 26
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.09, 0.11, 0.12)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_form = MarginContainer.new()
	_form.theme = _theme
	_form.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		_form.add_theme_constant_override("margin_" + side, 48)
	add_child(_form)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	_form.add_child(column)
	var title := Label.new()
	title.text = "Lanzador de peleas (hito 5)"
	title.add_theme_font_size_override("font_size", 48)
	column.add_child(title)
	var help := Label.new()
	help.text = "Elige los equipos y juega contra la IA en la pantalla de combate. Los aliens sin arte no salen en la lista."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	var teams := HBoxContainer.new()
	teams.add_theme_constant_override("separation", 80)
	column.add_child(teams)
	for player: int in [1, 2]:
		teams.add_child(_build_team(player))
	var options := GridContainer.new()
	options.columns = 2
	options.add_theme_constant_override("h_separation", 24)
	options.add_theme_constant_override("v_separation", 12)
	column.add_child(options)
	options.add_child(_label("Escenario"))
	_stage_option = OptionButton.new()
	_stage_option.add_item("Al azar")
	for i: int in _stages.size():
		_stage_option.add_item("Escenario %d (%s)" % [i + 1, _stages[i].id])
	options.add_child(_stage_option)
	options.add_child(_label("Música"))
	_music_option = OptionButton.new()
	for entry: Array in MUSIC_OPTIONS:
		_music_option.add_item(entry[0])
	options.add_child(_music_option)
	options.add_child(_label("Objetos"))
	_items_check = CheckBox.new()
	_items_check.text = "Objetos de prueba (curas, recargas, Omnitrix, Prototecnología, Flor de energía…)"
	_items_check.button_pressed = true
	options.add_child(_items_check)
	options.add_child(_label("Semilla"))
	var seed_row := HBoxContainer.new()
	_seed_box = SpinBox.new()
	_seed_box.min_value = 0
	_seed_box.max_value = 999999
	_seed_box.custom_minimum_size.x = 160
	seed_row.add_child(_seed_box)
	seed_row.add_child(_label("0 = al azar. Con la misma semilla y las mismas decisiones, la pelea se repite."))
	options.add_child(seed_row)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	column.add_child(buttons)
	var random_button := Button.new()
	random_button.text = "Equipos al azar"
	random_button.pressed.connect(_randomize_teams)
	buttons.add_child(random_button)
	var start_button := Button.new()
	start_button.text = "Empezar pelea"
	start_button.pressed.connect(_on_start_pressed)
	buttons.add_child(start_button)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	start_button.grab_focus.call_deferred()


func _build_team(player: int) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	var title := _label("Tu equipo" if player == 1 else "Rival (IA)")
	title.add_theme_font_size_override("font_size", 34)
	box.add_child(title)
	for slot: int in TEAM_SIZE:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(_label("%d." % (slot + 1)))
		var option := OptionButton.new()
		option.custom_minimum_size.x = 340
		option.add_item("(vacío)")
		for alien: AlienData in _aliens:
			option.add_item(tr(alien.name_key))
		row.add_child(option)
		row.add_child(_label("Nivel"))
		var level := SpinBox.new()
		level.min_value = 1
		level.max_value = 99
		level.value = DEFAULT_LEVELS[slot] if player == 1 else RIVAL_LEVEL
		row.add_child(level)
		box.add_child(row)
		_alien_options[player - 1].append(option)
		_level_boxes[player - 1].append(level)
	var watch_row := HBoxContainer.new()
	watch_row.add_theme_constant_override("separation", 10)
	watch_row.add_child(_label("Reloj"))
	var watch_option := OptionButton.new()
	for watch: WatchData in _watches:
		watch_option.add_item("%s (%s)" % [tr(watch.name_key), watch.id])
	watch_row.add_child(watch_option)
	box.add_child(watch_row)
	_watch_options.append(watch_option)
	return box


func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


func _randomize_teams() -> void:
	for player: int in [1, 2]:
		var picks: Array[int] = []
		for slot: int in TEAM_SIZE:
			var pick := _rng.randi_range(0, _aliens.size() - 1)
			while picks.has(pick) and picks.size() < _aliens.size():
				pick = _rng.randi_range(0, _aliens.size() - 1)
			picks.append(pick)
			(_alien_options[player - 1][slot] as OptionButton).select(pick + 1)
		_watch_options[player - 1].select(_rng.randi_range(0, _watches.size() - 1))

#endregion


#region Pelea

func _on_start_pressed() -> void:
	_last_seed = int(_seed_box.value) if _seed_box.value > 0 else _rng.randi_range(1, 999999)
	_start_battle()


func _start_battle() -> void:
	var setup := _build_setup(_last_seed)
	if setup == null:
		return
	_save_config()
	_form.visible = false
	_stage_frame = (load(STAGE_FRAME_SCENE) as PackedScene).instantiate() as StageFrame
	_stage_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_stage_frame)
	var screen := _stage_frame.show_screen(load(BattleScreen.SCENE_PATH)) as BattleScreen
	screen.battle_finished.connect(_on_battle_finished)
	_show_overlay(false, null)
	screen.start(setup, MUSIC_OPTIONS[_music_option.selected][1])


## La pelea con lo que dice el formulario, o null si falta algún equipo.
func _build_setup(seed_value: int) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.mode = BattleSetup.Mode.EXHIBITION
	setup.rules = AlienRegistry.rules
	setup.formulas = AlienRegistry.formulas
	setup.rng_seed = seed_value
	for player: int in [1, 2]:
		var team: Array[AlienSpec] = []
		for slot: int in TEAM_SIZE:
			var selected := (_alien_options[player - 1][slot] as OptionButton).selected
			if selected <= 0:
				continue
			var level := int((_level_boxes[player - 1][slot] as SpinBox).value)
			team.append(AlienSpec.create(_aliens[selected - 1], level, player == 2))
		if team.is_empty():
			_status.text = "Falta el equipo %s: elige al menos un alien." % ("tuyo" if player == 1 else "rival")
			return null
		var side := setup.get_side(player)
		side.team = team
		var watch_index := _watch_options[player - 1].selected
		side.watch_id = _watches[watch_index].id if watch_index >= 0 and watch_index < _watches.size() else AlienViewData.DEFAULT_WATCH
	if _items_check.button_pressed:
		var inventory := Inventory.new()
		for item_id: StringName in TEST_INVENTORY:
			if AlienRegistry.get_item(item_id) != null:
				inventory.add(item_id, TEST_INVENTORY[item_id])
		setup.player_1.inventory = inventory
	setup.player_2.emergency_item = AlienRegistry.rules.ai_emergency_item
	if not _stages.is_empty():
		var stage_index := _stage_option.selected - 1
		if stage_index < 0:
			stage_index = posmod(seed_value, _stages.size())
		setup.stage = _stages[stage_index]
	return setup


func _on_battle_finished(result: BattleResult) -> void:
	_show_overlay(true, result)


## Botón de abandonar durante la pelea o, con [param finished], el resultado y qué hacer después.
func _show_overlay(finished: bool, result: BattleResult) -> void:
	if _overlay != null:
		_overlay.queue_free()
	_overlay = CanvasLayer.new()
	_overlay.layer = 10
	add_child(_overlay)
	if not finished:
		var leave := Button.new()
		leave.theme = _theme
		leave.text = "Abandonar"
		leave.focus_mode = Control.FOCUS_NONE
		leave.position = Vector2(12, 12)
		leave.pressed.connect(_back_to_form)
		_overlay.add_child(leave)
		return
	var center := CenterContainer.new()
	center.theme = _theme
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.1, 0.12, 0.96)
	style.border_color = Color(0.35, 0.83, 0.25)
	style.set_border_width_all(3)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(32)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var won := result != null and result.player_1_won()
	var title := _label("¡Ganaste!" if won else "Ganó la IA")
	title.add_theme_font_size_override("font_size", 56)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var details := _label("Turnos: %d · Semilla: %d" % [result.turns if result != null else 0, _last_seed])
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(details)
	var rematch := Button.new()
	rematch.text = "Repetir la pelea (misma semilla)"
	rematch.pressed.connect(_restart.bind(false))
	box.add_child(rematch)
	var another := Button.new()
	another.text = "Otra pelea (semilla nueva)"
	another.pressed.connect(_restart.bind(true))
	box.add_child(another)
	var back := Button.new()
	back.text = "Volver al lanzador"
	back.pressed.connect(_back_to_form)
	box.add_child(back)
	rematch.grab_focus.call_deferred()


func _restart(new_seed: bool) -> void:
	_close_battle()
	if new_seed:
		_last_seed = _rng.randi_range(1, 999999)
	_start_battle()


func _back_to_form() -> void:
	_close_battle()
	_form.visible = true
	_status.text = "Última pelea: semilla %d." % _last_seed


func _close_battle() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	if _stage_frame != null:
		_stage_frame.queue_free()
		_stage_frame = null
	AudioManager.stop_music()
	AudioManager.stop_all_sfx()

#endregion


#region Configuración

func _save_config() -> void:
	var config := ConfigFile.new()
	for player: int in [1, 2]:
		var section := "player_%d" % player
		for slot: int in TEAM_SIZE:
			var selected := (_alien_options[player - 1][slot] as OptionButton).selected
			config.set_value(section, "alien_%d" % slot, String(_aliens[selected - 1].id) if selected > 0 else "")
			config.set_value(section, "level_%d" % slot, int((_level_boxes[player - 1][slot] as SpinBox).value))
		var watch_index := _watch_options[player - 1].selected
		config.set_value(section, "watch", String(_watches[watch_index].id) if watch_index >= 0 else "")
	config.set_value("battle", "stage", _stage_option.selected)
	config.set_value("battle", "music", _music_option.selected)
	config.set_value("battle", "items", _items_check.button_pressed)
	config.set_value("battle", "seed", int(_seed_box.value))
	config.save(CONFIG_PATH)


func _load_config() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		_randomize_teams()
		return
	for player: int in [1, 2]:
		var section := "player_%d" % player
		for slot: int in TEAM_SIZE:
			var alien_id := StringName(str(config.get_value(section, "alien_%d" % slot, "")))
			var option := _alien_options[player - 1][slot] as OptionButton
			option.select(0)
			for i: int in _aliens.size():
				if _aliens[i].id == alien_id:
					option.select(i + 1)
			(_level_boxes[player - 1][slot] as SpinBox).value = int(config.get_value(section, "level_%d" % slot, DEFAULT_LEVELS[slot] if player == 1 else RIVAL_LEVEL))
		var watch_id := StringName(str(config.get_value(section, "watch", "")))
		for i: int in _watches.size():
			if _watches[i].id == watch_id:
				_watch_options[player - 1].select(i)
	_stage_option.select(clampi(int(config.get_value("battle", "stage", 0)), 0, _stage_option.item_count - 1))
	_music_option.select(clampi(int(config.get_value("battle", "music", 0)), 0, _music_option.item_count - 1))
	_items_check.button_pressed = bool(config.get_value("battle", "items", true))
	_seed_box.value = int(config.get_value("battle", "seed", 0))

#endregion
