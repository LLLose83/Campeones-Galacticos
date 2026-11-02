class_name AlienViewImporter
extends RefCounted
## Importa las animaciones de combate de un alien desde su SWF (hito 4, D-041).
##
## Pasos, con los archivos de trabajo en <carpeta de trabajo>/aliens/<alien>/ (fuera del
## proyecto, D-008):
## 1. JPEXS convierte la SWF en XML y exporta su código (para leer los eventos de cada clip).
## 2. Se genera una SWF con todos los estados de AlienView seguidos y se renderiza a poca escala
##    para medir el lienzo que ocupan.
## 3. Se renderiza a escala 2 una vez sin el logo del Omnitrix (los fotogramas) y una vez por reloj
##    (8), con su logo (de ahí salen las capas del logo).
## 4. [AlienViewBuilder] crea las hojas, los SpriteFrames y el AlienViewData, y el alien de
##    res://data/aliens/ pasa a apuntar a él.

## Escala del render final: 2 = 1 píxel por unidad del escenario de 1700 × 1100 (D-022, D-028).
const ZOOM: float = 2.0
## Escala de la pasada que mide el lienzo.
const BOUNDS_ZOOM: float = 0.5
## Margen alrededor de lo medido, en unidades del escenario original (cubre el redondeo).
const BOUNDS_MARGIN: float = 6.0
## Fotogramas extra para mantener parados los clips que hacen stop().
const PAD_FRAMES: int = 200
## Relojes del original (fotogramas Watch1…Watch8 del logo).
const WATCH_COUNT: int = 8

var alien_id: StringName = &""
## Prefijo de los archivos y nombre de las carpetas (el de la SWF en minúsculas: pyronite).
var file_prefix: String = ""
## Recibe mensajes de progreso mientras trabaja (opcional).
var progress: Callable = Callable()
var swf_path: String = ""
var work_dir: String = ""
var output_dir: String = ""
var jpexs_path: String = ""
## Procesos de JPEXS a la vez.
var threads: int = 2
## Repetir los renders aunque ya existan.
var force_render: bool = false
var messages: PackedStringArray = []
var written_files: PackedStringArray = []
var view: AlienViewData = null


## Hace todo el proceso. Devuelve true si terminó bien.
func run() -> bool:
	var prefix := file_prefix if not file_prefix.is_empty() else str(alien_id).to_snake_case()
	var alien_work := work_dir.path_join("aliens").path_join(prefix)
	DirAccess.make_dir_recursive_absolute(alien_work)
	var jpexs := Jpexs.find(jpexs_path)
	if not jpexs.is_valid():
		messages.append("No se encuentra JPEXS.")
		return false
	# 1. XML y código.
	var xml_path := alien_work.path_join(prefix + ".xml")
	if force_render or not FileAccess.file_exists(xml_path):
		if not jpexs.swf_to_xml(swf_path, xml_path):
			messages.append("JPEXS no pudo convertir %s en XML: %s" % [swf_path, jpexs.last_output])
			return false
	var scripts_dir := alien_work.path_join("codigo")
	if force_render or not DirAccess.dir_exists_absolute(scripts_dir.path_join("scripts")):
		if not jpexs.export_items("script", "as", swf_path, scripts_dir):
			messages.append("JPEXS no pudo exportar el código de %s: %s" % [swf_path, jpexs.last_output])
			return false
	var document := SwfDocument.load_file(xml_path)
	if document == null:
		messages.append("No se pudo leer %s." % xml_path)
		return false
	var source := AlienViewSource.analyze(document, scripts_dir.path_join("scripts"))
	messages.append_array(source.warnings)
	if not source.errors.is_empty():
		messages.append_array(source.errors)
		return false
	# 2. Lienzo.
	_progress("  %d estados, %d fotogramas por reloj. Midiendo el lienzo…" % [source.states.size(), source.get_total_frames()])
	var canvas := _measure_canvas(jpexs, source, alien_work)
	if not canvas.has_area():
		return false
	var origin := -canvas.position
	var stage := canvas.size
	# 3. Un render sin logo y uno por reloj.
	var jobs: Array[Dictionary] = []
	var frame_dirs: Dictionary[StringName, String] = {}
	var total := source.get_total_frames()
	var base_dir := alien_work.path_join("render_sin_logo")
	for watch: int in range(0, WATCH_COUNT + 1):
		var render_name := "render_sin_logo" if watch == 0 else "render_watch%d" % watch
		var frames_dir := alien_work.path_join(render_name)
		if watch > 0:
			frame_dirs[StringName("Watch%d" % watch)] = frames_dir
		if not force_render and _has_frames(frames_dir, total, stage * ZOOM):
			continue
		var render_xml := alien_work.path_join(render_name + ".xml")
		var bytes := source.build_render_xml(watch, origin, stage, PAD_FRAMES)
		if not _write(render_xml, bytes):
			return false
		jobs.append({"xml": render_xml, "swf": alien_work.path_join(render_name + ".swf"), "dir": frames_dir})
	if not jobs.is_empty():
		_progress("  Renderizando %d pasadas (lienzo de %d × %d px)…" % [jobs.size(), roundi(stage.x * ZOOM), roundi(stage.y * ZOOM)])
	if not _run_render_jobs(jobs):
		return false
	# 4. Recursos.
	_progress("  Creando hojas de sprites y recortes del logo…")
	var builder := AlienViewBuilder.new()
	builder.alien_id = alien_id
	builder.file_prefix = prefix
	builder.source = source
	builder.output_dir = output_dir
	builder.base_dir = base_dir
	builder.frame_dirs = frame_dirs
	builder.origin = origin * ZOOM
	view = builder.build()
	messages.append_array(builder.messages)
	written_files.append_array(builder.written_files)
	return view != null


