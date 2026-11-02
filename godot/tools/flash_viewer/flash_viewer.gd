extends Control
## Visor de clips convertidos de Flash (hito 5, D-046).
##
## Uso: abre flash_viewer.tscn y pulsa F6. A la izquierda se elige la escena (los fondos de
## combate y, más adelante, las piezas de la interfaz) y, si el clip tiene etiquetas, se salta a
## una con un clic. El escenario de 1700 × 1100 se ve escalado a la derecha. Abajo aparecen los
## eventos que lanzan los clips (dispatchEvent) y, junto al fotograma, los fotogramas por segundo
## del juego (para ver si los filtros pesan en tu equipo). Teclas: Espacio = pausa, ← → =
## fotograma anterior o siguiente, Inicio = volver a empezar.

## Carpetas donde se buscan escenas convertidas.
const SCENE_DIRS: PackedStringArray = ["res://assets/sprites/stages", "res://assets/sprites/ui"]
const STAGE_SIZE: Vector2 = Vector2(1700.0, 1100.0)
const PANEL_WIDTH: float = 430.0
const BACKGROUNDS: Array[Color] = [Color(0.12, 0.12, 0.14), Color(0.36, 0.52, 0.36), Color(0.85, 0.85, 0.85)]

var _scene_paths: PackedStringArray = []
var _scene_list: ItemList
var _all_check: CheckBox
var _label_list: ItemList
var _labels: Array[StringName] = []
var _pause_button: Button
var _speed_slider: HSlider
var _info: Label
var _events: TextEdit
var _stage: Control
var _stage_root: Node2D
var _clip: FlashClip = null
var _current_path: String = ""
var _paused: bool = false
var _background_index: int = 0
## Reloj común cuando empezó la escena actual.
var _start_tick: int = 0


func _ready() -> void:
	FlashClock.reset(false)
	_build_interface()
	_fill_scene_list()
	if _scene_list.item_count > 0:
		_scene_list.select(0)
		_load_scene(0)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	FlashClock.reset(false)


func _process(_delta: float) -> void:
	_update_info()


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
		KEY_HOME:
			_restart()
		_:
			return
	get_viewport().set_input_as_handled()


#region Interfaz

func _build_interface() -> void:
	var area := get_viewport_rect().size
	var panel := VBoxContainer.new()
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(PANEL_WIDTH, area.y - 32.0)
	panel.add_theme_constant_override("separation", 10)
	add_child(panel)
	panel.add_child(_title("Escena"))
	_scene_list = ItemList.new()
	_scene_list.custom_minimum_size = Vector2(PANEL_WIDTH, 260.0)
	_scene_list.item_selected.connect(_load_scene)
	panel.add_child(_scene_list)
	_all_check = CheckBox.new()
	_all_check.text = "Ver también los subclips"
	_all_check.toggled.connect(func(_on: bool) -> void: _fill_scene_list())
	panel.add_child(_all_check)
	panel.add_child(_title("Etiquetas (clic = ir y reproducir)"))
	_label_list = ItemList.new()
	_label_list.custom_minimum_size = Vector2(PANEL_WIDTH, 220.0)
	_label_list.item_selected.connect(_goto_label)
	panel.add_child(_label_list)
	var buttons := HBoxContainer.new()
	buttons.add_child(_button("◀", func() -> void: _step(-1)))
	_pause_button = _button("Pausa", _toggle_pause)
	buttons.add_child(_pause_button)
	buttons.add_child(_button("▶", func() -> void: _step(1)))
	buttons.add_child(_button("Inicio", _restart))
	buttons.add_child(_button("Fondo", _next_background))
	panel.add_child(buttons)
	var speed_row := HBoxContainer.new()
	speed_row.add_child(_title("Velocidad"))
	_speed_slider = HSlider.new()
	_speed_slider.min_value = 0.1
	_speed_slider.max_value = 2.0
	_speed_slider.step = 0.1
	_speed_slider.value = 1.0
	_speed_slider.custom_minimum_size = Vector2(260.0, 0.0)
	_speed_slider.value_changed.connect(func(value: float) -> void: Engine.time_scale = value)
	speed_row.add_child(_speed_slider)
	panel.add_child(speed_row)
	_info = Label.new()
	panel.add_child(_info)
	panel.add_child(_title("Eventos"))
	_events = TextEdit.new()
	_events.editable = false
	_events.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(_events)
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


