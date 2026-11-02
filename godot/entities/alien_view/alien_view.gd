class_name AlienView
extends Node2D
## Un alien en pantalla (D-041): equivale a la clase AlienView del original.
##
## Reproduce las animaciones por la etiqueta del original (enter, idle, attack3…), muestra el logo
## del Omnitrix del reloj elegido y avisa del impacto y del final de cada animación, como hacían
## los eventos attackImpact, attackEnd, hitEnd… (DISEÑO §6.4 y §14.2). Solo es presentación: no
## sabe nada de las reglas del combate.
##
## El cuerpo se dibuja sin el logo del Omnitrix; el del reloj elegido va en tres capas encima, en el
## mismo fotograma (ver AlienViewData): LogoOver con mezcla normal, LogoAdd con mezcla aditiva y
## LogoSubtract con mezcla sustractiva.
##
## El nodo se coloca en los pies del alien. El rival se refleja con [member flipped].
## Sin animaciones (aliens sin arte, D-007) dibuja un marcador provisional con las mismas
## duraciones aproximadas, para que el combate funcione igual.

## Fotograma de impacto de un ataque (desde 1). Con dos impactos se emite en ambos; el combate
## aplica el golpe en el primero.
signal impact(label: StringName, frame: int)
## La animación lanzó su evento de fin (enterEnd, attackEnd, hitEnd, missEnd, outEnd o killEnd).
signal finished(label: StringName, end_event: StringName)

## Etiquetas de los estados del original (DISEÑO §14.2).
const LABELS: Array[StringName] = [
	&"enter", &"out", &"idle", &"idlePoison", &"attack1", &"attack2", &"attack3", &"attack4",
	&"hitted", &"killed", &"miss", &"defenseIdle", &"defend", &"poisonHitted",
]
## Etiquetas que se repiten.
const LOOPING_LABELS: Array[StringName] = [&"idle", &"idlePoison", &"defenseIdle"]
## Duración del marcador provisional, en fotogramas a 30 por segundo.
const PLACEHOLDER_FRAMES: int = 30
const PLACEHOLDER_IMPACT_FRAME: int = 15
const PLACEHOLDER_SIZE: Vector2 = Vector2(140.0, 300.0)

## Refleja el alien (el rival mira hacia la izquierda).
@export var flipped: bool = false:
	set(value):
		flipped = value
		scale.x = -absf(scale.x) if value else absf(scale.x)

var _view: AlienViewData = null
var _frames: SpriteFrames = null
var _watch: StringName = AlienViewData.DEFAULT_WATCH
var _label: StringName = &""
var _animation: AlienAnimationData = null
## Marcador provisional: nombre que se muestra y avance de su animación simulada.
var _placeholder_name: String = ""
var _placeholder_color: Color = Color.GRAY
var _placeholder_frame: float = 0.0
var _placeholder_playing: bool = false
## Durante [method seek] no se lanzan eventos.
var _seeking: bool = false

## Nodos hijos. Se buscan al usarlos, así [method setup] funciona antes de entrar en el árbol.
var _body: AnimatedSprite2D:
	get:
		if _body_node == null:
			_body_node = get_node("Body") as AnimatedSprite2D
			_body_node.frame_changed.connect(_on_frame_changed)
		return _body_node
var _logo_layers: Array[AnimatedSprite2D]:
	get:
		if _logo_nodes.is_empty():
			_logo_nodes = [get_node("LogoOver") as AnimatedSprite2D, get_node("LogoAdd") as AnimatedSprite2D, get_node("LogoSubtract") as AnimatedSprite2D]
		return _logo_nodes
var _body_node: AnimatedSprite2D = null
var _logo_nodes: Array[AnimatedSprite2D] = []


## Prepara el alien. [param view] puede ser null (marcador provisional); entonces
## [param placeholder_name] se muestra sobre él.
func setup(view: AlienViewData, watch_id: StringName = AlienViewData.DEFAULT_WATCH, placeholder_name: String = "") -> void:
	_view = view
	_placeholder_name = placeholder_name
	_placeholder_color = Color.from_hsv(float(absi(hash(placeholder_name)) % 360) / 360.0, 0.45, 0.8)
	_frames = view.load_frames() if view != null else null
	if view != null and _frames == null:
		GameLog.warning("AlienView: no se pudieron cargar los fotogramas de %s." % view.frames_path)
		_view = null
	_body.sprite_frames = _frames
	_body.centered = false
	if _view != null:
		_body.offset = -_view.origin
	for layer: AnimatedSprite2D in _logo_layers:
		layer.centered = false
		layer.offset = _body.offset
	_body.visible = _view != null
	set_watch(watch_id)
	_label = &""
	queue_redraw()


## Cambia el reloj (el logo del Omnitrix del pecho).
func set_watch(watch_id: StringName) -> void:
	_watch = watch_id
	var logo_frames := _view.load_watch_logo(watch_id) if _view != null else null
	for layer: AnimatedSprite2D in _logo_layers:
		layer.sprite_frames = logo_frames
		layer.visible = logo_frames != null
	_sync_logo()


func get_watch() -> StringName:
	return _watch


## true si tiene animaciones (no es un marcador provisional).
func has_view() -> bool:
	return _view != null


