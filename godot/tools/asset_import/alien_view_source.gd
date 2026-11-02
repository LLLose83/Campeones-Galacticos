class_name AlienViewSource
extends RefCounted
## Lo que se necesita de la SWF de un alien para renderizar sus animaciones (hito 4, D-041).
##
## La clase AlienView del original tiene 14 fotogramas con etiqueta (enter, idle, attack1…). Cada
## uno coloca la sombra y el cuerpo del alien (inner_mc), dos clips que se animan solos. El código
## del juego salta a la etiqueta del estado y escucha los eventos del clip del cuerpo. Esta clase
## lee esos estados, la duración de cada uno y sus eventos, y genera la SWF que JPEXS renderiza:
## todos los estados seguidos en la línea de tiempo principal (ver [method build_render_xml]).

const ALIEN_VIEW_CLASS: String = "players.aliens.AlienView"
const LOGO_CLASS: String = "OmnitrixLogo"
## Evento del impacto de un ataque (el daño se muestra aquí, DISEÑO §6.4).
const IMPACT_EVENT: String = "attackImpact"


## Un objeto colocado en un estado: la sombra o el cuerpo.
class Placement:
	extends RefCounted
	var depth: int = 0
	var character_id: int = 0
	## Etiqueta PlaceObject que lo colocó (se copia tal cual al generar la SWF).
	var place_tag: SwfDocument.Tag = null
	## Matriz vigente (atributos de <matrix>, translate en twips).
	var matrix: Dictionary[String, String] = {}


## Un estado de AlienView (un fotograma con etiqueta).
class State:
	extends RefCounted
	## Etiqueta del original: enter, out, idle, idlePoison, attack1…attack4, hitted, killed, miss,
	## defenseIdle, defend, poisonHitted.
	var label: StringName = &""
	## Objetos en pantalla, de abajo arriba (el último es el cuerpo).
	var placements: Array[Placement] = []
	## Si coloca exactamente los mismos clips que un estado anterior, la etiqueta de ese estado.
	var alias_of: StringName = &""
	## Fotogramas que dura: hasta el stop() del cuerpo, o todos si se repite.
	var frame_count: int = 0
	## El cuerpo no se para: la animación se repite (idle, idlePoison, defenseIdle).
	var loops: bool = false
	## Fotogramas (desde 1) con el evento de impacto.
	var impact_frames: PackedInt32Array = []
	## Fotograma y nombre del evento de fin (enterEnd, attackEnd…); 0 y vacío si se repite.
	var end_frame: int = 0
	var end_event: StringName = &""
	## Primer fotograma de este estado en la línea de tiempo generada (desde 1).
	var timeline_start: int = 0

	func get_body() -> Placement:
		return placements[placements.size() - 1]

	func key() -> String:
		var parts: PackedStringArray = []
		for placement: Placement in placements:
			parts.append("%d:%d" % [placement.depth, placement.character_id])
		return ",".join(parts)


var document: SwfDocument = null
var alien_view_id: int = -1
var logo_ids: PackedInt32Array = []
var states: Array[State] = []
## Clips con código que se paran: id → primer fotograma con stop().
var stop_frames: Dictionary[int, int] = {}
## Problemas encontrados (si hay alguno, no se puede renderizar).
var errors: PackedStringArray = []
## Avisos (se puede renderizar).
var warnings: PackedStringArray = []


## Analiza la SWF de un alien a partir de su XML y de la carpeta de scripts que exporta JPEXS.
static func analyze(source_document: SwfDocument, scripts_dir: String) -> AlienViewSource:
	var source := AlienViewSource.new()
	source.document = source_document
	source._analyze(scripts_dir)
	return source


## Estados que hay que renderizar (sin los repetidos), en orden.
func get_unique_states() -> Array[State]:
	var result: Array[State] = []
	for state: State in states:
		if state.alias_of == &"":
			result.append(state)
	return result


## Fotogramas totales de la línea de tiempo generada.
func get_total_frames() -> int:
	var total := 0
	for state: State in get_unique_states():
		total += state.frame_count
	return total