func _title(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(76.0, 48.0)
	button.pressed.connect(action)
	return button


func _draw_stage() -> void:
	var area := Rect2(Vector2.ZERO, STAGE_SIZE * _stage_root.scale.x)
	_stage.draw_rect(area, BACKGROUNDS[_background_index])
	_stage.draw_rect(area, Color(1.0, 1.0, 1.0, 0.4), false, 2.0)


func _fill_scene_list() -> void:
	_scene_paths.clear()
	_scene_list.clear()
	for directory: String in SCENE_DIRS:
		_collect_scenes(directory, _scene_paths)
	_scene_paths.sort()
	for path: String in _scene_paths:
		var shown := path.trim_prefix("res://assets/sprites/").get_basename()
		_scene_list.add_item(shown)
	var index := _scene_paths.find(_current_path)
	if index >= 0:
		_scene_list.select(index)


func _collect_scenes(directory: String, result: PackedStringArray) -> void:
	if not DirAccess.dir_exists_absolute(directory):
		return
	for file_name: String in DirAccess.get_files_at(directory):
		if file_name.get_extension() != "tscn":
			continue
		if not _all_check.button_pressed and file_name.begins_with("clip_"):
			continue
		result.append(directory.path_join(file_name))
	for sub_dir: String in DirAccess.get_directories_at(directory):
		_collect_scenes(directory.path_join(sub_dir), result)

#endregion


#region Acciones

func _load_scene(index: int) -> void:
	if index < 0 or index >= _scene_paths.size():
		return
	_current_path = _scene_paths[index]
	_restart()
	_labels.clear()
	_label_list.clear()
	if _clip != null and _clip.timeline != null:
		var entries: Array = []
		for label: StringName in _clip.timeline.labels:
			entries.append([_clip.timeline.labels[label], label])
		entries.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for entry: Array in entries:
			_labels.append(entry[1])
			_label_list.add_item("%s  (fotograma %d)" % [entry[1], int(entry[0]) + 1])


## Vuelve a crear la escena desde el principio (respeta la pausa).
func _restart() -> void:
	if _clip != null:
		_clip.queue_free()
		_clip = null
	_events.text = ""
	if _current_path.is_empty():
		return
	var packed := load(_current_path) as PackedScene
	if packed == null:
		_events.text = "No se pudo cargar %s." % _current_path
		return
	_clip = packed.instantiate() as FlashClip
	if _clip == null:
		_events.text = "%s no es un clip convertido." % _current_path
		return
	_start_tick = FlashClock.tick
	_stage_root.add_child(_clip)
	_connect_events(_clip)


func _connect_events(node: Node) -> void:
	if node is FlashClip:
		var clip := node as FlashClip
		clip.flash_event.connect(func(event_name: StringName) -> void: _log_event(clip, event_name))
	for child: Node in node.get_children():
		_connect_events(child)


func _log_event(clip: FlashClip, event_name: StringName) -> void:
	_events.text += "%s: %s\n" % [clip.name, event_name]
	_events.scroll_vertical = _events.get_line_count()


func _goto_label(index: int) -> void:
	if _clip == null or index < 0 or index >= _labels.size():
		return
	_clip.goto_and_play(_labels[index])


func _toggle_pause() -> void:
	_paused = not _paused
	FlashClock.manual = _paused
	_pause_button.text = "Seguir" if _paused else "Pausa"


## Un fotograma adelante o atrás (hacia atrás se repite desde el principio, así los subclips
## quedan igual que al reproducir).
func _step(direction: int) -> void:
	if not _paused:
		_toggle_pause()
	if _clip == null:
		return
	if direction > 0:
		FlashClip.advance_tree(_clip, 1)
		return
	var ticks := _tick_count() - 1
	if ticks < 0:
		return
	_restart()
	FlashClip.advance_tree(_clip, ticks)


## Fotogramas de Flash desde que empezó la escena actual.
func _tick_count() -> int:
	return FlashClock.tick - _start_tick


func _next_background() -> void:
	_background_index = (_background_index + 1) % BACKGROUNDS.size()
	_stage.queue_redraw()


func _update_info() -> void:
	var fps := "%d fps" % Engine.get_frames_per_second()
	if _clip == null or _clip.timeline == null:
		_info.text = fps
		return
	var label := _clip.get_current_label()
	_info.text = "Fotograma %d de %d%s\nTiempo: %d fotogramas (%.1f s) · %s" % [
		_clip.get_current_frame(), _clip.get_total_frames(),
		("  · %s" % label) if not String(label).is_empty() else "",
		_tick_count(), _tick_count() / FlashClock.FRAME_RATE, fps]

#endregion
