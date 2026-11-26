class_name BadgeNotice
extends Node2D
## Aviso en pantalla de un logro conseguido (hito 6, parte 4; D-020 y D-054).
##
## El original no tenía este aviso: las insignias se veían en la web de Cartoon Network. Por eso
## lleva arte provisional, hecho con formas y colores: un panel que baja por arriba del escenario
## con una estrella, «¡LOGRO CONSEGUIDO!», el nombre del logro y su descripción, y vuelve a subir.
## Si llegan varios seguidos, salen de uno en uno. No tapa el ratón ni recibe el foco: el juego sigue
## mientras se ve.
##
## Escucha [signal EventBus.badge_earned]; las teclas de prueba lo muestran con [method show_badge].

## Empezó a verse el aviso de un logro.
signal notice_shown(badge_id: StringName)
## Terminó de verse (ya subió).
signal notice_finished(badge_id: StringName)

## Tamaño del panel, en unidades del escenario de 1700 × 1100 (D-028).
const PANEL_SIZE: Vector2 = Vector2(1080.0, 170.0)
## Distancia del panel al borde de arriba mientras se ve.
const TOP_MARGIN: float = 26.0
## Tiempos del aviso, en segundos: bajar, quedarse y subir.
const SLIDE_IN_SECONDS: float = 0.35
const HOLD_SECONDS: float = 3.5
const SLIDE_OUT_SECONDS: float = 0.3
## Sonido al aparecer (el de las ventanas de premio).
const SOUND_ID: StringName = &"Rewardfadein"
## Texto del título (texts_remake.csv).
const TITLE_KEY: StringName = &"BadgeNoticeTitle"
## Tamaños de letra del nombre y de la descripción; un texto que no cabe baja hasta el mínimo.
const NAME_FONT_SIZE: int = 52
const DESCRIPTION_FONT_SIZE: int = 34
const MIN_FONT_SIZE: int = 24
## Fuentes del original para el título y el nombre (THURSTON, la de los títulos) y para la
## descripción; el catálogo da su sustituta (D-045).
const TITLE_FONT: String = "THURSTON_erc"
const TEXT_FONT: String = "DIN Next LT Pro Medium Condensed"
## Colores provisionales: el verde del Omnitrix sobre un azul muy oscuro.
const BACKGROUND_COLOR: Color = Color(0.05, 0.1, 0.13, 0.94)
const BORDER_COLOR: Color = Color(0.48, 0.78, 0.19)
const TITLE_COLOR: Color = Color(0.6, 0.9, 0.25)
const NAME_COLOR: Color = Color(1.0, 1.0, 1.0)
const DESCRIPTION_COLOR: Color = Color(0.82, 0.88, 0.9)
const STAR_COLOR: Color = Color(1.0, 0.82, 0.2)

var _queue: Array[StringName] = []
var _current: StringName = &""
var _panel: Panel = null
var _title: Label = null
var _name: Label = null
var _description: Label = null
var _tween: Tween = null


func _init() -> void:
	name = "BadgeNotice"
	_build()


func _ready() -> void:
	if not EventBus.badge_earned.is_connected(show_badge):
		EventBus.badge_earned.connect(show_badge)
	if _current.is_empty() and not _queue.is_empty():
		_show_next()


func _exit_tree() -> void:
	if EventBus.badge_earned.is_connected(show_badge):
		EventBus.badge_earned.disconnect(show_badge)


## Muestra el aviso de un logro; si ya se ve otro, sale después.
func show_badge(badge_id: StringName) -> void:
	if AlienRegistry.get_badge(badge_id) == null:
		GameLog.warning("BadgeNotice: el logro «%s» no está en los datos." % badge_id)
		return
	_queue.append(badge_id)
	# Fuera del árbol no hay animación: el aviso espera a entrar.
	if _current.is_empty() and is_inside_tree():
		_show_next()


## true mientras se ve un aviso.
func is_showing() -> bool:
	return not _current.is_empty()


## Logro del aviso que se ve; vacío si ninguno.
func get_current_badge() -> StringName:
	return _current


## Avisos que esperan su turno.
func get_pending_count() -> int:
	return _queue.size()


