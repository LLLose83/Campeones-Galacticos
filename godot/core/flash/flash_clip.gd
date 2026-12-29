class_name FlashClip
extends Node2D
## Clip de Flash convertido (MovieClip; D-046). Reproduce su [FlashTimelineData] a 30 fotogramas por
## segundo con las reglas de Flash:
## - Cada fotograma coloca, mueve o quita los hijos de la línea de tiempo. Un hijo que Flash crea de
##   nuevo (instancia nueva) vuelve a empezar desde su primer fotograma; uno que sigue en su sitio
##   sigue su propia animación, también al volver al principio del bucle.
## - Los scripts de fotograma (stop, gotoAndPlay, dispatchEvent…) se ejecutan al entrar en el
##   fotograma. dispatchEvent llega como la señal [signal flash_event] y a quien escucha ese evento
##   ([method add_event_listener]).
## - Si el código mueve un hijo que anima la línea de tiempo, la línea de tiempo deja de moverlo
##   (como en Flash, el código manda).
## - Los hijos que no están en el fotograma se ocultan y no se procesan.
## - Los clips cuya clase del original tenía comportamiento propio (los botones RollOutBtn…) llevan
##   un script que extiende este y porta esa clase; su constructor es [method _flash_init].
## - El color, los filtros y los modos de fusión se aplican como explica [FlashGroup]. Un modo de
##   fusión en un clip que solo contiene una forma (y sin filtros) pasa a la forma: así no hace
##   falta dibujarlo como grupo y funcionan también los modos que leen lo que hay detrás.
##
## La API sigue la de MovieClip para portar el código del original: los fotogramas se numeran desde
## 1 y los destinos de goto pueden ser un número o una etiqueta. [method get_child_by_name] equivale a
## getChildByName.

## Evento lanzado por un script de fotograma (dispatchEvent en este clip o parent.dispatchEvent en
## un hijo).
signal flash_event(event_name: StringName)

## Línea de tiempo (la genera la herramienta de importación).
@export var timeline: FlashTimelineData = null
## El clip es un hijo de la línea de tiempo de otro clip: empieza cuando el padre lo coloca. Los
## clips raíz (sin padre que los coloque) empiezan solos.
@export_storage var timeline_child: bool = false

const _UNSET: int = -2

## Ejecutar los scripts de fotograma (stop, gotoAndPlay…). Las herramientas lo desactivan para ver
## las líneas de tiempo enteras, como las renderiza JPEXS (que no ejecuta el código); el juego
## siempre los ejecuta.
static var scripts_enabled: bool = true
## Fotograma del reloj común que procesa el clip que está avanzando, o −1. Si un clip avanza varios
## fotogramas de golpe (un fotograma lento del juego), los hijos que coloca a mitad empiezan en ese
## fotograma y después avanzan los que les faltan, como en Flash.
static var _stepping_tick: int = -1

var _frame: int = 0
var _playing: bool = true
var _started: bool = false
var _last_tick: int = 0
var _goto_depth: int = 0
## Lo que espera a que terminen los scripts del fotograma en marcha ([method call_after_scripts]).
var _after_scripts: Array[Callable] = []
var _slots: Array[Node2D] = []
var _slot_names: Dictionary[StringName, Node2D] = {}
var _applied_key: PackedInt32Array = []
var _applied_instance: PackedInt32Array = []
var _applied_transform: Array[Transform2D] = []
var _script_controlled: PackedByteArray = []
## Transformación de color y efecto propios (los pone el clip padre).
var _own_mult: Color = Color.WHITE
var _own_add: Color = Color(0, 0, 0, 0)
var _effect: FlashEffectData = null
## Quién escucha cada evento del clip ([method add_event_listener]).
var _listeners: Dictionary[StringName, Array] = {}
var _grouped: bool = false
## El efecto pide dibujar el clip como grupo (aunque no lo sea si está dentro de otro grupo; ver
## [FlashGroup]).
var _wants_group: bool = false
## Matriz de color que el clip reparte en lo que contiene en vez de dibujarse como grupo (vacía si
## no reparte ninguna; ver [FlashGroup]).
var _spread_matrix: PackedFloat32Array = []


