class_name ShopScreen
extends ScreenWidget
## Tienda: porta ui.UIShop del original (hito 6, parte 2; D-051).
##
## A la derecha, la lista de compra de seis en seis, con flechas para recorrerla; a la izquierda,
## «MIS ITEMS», con lo que tienes de cada objeto. Al pasar por un objeto sale una ficha con lo que
## hace. Al elegir una opción se abre la confirmación de compra ([BuyConfirmationScreen]) y, si se
## acepta, la compra la hace la lógica ([method Shop.buy]) y se guarda la partida (D-052).
##
## Diferencias con el original, a propósito:
## - Qué se puede comprar, a qué precio y cuántas unidades lo dice la lógica ([method Shop.get_offer]);
##   el original lo calculaba aquí.
## - Los iconos de los objetos y las caras de los aliens son piezas de arte de sus datos (D-047).
## - La insignia «Equipo completo» la da la lógica de la compra ([method Shop.buy], [Badges]).

## Opciones de la lista de compra que se ven a la vez.
const VISIBLE_OPTIONS: int = 6
const ACCEPT_BUTTON: String = "accept_btn"
const CLOSE_BUTTON: String = "close_btn"
const SHOP_LIST: String = "shop"
const INVENTORY: String = "inventory"
const OPTION_INFO: String = "optionInfo"
const UP_BUTTON: String = "upBtn"
const DOWN_BUTTON: String = "downBtn"
const ITEM_OPTION: StringName = &"itemOption"
const ALIEN_OPTION: StringName = &"alienOption"
const HIT_AREA: StringName = &"hitArea_mc"
const BASE: StringName = &"base"
const NEW_FX: StringName = &"new_fx"
const ICON_CONTAINER: StringName = &"icon_container"
## Nombre de los iconos de stat de la ficha de un objeto, por stat (EffectsFactory.GetStatsAfectedByEffect).
const STAT_ICONS: Dictionary[EffectData.Stat, StringName] = {
	EffectData.Stat.HP: &"hp",
	EffectData.Stat.MP: &"mp",
	EffectData.Stat.STRENGTH: &"str",
	EffectData.Stat.DEFENSE: &"def",
	EffectData.Stat.AGILITY: &"agl",
}

## Opciones de la tienda, sin los aliens no disponibles (_optionsData).
var _entries: Array[ShopEntryData] = []
## Primera opción que se ve en la lista (_shopIndexOffset).
var _shop_index_offset: int = 0
## Opción que se está mirando o comprando (_buyingIndex).
var _buying_index: int = 0
var _items_shop: FlashClip = null
var _options_info: FlashClip = null
## Zonas activas de las opciones de la lista y de las flechas.
var _option_areas: Dictionary[FlashButton, FlashClip] = {}
var _up_area: FlashButton = null
var _down_area: FlashButton = null


func _construct() -> void:
	get_button(CLOSE_BUTTON).click_sound_id = &"ClickSnd"
	_items_shop = get_clip(SHOP_LIST)
	_options_info = get_clip(OPTION_INFO)
	# La ficha no tapa el ratón (mouseChildren y mouseEnabled = false): sus clips no tienen botones.
	for slot: int in range(1, VISIBLE_OPTIONS + 1):
		for kind: StringName in [ITEM_OPTION, ALIEN_OPTION]:
			var option := _option_clip(slot, kind)
			var area := option.get_child_by_name(HIT_AREA) if option != null else null
			if area != null:
				_option_areas[FlashButton.attach(area)] = option
	_up_area = get_hit_area(UP_BUTTON + "/hitArea_mc")
	_down_area = get_hit_area(DOWN_BUTTON + "/hitArea_mc")
	_set_area_active(_up_area, false)
	_set_area_active(_down_area, false)
	for area: FlashButton in _option_areas:
		_set_area_active(area, false)


func on_fade_in_over() -> void:
	super()
	_add_buttons_event_listeners()


func _add_buttons_event_listeners() -> void:
	add_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	add_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	_add_shop_menu_listeners()


