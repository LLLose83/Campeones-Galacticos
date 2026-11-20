class_name BuyConfirmationScreen
extends ScreenWidget
## Confirmación de compra y de entrenamiento: porta ui.UIBuyConfirmation del original (hito 6,
## parte 2; D-051).
##
## La tienda la prepara con un objeto ([method set_up_buy_item]) o un alien
## ([method set_up_buy_alien]), y el entrenamiento con un stat ([method set_up_buy_stat]); después
## la abre. Muestra el coste, deja elegir con + y − cuántas unidades o puntos (hasta el máximo que
## se puede) y desactiva «aceptar» si no alcanza el oro. Al cerrarse después de aceptar llama a
## [member on_confirmation] con la cantidad: quien la abrió hace la compra.
##
## Diferencias con el original, a propósito:
## - SetUpBuyTournamentEntry no se porta: nadie la llamaba y su SWF no tiene el clip «tournament»
##   que usa, así que habría fallado. La cuota de los torneos llega en la parte 3 (D-023).
## - El título de la compra de un alien sale del texto buyConfirmationTitleShop («COMPRAR»); el
##   original escribía «COMPRAR» en el código.

## Botón que eligió el jugador (OPTION_NONE, OPTION_ACCEPT y OPTION_CANCEL).
enum Option {
	NONE = -1,
	ACCEPT = 0,
	CANCEL = 1,
}

## Tipos de compra: el nombre de su clip en optionsMc.
const SCREEN_ITEM: StringName = &"item"
const SCREEN_ALIEN: StringName = &"alien"
const SCREEN_STAT: StringName = &"stat"
## Stats que se entrenan: el fotograma de su icono (statIcon).
const STAT_STRENGTH: StringName = &"str"
const STAT_DEFENSE: StringName = &"def"
const STAT_AGILITY: StringName = &"agl"

const CLOSE_BUTTON: String = "close_btn"
const OK_BUTTON: String = "optionsContainer/ok_btn"
const OPTIONS_CONTAINER: String = "optionsContainer"
const OPTIONS: String = "optionsContainer/optionsMc"
const GOLD_COST: String = "optionsContainer/goldCost/cost"
const GOLD_TEXT: String = GOLD_COST + "/cost/value"
const TITLE: String = "title/teamScreenTitle"
## Opacidad de + y − cuando no se puede ir más allá.
const MOD_BUTTON_DIMMED_ALPHA: float = 0.6
## Sonido de + y −.
const MOD_BUTTON_SOUND: StringName = &"UpDownBtnSnd"

## Lo que se llama al cerrarse después de aceptar, con la cantidad elegida (onConfirmation). Se
## usa una vez.
var on_confirmation: Callable = Callable()

var _option_selected: Option = Option.NONE
var _screen_type: StringName = &""
## Coste de cada unidad o punto.
var _cost: int = 0
## Unidades o puntos elegidos.
var _amount: int = 1
## Máximo que se puede elegir.
var _max_buyable: int = 1
var _gold_text: FlashText = null
var _amount_text: FlashText = null
var _btn_minus: FlashRolloutButton = null
var _btn_plus: FlashRolloutButton = null


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(OK_BUTTON).hit_area.pressed, _on_accept_button_click)
	for screen_type: StringName in [SCREEN_ITEM, SCREEN_STAT]:
		add_listener(get_button("%s/%s/plus_btn" % [OPTIONS, screen_type]).hit_area.pressed, _on_plus_button_click)
		add_listener(get_button("%s/%s/minus_btn" % [OPTIONS, screen_type]).hit_area.pressed, _on_minus_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(OK_BUTTON).hit_area.pressed, _on_accept_button_click)
	for screen_type: StringName in [SCREEN_ITEM, SCREEN_STAT]:
		remove_listener(get_button("%s/%s/plus_btn" % [OPTIONS, screen_type]).hit_area.pressed, _on_plus_button_click)
		remove_listener(get_button("%s/%s/minus_btn" % [OPTIONS, screen_type]).hit_area.pressed, _on_minus_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)


## Aceptar: si alcanza el oro, cierra y después confirma; si no, avisa de que falta oro. El botón
## está desactivado cuando no alcanza, así que el aviso no llega a salir, como en el original.
func _on_accept_button_click() -> void:
	if _gold() >= _cost * _amount:
		_option_selected = Option.ACCEPT
		_remove_listeners_from_buttons()
		fade_out()
	else:
		hide()
		_factory.no_gold_warning.fade_in()


func _on_close_button_click() -> void:
	_option_selected = Option.CANCEL
	_remove_listeners_from_buttons()
	fade_out()


func on_fade_out_over() -> void:
	super()
	if _option_selected == Option.ACCEPT and on_confirmation.is_valid():
		var confirmation := on_confirmation
		on_confirmation = Callable()
		confirmation.call(_amount)


func _on_minus_button_click() -> void:
	_amount = maxi(_amount - 1, 1)
	_update_purchase_info()


func _on_plus_button_click() -> void:
	_amount = mini(_amount + 1, _max_buyable)
	_update_purchase_info()


## Cantidad, coste total y si se puede pagar (UpdatePurchaseInfo).
func _update_purchase_info() -> void:
	if _amount_text != null:
		if _screen_type == SCREEN_STAT:
			_amount_text.text = "+%d" % _amount
		elif _screen_type == SCREEN_ITEM:
			_amount_text.text = "x%d" % _amount
	var total := _cost * _amount
	if _gold_text != null:
		_gold_text.text = str(total)
	var ok_button := get_button(OK_BUTTON)
	var gold_cost := get_clip(GOLD_COST)
	if total > _gold():
		ok_button.disable()
		gold_cost.goto_and_stop(&"not_ok")
	else:
		ok_button.enable()
		gold_cost.goto_and_stop(&"ok")
	_check_mod_btns()


