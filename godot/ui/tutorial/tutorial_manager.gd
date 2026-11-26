class_name TutorialManager
extends RefCounted
## Tutorial del juego: porta tutorial.TutorialManager del original (hito 6, parte 4; DISEÑO §3.1).
##
## Lleva la partida nueva por sus 6 secciones: Ben da la bienvenida y pide elegir reloj, el primer
## alien, una pelea rápida, un entrenamiento y un torneo, y al final felicita. En qué paso está lo
## decide la lógica ([TutorialProgress]), que lo apunta en el perfil; esta clase muestra cada paso
## (los hijos de la escena convertida de tutorial.swf, uno por paso) en la capa del tutorial, abre la
## pantalla o activa el botón del mapa que toca, y guarda la partida al empezar cada sección (D-052).
## Las pantallas le preguntan en los mismos sitios que en el original.
##
## Diferencias con el original, a propósito:
## - Mientras Ben espera a que pulses aceptar, el ratón no llega a lo de debajo (en el original lo
##   tapaba la capa oscura del paso) y el teclado y el mando solo llegan a su botón ([TutorialStep]).

## Pasos del tutorial (constantes de TutorialManager): los de [TutorialProgress].
const STEP_INTRODUCTION: int = TutorialProgress.STEP_INTRODUCTION
const STEP_WATCH_SELECTION_INTRO: int = TutorialProgress.STEP_WATCH_SELECTION_INTRO
const STEP_WATCH_SELECTION: int = TutorialProgress.STEP_WATCH_SELECTION
const STEP_ALIEN_SELECTION_INTRO: int = TutorialProgress.STEP_ALIEN_SELECTION_INTRO
const STEP_ALIEN_SELECTION: int = TutorialProgress.STEP_ALIEN_SELECTION
const STEP_FIGHT_INTRO: int = TutorialProgress.STEP_FIGHT_INTRO
const STEP_FIGHT: int = TutorialProgress.STEP_FIGHT
const STEP_TRAINING_INTRO: int = TutorialProgress.STEP_TRAINING_INTRO
const STEP_TRAINING: int = TutorialProgress.STEP_TRAINING
const STEP_TRAINING_EMPTY: int = TutorialProgress.STEP_TRAINING_EMPTY
const STEP_TOURNAMENT_INTRO: int = TutorialProgress.STEP_TOURNAMENT_INTRO
const STEP_TOURNAMENT: int = TutorialProgress.STEP_TOURNAMENT
const STEP_CONGRATULATIONS: int = TutorialProgress.STEP_CONGRATULATIONS
const STEP_CONGRATULATIONS2: int = TutorialProgress.STEP_CONGRATULATIONS2
const STEP_NONE: int = TutorialProgress.STEP_NONE
## Escena convertida del tutorial (TutorialAsset de tutorial.swf): un hijo por paso.
const VIEW_SCENE: String = "res://assets/sprites/ui/screens/tutorial/tutorial_asset.tscn"

## Terminó el tutorial (para las pruebas y la depuración).
signal finished

var _flow: GameFlow = null
var _layer: Node2D = null
var _progress: TutorialProgress = TutorialProgress.new()
## Vista del tutorial (_view); null si no está activo.
var _view: FlashClip = null
var _blocker: Control = null
var _tutorial_step: TutorialStep = null


## Conecta el tutorial con el flujo del juego y su capa (LayerFactory.TUTORIAL).
func setup(flow: GameFlow, layer: Node2D) -> void:
	_flow = flow
	_layer = layer


## true si una partida nueva empieza con el tutorial (tutorial_active de config.xml).
func is_available() -> bool:
	var config := AlienRegistry.config
	return config != null and config.tutorial_enabled


## Prepara el tutorial para la partida en curso (Initialize): si no lo terminó, sigue en el primer
## paso de la sección guardada.
func initialize() -> void:
	_destroy()
	_progress = TutorialProgress.create(GameState.profile, is_available())
	if not _progress.is_active():
		return
	var scene := load(VIEW_SCENE) as PackedScene
	_view = scene.instantiate() as FlashClip if scene != null else null
	if _view == null:
		GameLog.error("TutorialManager: no se pudo cargar la vista del tutorial (%s)." % VIEW_SCENE)
		return
	_tutorial_step = TutorialStep.new()
	_tutorial_step.blocking_changed.connect(_on_blocking_changed)
	_tutorial_step.fade_out_over.connect(_on_step_fade_out_over)
	# El original la añadía a su capa al mostrar el primer paso; aquí queda en la capa desde el
	# principio, con todos los pasos ocultos, y se libera con ella.
	_view.name = "Tutorial"
	_layer.add_child(_view)
	_hide_steps()
	_blocker = Control.new()
	_blocker.name = "TutorialBlocker"
	_blocker.size = StageFrame.STAGE_SIZE
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.focus_mode = Control.FOCUS_NONE
	_blocker.visible = false
	_view.add_child(_blocker)
	_view.move_child(_blocker, 0)
	FlashButton.set_scope_blocked(_view, false)


