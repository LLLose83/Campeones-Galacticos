class_name FlashTextFormat
extends RefCounted
## Formato de un texto dinámico de Flash (DefineEditText) y su Label equivalente (hito 5, D-046).
##
## Lee el texto inicial (HTML sencillo de Flash: <p align>, <font face size color>) y los atributos
## del campo, y prepara un Label con la fuente que sustituye a la del original (D-045). Flash deja
## un margen de 2 píxeles dentro de la caja del texto; el Label se coloca dentro de ese margen.

## Margen interior de los campos de texto de Flash, en píxeles de Flash.
const GUTTER: float = 2.0

var text: String = ""
var font_name: String = ""
## Tamaño en píxeles de Flash.
var size: float = 12.0
var color: Color = Color.BLACK
var align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
## Caja del texto en píxeles de Flash.
var bounds: Rect2 = Rect2()
var word_wrap: bool = false
var multiline: bool = false
var letter_spacing: float = 0.0


static func from_edit_text(character: FlashSwfModel.Character, model: FlashSwfModel) -> FlashTextFormat:
	var format := FlashTextFormat.new()
	var attributes := character.attributes
	format.bounds = character.bounds
	format.word_wrap = attributes.get("wordWrap", "false") == "true"
	format.multiline = attributes.get("multiline", "false") == "true"
	format.size = int(attributes.get("fontHeight", "240")) / 20.0
	format.color = character.text_color
	format.font_name = model.font_names.get(int(attributes.get("fontId", "-1")), "")
	format.align = _alignment(int(attributes.get("align", "0")))
	var initial: String = attributes.get("initialText", "")
	if attributes.get("html", "false") == "true":
		format._read_html(initial)
	else:
		format.text = initial
	return format


## Configura [param label] (hijo del nodo del texto, que lleva la matriz de Flash).
func configure_label(label: Label, fonts: FontCatalog) -> void:
	var scale := FlashTimelineCompiler.STAGE_SCALE
	label.position = (bounds.position + Vector2(GUTTER, GUTTER)) * scale
	label.size = Vector2(maxf(bounds.size.x - GUTTER * 2.0, 1.0), maxf(bounds.size.y - GUTTER * 2.0, 1.0)) * scale
	label.text = text
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if word_wrap else TextServer.AUTOWRAP_OFF
	label.clip_text = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var settings := LabelSettings.new()
	settings.font_size = maxi(roundi(size * scale), 1)
	settings.font_color = color
	if fonts != null:
		settings.font = fonts.get_font(font_name)
	label.label_settings = settings


func _read_html(html: String) -> void:
	var face := RegEx.create_from_string("face=\"([^\"]*)\"").search(html)
	if face != null:
		font_name = face.get_string(1)
	var size_match := RegEx.create_from_string("size=\"([0-9.]+)\"").search(html)
	if size_match != null:
		size = float(size_match.get_string(1))
	var color_match := RegEx.create_from_string("color=\"#([0-9a-fA-F]{6})\"").search(html)
	if color_match != null:
		color = Color.html(color_match.get_string(1))
	var align_match := RegEx.create_from_string("align=\"([a-z]+)\"").search(html)
	if align_match != null:
		match align_match.get_string(1):
			"center":
				align = HORIZONTAL_ALIGNMENT_CENTER
			"right":
				align = HORIZONTAL_ALIGNMENT_RIGHT
			"justify":
				align = HORIZONTAL_ALIGNMENT_FILL
			_:
				align = HORIZONTAL_ALIGNMENT_LEFT
	var spacing := RegEx.create_from_string("letterSpacing=\"(-?[0-9.]+)\"").search(html)
	if spacing != null:
		letter_spacing = float(spacing.get_string(1))
	var plain := html.replace("<br>", "\n").replace("<br/>", "\n").replace("</p><p", "</p>\n<p")
	plain = RegEx.create_from_string("<[^>]*>").sub(plain, "", true)
	text = plain.replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&apos;", "'").replace("&amp;", "&")


static func _alignment(value: int) -> HorizontalAlignment:
	match value:
		1:
			return HORIZONTAL_ALIGNMENT_RIGHT
		2:
			return HORIZONTAL_ALIGNMENT_CENTER
		3:
			return HORIZONTAL_ALIGNMENT_FILL
	return HORIZONTAL_ALIGNMENT_LEFT