## + y −: ocultos si solo se puede una unidad; apagados en los extremos (CheckModBtns).
func _check_mod_btns() -> void:
	if _btn_plus == null or _btn_minus == null:
		return
	if _max_buyable == 1:
		_btn_plus.visible = false
		_btn_minus.visible = false
		return
	_btn_plus.visible = true
	_btn_minus.visible = true
	_set_mod_button_active(_btn_plus, _amount < _max_buyable)
	_set_mod_button_active(_btn_minus, _amount > 1)


static func _set_mod_button_active(button: FlashRolloutButton, active: bool) -> void:
	button.flash_set_alpha(1.0 if active else MOD_BUTTON_DIMMED_ALPHA)
	button.hit_area.visible = active


## Prepara la compra de [param max_amount] unidades como mucho de un objeto (SetUpBuyItem).
func set_up_buy_item(item_id: StringName, price: int, max_amount: int) -> void:
	_screen_type = SCREEN_ITEM
	set_text(TITLE, tr(&"buyConfirmationTitleShop"))
	var option := _show_option(&"distribution1")
	var item := AlienRegistry.get_item(item_id)
	FlashArt.set_piece(option.get_child_by_name(&"icon_container"), item.get_art(ArtRoles.BUY_ICON) if item != null else "")
	_set_description(option, tr(item.name_key if item != null else StringName("Item_%s_Name" % item_id)).to_upper())
	_set_up_purchase(price, max_amount, option.get_node_by_names("itemChangeMc/itemChange") as FlashText, option)


## Prepara la compra de un alien (SetUpBuyAlien).
func set_up_buy_alien(alien_id: StringName, price: int) -> void:
	_screen_type = SCREEN_ALIEN
	set_text(TITLE, tr(&"buyConfirmationTitleShop"))
	var option := _show_option(&"distribution1")
	var alien := AlienRegistry.get_alien(alien_id)
	FlashArt.set_piece(option.get_child_by_name(&"face_container"), alien.get_art(ArtRoles.BUY_FACE) if alien != null else "")
	_set_description(option, tr(alien.name_key if alien != null else StringName("%sName" % alien_id)).to_upper())
	_set_up_purchase(price, 1, null, null)


## Prepara el entrenamiento de [param max_points] puntos como mucho de un stat («str», «def» o
## «agl»), al coste de entrenamiento de los datos (SetUpBuyStat).
func set_up_buy_stat(stat: StringName, max_points: int) -> void:
	_screen_type = SCREEN_STAT
	set_text(TITLE, tr(&"buyConfirmationTitleTrainining"))
	var option := _show_option(&"distribution1")
	var icon := option.get_clip(&"statIcon")
	if icon != null:
		icon.goto_and_stop(stat)
	_set_up_purchase(Training.cost(1, AlienRegistry.formulas), max_points, option.get_node_by_names("statChangeMc/statChange") as FlashText, option)


## La cantidad elegida y el coste de cada una (para las pruebas y el tutorial).
func get_amount() -> int:
	return _amount


func get_total_cost() -> int:
	return _cost * _amount


## Va a la distribución de la ventana y deja visible solo la opción del tipo de compra.
func _show_option(distribution: StringName) -> FlashClip:
	get_clip(OPTIONS_CONTAINER).goto_and_stop(distribution)
	_hide_all_options()
	var option := get_clip("%s/%s" % [OPTIONS, _screen_type])
	option.visible = true
	return option


func _set_up_purchase(cost: int, max_amount: int, amount_text: FlashText, option: FlashClip) -> void:
	_cost = cost
	_amount = 1
	_max_buyable = max_amount
	_gold_text = get_text(GOLD_TEXT)
	_amount_text = amount_text
	_btn_plus = option.get_child_by_name(&"plus_btn") as FlashRolloutButton if option != null else null
	_btn_minus = option.get_child_by_name(&"minus_btn") as FlashRolloutButton if option != null else null
	for button: FlashRolloutButton in [_btn_plus, _btn_minus]:
		if button != null:
			button.click_sound_id = MOD_BUTTON_SOUND
	_update_purchase_info()


static func _set_description(option: FlashClip, value: String) -> void:
	var description := option.get_node_by_names("descriptionMc/description") as FlashText
	if description != null:
		description.text = value


func _hide_all_options() -> void:
	var options := get_clip(OPTIONS)
	if options == null:
		return
	for child: Node2D in options.get_timeline_children():
		child.visible = false


func fade_in() -> void:
	view.get_child_by_name(CLOSE_BUTTON).visible = not _flow.tutorial.is_active()
	_option_selected = Option.NONE
	_blur_back(0.2)
	super()


func show_faded_in() -> void:
	view.get_child_by_name(CLOSE_BUTTON).visible = not _flow.tutorial.is_active()
	_option_selected = Option.NONE
	_blur_back(0.0)
	super()


func hide() -> void:
	_remove_blur()
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_un_blur_back(0.0)
	_remove_listeners_from_buttons()
	super()


## El teclado y el mando empiezan en «aceptar» si se puede pagar; si no, en cerrar.
func get_default_focus() -> Control:
	var ok_button := get_button(OK_BUTTON)
	if ok_button != null and ok_button.is_enabled():
		return ok_button.hit_area
	var close_button := get_button(CLOSE_BUTTON)
	if close_button != null and close_button.is_visible_in_tree():
		return close_button.hit_area
	return super()


static func _gold() -> int:
	return GameState.profile.gold if GameState.profile != null else 0
