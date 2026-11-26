class_name FirstAlienConfirmationScreen
extends ScreenWidget
## Confirmación del primer alien en el tutorial: porta ui.UIFirstAlienConfirmation del original
## (hito 6, parte 4; D-051).
##
## «TU SELECCIÓN ES» con el alien elegido en [FirstAlienSelectionScreen], animado con el logo de tu
## reloj y con sus stats. Al pulsar su botón, el alien pasa a ser tuyo ([method Progression.add_alien]),
## se guarda la partida (D-052) y el tutorial sigue con la pelea rápida. Como en el original, no se
## puede volver atrás.
##
## Diferencias con el original, a propósito:
## - El retrato es una pieza de arte de los datos del alien (D-047).

const CLICK_BLOCKER: StringName = &"clickBlocker"
const ALIEN: StringName = &"alien"
const SELECT_BUTTON: String = "alien/select_btn"
const TITLE: String = "alienName/firstAlienConfirmationTitle"

## Alien elegido en la pantalla anterior (alienSelected).
var alien_selected: StringName = &""


func _construct() -> void:
	# En Flash, el clickBlocker visible tapa el ratón; aquí lo hace un botón sin función.
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null:
		FlashButton.attach(blocker, true)
	# «TU SELECCION ES» cabe en una línea en el original; con la fuente sustituta, el «ES» bajaba.
	var title := get_text(TITLE)
	if title != null:
		title.fit_on_one_line()


func on_fade_in_over() -> void:
	super()
	_add_listeners_to_buttons()


func on_fade_out_over() -> void:
	super()
	_flow.tutorial.show_current_step()


func _add_listeners_to_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = false


func _remove_listeners_from_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = true


func show_faded_in() -> void:
	_set_up_screen()
	super()


func fade_in() -> void:
	_set_up_screen()
	AudioManager.play_sfx(&"FirstAlienConfirmationFadeInSnd")
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_factory.map.pop_up_close()
	_remove_listeners_from_buttons()
	super()


## El alien elegido con su nombre, su retrato con tu reloj y sus stats (SetUpScreen).
func _set_up_screen() -> void:
	var alien := AlienRegistry.get_alien(alien_selected)
	var option := view.get_clip(ALIEN)
	if alien == null or option == null:
		GameLog.warning("FirstAlienConfirmationScreen: no hay alien elegido que mostrar («%s»)." % alien_selected)
		return
	FirstAlienSelectionScreen.show_alien(self, option, alien, ArtRoles.FIRST_ALIEN_CONFIRMATION_PICTURE)
	add_listener(get_button(SELECT_BUTTON).hit_area.pressed, _on_alien_chosen)


## Confirmado: el alien es tuyo, se guarda la partida y el tutorial termina el paso (OnAlienChosen).
func _on_alien_chosen() -> void:
	# El clickBlocker visible tapa el botón también para el teclado y el mando.
	if view.get_child_by_name(CLICK_BLOCKER).visible:
		return
	var profile := GameState.profile
	var alien := AlienRegistry.get_alien(alien_selected)
	if profile != null and Progression.add_alien(profile, alien):
		GameState.save_game()
	_flow.tutorial.step_complete(TutorialManager.STEP_ALIEN_SELECTION)
	fade_out()


## El teclado y el mando empiezan en el botón de confirmar. Sin nada que pulsar (clickBlocker
## visible), no enfocan nada.
func get_default_focus() -> Control:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null and blocker.visible:
		return null
	var button := view.get_node_by_names(SELECT_BUTTON) as FlashRolloutButton
	if button != null and button.is_visible_in_tree():
		return button.hit_area
	return super()
