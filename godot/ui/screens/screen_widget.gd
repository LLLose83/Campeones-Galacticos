class_name ScreenWidget
extends Node
## Base de las pantallas del juego: porta ui.UIWidget del original (hito 6, D-051).
##
## Cada pantalla es su escena convertida ([member view], D-046) más una clase que hereda de esta y
## porta la del original (UIMainMenu → [MainMenuScreen]) con los mismos nombres de métodos en
## inglés. La vista se queda como la genera la herramienta; esta clase la maneja por los nombres
## de sus clips, como el original.
##
## Las vistas tienen las etiquetas «Start» (entrada), «FadedIn» (visible) y «End» (salida), y sus
## scripts de fotograma avisan con los eventos OnFadeIn, OnFadeInOver, OnFadeOut y OnFadeOutOver,
## que llegan a los métodos del mismo nombre.
##
## Diferencias con el original, a propósito:
## - El widget es un nodo sin dibujo (así tiene temporizadores y entradas); su vista cuelga de la
##   capa de pantallas ([ScreenFactory]).
## - Una pantalla visible tapa el ratón para las que tiene debajo, en todo el escenario (en el
##   original, solo donde su arte las cubría), y mientras tiene otra encima sus botones no reciben
##   el foco del teclado ni del mando.
## - El original repetía en casi todas las pantallas BlurBack, UnBlurBack y RemoveBlur; aquí están
##   una vez, en esta clase.

## Eventos de la vista (constantes de UIWidget).
const FADE_IN: StringName = &"OnFadeIn"
const FADE_IN_OVER: StringName = &"OnFadeInOver"
const FADE_OUT: StringName = &"OnFadeOut"
const FADE_OUT_OVER: StringName = &"OnFadeOutOver"
const FORTH: StringName = &"OnForth"
const BACK: StringName = &"OnBack"
const ACTION: StringName = &"OnAction"
const SECOND_ACTION: StringName = &"OnSecondAction"
## Etiquetas de la línea de tiempo de la vista.
const LABEL_START: StringName = &"Start"
const LABEL_FADED_IN: StringName = &"FadedIn"
const LABEL_END: StringName = &"End"
## Clip de la vista donde va la imagen desenfocada de lo que hay detrás.
const BLUR_CONTAINER: StringName = &"blurContainer"
## Duración de las barras animadas (TweenLite de medio segundo en casi todas las pantallas).
const BAR_SECONDS: float = 0.5

## La vista lanzó uno de los eventos de arriba (el dispatchEvent de UIWidget).
signal widget_event(event_name: StringName)
## La vista se mostró o se ocultó.
signal view_visibility_changed

## Vista: la escena convertida de la pantalla (View).
var view: FlashClip = null
## Posición en la pila de pantallas; −1 si no se indicó (Depth).
var depth: int = -1
## La vista tiene animación de entrada (etiqueta «Start») y de salida («End»).
var has_fade_in: bool = false
var has_fade_out: bool = false

## Flujo del juego (MainApp.instance) y fábrica de pantallas (UIFactory.Instance).
var _flow: GameFlow = null
var _factory: ScreenFactory = null
var _blocker: Control = null
var _blur_bitmap: ScreenModifier.Snapshot = null


## Constructor de UIWidget: recibe la vista y prepara sus eventos. [ScreenFactory] lo llama al
## crear la pantalla, con la vista ya en el árbol.
func setup(view_clip: FlashClip, flow: GameFlow, factory: ScreenFactory, widget_depth: int = -1) -> void:
	view = view_clip
	depth = widget_depth
	_flow = flow
	_factory = factory
	validate()
	view.flash_event.connect(_on_view_event)
	view.visibility_changed.connect(_on_view_visibility_changed)
	_add_blocker()
	FlashButton.set_scope_blocked(view, false)
	init()
	_construct()


## Lo que hace el constructor de cada pantalla después de super(). Las pantallas lo redefinen.
func _construct() -> void:
	pass


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# La imagen de fondo puede estar fuera del árbol.
		if _blur_bitmap != null and is_instance_valid(_blur_bitmap) and not _blur_bitmap.is_inside_tree():
			_blur_bitmap.free()