func _ready() -> void:
	if timeline == null:
		# Contenedor vacío (el de una pieza de arte, D-047): no tiene nada que reproducir.
		set_process(false)
		return
	if not timeline_child and not _started:
		flash_restart()


func _draw() -> void:
	# Un grupo girado dibuja su propio rectángulo (D-058); Godot lo borra al volver a dibujar el nodo.
	FlashGroup.draw_own_rect(self)


func _process(delta: float) -> void:
	FlashClock.sync(delta)
	if not timeline_child:
		# Píxeles de pantalla por unidad del escenario: la escala del clip en su lienzo por la del
		# estiramiento de la ventana (canvas_items: el lienzo de 1920 × 1080 se dibuja al tamaño de
		# la ventana).
		var scale_on_screen := absf(get_global_transform_with_canvas().get_scale().y)
		var viewport := get_viewport()
		if viewport != null:
			scale_on_screen *= absf(viewport.get_stretch_transform().get_scale().y)
		FlashShaders.set_px_per_unit(scale_on_screen)
	flash_catch_up()


## Avanza los fotogramas que le faltan hasta el reloj común ([FlashClock]).
func flash_catch_up() -> void:
	if timeline == null:
		return
	while _playing and _last_tick < FlashClock.tick:
		_last_tick += 1
		var outer_tick := _stepping_tick
		_stepping_tick = _last_tick
		_step()
		_stepping_tick = outer_tick
	if not _playing:
		_last_tick = FlashClock.tick


## Después de una pausa (nodos sin procesar), los clips de [param root] siguen desde el fotograma
## en que se pararon, en lugar de recuperar de golpe los fotogramas del reloj común que pasaron.
static func skip_missed_ticks(root: Node) -> void:
	if root is FlashClip:
		(root as FlashClip)._last_tick = FlashClock.tick
	for child: Node in root.get_children():
		skip_missed_ticks(child)


## Avanza el reloj común [param ticks] fotogramas y, con él, los clips que cuelgan de
## [param root], en el mismo orden que el juego (cada padre antes que sus hijos). Para herramientas
## y pruebas, con el reloj en modo manual.
static func advance_tree(root: Node, ticks: int = 1) -> void:
	for i: int in ticks:
		FlashClock.advance(1)
		_catch_up_tree(root)


static func _catch_up_tree(node: Node) -> void:
	if node is FlashClip:
		var clip := node as FlashClip
		if clip.is_processing() and clip.can_process():
			clip.flash_catch_up()
	for child: Node in node.get_children():
		_catch_up_tree(child)


#region API de MovieClip

## Fotograma actual (desde 1).
func get_current_frame() -> int:
	return _frame + 1


func get_total_frames() -> int:
	return timeline.frame_count if timeline != null else 1


## Etiqueta del fotograma actual o de la anterior más cercana (currentLabel).
func get_current_label() -> StringName:
	return timeline.get_label_at(_frame) if timeline != null else &""


func has_label(label: StringName) -> bool:
	return timeline != null and timeline.labels.has(label)


func is_playing() -> bool:
	return _playing


func play() -> void:
	if _playing:
		return
	_playing = true
	_last_tick = _now()
	_update_processing()


func stop() -> void:
	_playing = false
	_update_processing()


## Va a un fotograma (número desde 1) o etiqueta y sigue reproduciendo.
func goto_and_play(target: Variant) -> void:
	_goto(target, true)


## Va a un fotograma (número desde 1) o etiqueta y se para.
func goto_and_stop(target: Variant) -> void:
	_goto(target, false)


func next_frame() -> void:
	goto_and_stop(mini(_frame + 2, get_total_frames()))


func prev_frame() -> void:
	goto_and_stop(maxi(_frame, 1))


## addEventListener(evento, función): llama a [param listener] cada vez que el clip lanza
## [param event_name]. Como en Flash, añadir dos veces la misma función no la duplica.
func add_event_listener(event_name: StringName, listener: Callable) -> void:
	if not _listeners.has(event_name):
		_listeners[event_name] = []
	if not _listeners[event_name].has(listener):
		_listeners[event_name].append(listener)