func _progress(message: String) -> void:
	if progress.is_valid():
		progress.call(message)


## Renderiza a poca escala en un escenario grande y devuelve el rectángulo que ocupan todos los
## fotogramas, en coordenadas de AlienView (unidades del escenario original).
func _measure_canvas(jpexs: Jpexs, source: AlienViewSource, alien_work: String) -> Rect2:
	var half_size := 800.0
	for attempt: int in 3:
		var origin := Vector2(half_size, half_size)
		var stage := Vector2(half_size * 2.0, half_size * 1.5)
		var xml_path := alien_work.path_join("medida.xml")
		var swf := alien_work.path_join("medida.swf")
		var frames_dir := alien_work.path_join("medida")
		_clear_dir(frames_dir)
		if not _write(xml_path, source.build_render_xml(1, origin, stage, PAD_FRAMES)):
			return Rect2()
		if not jpexs.xml_to_swf(xml_path, swf) or not jpexs.export_frames(swf, frames_dir, BOUNDS_ZOOM):
			messages.append("JPEXS falló al medir el lienzo: %s" % jpexs.last_output)
			return Rect2()
		var used := Rect2i()
		var image_size := Vector2i.ZERO
		for frame: int in range(1, source.get_total_frames() + 1):
			var image := Image.load_from_file(frames_dir.path_join("%d.png" % frame))
			if image == null:
				messages.append("Falta el fotograma %d de la medida." % frame)
				return Rect2()
			image_size = image.get_size()
			var frame_used := image.get_used_rect()
			if frame_used.has_area():
				used = frame_used if not used.has_area() else used.merge(frame_used)
		if not used.has_area():
			messages.append("Las animaciones están vacías.")
			return Rect2()
		var touches_border := used.position.x <= 0 or used.position.y <= 0 or used.end.x >= image_size.x or used.end.y >= image_size.y
		if touches_border:
			half_size *= 2.0
			continue
		var top_left := Vector2(used.position) / BOUNDS_ZOOM - origin - Vector2(BOUNDS_MARGIN, BOUNDS_MARGIN)
		var bottom_right := Vector2(used.end) / BOUNDS_ZOOM - origin + Vector2(BOUNDS_MARGIN, BOUNDS_MARGIN)
		top_left = top_left.floor()
		bottom_right = bottom_right.ceil()
		return Rect2(top_left, bottom_right - top_left)
	messages.append("Las animaciones no caben en el escenario de medida.")
	return Rect2()


## Lanza los renders en paralelo (cada uno es un proceso de JPEXS).
func _run_render_jobs(jobs: Array[Dictionary]) -> bool:
	var ok := true
	var index := 0
	while index < jobs.size():
		var running: Array[Thread] = []
		var batch: Array[Dictionary] = []
		for i: int in maxi(threads, 1):
			if index >= jobs.size():
				break
			var job := jobs[index]
			index += 1
			var thread := Thread.new()
			thread.start(_render_job.bind(job))
			running.append(thread)
			batch.append(job)
		for i: int in running.size():
			var error: String = running[i].wait_to_finish()
			if not error.is_empty():
				messages.append(error)
				ok = false
	return ok


## Un render (se ejecuta en un hilo). Devuelve el error o "".
func _render_job(job: Dictionary) -> String:
	var jpexs := Jpexs.find(jpexs_path)
	var frames_dir: String = job["dir"]
	_clear_dir(frames_dir)
	if not jpexs.xml_to_swf(job["xml"], job["swf"]):
		return "JPEXS no pudo crear %s: %s" % [job["swf"], jpexs.last_output]
	if not jpexs.export_frames(job["swf"], frames_dir, ZOOM):
		return "JPEXS no pudo renderizar %s: %s" % [job["swf"], jpexs.last_output]
	return ""


## true si la carpeta ya tiene todos los fotogramas del tamaño esperado.
static func _has_frames(frames_dir: String, count: int, size: Vector2) -> bool:
	if not FileAccess.file_exists(frames_dir.path_join("%d.png" % count)):
		return false
	if FileAccess.file_exists(frames_dir.path_join("%d.png" % (count + 1))):
		return false
	var image := Image.load_from_file(frames_dir.path_join("1.png"))
	return image != null and image.get_size() == Vector2i(roundi(size.x), roundi(size.y))


func _write(path: String, bytes: PackedByteArray) -> bool:
	if bytes.is_empty():
		messages.append("No se pudo generar %s." % path)
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		messages.append("No se pudo escribir %s." % path)
		return false
	file.store_buffer(bytes)
	file.close()
	return true


## Borra los PNG de una carpeta (los renders anteriores) y la crea si no existe.
static func _clear_dir(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path)
	for file_name: String in DirAccess.get_files_at(path):
		if file_name.ends_with(".png"):
			DirAccess.remove_absolute(path.path_join(file_name))
