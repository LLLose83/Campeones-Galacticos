class_name FlashRolloutButton
extends FlashClip
## Botón de las pantallas convertidas: porta buttons.RollOutBtn del original (hito 6, D-051).
##
## En el original, los botones eran clips de la biblioteca enlazados con una clase que heredaba de
## RollOutBtn. El clip tiene un hijo por estado (up_mc, over_mc, down_mc, out_mc y, a veces,
## disabled_mc) y una zona activa (hitArea_mc, o el propio clip si no la tiene). La clase muestra
## el estado que toca: al pasar el ratón reproduce over_mc y, al salir, out_mc desde el fotograma
## simétrico, así la animación se invierte sin saltos.
##
## La herramienta de importación pone este script en los clips de esas clases
## ([member FlashConverter.class_scripts]). Los métodos tienen el nombre del original en inglés.
## El ratón, el teclado y el mando llegan por un [FlashButton] puesto en la zona activa: el foco
## hace de «ratón encima» y aceptar de clic (principio 3). Las pantallas escuchan
## [signal FlashButton.pressed] de [member hit_area], como el original escuchaba el CLICK de
## HitArea.

## Nombres de los hijos del clip en el original.
const HIT_AREA_NAME: StringName = &"hitArea_mc"
const UP_NAME: StringName = &"up_mc"
const OVER_NAME: StringName = &"over_mc"
const DOWN_NAME: StringName = &"down_mc"
const OUT_NAME: StringName = &"out_mc"
const DISABLED_NAME: StringName = &"disabled_mc"
const TEXT_CONTAINER_NAME: StringName = &"textContainer_mc"
const TEXT_NAME: StringName = &"text_txt"
## Sonidos por defecto (RollOutBtn.Construct).
const DEFAULT_OVER_SOUND: StringName = &"RollOverSnd"
const DEFAULT_CLICK_SOUND: StringName = &"ClickSnd"

## Sonido al pasar el ratón por encima (OverSoundId); vacío = ninguno.
var over_sound_id: StringName = DEFAULT_OVER_SOUND
## Sonido al salir el ratón (OutSoundId); vacío = ninguno.
var out_sound_id: StringName = &""
## Sonido al pulsar (clickSoundId); vacío = ninguno.
var click_sound_id: StringName = DEFAULT_CLICK_SOUND

## Zona activa del botón (HitArea del original): recibe el ratón, el teclado y el mando.
var hit_area: FlashButton:
	get:
		_ensure_constructed()
		return _hit_button

var _constructed: bool = false
var _hit_area_node: Node2D = null
var _hit_button: FlashButton = null
var _up_mc: FlashClip = null
var _over_mc: FlashClip = null
var _down_mc: FlashClip = null
var _out_mc: FlashClip = null
var _disabled_mc: FlashClip = null
var _total_frames: int = 1
var _enabled: bool = false
## Se está esperando a que out_mc termine para volver a up_mc (el ENTER_FRAME de OnOutEnterFrame).
var _watching_out: bool = false


## Constructor de RollOutBtn: busca sus piezas y activa el botón.
func _flash_init() -> void:
	_constructed = false
	_construct()
	enable()


func _exit_tree() -> void:
	_stop_watching_out()


## true si el botón está activo (entre Enable y Disable).
func is_enabled() -> bool:
	return _enabled


## Activa el botón y muestra su estado de reposo (Enable).
func enable() -> void:
	_ensure_constructed()
	_enabled = true
	_connect_hit_area(true)
	if _up_mc == null or _over_mc == null or _down_mc == null:
		return
	_up_mc.visible = false
	_over_mc.visible = false
	_over_mc.goto_and_stop(1)
	_total_frames = _over_mc.get_total_frames()
	_down_mc.visible = false
	if _out_mc != null:
		_out_mc.visible = false
		_out_mc.goto_and_stop(_total_frames)
	_show_state(_up_mc)


## Desactiva el botón: no responde y muestra disabled_mc si lo tiene (Disable).
func disable() -> void:
	_ensure_constructed()
	_enabled = false
	_connect_hit_area(false)
	if _disabled_mc != null:
		_show_state(_disabled_mc)
	else:
		# El original avisa aquí: «se intenta deshabilitar un boton sin disabled_mc».
		_show_state(_up_mc)


## Texto del botón en todos sus estados (Text).
func set_text(value: String) -> void:
	_ensure_constructed()
	for holder: FlashClip in [self as FlashClip, _up_mc, _down_mc, _over_mc, _out_mc]:
		_set_text(holder, value)


func _construct() -> void:
	_constructed = true
	_hit_area_node = get_child_by_name(HIT_AREA_NAME)
	if _hit_area_node == null:
		_hit_area_node = self
	elif _hit_area_node is FlashClip:
		# hitArea.alpha = 0: la zona activa no se ve.
		(_hit_area_node as FlashClip).flash_set_color(Color(1.0, 1.0, 1.0, 0.0), Color(0.0, 0.0, 0.0, 0.0))
	else:
		_hit_area_node.modulate.a = 0.0
	_hit_button = FlashButton.attach(_hit_area_node)
	_up_mc = get_clip(UP_NAME)
	_over_mc = get_clip(OVER_NAME)
	_down_mc = get_clip(DOWN_NAME)
	_out_mc = get_clip(OUT_NAME)
	_disabled_mc = get_clip(DISABLED_NAME)
	if _up_mc == null or _over_mc == null or _down_mc == null:
		GameLog.warning("FlashRolloutButton %s: faltan up_mc, over_mc o down_mc." % name)
	over_sound_id = DEFAULT_OVER_SOUND
	click_sound_id = DEFAULT_CLICK_SOUND
	_stop_watching_out()