## removeEventListener(evento, función).
func remove_event_listener(event_name: StringName, listener: Callable) -> void:
	if not _listeners.has(event_name):
		return
	_listeners[event_name].erase(listener)
	if _listeners[event_name].is_empty():
		_listeners.erase(event_name)


func has_event_listener(event_name: StringName, listener: Callable) -> bool:
	return _listeners.has(event_name) and _listeners[event_name].has(listener)


## dispatchEvent(new Event(nombre)): emite [signal flash_event] y llama a quien escucha el evento.
## Una función que se quita o se añade mientras se reparte el evento no cambia este reparto.
func dispatch_event(event_name: StringName) -> void:
	flash_event.emit(event_name)
	if not _listeners.has(event_name):
		return
	for listener: Callable in _listeners[event_name].duplicate():
		if listener.is_valid():
			listener.call()


## Llama a [param callable] cuando terminen los scripts del fotograma que este clip está ejecutando,
## o enseguida si no ejecuta ninguno. Sirve para saltar a otro fotograma desde un evento que lanza un
## script (dispatchEvent) sin que el resto de ese script deshaga el salto: con «dispatchEvent; stop»,
## como el fotograma FadedIn de las pantallas, el «stop» pararía la animación a la que se acaba de
## saltar. En Flash pasaría lo mismo (D-059).
func call_after_scripts(callable: Callable) -> void:
	if _goto_depth == 0:
		callable.call()
	else:
		_after_scripts.append(callable)


## Hijo de la línea de tiempo por su nombre de instancia (getChildByName), aunque esté dentro de
## una máscara. Si no lo encuentra, busca entre los hijos directos (los que añade el código).
func get_child_by_name(instance_name: StringName) -> Node2D:
	_ensure_slots()
	if _slot_names.has(instance_name):
		return _slot_names[instance_name]
	return get_node_or_null(NodePath(instance_name)) as Node2D


## Todos los nodos de la instancia [param instance_name]: la conversión divide en varios nodos
## («base», «base_2»…) una instancia que a lo largo de la línea de tiempo cambia de máscara (D-046).
## El código del original la manejaba como una sola: lo que se le haga hay que hacérselo a todos.
func get_children_by_name(instance_name: StringName) -> Array[Node2D]:
	_ensure_slots()
	var result: Array[Node2D] = []
	for node: Node2D in _slots:
		if node != null and not result.has(node) and has_instance_name(node, instance_name):
			result.append(node)
	return result


## true si [param node] es un hijo convertido con el nombre de instancia [param instance_name] del
## original. Cuando varios nodos de un clip tienen el mismo nombre de instancia (la misma instancia
## partida por máscaras, o varias instancias con el mismo nombre), la conversión los distingue con
## «_2», «_3»…: el tutorial tiene cinco pasos «empty».
static func has_instance_name(node: Node, instance_name: StringName) -> bool:
	if node == null:
		return false
	var node_name := String(node.name)
	var prefix := String(instance_name) + "_"
	return node_name == String(instance_name) or (node_name.begins_with(prefix) and node_name.substr(prefix.length()).is_valid_int())


## Hijos de la línea de tiempo en orden de dibujo (getChildAt de 0 a numChildren − 1), estén o
## no en el fotograma actual.
func get_timeline_children() -> Array[Node2D]:
	_ensure_slots()
	var result: Array[Node2D] = []
	for node: Node2D in _slots:
		if node != null:
			result.append(node)
	return result


## Subclip por su nombre de instancia, o null.
func get_clip(instance_name: StringName) -> FlashClip:
	return get_child_by_name(instance_name) as FlashClip


## Texto por su nombre de instancia, o null.
func get_text(instance_name: StringName) -> FlashText:
	return get_child_by_name(instance_name) as FlashText


## Subclip por una ruta de nombres de instancia («stats/strBar»), o null.
func get_clip_path(path: String) -> FlashClip:
	return get_node_by_names(path) as FlashClip


