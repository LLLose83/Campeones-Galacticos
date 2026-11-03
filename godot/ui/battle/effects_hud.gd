class_name EffectsHud
extends RefCounted
## Iconos de los estados de un alien bajo sus barras (EffectsHUD del original; hito 5).
##
## Maneja el clip «effectsHUDPlayerN» del HUD de combate: cuatro huecos («effect1» a «effect4») con
## un icono cada uno y sus animaciones de entrada, de golpe (Veneno, Quemar y Regeneración vuelven a
## actuar) y de salida. Al pasar el ratón por un icono se ve el nombre del estado.
##
## Lleva la lista de estados que muestra ([method get_effects]); cada icono es el arte
## [constant ArtRoles.HUD_ICON] del efecto (D-047). Cada método que anima llama a su función al
## terminar, una sola vez.

## Icono de un hueco sin estado (el fotograma «none» del original).
const EMPTY_ICON: String = "res://assets/sprites/ui/battlehud/art/effect_icon/none.tscn"
const SLOTS: int = 4
## Altura del nombre del estado sobre los iconos, en unidades del escenario (−28 px).
const TOOLTIP_Y: float = -56.0
## Estados cuyo nombre sale en el cartel de efecto positivo; el resto, en el negativo.
const POSITIVE_EFFECTS: Array[StringName] = [&"HP_regeneration", &"Invulnerability"]

## El clip effectsHUDPlayerN.
var view: FlashClip

var _effects: Array[StringName] = []
## Estado que muestra cada hueco (puede ir por delante o por detrás de la lista durante las
## animaciones, como el fotograma del contenedor del original).
var _shown: Array[StringName] = []
var _slots: Array[FlashClip] = []
var _active_animations: int = 0
var _on_complete_update: Callable = Callable()
## Funciones que esperan a que termine la entrada de cada hueco.
var _enter_callbacks: Array[Callable] = []


func _init(effects_view: FlashClip) -> void:
	view = effects_view
	view.visible = false
	view.get_child_by_name(&"positive").visible = false
	view.get_child_by_name(&"negative").visible = false
	for number: int in range(1, SLOTS + 1):
		var slot := view.get_clip(StringName("effect%d" % number))
		_slots.append(slot)
		_shown.append(&"")
		_enter_callbacks.append(Callable())
		_show_in_slot(number - 1, &"")
		slot.flash_event.connect(_on_slot_event.bind(number - 1))
		# Solo informa: no se pulsa ni recibe el foco.
		var button := FlashButton.attach(slot.get_child_by_name(&"hitArea_mc"), true)
		button.hovered.connect(_on_mouse_over_effect.bind(number - 1))
		button.unhovered.connect(_on_mouse_out_effect)


## Estados que muestra, en orden.
func get_effects() -> Array[StringName]:
	return _effects.duplicate()


## Estado que muestra el hueco [param slot] (desde 0), o vacío.
func get_shown(slot: int) -> StringName:
	return _shown[slot]


## Quita todos los iconos (Reset), por ejemplo al caer el alien.
func reset() -> void:
	_effects.clear()
	_relocate_effects()


## Muestra los estados de la lista de efectos de un alien que entra (SetCurrentEffects).
func set_current_effects(effect_ids: Array[StringName]) -> void:
	_effects = effect_ids.duplicate()
	_relocate_effects()


## Añade un estado con su animación de entrada y llama a [param on_done] al acabar
## (ShowNewEffect). Si ya hay cuatro, no se ve y llama en el acto.
func show_new_effect(effect_id: StringName, on_done: Callable = Callable()) -> void:
	_effects.append(effect_id)
	view.visible = true
	var index := _effects.size() - 1
	if index >= SLOTS:
		if on_done.is_valid():
			on_done.call()
		return
	_show_in_slot(index, effect_id)
	_finish_enter(index)
	_enter_callbacks[index] = on_done
	_slots[index].goto_and_play(&"enter")


## Animación de golpe de los estados que vuelven a actuar (EffectsHitted).
func effects_hit(effect_ids: Array[StringName], on_done: Callable = Callable()) -> void:
	_on_complete_update = on_done
	_active_animations = effect_ids.size()
	if _active_animations <= 0:
		_check_state_complete()
		return
	for effect_id: StringName in effect_ids:
		var index := _effects.find(effect_id)
		if index != -1 and index < SLOTS:
			_slots[index].goto_and_play(&"affect")
		else:
			_active_animations -= 1
			_check_state_complete()


## Animación de salida de los estados que se van; al acabar, los demás se recolocan
## (EffectsGone).
func effects_gone(effect_ids: Array[StringName], on_done: Callable = Callable()) -> void:
	_on_complete_update = on_done
	_active_animations = effect_ids.size()
	if _active_animations <= 0:
		_check_state_complete()
		return
	for effect_id: StringName in effect_ids:
		var index := _effects.find(effect_id)
		if index != -1 and index < SLOTS:
			_slots[index].goto_and_play(&"exit")
		else:
			_active_animations -= 1
			_check_state_complete()
	for effect_id: StringName in effect_ids:
		_effects.erase(effect_id)


func _on_slot_event(event_name: StringName, index: int) -> void:
	match event_name:
		&"enterEnd":
			_finish_enter(index)
		&"hitEnd":
			_slots[index].goto_and_stop(&"idle")
			_active_animations -= 1
			_check_state_complete()
		&"exitEnd":
			_active_animations -= 1
			_slots[index].goto_and_stop(&"idle")
			_show_in_slot(index, &"")
			if _active_animations <= 0:
				_relocate_effects()
			_check_state_complete()


func _finish_enter(index: int) -> void:
	var callback := _enter_callbacks[index]
	_enter_callbacks[index] = Callable()
	if callback.is_valid():
		callback.call()


func _relocate_effects() -> void:
	for index: int in SLOTS:
		_show_in_slot(index, _effects[index] if index < _effects.size() else &"")
	view.visible = not _effects.is_empty()


func _show_in_slot(index: int, effect_id: StringName) -> void:
	_shown[index] = effect_id
	var container := _slots[index].get_child_by_name(&"effectContainer")
	var effect := AlienRegistry.get_effect(effect_id) if not effect_id.is_empty() else null
	FlashArt.set_piece(container, effect.get_art(ArtRoles.HUD_ICON) if effect != null else EMPTY_ICON)


func _check_state_complete() -> void:
	if _active_animations <= 0 and _on_complete_update.is_valid():
		var callback := _on_complete_update
		_on_complete_update = Callable()
		callback.call()


func _on_mouse_over_effect(index: int) -> void:
	var effect_id := _shown[index]
	if effect_id.is_empty():
		return
	var tooltip := view.get_clip(&"positive" if POSITIVE_EFFECTS.has(effect_id) else &"negative")
	tooltip.visible = true
	tooltip.position = Vector2(_slots[index].position.x, TOOLTIP_Y)
	tooltip.get_text(&"effectName_txt").text = effect_name(effect_id).to_upper()


func _on_mouse_out_effect() -> void:
	view.get_child_by_name(&"positive").visible = false
	view.get_child_by_name(&"negative").visible = false


## Nombre visible de un efecto (el texto Effect_<id> del original).
static func effect_name(effect_id: StringName) -> String:
	var effect := AlienRegistry.get_effect(effect_id)
	var key := effect.name_key if effect != null and not effect.name_key.is_empty() else StringName("Effect_" + effect_id)
	return TranslationServer.translate(key)
