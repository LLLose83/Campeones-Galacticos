class_name HudManager
extends Node
## HUD de la pelea por encima del de combate: el botón de salir, el del sonido y el cartel de
## pausa. Porta ui.HUDManager del original (hito 6, parte 3; D-051).
##
## Lo crea [GameFlow] en su capa del HUD, encima de la pelea y debajo de las pantallas. «Salir»
## avisa con «OnExitBtnClick»; la pelea se pausa y se abre la ventana de salir ([ExitScreen]).
##
## Diferencias con el original, a propósito:
## - Al ocultarse, el HUD también deja de responder al ratón. En el original solo se volvía
##   transparente.
## - El HUD de combate ([BattleHud]) va en la pantalla de combate, no dentro de este (en el original
##   iba en su BattleHUDContainer): se ve igual, debajo de estos botones.

const SCENE: String = "res://assets/sprites/ui/screens/hud/hud_asset.tscn"
const EXIT_BUTTON: String = "exit_btn"
const LABEL_IDLE: StringName = &"idle"
const LABEL_PAUSE: StringName = &"pause"
## Duración del fundido al mostrarse u ocultarse sin prisa (TweenLite de 1 s).
const FADE_SECONDS: float = 1.0

## Vista: el HUDAsset de hud.swf.
var view: FlashClip = null

var _flow: GameFlow = null
var _fade: Tween = null


## Crea la vista en [param layer] (Initialize): empieza oculta.
func initialize(flow: GameFlow, layer: Node) -> void:
	_flow = flow
	name = "HudManager"
	var scene := load(SCENE) as PackedScene
	view = scene.instantiate() as FlashClip if scene != null else null
	if view == null:
		GameLog.warning("HudManager: falta el HUD de la pelea (%s)." % SCENE)
		return
	layer.add_child(view)
	view.goto_and_stop(LABEL_IDLE)
	var exit := _exit_button()
	if exit != null:
		ScreenWidget.add_listener(exit.hit_area.pressed, _on_exit_button_click)
	hide_hud(true)


func _on_exit_button_click() -> void:
	_flow.on_game_event(&"OnExitBtnClick")


## Muestra el HUD (Show): de golpe con [param immediately] o con un fundido de un segundo. En el
## tutorial no hay botón de salir.
func show_hud(immediately: bool = false) -> void:
	if view == null:
		return
	_stop_fade()
	view.visible = true
	if immediately:
		view.modulate.a = 1.0
	else:
		_fade = view.create_tween()
		_fade.tween_property(view, "modulate:a", 1.0, FADE_SECONDS)
	var exit := view.get_child_by_name(EXIT_BUTTON)
	if exit != null:
		exit.visible = not _flow.tutorial.is_active()


## Oculta el HUD (Hide): de golpe con [param immediately] o con un fundido de un segundo.
func hide_hud(immediately: bool = false) -> void:
	if view == null:
		return
	_stop_fade()
	if immediately:
		view.modulate.a = 0.0
		view.visible = false
	else:
		_fade = view.create_tween()
		_fade.tween_property(view, "modulate:a", 0.0, FADE_SECONDS)
		_fade.finished.connect(func() -> void: view.visible = false)


## Cartel de pausa (OnPause).
func on_pause() -> void:
	if view != null:
		view.goto_and_stop(LABEL_PAUSE)


## Quita el cartel de pausa (OnResume).
func on_resume() -> void:
	if view != null:
		view.goto_and_stop(LABEL_IDLE)


## El HUD se ve (o se está mostrando).
func is_shown() -> bool:
	return view != null and view.visible and view.modulate.a > 0.0


func _exit_button() -> FlashRolloutButton:
	return view.get_node_by_names(EXIT_BUTTON) as FlashRolloutButton if view != null else null


func _stop_fade() -> void:
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = null