func _remove_listeners_from_buttons() -> void:
	remove_listener(get_button(ACCEPT_BUTTON).hit_area.pressed, _on_accept_button_click)
	remove_listener(get_button(CLOSE_BUTTON).hit_area.pressed, _on_close_button_click)
	_remove_shop_menu_listeners()


func _on_accept_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func _on_close_button_click() -> void:
	_remove_listeners_from_buttons()
	fade_out()


func fade_in() -> void:
	_set_up_screen()
	_factory.map.pop_up_open()
	super()


func _set_up_screen() -> void:
	if _options_info != null:
		_options_info.visible = false
	update_player_gold()
	_shop_index_offset = 0
	_entries.clear()
	# FiltrateAvailableAliens: los aliens que no están en el juego no se venden.
	for entry: ShopEntryData in AlienRegistry.shop.entries:
		if not entry.is_alien() or entry.alien.available:
			_entries.append(entry)
	_update_options_scroll()
	_update_inventory()


## «MIS ITEMS»: cada hueco muestra un objeto de la tienda en su orden, con cuántos tienes
## (UpdateInventory).
func _update_inventory() -> void:
	var inventory := get_clip(INVENTORY)
	var profile := GameState.profile
	if inventory == null or profile == null:
		return
	var order := AlienRegistry.shop.inventory_order
	var slot := 1
	var option := inventory.get_clip(StringName("option%d" % slot))
	while option != null:
		if slot <= order.size():
			var item := order[slot - 1]
			var amount := profile.inventory.get_amount(item.id)
			FlashArt.set_piece(option.get_child_by_name(ICON_CONTAINER), item.get_art(ArtRoles.SHOP_ICON))
			if amount == 0:
				option.goto_and_stop(&"off")
			else:
				var amount_text := option.get_node_by_names("amount/amount") as FlashText
				if amount_text != null:
					amount_text.text = "X%d" % amount
				option.goto_and_stop(&"on")
		else:
			option.goto_and_stop(&"empty")
		slot += 1
		option = inventory.get_clip(StringName("option%d" % slot))


## Compra de un alien confirmada (onAlienConfirmation).
func _on_alien_confirmation(amount: int = 1) -> void:
	if not _buy(amount):
		return
	_factory.map.update_player_gold()
	_show_new_fx_menu()
	AudioManager.play_sfx(&"ShopBuyItemSnd")
	update_player_gold()
	_update_options_scroll()


## Compra de un objeto confirmada (onItemConfirmation).
func _on_item_confirmation(amount: int = 1) -> void:
	var entry := _buying_entry()
	if not _buy(amount):
		return
	_factory.map.update_player_gold()
	_show_new_fx_inventory(entry.item.id)
	AudioManager.play_sfx(&"ShopBuyItemSnd")
	update_player_gold()
	_update_options_scroll()
	_update_inventory()


## Hace la compra de la opción que se está comprando y guarda la partida. Devuelve false si la
## lógica la rechaza (no debería: la confirmación solo deja aceptar lo que se puede pagar).
func _buy(amount: int) -> bool:
	var entry := _buying_entry()
	var profile := GameState.profile
	if entry == null or profile == null:
		return false
	var result := Shop.buy(profile, AlienRegistry.shop, entry, amount, AlienRegistry.formulas)
	if result != Shop.Result.OK:
		GameLog.warning("ShopScreen: compra rechazada (%s × %d): %s." % [_entry_id(entry), amount, Shop.Result.find_key(result)])
		return false
	GameState.save_game()
	return true


## Destello sobre la opción de la lista recién comprada (ShowNewFxMenu).
func _show_new_fx_menu() -> void:
	var entry := _buying_entry()
	if entry == null:
		return
	var option := _option_clip(_buying_index - _shop_index_offset + 1, ALIEN_OPTION if entry.is_alien() else ITEM_OPTION)
	var fx := option.get_clip(NEW_FX) if option != null else null
	if fx != null:
		fx.goto_and_play(2)
		fx.visible = true


