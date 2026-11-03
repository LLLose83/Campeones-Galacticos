class_name FlashTextFormat
extends RefCounted
## Formato de un texto dinámico de Flash (DefineEditText) y su Label equivalente (hito 5, D-046).
##
## Lee el texto inicial (HTML sencillo de Flash: <p align>, <font face size color letterSpacing>,
## <textformat leading>) y los atributos del campo, y prepara un Label con la fuente que sustituye a
## la del original (D-045), colocado como lo coloca Flash:
## - Flash deja un margen de 2 píxeles dentro de la caja, más los márgenes del campo.
## - La primera línea tiene la base a la altura del ascendente de la fuente original; el Label se
##   desplaza para que la base de la sustituta caiga en el mismo sitio.
## - Entre líneas hay ascendente + descendente de la original + el interlineado del campo.
## - El tamaño se multiplica por la escala de la sustituta del catálogo de fuentes, para que los
##   textos ocupen lo mismo que en el original.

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
## Espacio extra entre letras, en píxeles de Flash.
var letter_spacing: float = 0.0
## Interlineado del campo y márgenes, en píxeles de Flash.
var leading: float = 0.0
var left_margin: float = 0.0
var right_margin: float = 0.0
var indent: float = 0.0
## Ascendente y descendente de la fuente original, en fracciones del tamaño (0 = desconocidos: se
## usan los de la sustituta).
var ascent: float = 0.0
var descent: float = 0.0


static func from_edit_text(character: FlashSwfModel.Character, model: FlashSwfModel) -> FlashTextFormat:
	var format := FlashTextFormat.new()
	var attributes := character.attributes
	format.bounds = character.bounds
	format.word_wrap = attributes.get("wordWrap", "false") == "true"
	format.multiline = attributes.get("multiline", "false") == "true"
	format.size = int(attributes.get("fontHeight", "240")) / 20.0
	format.color = character.text_color
	var font_id := int(attributes.get("fontId", "-1"))
	format.font_name = model.font_names.get(font_id, "")
	format.align = _alignment(int(attributes.get("align", "0")))
	format.leading = int(attributes.get("leading", "0")) / 20.0
	format.left_margin = int(attributes.get("leftMargin", "0")) / 20.0
	format.right_margin = int(attributes.get("rightMargin", "0")) / 20.0
	format.indent = int(attributes.get("indent", "0")) / 20.0
	var initial: String = attributes.get("initialText", "")
	if attributes.get("html", "false") == "true":
		format._read_html(initial)
	else:
		format.text = initial
	var font := model.find_font(format.font_name)
	if font == null:
		font = model.characters.get(font_id) as FlashSwfModel.Character
	if font != null and font.font_ascent > 0.0:
		format.ascent = font.font_ascent
		format.descent = font.font_descent
	return format


## Configura [param label] (hijo del nodo del texto, que lleva la matriz de Flash).
## [param resource_id] da nombres fijos a sus recursos en la escena (la conversión debe dar
## siempre el mismo archivo).
func configure_label(label: Label, fonts: FontCatalog, resource_id: String = "") -> void:
	var scale := FlashTimelineCompiler.STAGE_SCALE
	var font: Font = fonts.get_font(font_name) if fonts != null else null
	var size_scale := fonts.get_size_scale(font_name) if fonts != null else 1.0
	var font_size := maxi(roundi(size * scale * size_scale), 1)
	var left := bounds.position.x + GUTTER + left_margin
	var width := bounds.size.x - GUTTER * 2.0 - left_margin - right_margin
	if not multiline:
		left += indent
		width -= indent
	var top := (bounds.position.y + GUTTER) * scale
	var settings := LabelSettings.new()
	if not resource_id.is_empty():
		settings.resource_scene_unique_id = resource_id
	settings.font_size = font_size
	settings.font_color = color
	if font != null and ascent > 0.0:
		top += ascent * size * scale - font.get_ascent(font_size)
		settings.line_spacing = ((ascent + descent) * size + leading) * scale - font.get_height(font_size)
	if font != null and not is_zero_approx(letter_spacing):
		var variation := FontVariation.new()
		if not resource_id.is_empty():
			variation.resource_scene_unique_id = resource_id + "_font"
		variation.base_font = font
		variation.spacing_glyph = roundi(letter_spacing * scale)
		font = variation
	settings.font = font
	label.position = Vector2(left * scale, top)
	label.size = Vector2(maxf(width, 1.0), maxf(bounds.size.y - GUTTER * 2.0, 1.0)) * scale
	label.text = text
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if word_wrap else TextServer.AUTOWRAP_OFF
	label.clip_text = false
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	var leading_match := RegEx.create_from_string("<textformat[^>]*leading=\"(-?[0-9.]+)\"").search(html)
	if leading_match != null:
		leading = float(leading_match.get_string(1))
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
