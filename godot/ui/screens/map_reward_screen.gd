class_name MapRewardScreen
extends ScreenWidget
## Ventana de premio del mapa (XP, oro, carta, alien u objeto): porta ui.UIMapReward del original
## (hito 6, D-051).
##
## El mapa la prepara con el premio (set_up_…_won) y la abre. Al aceptar, el premio «vuela» hasta
## su sitio en el mapa (fxContainer) y, al llegar, el mapa actualiza el dato. La cara del alien, el
## icono del objeto y la carta son piezas de arte de sus datos (D-047).

const REWARD_ITEM: StringName = &"item"
const REWARD_ALIEN: StringName = &"alien"
const REWARD_MEDAL: StringName = &"medal"
const REWARD_GOLD: StringName = &"gold"
const REWARD_XP: StringName = &"xp"

const ACCEPT_BUTTON: String = "accept_btn"
const CLOSE_BUTTON: String = "close_btn"
const REWARDS_CONTAINER: StringName = &"rewardsContainer"
const FX_CONTAINER: StringName = &"fxContainer"
const DESCRIPTION: String = "descriptionMc/description"

## Lo que se llama al cerrarse la ventana (onConfirmation); se usa una sola vez.
var on_confirmation: Callable = Callable()

var _screen_type: StringName = &""
var _fx_container: FlashClip = null
## Al cerrar, el premio vuela hasta su sitio en el mapa (_showFX).
var _must_show_fx: bool = true


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"
	_fx_container = view.get_clip(FX_CONTAINER)
	if _fx_container != null:
		# En el archivo el contenedor está transparente; el original lo hace opaco al construirse.
		_fx_container.flash_set_alpha(1.0)


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _on_update_xp() -> void:
	AudioManager.play_sfx(&"MapRewardLandedSnd")
	_factory.map.update_player_xp(true)


func _on_update_medals() -> void:
	AudioManager.play_sfx(&"MapRewardLandedSnd")
	_factory.map.update_player_medals()


func _on_update_gold() -> void:
	AudioManager.play_sfx(&"MapRewardLandedSnd")
	_factory.map.update_player_gold()


func _on_update_alien() -> void:
	AudioManager.play_sfx(&"MapRewardLandedSnd")


func _on_update_item() -> void:
	AudioManager.play_sfx(&"MapRewardLandedSnd")


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _on_accept_button_click() -> void:
	fade_out()
	if _must_show_fx:
		_show_fx()


func _on_close_button_click() -> void:
	fade_out()
	if _must_show_fx:
		_show_fx()


## Lanza el premio hacia su sitio en el mapa (ShowFX).
func _show_fx() -> void:
	if _fx_container == null:
		return
	for child: Node2D in _fx_container.get_timeline_children():
		child.visible = false
	var fx := _fx_container.get_clip(_screen_type)
	if fx != null:
		_fx_container.visible = true
		add_clip_listener(_fx_container, &"updateGold", _on_update_gold)
		add_clip_listener(_fx_container, &"updateMedals", _on_update_medals)
		add_clip_listener(_fx_container, &"updateXP", _on_update_xp)
		add_clip_listener(_fx_container, &"updateAlien", _on_update_alien)
		add_clip_listener(_fx_container, &"updateItem", _on_update_item)
		fx.visible = true
		fx.goto_and_play(2)
	AudioManager.play_sfx(&"MapRewardFlySnd")


func on_fade_out_over() -> void:
	super()
	if on_confirmation.is_valid():
		var confirmation := on_confirmation
		on_confirmation = Callable()
		confirmation.call()


## Prepara la ventana para un objeto ganado.
func set_up_item_won(item_id: StringName, show_fx: bool = true) -> void:
	var option := _set_up(REWARD_ITEM, show_fx)
	if option == null:
		return
	var item := AlienRegistry.get_item(item_id)
	FlashArt.set_piece(option.get_child_by_name(&"icon"), item.get_art(ArtRoles.MAP_REWARD_ITEM) if item != null else "")
	_set_description(option, tr("Item_%s_Name" % item_id).to_upper())


## Prepara la ventana para un alien ganado.
func set_up_alien_won(alien_id: StringName, show_fx: bool = true) -> void:
	var option := _set_up(REWARD_ALIEN, show_fx)
	if option == null:
		return
	var alien := AlienRegistry.get_alien(alien_id)
	FlashArt.set_piece(option.get_child_by_name(&"face"), alien.get_art(ArtRoles.MAP_REWARD_FACE) if alien != null else "")
	_set_description(option, tr("%sName" % alien_id).to_upper())


## Prepara la ventana para el oro ganado.
func set_up_gold_won(amount: int, show_fx: bool = true) -> void:
	var option := _set_up(REWARD_GOLD, show_fx)
	if option != null:
		_set_description(option, str(amount))


## Prepara la ventana para una carta de héroe (medalla) ganada.
func set_up_medal_won(card_id: StringName, show_fx: bool = true) -> void:
	var option := _set_up(REWARD_MEDAL, show_fx)
	if option == null:
		return
	var tournament := AlienRegistry.get_tournament_by_card(card_id)
	FlashArt.set_piece(option.get_child_by_name(&"icon"), tournament.get_art(ArtRoles.MAP_REWARD_CARD) if tournament != null else "")
	_set_description(option, tr("%sName" % card_id).to_upper())


## Prepara la ventana para la XP de jugador ganada.
func set_up_xp_won(amount: int, show_fx: bool = true) -> void:
	var option := _set_up(REWARD_XP, show_fx)
	if option != null:
		_set_description(option, str(amount))


## Lo común de los set_up_…_won: tipo de premio y su opción visible. Devuelve el clip de la opción.
func _set_up(screen_type: StringName, show_fx: bool) -> FlashClip:
	_must_show_fx = show_fx
	_screen_type = screen_type
	_hide_all_options()
	var container := view.get_clip(REWARDS_CONTAINER)
	var option := container.get_clip(screen_type) if container != null else null
	if option == null:
		GameLog.warning("MapRewardScreen: la vista no tiene la opción «%s»." % screen_type)
		return null
	option.visible = true
	return option


static func _set_description(option: FlashClip, value: String) -> void:
	var description := option.get_node_by_names(DESCRIPTION) as FlashText
	if description != null:
		description.text = value


func _hide_all_options() -> void:
	var container := view.get_clip(REWARDS_CONTAINER)
	if container == null:
		return
	for child: Node2D in container.get_timeline_children():
		child.visible = false


func fade_in() -> void:
	AudioManager.play_sfx(&"Rewardfadein")
	if _fx_container != null:
		_fx_container.visible = false
	super()


func show_faded_in() -> void:
	if _fx_container != null:
		_fx_container.visible = false
	super()


func hide() -> void:
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_remove_listeners_from_buttons()
	super()
