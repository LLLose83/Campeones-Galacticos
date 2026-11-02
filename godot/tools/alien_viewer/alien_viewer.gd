extends Control
## Visor de animaciones de los aliens (hito 4).
##
## Uso: abre alien_viewer.tscn y pulsa F6. Elige alien, animación y reloj a la izquierda. El
## escenario muestra el alien en su posición de combate (la del jugador, o la del rival si se
## marca «Lado del rival») y una marca en la posición del otro alien, para ver hasta dónde llegan
## los ataques. Teclas: Espacio = pausa, ← → = fotograma anterior o siguiente, ↑ ↓ = animación.

## Nombre en pantalla de cada etiqueta del original (DISEÑO §14.2).
const LABEL_NAMES: Dictionary[StringName, String] = {
	&"enter": "Entrada",
	&"out": "Salida",
	&"idle": "Reposo",
	&"idlePoison": "Reposo afectado",
	&"attack1": "Ataque 1",
	&"attack2": "Ataque 2",
	&"attack3": "Ataque 3",
	&"attack4": "Ataque 4",
	&"hitted": "Golpe",
	&"killed": "Derrota",
	&"miss": "Esquivar",
	&"defenseIdle": "Guardia",
	&"defend": "Bloqueo",
	&"poisonHitted": "Golpe por efecto",
}
## Escenario de combate (D-028) y posiciones de los aliens: las del original × 2 (DISEÑO §6.4).
const STAGE_SIZE: Vector2 = Vector2(1700.0, 1100.0)
const PLAYER_POSITION: Vector2 = Vector2(480.0, 786.0)
const RIVAL_POSITION: Vector2 = Vector2(1220.0, 786.0)
const BACKGROUNDS: Array[Color] = [Color(0.36, 0.52, 0.36), Color(0.12, 0.12, 0.14), Color(0.85, 0.85, 0.85)]
const PANEL_WIDTH: float = 430.0

var _aliens: Array[AlienData] = []
var _alien_list: ItemList
var _animation_list: ItemList
var _watch_button: OptionButton
var _rival_check: CheckBox
var _speed_slider: HSlider
var _info: Label
var _events: Label
var _stage: Control
var _stage_root: Node2D
var _alien_view: AlienView
var _background_index: int = 0
var _paused: bool = false


func _ready() -> void:
	_build_interface()
	for alien: AlienData in AlienRegistry.get_aliens():
		_aliens.append(alien)
		_alien_list.add_item("%s%s" % [tr(alien.name_key), "" if alien.has_view() else "  (sin arte)"])
	for label: StringName in AlienView.LABELS:
		_animation_list.add_item(LABEL_NAMES.get(label, str(label)))
	for watch: int in range(1, 9):
		_watch_button.add_item("Reloj %d" % watch)
	_alien_list.select(0)
	_animation_list.select(AlienView.LABELS.find(&"idle"))
	_load_alien(0)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed:
		return
	match key.keycode:
		KEY_SPACE:
			_toggle_pause()
		KEY_LEFT:
			_step(-1)
		KEY_RIGHT:
			_step(1)
		KEY_UP:
			_select_animation(-1)
		KEY_DOWN:
			_select_animation(1)
		_:
			return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	_update_info()


#region Interfaz

func _build_interface() -> void:
	var area := get_viewport_rect().size
	var panel := VBoxContainer.new()
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(PANEL_WIDTH, area.y - 32.0)
	panel.add_theme_constant_override("separation", 10)
	add_child(panel)
	panel.add_child(_title("Alien"))
	_alien_list = ItemList.new()
	_alien_list.custom_minimum_size = Vector2(PANEL_WIDTH, 300.0)
	_alien_list.item_selected.connect(_load_alien)
	panel.add_child(_alien_list)
	panel.add_child(_title("Animación"))
	_animation_list = ItemList.new()
	_animation_list.custom_minimum_size = Vector2(PANEL_WIDTH, 330.0)
	_animation_list.item_selected.connect(func(_index: int) -> void: _play_selected())
	panel.add_child(_animation_list)
	_watch_button = OptionButton.new()
	_watch_button.item_selected.connect(func(index: int) -> void: _alien_view.set_watch(StringName("Watch%d" % (index + 1))))
	panel.add_child(_watch_button)
	_rival_check = CheckBox.new()
	_rival_check.text = "Lado del rival"
	_rival_check.toggled.connect(func(_on: bool) -> void: _place_alien())
	panel.add_child(_rival_check)
	var speed_row := HBoxContainer.new()
	speed_row.add_child(_title("Velocidad"))
	_speed_slider = HSlider.new()
	_speed_slider.min_value = 0.1
	_speed_slider.max_value = 2.0
	_speed_slider.step = 0.1
	_speed_slider.value = 1.0
	_speed_slider.custom_minimum_size = Vector2(240.0, 0.0)
	_speed_slider.value_changed.connect(func(value: float) -> void: _alien_view.set_speed(value))
	speed_row.add_child(_speed_slider)
	panel.add_child(speed_row)
	var buttons := HBoxContainer.new()
	buttons.add_child(_button("◀", func() -> void: _step(-1)))
	buttons.add_child(_button("Pausa", _toggle_pause))
	buttons.add_child(_button("▶", func() -> void: _step(1)))
	buttons.add_child(_button("Fondo", _next_background))
	panel.add_child(buttons)
	_info = Label.new()
	panel.add_child(_info)
	_events = Label.new()
	_events.autowrap_mode = TextServer.AUTOWRAP_WORD
	_events.custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	panel.add_child(_events)
	# Escenario, escalado para caber a la derecha del panel.
	_stage = Control.new()
	_stage.position = Vector2(PANEL_WIDTH + 40.0, 16.0)
	_stage.size = Vector2(area.x - PANEL_WIDTH - 56.0, area.y - 32.0)
	_stage.clip_contents = true
	_stage.draw.connect(_draw_stage)
	add_child(_stage)
	_stage_root = Node2D.new()
	var stage_scale := minf(_stage.size.x / STAGE_SIZE.x, _stage.size.y / STAGE_SIZE.y)
	_stage_root.scale = Vector2(stage_scale, stage_scale)
	_stage.add_child(_stage_root)
	_alien_view = (load("res://entities/alien_view/alien_view.tscn") as PackedScene).instantiate() as AlienView
	_alien_view.impact.connect(_on_impact)
	_alien_view.finished.connect(_on_finished)
	_stage_root.add_child(_alien_view)