## Crea el XML de la SWF que se renderiza: los estados únicos uno tras otro, con el logo del
## Omnitrix fijo en el fotograma [param watch_frame] (Watch1 = 1; 0 = sin logo), el origen de
## AlienView en [param origin] (unidades del escenario original) y un escenario de
## [param stage_size]. [param pad_frames] fotogramas extra mantienen parados los clips que hacen
## stop().
func build_render_xml(watch_frame: int, origin: Vector2, stage_size: Vector2, pad_frames: int) -> PackedByteArray:
	var replacements: Array[SwfDocument.Replacement] = []
	var total := get_total_frames()
	# Cabecera: número de fotogramas y escenario.
	var header := document.header.duplicate()
	header["frameCount"] = str(total)
	replacements.append(SwfDocument.Replacement.new(document.header_start, document.header_open_end, SwfDocument.element("swf", header, false)))
	var rect: Dictionary[String, String] = {
		"type": "RECT",
		"Xmax": str(roundi(stage_size.x * 20.0)),
		"Xmin": "0",
		"Ymax": str(roundi(stage_size.y * 20.0)),
		"Ymin": "0",
		"nbits": "20",
	}
	replacements.append(SwfDocument.Replacement.new(document.display_rect_start, document.display_rect_end, SwfDocument.element("displayRect", rect)))
	var last_show_frame: SwfDocument.Tag = null
	for tag: SwfDocument.Tag in document.tags:
		if tag.type == "SetBackgroundColorTag":
			# Sin color de fondo, JPEXS exporta los fotogramas con transparencia.
			replacements.append(SwfDocument.Replacement.new(tag.start, tag.end, ""))
		elif tag.type == "ShowFrameTag":
			last_show_frame = tag
	# Logo del Omnitrix con un solo fotograma: el del reloj, o vacío.
	for logo_id: int in logo_ids:
		if watch_frame <= 0:
			replacements.append_array(_empty_sprite(document.get_character(logo_id)))
		else:
			replacements.append_array(_freeze_sprite(document.get_character(logo_id), watch_frame, 0, true))
	# Clips que se paran: se cortan en su stop() y se alargan con fotogramas iguales.
	for character_id: int in stop_frames:
		replacements.append_array(_freeze_sprite(document.get_character(character_id), stop_frames[character_id], pad_frames, false))
	# Línea de tiempo principal.
	var timeline: PackedStringArray = []
	for state: State in get_unique_states():
		for placement: Placement in state.placements:
			timeline.append(_place_text(placement, origin))
		for i: int in state.frame_count:
			timeline.append(SwfDocument.SHOW_FRAME)
		for placement: Placement in state.placements:
			timeline.append(SwfDocument.element("item", {"type": "RemoveObject2Tag", "depth": str(placement.depth), "forceWriteAsLong": "false"}))
	if last_show_frame == null:
		errors.append("La SWF no tiene ShowFrame en la línea de tiempo principal.")
		return PackedByteArray()
	replacements.append(SwfDocument.Replacement.new(last_show_frame.start, last_show_frame.end, "\n".join(timeline)))
	return document.build(replacements)


func _analyze(scripts_dir: String) -> void:
	var views := document.find_class(ALIEN_VIEW_CLASS)
	if views.is_empty():
		errors.append("No hay ninguna clase %s." % ALIEN_VIEW_CLASS)
		return
	alien_view_id = views[0]
	logo_ids = document.find_class(LOGO_CLASS)
	if logo_ids.is_empty():
		warnings.append("No hay logo del Omnitrix (%s): el reloj no cambiará nada." % LOGO_CLASS)
	# Clips con código: dónde se paran.
	var scripts: Dictionary[int, FrameScripts] = {}
	for character_id: int in document.class_names:
		if character_id == alien_view_id or logo_ids.has(character_id) or not document.is_sprite(character_id):
			continue
		var frame_scripts := FrameScripts.load_class(scripts_dir, document.class_names[character_id])
		scripts[character_id] = frame_scripts
		var stop := frame_scripts.first_stop()
		if stop > 0:
			stop_frames[character_id] = stop
			if stop < document.get_character(character_id).get_frame_count():
				# Normal en algunas sombras; se respeta el stop() del original.
				pass
	_read_states(scripts)


## Simula la lista de visualización de AlienView fotograma a fotograma.
func _read_states(scripts: Dictionary[int, FrameScripts]) -> void:
	var view := document.get_character(alien_view_id)
	var display: Dictionary[int, Placement] = {}
	var label := &""
	var seen: Dictionary[String, StringName] = {}
	for tag: SwfDocument.Tag in view.sub_tags:
		if tag.type == "FrameLabelTag":
			label = StringName(tag.attributes.get("name", ""))
		elif tag.is_place_object():
			var depth := tag.get_int("depth")
			if tag.is_true("placeFlagHasCharacter"):
				var placement := Placement.new()
				placement.depth = depth
				placement.character_id = tag.get_int("characterId")
				placement.place_tag = tag
				placement.matrix = tag.matrix.duplicate()
				display[depth] = placement
			elif display.has(depth) and tag.is_true("placeFlagHasMatrix"):
				display[depth].matrix = tag.matrix.duplicate()
		elif tag.is_remove_object():
			display.erase(tag.get_int("depth"))
		elif tag.type == "ShowFrameTag":
			var state := State.new()
			state.label = label
			var depths := display.keys()
			depths.sort()
			for depth: int in depths:
				state.placements.append(display[depth])
			label = &""
			if state.label == &"" or state.placements.is_empty():
				warnings.append("Fotograma de AlienView sin etiqueta o vacío: se ignora.")
				continue
			var state_key := state.key()
			if seen.has(state_key):
				state.alias_of = seen[state_key]
			else:
				seen[state_key] = state.label
			_read_timing(state, scripts)
			states.append(state)
	var start := 1
	for state: State in get_unique_states():
		state.timeline_start = start
		start += state.frame_count
	for state: State in states:
		if state.alias_of != &"":
			state.timeline_start = _find_state(state.alias_of).timeline_start


