class_name WatchSelectionScreen
extends ScreenWidget
## Selección de reloj: porta ui.UIWatchSelectionScreen del original (hito 6, parte 2; D-051).
##
## Los relojes en sus huecos y, en la muñeca, el que se mira o el elegido. Al aceptar, el reloj
## elegido pasa al jugador ([method Progression.set_watch]), el mapa lo muestra y se guarda la
## partida (D-052). Cerrar no cambia nada.
##
## Diferencias con el original, a propósito:
## - Cada hueco muestra el reloj de los datos que le toca por orden
##   ([method AlienRegistry.get_watches]); el original usaba el nombre del hueco (Watch1…) como id.
##   El arte de cada reloj es una pieza de sus datos (D-047).

const CLOSE_BUTTON: String = "close_btn"
const ACCEPT_BUTTON: String = "accept_btn"
const WATCH_CONTAINER: String = "watchContainer"
const WRIST_WATCH: String = "wrist/watch"
const HIT_AREA: StringName = &"hitArea_mc"
const EVENT_WATCH_OUT_END: StringName = &"watchOutEnd"

## Reloj elegido en la pantalla (_watchSelected).
var _watch_selected: StringName = &""
## Hueco (clip WatchN) → reloj que muestra, en orden.
var _slot_watches: Dictionary[FlashClip, StringName] = {}
## Zona activa de cada hueco → su clip.
var _slot_areas: Dictionary[FlashButton, FlashClip] = {}


func _construct() -> void:
	_initialize()
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"


## Huecos y relojes, y el aviso del final de la animación de salida de cada hueco (Initialize).
func _initialize() -> void:
	var container := get_clip(WATCH_CONTAINER)
	var watches := AlienRegistry.get_watches()
	var slot := 1
	var slot_clip := container.get_clip(StringName("Watch%d" % slot)) if container != null else null
	while slot_clip != null:
		if slot <= watches.size():
			_slot_watches[slot_clip] = watches[slot - 1].id
			var area := slot_clip.get_child_by_name(HIT_AREA)
			if area != null:
				var button := FlashButton.attach(area)
				set_area_active(button, false)
				_slot_areas[button] = slot_clip
			add_clip_listener(slot_clip, EVENT_WATCH_OUT_END, _on_watch_out_end.bind(slot_clip))
		else:
			slot_clip.visible = false
		slot += 1
		slot_clip = container.get_clip(StringName("Watch%d" % slot))


func _on_watch_out_end(slot_clip: FlashClip) -> void:
	slot_clip.goto_and_stop(&"selected" if _slot_watches.get(slot_clip, &"") == _watch_selected else &"idle")


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	var player_watch := _player_watch()
	for area: FlashButton in _slot_areas:
		var slot_clip := _slot_areas[area]
		slot_clip.goto_and_stop(&"selected" if _slot_watches[slot_clip] == player_watch else &"idle")
		set_area_active(area, true)
		add_listener(area.hovered, _on_over_watch.bind(slot_clip))
		add_listener(area.unhovered, _on_out_watch.bind(slot_clip))
		add_listener(area.pressed, _on_watch_click.bind(slot_clip))
	_watch_selected = player_watch


func _on_watch_click(slot_clip: FlashClip) -> void:
	var previous := _slot_of(_watch_selected)
	if previous != null:
		previous.goto_and_stop(&"idle")
	_watch_selected = _slot_watches[slot_clip]
	_show_on_wrist(_watch_selected)
	slot_clip.goto_and_stop(&"selected")
	AudioManager.play_sfx(&"WatchSelectedSnd")


func _on_out_watch(slot_clip: FlashClip) -> void:
	if _slot_watches[slot_clip] != _watch_selected:
		slot_clip.goto_and_play(&"out")
	_show_on_wrist(_watch_selected)


func _on_over_watch(slot_clip: FlashClip) -> void:
	if _slot_watches[slot_clip] != _watch_selected:
		AudioManager.play_sfx(&"RollOverWatchSnd")
		slot_clip.goto_and_play(&"over")
	_show_on_wrist(_slot_watches[slot_clip])


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	for area: FlashButton in _slot_areas:
		var slot_clip := _slot_areas[area]
		set_area_active(area, false)
		remove_listener(area.hovered, _on_over_watch.bind(slot_clip))
		remove_listener(area.unhovered, _on_out_watch.bind(slot_clip))
		remove_listener(area.pressed, _on_watch_click.bind(slot_clip))


## Aceptar: el reloj elegido pasa al jugador y al mapa, y se guarda la partida.
func _on_accept_button_click() -> void:
	var profile := GameState.profile
	if profile != null and Progression.set_watch(profile, _watch_selected):
		GameState.save_game()
	_factory.map.update_player_watch()
	_flow.tutorial.step_complete(TutorialManager.STEP_WATCH_SELECTION)
	_remove_listeners_from_buttons()
	fade_out()


func _on_close_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func fade_in() -> void:
	_set_up()
	_factory.map.pop_up_open()
	super()


func show_faded_in() -> void:
	_set_up()
	_factory.map.pop_up_open()
	super()


func on_fade_out_over() -> void:
	super()
	if _flow.tutorial.is_active():
		_flow.tutorial.show_current_step()


## Relojes en sus huecos con su nombre, y en la muñeca el del jugador (SetUp).
func _set_up() -> void:
	for slot_clip: FlashClip in _slot_watches:
		var watch := AlienRegistry.get_watch(_slot_watches[slot_clip])
		slot_clip.goto_and_stop(&"idle")
		FlashArt.set_piece(slot_clip.get_child_by_name(&"watchBase"), watch.get_art(ArtRoles.WATCH_SELECTION_OPTION) if watch != null else "")
		var name_text := slot_clip.get_node_by_names("watchName/name_txt") as FlashText
		if name_text != null and watch != null:
			name_text.text = tr(watch.name_key)
	_show_on_wrist(_player_watch())
	view.get_child_by_name(CLOSE_BUTTON).visible = not _flow.tutorial.is_active()
	AudioManager.play_sfx(&"MapOpenTournamentSnd")


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_factory.map.pop_up_close()
	_remove_listeners_from_buttons()
	super()


## El teclado y el mando empiezan en el reloj elegido.
func get_default_focus() -> Control:
	for area: FlashButton in _slot_areas:
		if _slot_watches[_slot_areas[area]] == _watch_selected and not area.disabled:
			return area
	return super()


## Reloj elegido en la pantalla (para las pruebas).
func get_selected_watch() -> StringName:
	return _watch_selected


## Hueco que muestra un reloj, o null.
func _slot_of(watch_id: StringName) -> FlashClip:
	for slot_clip: FlashClip in _slot_watches:
		if _slot_watches[slot_clip] == watch_id:
			return slot_clip
	return null


func _show_on_wrist(watch_id: StringName) -> void:
	var watch := AlienRegistry.get_watch(watch_id)
	FlashArt.set_piece(get_clip(WRIST_WATCH), watch.get_art(ArtRoles.WATCH_SELECTION_WRIST) if watch != null else "")


static func _player_watch() -> StringName:
	return GameState.profile.watch_id if GameState.profile != null else &""