func _title(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(96.0, 48.0)
	button.pressed.connect(action)
	return button


func _draw_stage() -> void:
	var stage_scale := _stage_root.scale.x
	var area := Rect2(Vector2.ZERO, STAGE_SIZE * stage_scale)
	_stage.draw_rect(area, BACKGROUNDS[_background_index])
	_stage.draw_rect(area, Color(1.0, 1.0, 1.0, 0.4), false, 2.0)
	var other := (PLAYER_POSITION if _rival_check.button_pressed else RIVAL_POSITION) * stage_scale
	_stage.draw_line(other + Vector2(-20.0, 0.0), other + Vector2(20.0, 0.0), Color.RED, 2.0)
	_stage.draw_line(other + Vector2(0.0, -20.0), other + Vector2(0.0, 20.0), Color.RED, 2.0)

#endregion

#region Acciones

func _load_alien(index: int) -> void:
	var alien := _aliens[index]
	var view := alien.load_view()
	var watch := StringName("Watch%d" % (_watch_button.selected + 1)) if _watch_button.selected >= 0 else AlienViewData.DEFAULT_WATCH
	_alien_view.setup(view, watch, tr(alien.name_key))
	_place_alien()
	_play_selected()


func _place_alien() -> void:
	var rival := _rival_check.button_pressed
	_alien_view.position = RIVAL_POSITION if rival else PLAYER_POSITION
	_alien_view.flipped = rival
	_stage.queue_redraw()


func _play_selected() -> void:
	var selected := _animation_list.get_selected_items()
	if selected.is_empty():
		return
	_events.text = ""
	_alien_view.play_label(AlienView.LABELS[selected[0]])
	_alien_view.set_speed(_speed_slider.value)
	if _paused:
		_alien_view.set_paused(true)


func _select_animation(direction: int) -> void:
	var selected := _animation_list.get_selected_items()
	var index := wrapi((selected[0] if not selected.is_empty() else 0) + direction, 0, AlienView.LABELS.size())
	_animation_list.select(index)
	_animation_list.ensure_current_is_visible()
	_play_selected()


func _toggle_pause() -> void:
	_paused = not _paused
	_alien_view.set_paused(_paused)


func _step(direction: int) -> void:
	_paused = true
	_alien_view.set_paused(true)
	var count := maxi(_alien_view.get_frame_count(), 1)
	_alien_view.seek(wrapi(_alien_view.get_frame() - 1 + direction, 0, count) + 1)


func _next_background() -> void:
	_background_index = (_background_index + 1) % BACKGROUNDS.size()
	_stage.queue_redraw()


func _update_info() -> void:
	var label := _alien_view.get_label()
	var lines: PackedStringArray = ["Fotograma %d de %d" % [_alien_view.get_frame(), _alien_view.get_frame_count()]]
	var data := _alien_view.get_animation_data(label)
	if data != null:
		if data.name != label:
			lines.append("Usa la animación de %s" % LABEL_NAMES.get(data.name, str(data.name)))
		if not data.impact_frames.is_empty():
			var frames: PackedStringArray = []
			for frame: int in data.impact_frames:
				frames.append(str(frame))
			lines.append("Impacto en: %s" % ", ".join(frames))
		lines.append("Se repite" if data.loops else "Fin (%s) en el fotograma %d" % [data.end_event, data.end_frame])
	elif not _alien_view.has_view():
		lines.append("Sin arte: marcador provisional")
	_info.text = "\n".join(lines)


func _on_impact(_label: StringName, frame: int) -> void:
	_events.text += "¡Impacto! (fotograma %d)\n" % frame


func _on_finished(_label: StringName, end_event: StringName) -> void:
	_events.text += "Fin: %s\n" % end_event

#endregion