## Textos del aviso que se ve: título, nombre y descripción (para las pruebas).
func get_texts() -> PackedStringArray:
	return PackedStringArray([_title.text, _name.text, _description.text])


## Etiquetas del título, el nombre y la descripción (para las pruebas).
func get_labels() -> Array[Label]:
	return [_title, _name, _description]


func _show_next() -> void:
	if _queue.is_empty():
		_current = &""
		_panel.visible = false
		return
	_current = _queue.pop_front()
	var badge := AlienRegistry.get_badge(_current)
	_title.text = tr(TITLE_KEY)
	_set_fitted_text(_name, tr(badge.name_key), NAME_FONT_SIZE)
	_set_fitted_text(_description, tr(badge.description_key), DESCRIPTION_FONT_SIZE)
	_panel.visible = true
	_panel.position = Vector2(_panel_x(), -PANEL_SIZE.y - 10.0)
	AudioManager.play_sfx(SOUND_ID)
	notice_shown.emit(_current)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, "position:y", TOP_MARGIN, SLIDE_IN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(HOLD_SECONDS)
	_tween.tween_property(_panel, "position:y", -PANEL_SIZE.y - 10.0, SLIDE_OUT_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.finished.connect(_on_notice_done.bind(_current))


func _on_notice_done(badge_id: StringName) -> void:
	notice_finished.emit(badge_id)
	_show_next()


static func _panel_x() -> float:
	return (StageFrame.STAGE_SIZE.x - PANEL_SIZE.x) / 2.0


## Arte provisional: panel con borde, estrella y tres textos.
func _build() -> void:
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = BACKGROUND_COLOR
	style.border_color = BORDER_COLOR
	style.set_border_width_all(5)
	style.set_corner_radius_all(22)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	style.shadow_size = 10
	_panel.add_theme_stylebox_override(&"panel", style)
	_panel.visible = false
	add_child(_panel)
	var star := Polygon2D.new()
	star.name = "Star"
	star.polygon = _star_points(Vector2(92.0, PANEL_SIZE.y / 2.0), 58.0, 25.0)
	star.color = STAR_COLOR
	_panel.add_child(star)
	var fonts := FontCatalog.load_default()
	_title = _add_label("Title", Vector2(180.0, 14.0), 34, TITLE_COLOR, fonts.get_font(TITLE_FONT) if fonts != null else null)
	_name = _add_label("BadgeName", Vector2(180.0, 50.0), NAME_FONT_SIZE, NAME_COLOR, fonts.get_font(TITLE_FONT) if fonts != null else null)
	_description = _add_label("Description", Vector2(180.0, 112.0), DESCRIPTION_FONT_SIZE, DESCRIPTION_COLOR, fonts.get_font(TEXT_FONT) if fonts != null else null)


func _add_label(label_name: String, label_position: Vector2, font_size: int, color: Color, font: Font) -> Label:
	var label := Label.new()
	label.name = label_name
	label.position = label_position
	label.size = Vector2(PANEL_SIZE.x - label_position.x - 30.0, font_size * 1.2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if font != null:
		label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	_panel.add_child(label)
	return label


## Pone [param text] en [param label] con el tamaño [param font_size] o, si no cabe en una línea, con
## el mayor que quepa hasta [constant MIN_FONT_SIZE] (y, si ni así, con puntos suspensivos).
static func _set_fitted_text(label: Label, text: String, font_size: int) -> void:
	label.text = text
	var font := label.get_theme_font(&"font")
	var fitted := font_size
	while fitted > MIN_FONT_SIZE and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fitted).x > label.size.x:
		fitted -= 1
	label.add_theme_font_size_override(&"font_size", fitted)


## true si el texto de [param label] cabe entero en su ancho (para las pruebas).
static func fits(label: Label) -> bool:
	var font := label.get_theme_font(&"font")
	var font_size := label.get_theme_font_size(&"font_size")
	return font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= label.size.x


## Puntos de una estrella de cinco puntas.
static func _star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index: int in 10:
		var radius := outer if index % 2 == 0 else inner
		var angle := -PI / 2.0 + index * PI / 5.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
