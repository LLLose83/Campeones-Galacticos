class_name FirstAlienSelectionScreen
extends ScreenWidget
## Elección del primer alien en el tutorial: porta ui.UIFirstAlienSelection del original (hito 6,
## parte 4; D-051).
##
## Los aliens para elegir (firstAliensForSelection: Insectoid, Nosedeenian y Splixson) en sus
## huecos, cada uno animado con el logo de tu reloj, con su nombre y sus stats a nivel 1. Al elegir
## uno, la pantalla sale y se abre la confirmación ([FirstAlienConfirmationScreen]), que es la que
## lo da.
##
## Diferencias con el original, a propósito:
## - Los aliens salen de los datos ([member NewGameData.first_alien_choices]) y el retrato es una
##   pieza de arte de sus datos (D-047). El logo del Omnitrix del retrato toma el reloj del jugador
##   al crearse ([FlashOmnitrixLogo]).

const CLICK_BLOCKER: StringName = &"clickBlocker"
const SELECT_BUTTON: StringName = &"select_btn"

## Alien de cada hueco (alien1, alien2…) en orden; vacío si el hueco no tiene alien.
var _slot_aliens: Array[StringName] = []


func _construct() -> void:
	# En Flash, el clickBlocker visible tapa el ratón; aquí lo hace un botón sin función.
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null:
		FlashButton.attach(blocker, true)


func on_fade_in_over() -> void:
	super()
	_add_listeners_to_buttons()


func on_fade_out_over() -> void:
	super()
	_factory.first_alien_confirmation.fade_in()


func _add_listeners_to_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = false


func _remove_listeners_from_buttons() -> void:
	view.get_child_by_name(CLICK_BLOCKER).visible = true


func show_faded_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	super()


func fade_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	AudioManager.play_sfx(&"FirstAlienFadeInSnd")
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


## Cada hueco con su alien: nombre, retrato con tu reloj y stats a nivel 1, sin entrenar
## (SetUpScreen).
func _set_up_screen() -> void:
	_slot_aliens.clear()
	var choices := _choices()
	var slot := 1
	var option := view.get_clip(StringName("alien%d" % slot))
	while option != null:
		# Con menos aliens en los datos que huecos, los que sobran no se ven (el original los dejaba
		# con el arte de ejemplo de la SWF; con los datos del original no pasa).
		option.visible = slot <= choices.size()
		if option.visible:
			var alien := choices[slot - 1]
			_slot_aliens.append(alien.id)
			show_alien(self, option, alien, ArtRoles.FIRST_ALIEN_PICTURE)
			var button := option.get_child_by_name(SELECT_BUTTON) as FlashRolloutButton
			if button != null:
				add_listener(button.hit_area.pressed, _on_alien_chosen.bind(slot))
		slot += 1
		option = view.get_clip(StringName("alien%d" % slot))


## Ficha de un alien en [param option] (un clip con alienName, alienPicture y alienStats), con el
## retrato de su papel [param picture_role]: la usan esta pantalla y la confirmación. El original
## creaba un AlienInfo de nivel 1 sin XP ni entrenamiento (GetPlayer1AlienInfo con ceros).
static func show_alien(widget: ScreenWidget, option: FlashClip, alien: AlienData, picture_role: StringName) -> void:
	var name_text := option.get_node_by_names("alienName/alienName") as FlashText
	if name_text != null:
		name_text.text = widget.tr(alien.name_key).to_upper()
	# setOmnitrixIndex, gotoAndStop("clear") y gotoAndStop(alien): el retrato vuelve a empezar y su
	# logo toma el reloj del jugador.
	var picture := option.get_clip(&"alienPicture")
	if picture != null:
		FlashOmnitrixLogo.set_watch(picture, GameState.profile.watch_id if GameState.profile != null else &"")
		FlashArt.set_piece(picture, alien.get_art(picture_role), true)
	var stats_clip := option.get_clip(&"alienStats")
	if stats_clip == null:
		return
	var formulas := AlienRegistry.formulas
	var stats := formulas.alien_stats(alien, formulas.alien_level(0), false)
	for code: StringName in AlienTrainingScreen.STATS:
		var stat := AlienTrainingScreen.STATS[code]
		widget.update_stat_bar(stats.get_base(stat) + stats.get_max_trained(stat), stats.get_base(stat),
			stats_clip.get_clip(StringName("%s_value" % code)), stats_clip.get_clip(StringName("%sBar" % code)))


## Elegido el alien del hueco [param slot] (desde 1): pasa a la confirmación (OnAlienChosen).
func _on_alien_chosen(slot: int) -> void:
	# El clickBlocker visible tapa los botones también para el teclado y el mando.
	if view.get_child_by_name(CLICK_BLOCKER).visible or slot < 1 or slot > _slot_aliens.size():
		return
	_factory.first_alien_confirmation.alien_selected = _slot_aliens[slot - 1]
	fade_out()


## El teclado y el mando empiezan en el botón del primer alien. Sin nada que pulsar (clickBlocker
## visible), no enfocan nada.
func get_default_focus() -> Control:
	var blocker := view.get_child_by_name(CLICK_BLOCKER)
	if blocker != null and blocker.visible:
		return null
	var option := view.get_clip(&"alien1")
	var button := option.get_child_by_name(SELECT_BUTTON) as FlashRolloutButton if option != null else null
	if button != null and button.is_visible_in_tree():
		return button.hit_area
	return super()


## Aliens de los huecos (para las pruebas).
func get_slot_aliens() -> Array[StringName]:
	return _slot_aliens.duplicate()


static func _choices() -> Array[AlienData]:
	var result: Array[AlienData] = []
	var new_game := AlienRegistry.new_game
	if new_game == null:
		return result
	for alien: AlienData in new_game.first_alien_choices:
		if alien != null:
			result.append(alien)
	return result
