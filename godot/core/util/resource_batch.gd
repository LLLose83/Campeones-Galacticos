class_name ResourceBatch
extends RefCounted
## Carga un grupo de recursos en segundo plano y dice cuánto lleva: lo que hacía ExternalLoader en
## el original con las SWF de una pelea (hito 6, parte 3).
##
## [codeblock]
## var batch := ResourceBatch.new()
## batch.start(paths)
## # … cada fotograma:
## if batch.poll():
##     use(batch.loaded)
## [/codeblock]
## Los recursos cargados se guardan en [member loaded] (así se quedan en la caché de Godot mientras
## alguien conserve el lote). Una ruta que no existe o no se puede cargar no bloquea el lote: queda
## como null y se avisa en el registro.
##
## Godot no deja cancelar una carga en segundo plano, y cada petición queda viva hasta que alguien
## la recoge con [method ResourceLoader.load_threaded_get]; sin eso, al salir del juego avisa de
## objetos perdidos. Por eso lo que pidió un lote cancelado (o soltado a medias) se sigue mirando
## cada fotograma, se recoge al terminar y se tira. Si otro lote pide una de esas rutas antes, se
## la queda él.

## Recursos cargados (ruta → recurso; null si no se pudo).
var loaded: Dictionary[String, Resource] = {}

## Rutas que pidieron lotes cancelados y que aún no se recogieron (en todo el juego).
static var _abandoned: PackedStringArray = []

var _paths: PackedStringArray = []
## Rutas que este lote pidió y todavía no recogió.
var _requested: PackedStringArray = []
var _canceled: bool = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# Al borrarse no se pueden llamar sus funciones (self ya no vale): solo las estáticas.
		ResourceBatch._abandon(_requested)


## Empieza a cargar [param paths] (las repetidas o vacías se ignoran). Lo que quedara pendiente de
## una carga anterior del mismo lote se abandona.
func start(paths: PackedStringArray) -> void:
	_abandon_requests()
	_paths.clear()
	loaded.clear()
	_canceled = false
	for path: String in paths:
		if path.is_empty() or _paths.has(path):
			continue
		_paths.append(path)
		if _abandoned.has(path):
			# Ya se está cargando para un lote cancelado: la recoge este.
			_abandoned.remove_at(_abandoned.find(path))
			_requested.append(path)
		elif not ResourceLoader.exists(path):
			GameLog.warning("ResourceBatch: no existe %s." % path)
			loaded[path] = null
		elif ResourceLoader.has_cached(path):
			loaded[path] = ResourceLoader.load(path)
		elif ResourceLoader.load_threaded_request(path) != OK:
			GameLog.warning("ResourceBatch: no se puede cargar %s." % path)
			loaded[path] = null
		else:
			_requested.append(path)


## Rutas del lote.
func get_paths() -> PackedStringArray:
	return _paths


## Porcentaje cargado, de 0 a 100 (ExternalLoader.GetLoadedPercent).
func get_percent() -> float:
	if _paths.is_empty():
		return 100.0
	var total := 0.0
	for path: String in _paths:
		total += _progress(path)
	return 100.0 * total / _paths.size()


## Comprueba el avance y devuelve true cuando todo está cargado.
func poll() -> bool:
	if _canceled:
		return false
	var complete := true
	for path: String in _paths:
		if _progress(path) < 1.0 or not loaded.has(path):
			complete = false
	return complete


## Deja de esperar el lote (ExternalLoader.CancelCurrentLoads). Lo que ya se pidió termina de
## cargarse en segundo plano, se recoge y no se usa.
func cancel() -> void:
	_canceled = true
	loaded.clear()
	_abandon_requests()


func is_canceled() -> bool:
	return _canceled


## Lo cargado de una ruta, de 0 a 1. Al terminar, guarda el recurso en [member loaded].
func _progress(path: String) -> float:
	if loaded.has(path):
		return 1.0
	var progress: Array = []
	match ResourceLoader.load_threaded_get_status(path, progress):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return float(progress[0]) if not progress.is_empty() else 0.0
		ResourceLoader.THREAD_LOAD_LOADED:
			loaded[path] = ResourceLoader.load_threaded_get(path)
			_forget_request(path)
			return 1.0
		ResourceLoader.THREAD_LOAD_FAILED:
			# Recogerla también suelta la petición.
			ResourceLoader.load_threaded_get(path)
	_forget_request(path)
	GameLog.warning("ResourceBatch: falló la carga de %s." % path)
	loaded[path] = null
	return 1.0


func _forget_request(path: String) -> void:
	var index := _requested.find(path)
	if index >= 0:
		_requested.remove_at(index)


## Pasa lo que este lote pidió y no recogió a las peticiones abandonadas, que se recogen solas.
func _abandon_requests() -> void:
	ResourceBatch._abandon(_requested)
	_requested.clear()


## Añade [param paths] (pedidas y sin recoger) a las peticiones abandonadas y se asegura de que se
## miren cada fotograma.
static func _abandon(paths: PackedStringArray) -> void:
	if paths.is_empty():
		return
	for path: String in paths:
		if not _abandoned.has(path):
			_abandoned.append(path)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and not tree.process_frame.is_connected(_collect_abandoned):
		tree.process_frame.connect(_collect_abandoned)


## Recoge y tira las peticiones abandonadas que ya terminaron (cada fotograma, mientras quede
## alguna).
static func _collect_abandoned() -> void:
	for index: int in range(_abandoned.size() - 1, -1, -1):
		var path := _abandoned[index]
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_get(path)
		_abandoned.remove_at(index)
	if _abandoned.is_empty():
		var tree := Engine.get_main_loop() as SceneTree
		if tree != null and tree.process_frame.is_connected(_collect_abandoned):
			tree.process_frame.disconnect(_collect_abandoned)


## Peticiones abandonadas que todavía no se recogieron (para las pruebas).
static func get_abandoned_count() -> int:
	return _abandoned.size()