func is_active() -> bool:
	return _progress.is_active()


func get_step() -> int:
	return _progress.get_step()


func get_section() -> int:
	return _progress.get_section()


## true si el tutorial está en ese paso (MustShow).
func must_show(step: int) -> bool:
	return _progress.must_show(step)


## Muestra el paso en el que está el tutorial (ShowCurrentStep): su vista, si tiene, y la pantalla o
## el botón del mapa que le toca.
func show_current_step() -> void:
	if not is_active() or _view == null:
		return
	_hide_steps()
	var steps := _view.get_timeline_children()
	var step := get_step()
	var step_view := steps[step] as FlashClip if step >= 0 and step < steps.size() else null
	if step_view != null:
		_tutorial_step.show(step_view)
	_show_tutorial()


## Lo que abre o activa cada paso (ShowTutorial).
func _show_tutorial() -> void:
	var factory := _flow.factory
	match get_step():
		STEP_WATCH_SELECTION:
			factory.watch_selection.fade_in()
		STEP_ALIEN_SELECTION:
			factory.first_alien_selection.fade_in()
		STEP_FIGHT_INTRO:
			factory.map.enable_quick_battle()
		STEP_TRAINING_INTRO:
			factory.map.enable_training()
		STEP_TOURNAMENT_INTRO:
			factory.map.enable_tournament()


## Da por hecho un paso si es el actual (StepComplete). Al empezar una sección se guarda la partida;
## al terminar la última, el tutorial desaparece y el mapa entrega los premios pendientes.
func step_complete(step: int) -> void:
	match _progress.step_complete(step):
		TutorialProgress.Advance.SECTION:
			GameState.save_game()
		TutorialProgress.Advance.FINISHED:
			GameState.save_game()
			_destroy()
			finished.emit()
			_flow.factory.map.check_new_rewards()


## Oculta lo que el tutorial tenga en pantalla (HideAll).
func hide_all() -> void:
	if not is_active() or _view == null:
		return
	_hide_steps()
	_tutorial_step.clear()


## true mientras un paso espera a que pulses su botón: lo de debajo no recibe el ratón, el teclado
## ni el mando ([ScreenFactory]).
func is_blocking() -> bool:
	return _view != null and _view.visible and _tutorial_step != null and _tutorial_step.is_blocking()


## Botón que recibe el foco del teclado y el mando mientras el tutorial tapa lo de debajo.
func get_default_focus() -> Control:
	return _tutorial_step.get_accept_area() if is_blocking() else null


## true si [param control] está en la vista del tutorial.
func contains(control: Node) -> bool:
	return _view != null and control != null and _view.is_ancestor_of(control)


## Vista del tutorial (para las pruebas); null si no está activo.
func get_view() -> FlashClip:
	return _view


## Vista del paso que se muestra (para las pruebas); null si ninguna.
func get_step_view() -> FlashClip:
	return _tutorial_step.get_view() if _tutorial_step != null else null


func _hide_steps() -> void:
	for step_view: Node2D in _view.get_timeline_children():
		step_view.visible = false


func _on_step_fade_out_over() -> void:
	step_complete(get_step())
	show_current_step()


func _on_blocking_changed() -> void:
	if _blocker != null:
		_blocker.visible = _tutorial_step.is_blocking()
	if _flow != null and _flow.factory != null:
		_flow.factory.update_focus_scopes()


## Quita la vista del tutorial (Destroy).
func _destroy() -> void:
	if _tutorial_step != null:
		_tutorial_step.clear()
		_tutorial_step = null
	if _view != null and is_instance_valid(_view):
		_view.visible = false
		_view.queue_free()
	_view = null
	_blocker = null
	if _flow != null and _flow.factory != null:
		_flow.factory.update_focus_scopes()