func _read_timing(state: State, scripts: Dictionary[int, FrameScripts]) -> void:
	var body := state.get_body()
	var body_tag := document.get_character(body.character_id)
	if body_tag == null or body_tag.type != "DefineSpriteTag":
		state.frame_count = 1
		state.loops = true
		return
	var frame_scripts: FrameScripts = scripts.get(body.character_id, FrameScripts.new())
	var stop := frame_scripts.first_stop()
	state.loops = stop == 0
	state.frame_count = stop if stop > 0 else body_tag.get_frame_count()
	state.impact_frames = frame_scripts.frames_with_event(IMPACT_EVENT)
	for pair: Array in frame_scripts.all_events():
		var event_name: String = pair[1]
		if event_name.ends_with("End"):
			state.end_frame = int(pair[0])
			state.end_event = StringName(event_name)
	if not state.loops and state.end_frame == 0:
		warnings.append("El estado %s se para pero no lanza ningún evento de fin." % state.label)


func _find_state(label: StringName) -> State:
	for state: State in states:
		if state.label == label:
			return state
	return null


## Deja un sprite con su lista de visualización del fotograma [param frame] y, detrás, [param pad]
## fotogramas iguales. Con [param single] el sprite queda con un único fotograma (el logo).
func _freeze_sprite(sprite: SwfDocument.Tag, frame: int, pad: int, single: bool) -> Array[SwfDocument.Replacement]:
	var replacements: Array[SwfDocument.Replacement] = []
	if sprite == null or sprite.sub_tags_start < 0:
		return replacements
	var parts: PackedStringArray = []
	var shown := 0
	for tag: SwfDocument.Tag in sprite.sub_tags:
		if tag.type == "ShowFrameTag":
			shown += 1
			if shown >= frame:
				break
			if not single:
				parts.append(document.slice_text(tag.start, tag.end))
			continue
		if tag.type == "FrameLabelTag" and single:
			continue
		parts.append(document.slice_text(tag.start, tag.end))
	parts.append(SwfDocument.SHOW_FRAME)
	for i: int in pad:
		parts.append(SwfDocument.SHOW_FRAME)
	var frame_count := 1 if single else frame + pad
	var attributes := sprite.attributes.duplicate()
	attributes["frameCount"] = str(frame_count)
	replacements.append(SwfDocument.Replacement.new(sprite.start, sprite.open_end, SwfDocument.element("item", attributes, false)))
	replacements.append(SwfDocument.Replacement.new(sprite.sub_tags_start, sprite.sub_tags_end, "\n".join(parts) + "\n"))
	return replacements


## Deja un sprite con un único fotograma vacío (el logo en la pasada sin logo).
func _empty_sprite(sprite: SwfDocument.Tag) -> Array[SwfDocument.Replacement]:
	var replacements: Array[SwfDocument.Replacement] = []
	if sprite == null or sprite.sub_tags_start < 0:
		return replacements
	var attributes := sprite.attributes.duplicate()
	attributes["frameCount"] = "1"
	replacements.append(SwfDocument.Replacement.new(sprite.start, sprite.open_end, SwfDocument.element("item", attributes, false)))
	replacements.append(SwfDocument.Replacement.new(sprite.sub_tags_start, sprite.sub_tags_end, SwfDocument.SHOW_FRAME + "\n"))
	return replacements


## PlaceObject del estado, copiado del original con la matriz desplazada a [param origin].
func _place_text(placement: Placement, origin: Vector2) -> String:
	var tag := placement.place_tag
	# Sin matriz en el original (posición 0, 0) se crea una; tiene que ser un diccionario tipado
	# como el que espera SwfDocument.element.
	var matrix: Dictionary[String, String] = placement.matrix.duplicate()
	if matrix.is_empty():
		matrix = {"type": "MATRIX", "hasRotate": "false", "hasScale": "false", "nRotateBits": "0", "nScaleBits": "0"}
	matrix["translateX"] = str(int(matrix.get("translateX", "0")) + roundi(origin.x * 20.0))
	matrix["translateY"] = str(int(matrix.get("translateY", "0")) + roundi(origin.y * 20.0))
	matrix["nTranslateBits"] = "20"
	var matrix_text := SwfDocument.element("matrix", matrix)
	# Siempre se coloca de nuevo (no como modificación de un objeto anterior) y con matriz.
	var attributes := tag.attributes.duplicate()
	attributes["placeFlagHasMatrix"] = "true"
	attributes["placeFlagMove"] = "false"
	var opening := SwfDocument.element("item", attributes, false)
	if tag.open_end == tag.end:
		return opening + matrix_text + "</item>"
	if tag.matrix_start >= 0:
		return opening + document.slice_text(tag.open_end, tag.matrix_start) + matrix_text + document.slice_text(tag.matrix_end, tag.end)
	return opening + matrix_text + document.slice_text(tag.open_end, tag.end)
