class_name PreloaderScreen
extends Node
## Pantalla de carga: el PreloaderAsset de game.swf y la carga de MainApp (StartPreloader,
## Preloader, OnExternalLoadProgress y OnCacheComplete; hito 6, D-051).
##
## El original cargaba aquí las SWF de todas las pantallas. Aquí se cargan, en segundo plano, las
## escenas convertidas de las pantallas, que quedan en memoria para que abrirlas después no tenga
## esperas. El porcentaje va de 1 a 99 mientras carga y a 100 al terminar, como en el original.

## Todas las escenas están cargadas (OnCacheComplete).
signal load_complete
## Terminó la animación de salida (evento AnimationEnd del clip).
signal animation_end

const SCENE: String = "res://assets/sprites/ui/screens/game/preloader_asset.tscn"
const PROGRESS_CLIP: StringName = &"progress_mc"
const PROGRESS_TEXT: StringName = &"progress_txt"
const LABEL_FADE_OUT: StringName = &"FadeOut"
const EVENT_ANIMATION_END: StringName = &"AnimationEnd"

## Vista: el clip de la pantalla de carga.
var view: FlashClip = null
## Escenas cargadas (ruta → recurso): quien use la pantalla de carga las conserva.
var loaded: Dictionary[String, Resource] = {}

var _paths: PackedStringArray = []
var _progress_mc: FlashClip = null
var _loading: bool = false


func _init() -> void:
	name = "Preloader"
	set_process(false)


## Muestra la pantalla de carga en [param layer] y empieza a cargar las escenas (StartPreloader).
func start(layer: Node, scene_paths: PackedStringArray) -> void:
	var scene := load(SCENE) as PackedScene
	if scene != null:
		view = scene.instantiate() as FlashClip
	if view != null:
		layer.add_child(view)
		view.goto_and_stop(1)
		_progress_mc = view.get_clip(PROGRESS_CLIP)
		if _progress_mc != null:
			_progress_mc.goto_and_stop(1)
	else:
		GameLog.warning("PreloaderScreen: falta la pantalla de carga (%s)." % SCENE)
	_paths = scene_paths
	for path: String in _paths:
		if not ResourceLoader.exists(path) or ResourceLoader.load_threaded_request(path) != OK:
			GameLog.error("PreloaderScreen: no se puede cargar %s." % path)
	_loading = true
	set_process(true)


## Reproduce la salida de la pantalla de carga; al terminar avisa con [signal animation_end].
func fade_out() -> void:
	if view == null or not view.has_label(LABEL_FADE_OUT):
		animation_end.emit()
		return
	ScreenWidget.add_clip_listener(view, EVENT_ANIMATION_END, _on_animation_end)
	view.goto_and_play(LABEL_FADE_OUT)


## Quita la pantalla de carga (MovieClipUtils.Remove).
func remove() -> void:
	if view != null:
		view.queue_free()
		view = null
	queue_free()


## Porcentaje cargado, de 0 a 100 (ExternalLoader.GetLoadedPercent).
func get_loaded_percent() -> float:
	if _paths.is_empty():
		return 100.0
	var total := 0.0
	for path: String in _paths:
		total += _path_progress(path)
	return 100.0 * total / _paths.size()


func _process(_delta: float) -> void:
	if not _loading:
		return
	# OnExternalLoadProgress: hasta que todo está cargado no pasa de 99.
	var percent := clampi(floori(get_loaded_percent()), 1, 99)
	_show_percent(percent)
	if _is_load_complete():
		_loading = false
		set_process(false)
		_show_percent(100)
		load_complete.emit()


func _show_percent(percent: int) -> void:
	if _progress_mc == null:
		return
	var text := _progress_mc.get_text(PROGRESS_TEXT)
	if text != null:
		text.text = "%02d" % percent if percent < 100 else "100"
	_progress_mc.goto_and_stop(clampi(percent, 1, _progress_mc.get_total_frames()))


## Lo cargado de una escena, de 0 a 1. Al terminar la guarda en [member loaded].
func _path_progress(path: String) -> float:
	if loaded.has(path):
		return 1.0
	var progress: Array = []
	match ResourceLoader.load_threaded_get_status(path, progress):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return float(progress[0]) if not progress.is_empty() else 0.0
		ResourceLoader.THREAD_LOAD_LOADED:
			loaded[path] = ResourceLoader.load_threaded_get(path)
			return 1.0
	# No existe o falló: no bloquea la carga (ya se avisó).
	loaded[path] = null
	return 1.0


func _is_load_complete() -> bool:
	for path: String in _paths:
		if not loaded.has(path):
			return false
	return true


func _on_animation_end() -> void:
	ScreenWidget.remove_clip_listener(view, EVENT_ANIMATION_END, _on_animation_end)
	animation_end.emit()