## Las pantallas pueden pedir el botón antes de que la línea de tiempo lo haya colocado.
func _ensure_constructed() -> void:
	if not _constructed and timeline != null:
		_construct()


func _connect_hit_area(active: bool) -> void:
	if _hit_button == null:
		return
	_hit_button.disabled = not active
	_hit_button.focusable = active
	# Un botón desactivado deja pasar el ratón (mouseEnabled = false).
	_hit_button.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
	_set_connected(_hit_button.button_down, _on_mouse_down, active)
	_set_connected(_hit_button.button_up, _on_mouse_up, active)
	_set_connected(_hit_button.hovered, _on_roll_over, active)
	_set_connected(_hit_button.unhovered, _on_roll_out, active)


static func _set_connected(target: Signal, callable: Callable, connected: bool) -> void:
	if connected and not target.is_connected(callable):
		target.connect(callable)
	elif not connected and target.is_connected(callable):
		target.disconnect(callable)


## Muestra un estado y oculta los demás (ShowState). Si ya se ve, no hace nada.
func _show_state(state: FlashClip, frame: int = 1) -> void:
	if state == null or state.visible:
		return
	_stop_watching_out()
	for other: FlashClip in [_up_mc, _over_mc, _down_mc, _out_mc, _disabled_mc]:
		if other != null:
			other.visible = false
	# Como el original, compara el fotograma actual con el pedido antes de ajustarlo. La primera vez
	# que se pasa por encima se pide el 0 (el clip «out» está en su último fotograma) y el clip
	# «over» está parado en el 1: como 1 ≠ 0, vuelve a empezar y reproduce su animación (en Flash,
	# gotoAndPlay(0) va al primer fotograma). Hasta el hito 7 se ajustaba antes de comparar, y el
	# clip se quedaba parado en el 1, sin animación (visto en tu equipo, 2026-11-26).
	if state.get_current_frame() != frame:
		state.goto_and_play(clampi(frame, 1, state.get_total_frames()))
	state.visible = true


func _on_mouse_down() -> void:
	_show_state(_down_mc)
	if _over_mc != null:
		_over_mc.goto_and_stop(1)
	if _out_mc != null:
		_out_mc.goto_and_stop(_total_frames)
	if not click_sound_id.is_empty():
		AudioManager.play_sfx(click_sound_id)


func _on_roll_over() -> void:
	var frame := 1
	if _out_mc != null:
		frame = _out_mc.get_total_frames() - _out_mc.get_current_frame()
	_show_state(_over_mc, frame)
	if not out_sound_id.is_empty():
		AudioManager.stop_sfx(out_sound_id)
	if not over_sound_id.is_empty():
		AudioManager.stop_sfx(over_sound_id)
		AudioManager.play_sfx(over_sound_id)


func _on_mouse_up() -> void:
	if _over_mc == null:
		return
	_show_state(_out_mc, _mirrored_out_frame())


func _on_roll_out() -> void:
	if _over_mc == null:
		return
	var frame := _mirrored_out_frame()
	if frame < _total_frames and _out_mc != null:
		_show_state(_out_mc, frame)
		_watch_out()
	else:
		_show_state(_up_mc)
	if not out_sound_id.is_empty():
		AudioManager.play_sfx(out_sound_id)


## Fotograma de out_mc simétrico al de over_mc (OnMouseUp y OnRollOut).
func _mirrored_out_frame() -> int:
	var frame := _over_mc.get_total_frames() - _over_mc.get_current_frame()
	if frame == _total_frames - 1:
		frame += 1
	return frame


func _watch_out() -> void:
	if _watching_out or not is_inside_tree():
		return
	_watching_out = true
	get_tree().process_frame.connect(_on_out_enter_frame)


func _stop_watching_out() -> void:
	if not _watching_out:
		return
	_watching_out = false
	if is_inside_tree() and get_tree().process_frame.is_connected(_on_out_enter_frame):
		get_tree().process_frame.disconnect(_on_out_enter_frame)


## Cuando out_mc llega a su último fotograma, vuelve al reposo (OnOutEnterFrame).
func _on_out_enter_frame() -> void:
	if _out_mc == null or _out_mc.get_current_frame() == _out_mc.get_total_frames():
		_show_state(_up_mc)


static func _set_text(holder: FlashClip, value: String) -> bool:
	if holder == null:
		return false
	var container := holder.get_clip(TEXT_CONTAINER_NAME)
	if container == null:
		return false
	var text := container.get_text(TEXT_NAME)
	if text == null:
		return false
	text.text = value
	return true