## Destello sobre el objeto recién comprado en «MIS ITEMS» (ShowNewFxInventory).
func _show_new_fx_inventory(item_id: StringName) -> void:
	var inventory := get_clip(INVENTORY)
	if inventory == null:
		return
	var order := AlienRegistry.shop.inventory_order
	for index: int in order.size():
		if order[index].id != item_id:
			continue
		var option := inventory.get_clip(StringName("option%d" % (index + 1)))
		var fx := option.get_clip(NEW_FX) if option != null else null
		if fx != null:
			fx.goto_and_play(2)
			fx.visible = true
		return


func hide() -> void:
	_remove_listeners_from_buttons()
	super()


func fade_out() -> void:
	_factory.map.pop_up_close()
	_remove_listeners_from_buttons()
	super()


func update_player_gold() -> void:
	if GameState.profile != null:
		set_text("player_gold_info/gold_number", str(GameState.profile.gold))


#region Lista de compra

func _add_shop_menu_listeners() -> void:
	_listen_scroll_area(_up_area, _on_items_menu_scroll_up_click, true)
	_listen_scroll_area(_down_area, _on_items_menu_scroll_down_click, true)
	for area: FlashButton in _option_areas:
		_set_area_active(area, true)
		add_listener(area.pressed, _on_option_selected.bind(area))
		add_listener(area.hovered, _on_option_roll_over.bind(area))
		add_listener(area.unhovered, _on_option_roll_out.bind(area))
		add_clip_listener(_option_areas[area].get_clip(BASE), &"outEnd", _on_option_out_end.bind(_option_areas[area]))
	# Las flechas solo responden si se puede ir en su dirección (UpdateOptionsScroll).
	_update_scroll_buttons()


func _remove_shop_menu_listeners() -> void:
	_listen_scroll_area(_up_area, _on_items_menu_scroll_up_click, false)
	_listen_scroll_area(_down_area, _on_items_menu_scroll_down_click, false)
	for area: FlashButton in _option_areas:
		_set_area_active(area, false)
		remove_listener(area.pressed, _on_option_selected.bind(area))
		remove_listener(area.hovered, _on_option_roll_over.bind(area))
		remove_listener(area.unhovered, _on_option_roll_out.bind(area))
		remove_clip_listener(_option_areas[area].get_clip(BASE), &"outEnd", _on_option_out_end.bind(_option_areas[area]))


func _listen_scroll_area(area: FlashButton, on_click: Callable, listen: bool) -> void:
	if area == null:
		return
	if listen:
		add_listener(area.pressed, on_click)
		add_listener(area.hovered, _on_items_menu_scroll_over.bind(area))
		add_listener(area.unhovered, _on_items_menu_scroll_out.bind(area))
	else:
		_set_area_active(area, false)
		remove_listener(area.pressed, on_click)
		remove_listener(area.hovered, _on_items_menu_scroll_over.bind(area))
		remove_listener(area.unhovered, _on_items_menu_scroll_out.bind(area))


func _on_items_menu_scroll_out(area: FlashButton) -> void:
	_scroll_button_of(area).goto_and_play(&"rollOut")


func _on_items_menu_scroll_over(area: FlashButton) -> void:
	AudioManager.play_sfx(&"RollOverSnd")
	_scroll_button_of(area).goto_and_play(&"rollOver")


func _on_items_menu_scroll_up_click() -> void:
	AudioManager.play_sfx(&"ScrollUpBtnSnd")
	_shop_index_offset -= 1
	_update_options_scroll()


func _on_items_menu_scroll_down_click() -> void:
	AudioManager.play_sfx(&"ScrollDownBtnSnd")
	_shop_index_offset += 1
	_update_options_scroll()


func _on_option_roll_out(area: FlashButton) -> void:
	var option := _option_areas[area]
	option.get_clip(BASE).goto_and_play(&"out")
	if _options_info != null:
		_options_info.goto_and_play(&"OUT")


func _on_option_out_end(option: FlashClip) -> void:
	option.get_clip(BASE).goto_and_stop(&"idle")