## Reproduce el estado con esta etiqueta del original desde su primer fotograma.
func play_label(label: StringName) -> void:
	_label = label
	if _view == null:
		_placeholder_frame = 0.0
		_placeholder_playing = true
		queue_redraw()
		return
	var animation_name := _view.get_animation_name(label)
	_animation = _view.get_animation(animation_name)
	if _animation == null:
		GameLog.warning("AlienView: no hay animación para la etiqueta \"%s\"." % label)
		return
	_body.play(animation_name)
	_body.frame = 0
	_sync_logo()


## Etiqueta que se está reproduciendo.
func get_label() -> StringName:
	return _label


## Datos de la animación de una etiqueta (null en el marcador provisional).
func get_animation_data(label: StringName) -> AlienAnimationData:
	return _view.get_animation_for_label(label) if _view != null else null


## Fotograma actual, empezando en 1.
func get_frame() -> int:
	if _view == null:
		return int(_placeholder_frame) + 1
	return _body.frame + 1


## Número de fotogramas de la animación actual.
func get_frame_count() -> int:
	if _view == null:
		return PLACEHOLDER_FRAMES
	return _animation.frame_count if _animation != null else 0


func is_playing() -> bool:
	return _placeholder_playing if _view == null else _body.is_playing()


## Pausa o reanuda la animación (visor).
func set_paused(paused: bool) -> void:
	if _view == null:
		_placeholder_playing = not paused
	elif paused:
		_body.pause()
	else:
		_body.play()


## Va a un fotograma (desde 1) sin lanzar eventos (visor).
func seek(frame_number: int) -> void:
	if _view == null:
		_placeholder_frame = float(clampi(frame_number, 1, PLACEHOLDER_FRAMES) - 1)
		queue_redraw()
		return
	_seeking = true
	_body.set_frame_and_progress(clampi(frame_number, 1, maxi(get_frame_count(), 1)) - 1, 0.0)
	_seeking = false
	_sync_logo()


## Velocidad de reproducción (1 = la del original).
func set_speed(speed: float) -> void:
	_body.speed_scale = speed


func _process(delta: float) -> void:
	if _view != null or not _placeholder_playing or _label == &"":
		return
	var previous := int(_placeholder_frame) + 1
	_placeholder_frame += delta * AlienViewData.FRAME_RATE * _body.speed_scale
	var current := int(_placeholder_frame) + 1
	if current == previous:
		return
	if _label.begins_with("attack") and previous < PLACEHOLDER_IMPACT_FRAME and current >= PLACEHOLDER_IMPACT_FRAME:
		impact.emit(_label, PLACEHOLDER_IMPACT_FRAME)
	if current > PLACEHOLDER_FRAMES:
		if LOOPING_LABELS.has(_label):
			_placeholder_frame = 0.0
		else:
			_placeholder_frame = float(PLACEHOLDER_FRAMES - 1)
			_placeholder_playing = false
			finished.emit(_label, _placeholder_end_event(_label))
	queue_redraw()


func _draw() -> void:
	if _view != null:
		return
	# Marcador provisional: sombra, cuerpo de color y nombre (D-007).
	var bounce := sin(_placeholder_frame / PLACEHOLDER_FRAMES * TAU) * 6.0
	draw_set_transform(Vector2(0.0, 0.0), 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, PLACEHOLDER_SIZE.x * 0.6, Color(0.0, 0.0, 0.0, 0.35))
	draw_set_transform(Vector2.ZERO)
	var body := Rect2(Vector2(-PLACEHOLDER_SIZE.x * 0.5, -PLACEHOLDER_SIZE.y + bounce), PLACEHOLDER_SIZE)
	draw_rect(body, _placeholder_color)
	draw_rect(body, Color.BLACK, false, 4.0)
	draw_circle(body.position + Vector2(PLACEHOLDER_SIZE.x * 0.5, PLACEHOLDER_SIZE.y * 0.35), 18.0, Color(0.1, 0.8, 0.2))
	if not _placeholder_name.is_empty():
		var font := ThemeDB.fallback_font
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(signf(scale.x), 1.0))
		draw_string(font, Vector2(-PLACEHOLDER_SIZE.x, -PLACEHOLDER_SIZE.y - 24.0), _placeholder_name, HORIZONTAL_ALIGNMENT_CENTER, PLACEHOLDER_SIZE.x * 2.0, 32)
		draw_set_transform(Vector2.ZERO)


func _on_frame_changed() -> void:
	_sync_logo()
	if _seeking or _animation == null or _body.animation != _animation.name:
		return
	var frame_number := _body.frame + 1
	if _animation.impact_frames.has(frame_number):
		impact.emit(_label, frame_number)
	if _animation.end_frame == frame_number:
		finished.emit(_label, _animation.end_event)


func _sync_logo() -> void:
	if _body.sprite_frames == null:
		return
	var layers := _logo_layers
	for index: int in layers.size():
		var layer := layers[index]
		var animation_name := AlienViewData.logo_animation(_body.animation, index)
		if layer.visible and layer.sprite_frames != null and layer.sprite_frames.has_animation(animation_name):
			layer.animation = animation_name
			layer.frame = _body.frame


static func _placeholder_end_event(label: StringName) -> StringName:
	match label:
		&"enter":
			return &"enterEnd"
		&"out":
			return &"outEnd"
		&"killed":
			return &"killEnd"
		&"miss":
			return &"missEnd"
		&"hitted", &"defend", &"poisonHitted":
			return &"hitEnd"
	return &"attackEnd"