#region UIWidget

func init() -> void:
	validate()


func play() -> void:
	view.play()


func stop() -> void:
	view.stop()


func hide() -> void:
	view.visible = false


func show() -> void:
	view.visible = true


## La vista está en su fotograma «FadedIn» (CompletelyFadedIn).
func is_completely_faded_in() -> bool:
	return view.get_current_label() == LABEL_FADED_IN


## Muestra la pantalla ya abierta, sin animación de entrada.
func show_faded_in() -> void:
	if view.get_current_label() != LABEL_FADED_IN:
		view.goto_and_stop(LABEL_FADED_IN)
	else:
		on_fade_in_over()
	view.visible = true


## Muestra la pantalla con su animación de entrada.
func fade_in() -> void:
	view.visible = true
	if has_fade_in:
		view.goto_and_play(LABEL_START)
	else:
		view.goto_and_stop(1)
		on_fade_in()


func on_fade_in() -> void:
	widget_event.emit(FADE_IN)


func on_fade_in_over() -> void:
	widget_event.emit(FADE_IN_OVER)


## Cierra la pantalla con su animación de salida.
func fade_out() -> void:
	if has_fade_out:
		view.goto_and_play(LABEL_END)
	else:
		view.goto_and_stop(view.get_total_frames())
		on_fade_out()


func on_fade_out() -> void:
	widget_event.emit(FADE_OUT)


func on_fade_out_over() -> void:
	widget_event.emit(FADE_OUT_OVER)
	view.visible = false


func on_action() -> void:
	widget_event.emit(ACTION)


func on_second_action() -> void:
	widget_event.emit(SECOND_ACTION)


func on_forth() -> void:
	widget_event.emit(FORTH)


func on_back() -> void:
	widget_event.emit(BACK)


## Mira si la vista tiene las etiquetas de entrada y de salida.
func validate() -> void:
	has_fade_in = view.has_label(LABEL_START)
	has_fade_out = view.has_label(LABEL_END)

#endregion


#region Fondo desenfocado (BlurBack, UnBlurBack y RemoveBlur de cada pantalla del original)

## Pone detrás de la pantalla una imagen fija y desenfocada de lo que se ve ahora. El desenfoque
## llega en [param seconds] segundos.
func _blur_back(seconds: float) -> void:
	_remove_blur()
	_blur_bitmap = ScreenModifier.capture_background(view)
	if _blur_bitmap == null:
		return
	var container := view.get_child_by_name(BLUR_CONTAINER)
	if container == null:
		_blur_bitmap.free()
		_blur_bitmap = null
		return
	container.add_child(_blur_bitmap)
	ScreenModifier.blur_bitmap(_blur_bitmap, seconds)


## Quita el desenfoque en [param seconds] segundos y después la imagen.
func _un_blur_back(seconds: float) -> void:
	if _blur_bitmap != null:
		ScreenModifier.un_blur_bitmap(_blur_bitmap, seconds, _remove_blur)


func _remove_blur() -> void:
	if _blur_bitmap != null:
		if is_instance_valid(_blur_bitmap):
			if _blur_bitmap.get_parent() != null:
				_blur_bitmap.get_parent().remove_child(_blur_bitmap)
			_blur_bitmap.queue_free()
		_blur_bitmap = null

#endregion


#region Ayudas para portar el código del original

## Botón de la vista por una ruta de nombres de instancia (RollOutBtn(View.getChildByName("…"))).
func get_button(path: String) -> FlashRolloutButton:
	var button := view.get_node_by_names(path) as FlashRolloutButton
	if button == null:
		GameLog.warning("%s: la vista no tiene el botón «%s»." % [name, path])
	return button


## Clip de la vista por una ruta de nombres de instancia.
func get_clip(path: String) -> FlashClip:
	var clip := view.get_clip_path(path)
	if clip == null:
		GameLog.warning("%s: la vista no tiene el clip «%s»." % [name, path])
	return clip