## Nodo por una ruta de nombres de instancia separados por «/», o null.
func get_node_by_names(path: String) -> Node2D:
	var node: Node2D = self
	for part: String in path.split("/", false):
		if node is FlashClip:
			node = (node as FlashClip).get_child_by_name(StringName(part))
		else:
			node = node.get_node_or_null(NodePath(part)) as Node2D
		if node == null:
			return null
	return node

#endregion


#region Colocación por el clip padre

## Empieza como una instancia nueva: primer fotograma, reproduciendo.
func flash_restart() -> void:
	if timeline == null:
		return
	_ensure_slots()
	_started = true
	_playing = true
	_frame = 0
	_applied_key.fill(_UNSET)
	_applied_instance.fill(0)
	_script_controlled.fill(0)
	for slot: int in _slots.size():
		_apply_key(slot, timeline.key_at(slot, 0))
	_last_tick = _now()
	_flash_init()
	_run_scripts(0)
	_update_processing()


## Constructor de la clase del clip en el original. Se llama cada vez que el clip empieza como una
## instancia nueva, con sus hijos del primer fotograma ya colocados y antes de los scripts de ese
## fotograma, que es el orden de Flash. Lo redefinen los clips cuya clase tenía comportamiento
## propio ([FlashRolloutButton], [FlashSoundButton]…).
func _flash_init() -> void:
	pass


func flash_set_transform(value: Transform2D) -> void:
	transform = value


## Transformación de color propia (la suma de 0 a 1; la suma de alfa se aplica como multiplicación).
func flash_set_color(mult: Color, add: Color) -> void:
	var new_mult := FlashGroup.fold_alpha(mult, add)
	var new_add := Color(add.r, add.g, add.b, 0.0)
	if new_mult == _own_mult and new_add == _own_add:
		return
	var translucency_changed := (new_mult.a < 0.999) != (_own_mult.a < 0.999)
	_own_mult = new_mult
	_own_add = new_add
	if translucency_changed and _effect != null:
		_update_group()
	refresh_color()
	if not _grouped:
		FlashGroup.refresh_subtree(self)


## clip.alpha = valor desde el código: cambia solo la opacidad propia del clip, sin tocar el resto
## de su color. La línea de tiempo del padre no la repone mientras el color de sus claves no cambie.
func flash_set_alpha(alpha: float) -> void:
	flash_set_color(Color(_own_mult.r, _own_mult.g, _own_mult.b, clampf(alpha, 0.0, 1.0)), _own_add)


## Opacidad propia del clip (clip.alpha).
func flash_get_alpha() -> float:
	return _own_mult.a


func flash_set_effect(effect: FlashEffectData) -> void:
	if effect == _effect:
		return
	_effect = effect
	_update_group()


## Si el clip se dibuja como grupo, pasa al grupo su color combinado con el de sus clips padres.
func refresh_color() -> void:
	if _grouped:
		FlashGroup.set_group_color(self, FlashGroup.chain(self, _own_mult, _own_add))


func get_color_mult() -> Color:
	return _own_mult


func get_color_add() -> Color:
	return _own_add


func is_grouped() -> bool:
	return _grouped


## Matriz de color que reparte en lo que contiene, o vacía (ver [FlashGroup]).
func get_spread_matrix() -> PackedFloat32Array:
	return _spread_matrix


## Vuelve a decidir si se dibuja como grupo, cuando un clip de encima empieza o deja de serlo
## (dentro de un grupo no puede serlo; ver [FlashGroup]).
func flash_refresh_group() -> void:
	var grouped := _wants_group and FlashGroup.get_group_ancestor(self) == null
	if grouped == _grouped:
		return
	_grouped = grouped
	FlashGroup.set_grouped(self, _effect, grouped)
	if grouped:
		FlashGroup.suppress_groups_below(self)
	else:
		FlashGroup.restore_groups_below(self)
	refresh_color()
	FlashGroup.refresh_subtree(self)