func _on_option_roll_over(area: FlashButton) -> void:
	var option := _option_areas[area]
	option.get_clip(BASE).goto_and_play(&"over")
	AudioManager.play_sfx(&"RollOverSnd")
	_buying_index = _shop_index_offset + _option_slot(option) - 1
	var entry := _buying_entry()
	if entry != null and not entry.is_alien():
		_show_item_effects(entry.item)
		if _options_info != null:
			var offset := AlienRegistry.config.shop_item_info_offset if AlienRegistry.config != null else Vector2.ZERO
			_options_info.position = view.to_local(option.to_global(Vector2.ZERO)) + StageFrame.from_original(offset)
	elif _options_info != null:
		_options_info.visible = false


## Ficha de un objeto: los iconos de los stats que cambia y su descripción, o solo la descripción
## si no cambia ninguno (ShowItemEffects).
func _show_item_effects(item: ItemData) -> void:
	if _options_info == null:
		return
	var stats: Array[StringName] = []
	for application: EffectApplicationData in item.effects:
		if application.effect != null and STAT_ICONS.has(application.effect.affected_stat):
			stats.append(STAT_ICONS[application.effect.affected_stat])
	var text_description := _options_info.get_clip(&"textDescription")
	var stats_description := _options_info.get_clip(&"statsDescription")
	if stats.is_empty():
		text_description.visible = true
		stats_description.visible = false
		var description := text_description.get_node_by_names("description/description") as FlashText
		if description != null:
			description.text = tr(item.description_key)
	else:
		text_description.visible = false
		stats_description.visible = true
		var icons := stats_description.get_clip(&"icons")
		for index: int in stats.size():
			var icon := icons.get_clip(StringName("icon%d" % (index + 1)))
			if icon == null:
				continue
			for child: Node2D in icon.get_timeline_children():
				child.visible = child.name == stats[index]
		icons.goto_and_stop(StringName("stats%d" % stats.size()))
		var stats_text := stats_description.get_node_by_names("statText/shopItemStatsChange") as FlashText
		if stats_text != null:
			stats_text.text = tr(item.description_key)
	_options_info.visible = true
	_options_info.goto_and_play(&"IN")


## Pone en las seis opciones las de la tienda a partir de [member _shop_index_offset] y activa las
## flechas que toque (UpdateOptionsScroll).
func _update_options_scroll() -> void:
	if _shop_index_offset + VISIBLE_OPTIONS >= _entries.size():
		_shop_index_offset = _entries.size() - VISIBLE_OPTIONS
	if _shop_index_offset < 0:
		_shop_index_offset = 0
	for slot: int in range(1, VISIBLE_OPTIONS + 1):
		var index := _shop_index_offset + slot - 1
		var item_option := _option_clip(slot, ITEM_OPTION)
		var alien_option := _option_clip(slot, ALIEN_OPTION)
		if item_option == null or alien_option == null:
			continue
		if index >= _entries.size():
			# El original no lo prevé: con menos de seis opciones fallaría.
			item_option.visible = false
			alien_option.visible = false
			continue
		var entry := _entries[index]
		item_option.visible = not entry.is_alien()
		alien_option.visible = entry.is_alien()
		_set_up_option(alien_option if entry.is_alien() else item_option, entry)
	_update_scroll_buttons()


## Flechas de la lista: encendidas y activas si se puede ir en su dirección.
func _update_scroll_buttons() -> void:
	var can_go_up := _shop_index_offset > 0
	var can_go_down := _shop_index_offset + VISIBLE_OPTIONS < _entries.size()
	for pair: Array in [[UP_BUTTON, _up_area, can_go_up], [DOWN_BUTTON, _down_area, can_go_down]]:
		var arrow := get_clip(pair[0])
		var area: FlashButton = pair[1]
		var active: bool = pair[2]
		if arrow != null:
			arrow.get_clip(BASE).goto_and_stop(&"on" if active else &"off")
			var hit_area := arrow.get_child_by_name(HIT_AREA)
			if hit_area != null:
				hit_area.visible = active
		_set_area_active(area, active and _listening_to(area))