## Texto de la vista por una ruta de nombres de instancia.
func get_text(path: String) -> FlashText:
	var text := view.get_node_by_names(path) as FlashText
	if text == null:
		GameLog.warning("%s: la vista no tiene el texto «%s»." % [name, path])
	return text


## Pone un texto de la vista (TextField(…).text = valor).
func set_text(path: String, value: String) -> void:
	var text := get_text(path)
	if text != null:
		text.text = value


## Zona activa de un clip que no es un RollOutBtn (su hitArea_mc): devuelve su [FlashButton].
func get_hit_area(path: String) -> FlashButton:
	var area := view.get_node_by_names(path)
	if area == null:
		GameLog.warning("%s: la vista no tiene la zona activa «%s»." % [name, path])
		return null
	return FlashButton.attach(area)


## addEventListener de Flash sobre una señal: conecta si no lo estaba ya.
static func add_listener(target: Signal, callable: Callable) -> void:
	if not target.is_connected(callable):
		target.connect(callable)


## removeEventListener de Flash sobre una señal: desconecta si lo estaba.
static func remove_listener(target: Signal, callable: Callable) -> void:
	if target.is_connected(callable):
		target.disconnect(callable)


## addEventListener(evento, función) sobre un clip que puede faltar en la vista: llama a
## [param callable] cuando un script de fotograma del clip lanza [param event_name].
static func add_clip_listener(clip: FlashClip, event_name: StringName, callable: Callable) -> void:
	if clip != null:
		clip.add_event_listener(event_name, callable)


## removeEventListener(evento, función) sobre un clip que puede faltar en la vista.
static func remove_clip_listener(clip: FlashClip, event_name: StringName, callable: Callable) -> void:
	if clip != null:
		clip.remove_event_listener(event_name, callable)


## TweenLite.to(clip, segundos, {frame: fotograma, ease: Linear.easeNone, onComplete: …}): lleva el
## clip, parado, hasta ese fotograma a velocidad constante.
func tween_frame(clip: FlashClip, seconds: float, frame: int, on_complete: Callable = Callable()) -> Tween:
	var tween := create_tween()
	tween.tween_method(_set_clip_frame.bind(clip), float(clip.get_current_frame()), float(frame), seconds)
	if on_complete.is_valid():
		tween.finished.connect(on_complete)
	return tween


static func _set_clip_frame(frame: float, clip: FlashClip) -> void:
	if is_instance_valid(clip):
		clip.goto_and_stop(maxi(roundi(frame), 1))


## buttonMode de las zonas activas que no son botones (hitArea_mc de las opciones de una lista, el
## reloj o las cartas del mapa): con false no responden al ratón ni reciben el foco.
static func set_area_active(area: FlashButton, active: bool) -> void:
	if area == null:
		return
	area.disabled = not active
	area.focusable = active
	area.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE


## Barra de XP (UpdateXPBar, que el original repetía en varias pantallas): textos con la XP dentro
## del nivel y barra en el fotograma 1 (vacía) a 101 (llena). Con [param animate], la barra se
## mueve en [param seconds] segundos con su sonido y después llama a [param on_complete]. Sin
## [param bar], solo los textos.
func update_xp_bar(min_xp: int, max_xp: int, current_xp: int, value: FlashClip, bar: FlashClip,
		animate: bool = false, on_complete: Callable = Callable(), seconds: float = BAR_SECONDS) -> void:
	if value != null:
		_set_child_text(value, &"current", str(current_xp - min_xp))
		_set_child_text(value, &"max", str(max_xp - min_xp))
	_move_bar(bar, xp_bar_frame(min_xp, max_xp, current_xp), animate, on_complete, seconds)


## Fotograma de la barra de XP: de 1 (vacía) a 101 (llena).
static func xp_bar_frame(min_xp: int, max_xp: int, current_xp: int) -> int:
	if min_xp >= max_xp:
		return 101
	return mini(ceili(float(current_xp - min_xp) / float(max_xp - min_xp) * 100.0) + 1, 101)