func _update_group() -> void:
	var blend := _effect.blend if _effect != null else FlashEffectData.Blend.NORMAL
	var leaf := _single_shape()
	var push := leaf != null and _effect != null and _effect.get_active_filters().is_empty() \
		and blend != FlashEffectData.Blend.NORMAL and blend != FlashEffectData.Blend.LAYER
	if leaf != null:
		leaf.flash_set_parent_blend(blend if push else FlashEffectData.Blend.NORMAL)
	var wants := not push and _effect != null and _effect.needs_group(_own_mult.a < 0.999)
	# Una matriz de color sola se reparte si dentro puede haber otro grupo (Godot no dibuja un grupo
	# dentro de otro).
	var spread := PackedFloat32Array()
	if wants and _effect.is_color_only() and FlashGroup.subtree_may_group(self):
		spread = _effect.get_color_matrix()
		wants = false
	var spread_changed := spread != _spread_matrix
	_spread_matrix = spread
	_wants_group = wants
	var grouped := wants and FlashGroup.get_group_ancestor(self) == null
	var changed := grouped != _grouped
	if grouped or changed:
		_grouped = grouped
		FlashGroup.set_grouped(self, _effect, grouped)
		if changed:
			if grouped:
				FlashGroup.suppress_groups_below(self)
			else:
				FlashGroup.restore_groups_below(self)
	refresh_color()
	if changed or spread_changed:
		FlashGroup.refresh_subtree(self)


## La forma, si el clip solo tiene una (y no es una máscara), o null.
func _single_shape() -> FlashShape:
	_ensure_slots()
	if _slots.size() != 1:
		return null
	var shape := _slots[0] as FlashShape
	return shape if shape != null and not shape.is_mask else null

#endregion


func _goto(target: Variant, playing: bool) -> void:
	if timeline == null:
		return
	_ensure_slots()
	var frame := timeline.find_frame(target)
	if frame < 0:
		GameLog.warning("FlashClip %s: no existe el fotograma o la etiqueta «%s»." % [name, target])
		return
	if not _started:
		flash_restart()
	_playing = playing
	_last_tick = _now()
	if frame != _frame:
		_enter_frame(frame, true)
	_update_processing()


func _step() -> void:
	var next := _frame + 1
	if next >= timeline.frame_count:
		if timeline.frame_count <= 1:
			return
		_enter_frame(0, true)
	else:
		_enter_frame(next, false)


func _enter_frame(frame: int, jump: bool) -> void:
	if jump:
		for slot: int in _slots.size():
			var key := timeline.key_at(slot, frame)
			if key != _applied_key[slot]:
				_apply_key(slot, key)
	else:
		for key: int in timeline.get_frame_keys(frame):
			_apply_key(timeline.get_key_slot(key), key)
	_frame = frame
	_run_scripts(frame)