## Una opción de la lista: lo que se vende, su precio y si se puede comprar (SetUpItemOption y
## SetUpAlienOption).
func _set_up_option(option: FlashClip, entry: ShopEntryData) -> void:
	var base := option.get_clip(BASE)
	var hit_area := option.get_child_by_name(HIT_AREA)
	var profile := GameState.profile
	if base == null or hit_area == null or profile == null:
		return
	var offer := Shop.get_offer(profile, entry, AlienRegistry.formulas)
	var art := ""
	var name_key := &""
	if entry.is_alien():
		art = entry.alien.get_art(ArtRoles.SHOP_FACE)
		name_key = entry.alien.name_key
	else:
		art = entry.item.get_art(ArtRoles.SHOP_ICON)
		name_key = entry.item.name_key
	FlashArt.set_piece(base.get_child_by_name(ICON_CONTAINER), art)
	_set_option_text(base, "description/description", tr(name_key).to_upper())
	match offer.state:
		Shop.OfferState.OWNED, Shop.OfferState.FULL:
			hit_area.visible = false
			base.goto_and_stop(&"full")
		Shop.OfferState.LOCKED:
			hit_area.visible = false
			_set_option_text(base, "levelInfo/levelNumber", str(entry.required_player_level))
			base.goto_and_stop(&"block")
		_:
			hit_area.visible = true
			_set_option_text(base, "cost/cost", str(entry.price))
			base.goto_and_stop(&"idle")


static func _set_option_text(base: FlashClip, path: String, value: String) -> void:
	var text := base.get_node_by_names(path) as FlashText
	if text != null:
		text.text = value


## Se elige una opción: se abre la confirmación de compra (onOptionSelected).
func _on_option_selected(area: FlashButton) -> void:
	AudioManager.play_sfx(&"ClickSnd")
	_buying_index = _shop_index_offset + _option_slot(_option_areas[area]) - 1
	if _options_info != null:
		_options_info.visible = false
	var entry := _buying_entry()
	var profile := GameState.profile
	if entry == null or profile == null:
		return
	var confirmation := _factory.buy_confirmation
	if entry.is_alien():
		confirmation.on_confirmation = _on_alien_confirmation
		confirmation.set_up_buy_alien(entry.alien.id, entry.price)
	else:
		confirmation.on_confirmation = _on_item_confirmation
		var offer := Shop.get_offer(profile, entry, AlienRegistry.formulas)
		confirmation.set_up_buy_item(entry.item.id, entry.price, offer.max_amount)
	confirmation.fade_in()

#endregion


## El teclado y el mando empiezan en la primera opción que se puede comprar; si no hay ninguna, en
## el primer botón.
func get_default_focus() -> Control:
	for area: FlashButton in _option_areas:
		if area.is_visible_in_tree() and area.focus_mode != Control.FOCUS_NONE and not area.disabled:
			return area
	return super()


#region Ayudas

## Opción de la lista número [param slot] (desde 1), en su versión de objeto o de alien.
func _option_clip(slot: int, kind: StringName) -> FlashClip:
	if _items_shop == null:
		return null
	var holder := _items_shop.get_clip(StringName("option%d" % slot))
	return holder.get_clip(kind) if holder != null else null


## Número del hueco de una opción (el de su clip «optionN», como el original con name.substr(6, 1)).
static func _option_slot(option: FlashClip) -> int:
	return String(option.get_parent().name).trim_prefix("option").to_int()


func _buying_entry() -> ShopEntryData:
	if _buying_index < 0 or _buying_index >= _entries.size():
		return null
	return _entries[_buying_index]


func _scroll_button_of(area: FlashButton) -> FlashClip:
	return get_clip(UP_BUTTON if area == _up_area else DOWN_BUTTON)


func _listening_to(area: FlashButton) -> bool:
	if area == null:
		return false
	var on_click := _on_items_menu_scroll_up_click if area == _up_area else _on_items_menu_scroll_down_click
	return area.pressed.is_connected(on_click)


static func _entry_id(entry: ShopEntryData) -> StringName:
	return entry.alien.id if entry.is_alien() else entry.item.id


## buttonMode de las zonas activas que no son botones: con false no responden.
static func _set_area_active(area: FlashButton, active: bool) -> void:
	if area == null:
		return
	area.disabled = not active
	area.focusable = active
	area.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE

#endregion