## Barra de un stat (UpdateStatBar): textos con el valor y el máximo, y barra en el fotograma del
## porcentaje más uno. Con [param animate], como [method update_xp_bar].
func update_stat_bar(max_value: int, current_value: int, value: FlashClip, bar: FlashClip,
		animate: bool = false, on_complete: Callable = Callable(), seconds: float = BAR_SECONDS) -> void:
	if value != null:
		_set_child_text(value, &"current", str(current_value))
		_set_child_text(value, &"max", str(max_value))
	_move_bar(bar, stat_bar_frame(max_value, current_value), animate, on_complete, seconds)


## Fotograma de la barra de un stat: el porcentaje más uno.
static func stat_bar_frame(max_value: int, current_value: int) -> int:
	if max_value <= 0:
		return 1
	return ceili(float(current_value) / float(max_value) * 100.0) + 1


func _move_bar(bar: FlashClip, frame: int, animate: bool, on_complete: Callable, seconds: float = BAR_SECONDS) -> void:
	if bar == null:
		return
	if not animate:
		bar.goto_and_stop(frame)
	elif frame != bar.get_current_frame():
		AudioManager.play_sfx(&"BarUpSnd" if frame > bar.get_current_frame() else &"BarDownSnd", -1.0, false)
		tween_frame(bar, seconds, frame, on_complete)
	elif on_complete.is_valid():
		on_complete.call()


static func _set_child_text(holder: FlashClip, text_name: StringName, value: String) -> void:
	var text := holder.get_text(text_name)
	if text != null:
		text.text = value

#endregion


#region Ratón, teclado y mando

## true si los botones de la pantalla no pueden recibir el foco (tiene otra pantalla encima).
func is_focus_blocked() -> bool:
	return view.get_meta(FlashButton.FOCUS_BLOCKED_META, false)


## [ScreenFactory] lo llama cuando la pantalla pasa a tener otra encima o deja de tenerla.
func set_focus_blocked(blocked: bool) -> void:
	if blocked != is_focus_blocked():
		FlashButton.set_scope_blocked(view, blocked)


## Botón que recibe el foco al empezar a usar el teclado o el mando: el que está más arriba (y,
## a igual altura, más a la izquierda) de los que se ven. Las pantallas pueden elegir otro.
func get_default_focus() -> Control:
	var best: FlashButton = null
	var best_position := Vector2.ZERO
	for button: FlashButton in _focusable_buttons(view):
		var button_position := button.get_global_rect().get_center()
		if best == null or button_position.y < best_position.y - 1.0 \
				or (absf(button_position.y - best_position.y) <= 1.0 and button_position.x < best_position.x):
			best = button
			best_position = button_position
	return best


static func _focusable_buttons(node: Node) -> Array[FlashButton]:
	var result: Array[FlashButton] = []
	if node is FlashButton:
		var button := node as FlashButton
		if button.is_visible_in_tree() and button.focus_mode != Control.FOCUS_NONE and not button.disabled:
			result.append(button)
	for child: Node in node.get_children():
		result.append_array(_focusable_buttons(child))
	return result


func _add_blocker() -> void:
	_blocker = Control.new()
	_blocker.name = "ScreenBlocker"
	_blocker.size = StageFrame.STAGE_SIZE
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.focus_mode = Control.FOCUS_NONE
	view.add_child(_blocker)
	view.move_child(_blocker, 0)

#endregion


func _on_view_event(event_name: StringName) -> void:
	match event_name:
		FADE_IN:
			on_fade_in()
		FADE_IN_OVER:
			on_fade_in_over()
		FADE_OUT:
			on_fade_out()
		FADE_OUT_OVER:
			on_fade_out_over()
		FORTH:
			on_forth()
		BACK:
			on_back()
		ACTION:
			on_action()
		SECOND_ACTION:
			on_second_action()


func _on_view_visibility_changed() -> void:
	view_visibility_changed.emit()