func _apply_key(slot: int, key: int) -> void:
	var node := _slots[slot]
	if node == null:
		return
	var previous := _applied_key[slot]
	_applied_key[slot] = key
	if key < 0 or timeline.key_instance[key] == 0:
		if _applied_instance[slot] != 0 or previous == _UNSET:
			node.visible = false
			if node is FlashClip:
				node.process_mode = Node.PROCESS_MODE_DISABLED
		_applied_instance[slot] = 0
		return
	var instance := timeline.key_instance[key]
	var fresh := instance != _applied_instance[slot]
	if fresh:
		_applied_instance[slot] = instance
		_script_controlled[slot] = 0
		node.visible = true
		if node is FlashClip:
			node.process_mode = Node.PROCESS_MODE_INHERIT
	if _script_controlled[slot] == 0:
		if not fresh and not node.transform.is_equal_approx(_applied_transform[slot]):
			_script_controlled[slot] = 1
		else:
			var value := timeline.get_transform(key)
			if node is FlashShape:
				(node as FlashShape).flash_set_transform(value)
			else:
				node.transform = value
			_applied_transform[slot] = node.transform
			if timeline.slot_flags[slot] & FlashTimelineData.SLOT_MASK:
				var content := node.get_node_or_null(^"MaskContent") as Node2D
				if content != null:
					content.transform = node.transform.affine_inverse()
	var color_changed := fresh or previous < 0 or timeline.key_color[key * 2] != timeline.key_color[previous * 2] or timeline.key_color[key * 2 + 1] != timeline.key_color[previous * 2 + 1]
	var effect_changed := fresh or previous < 0 or timeline.key_effect[key] != timeline.key_effect[previous]
	if node is FlashClip:
		var clip := node as FlashClip
		if effect_changed:
			clip.flash_set_effect(timeline.get_effect(key))
		if color_changed:
			clip.flash_set_color(timeline.get_color_mult(key), timeline.get_color_add(key))
		if fresh:
			clip.flash_restart()
	elif node is FlashShape:
		var shape := node as FlashShape
		if effect_changed:
			shape.flash_set_effect(timeline.get_effect(key))
		if color_changed:
			shape.flash_set_color(timeline.get_color_mult(key), timeline.get_color_add(key))
		if fresh or previous < 0 or timeline.key_variant[key] != timeline.key_variant[previous]:
			shape.flash_set_variant(timeline.key_variant[key])
	elif node is FlashText:
		var text := node as FlashText
		if effect_changed:
			text.flash_set_effect(timeline.get_effect(key))
		if color_changed:
			text.flash_set_color(timeline.get_color_mult(key), timeline.get_color_add(key))
		if fresh:
			text.flash_reset()


func _run_scripts(frame: int) -> void:
	if not scripts_enabled:
		return
	var commands := timeline.get_commands(frame)
	if commands.is_empty():
		return
	_goto_depth += 1
	if _goto_depth > 16:
		GameLog.warning("FlashClip %s: los scripts de fotograma saltan en bucle; se corta." % name)
		_goto_depth -= 1
		return
	for command: Array in commands:
		var target: FlashClip = self if command[0] == FlashTimelineData.Target.SELF else _parent_clip()
		if target == null:
			continue
		match command[1]:
			FlashTimelineData.Command.STOP:
				target.stop()
			FlashTimelineData.Command.PLAY:
				target.play()
			FlashTimelineData.Command.GOTO_AND_STOP:
				target.goto_and_stop(command[2])
			FlashTimelineData.Command.GOTO_AND_PLAY:
				target.goto_and_play(command[2])
			FlashTimelineData.Command.DISPATCH:
				target.dispatch_event(command[2])
			FlashTimelineData.Command.SET_VISIBLE:
				target.visible = command[2]
	_goto_depth -= 1
	if _goto_depth == 0 and not _after_scripts.is_empty():
		var pending := _after_scripts
		_after_scripts = []
		for callable: Callable in pending:
			if callable.is_valid():
				callable.call()


## Fotograma actual del reloj para este clip: el que procesa el clip que está avanzando, si lo hay.
static func _now() -> int:
	return _stepping_tick if _stepping_tick >= 0 else FlashClock.tick


## Clip padre (el que contiene a este en Flash), saltando los nodos auxiliares de las máscaras.
func _parent_clip() -> FlashClip:
	var node := get_parent()
	while node != null and not (node is FlashClip):
		node = node.get_parent()
	return node as FlashClip


func _ensure_slots() -> void:
	if timeline == null or _slots.size() == timeline.get_slot_count():
		return
	var count := timeline.get_slot_count()
	_slots.resize(count)
	_applied_key.resize(count)
	_applied_instance.resize(count)
	_applied_transform.resize(count)
	_script_controlled.resize(count)
	_applied_key.fill(_UNSET)
	_slot_names.clear()
	for slot: int in count:
		var node := get_node_or_null(timeline.slot_paths[slot]) as Node2D
		_slots[slot] = node
		if node == null:
			GameLog.warning("FlashClip %s: falta el nodo %s." % [name, timeline.slot_paths[slot]])
			continue
		if not _slot_names.has(node.name):
			_slot_names[node.name] = node


func _update_processing() -> void:
	set_process(not timeline_child or (_playing and timeline != null and timeline.frame_count > 1))

