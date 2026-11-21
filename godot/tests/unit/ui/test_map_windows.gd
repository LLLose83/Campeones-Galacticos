extends GutTest
## Ventanas del mapa (hito 6, parte 2; D-051 y D-052): tienda, confirmación de compra, aviso de
## oro, entrenamiento, selección de reloj y cartas, con el guardado automático de cada cambio. Usa
## las pantallas convertidas, el reloj de Flash en modo manual y una carpeta de partidas propia.

const TEST_DIR := "user://test_saves_map_windows"
## Fotogramas de Flash como mucho para llegar a un estado (30 por segundo).
const MAX_FRAMES := 900

var _flow: GameFlow
var _original_dir: String


func before_each() -> void:
	FlashClock.reset(true)
	_original_dir = SaveManager.save_dir
	SaveManager.save_dir = TEST_DIR
	_clear_test_dir()
	GameState.profile = null
	_flow = GameFlow.new()
	_flow.auto_start = false
	add_child_autofree(_flow)
	_flow.initialize()


func after_each() -> void:
	AudioManager.stop_all_sfx()
	AudioManager.stop_music()
	# Las piezas de arte que se cambian se liberan al final del fotograma (queue_free).
	await get_tree().process_frame
	await get_tree().process_frame
	FlashClock.reset(false)
	GameState.profile = null
	_clear_test_dir()
	SaveManager.save_dir = _original_dir


func _clear_test_dir() -> void:
	if not DirAccess.dir_exists_absolute(TEST_DIR):
		return
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		DirAccess.remove_absolute(TEST_DIR.path_join(file_name))
	DirAccess.remove_absolute(TEST_DIR)


#region Ayudas

func _advance_until(condition: Callable, what: String) -> void:
	for frame: int in MAX_FRAMES:
		if condition.call():
			return
		FlashClip.advance_tree(_flow, 1)
	assert_true(condition.call(), "no se llegó a: " + what)


func _advance(frames: int) -> void:
	FlashClip.advance_tree(_flow, frames)


## Partida nueva sin tutorial y el mapa abierto, con [param gold] de oro.
func _start(gold: int = 100) -> PlayerProfile:
	var profile := GameState.new_game(false)
	profile.gold = gold
	_flow.factory.map.show_faded_in()
	return profile


## Pulsa un botón (RollOutBtn) de la pantalla, como un clic.
func _press(widget: ScreenWidget, button_path: String) -> void:
	var button := widget.get_button(button_path)
	assert_not_null(button, button_path)
	assert_true(button.is_enabled(), "%s activo" % button_path)
	button.hit_area.pressed.emit()


## Zona activa (hitArea_mc) de un clip de la vista.
func _area(widget: ScreenWidget, clip_path: String) -> FlashButton:
	var area := widget.view.get_node_by_names(clip_path + "/hitArea_mc")
	assert_not_null(area, clip_path)
	return FlashButton.attach(area)


## Abre una ventana del mapa y espera a que termine de entrar.
func _open(widget: ScreenWidget, open: Callable) -> void:
	open.call()
	_advance_until(func() -> bool: return widget.is_completely_faded_in(), "%s abierta" % widget.name)


func _open_shop() -> ShopScreen:
	var shop := _flow.factory.shop
	_open(shop, func() -> void: _press(_flow.factory.map, "shop_btn"))
	return shop


func _close(widget: ScreenWidget, button_path: String) -> void:
	_press(widget, button_path)
	_advance_until(func() -> bool: return not widget.view.visible, "%s cerrada" % widget.name)


## Abre la confirmación de una opción de la tienda y espera a que termine de entrar.
func _choose_shop_option(shop: ShopScreen, slot: int, kind: StringName) -> BuyConfirmationScreen:
	var confirmation := _flow.factory.buy_confirmation
	var area := _area(shop, "shop/option%d/%s" % [slot, kind])
	assert_true(area.is_visible_in_tree() and not area.disabled, "opción %d elegible" % slot)
	_open(confirmation, func() -> void: area.pressed.emit())
	return confirmation


func _text(widget: ScreenWidget, path: String) -> String:
	var text := widget.view.get_node_by_names(path) as FlashText
	assert_not_null(text, path)
	return text.text if text != null else ""


func _label(widget: ScreenWidget, path: String) -> StringName:
	var clip := widget.view.get_clip_path(path)
	assert_not_null(clip, path)
	return clip.get_current_label() if clip != null else &""


func _piece(widget: ScreenWidget, container_path: String) -> String:
	return FlashArt.get_piece_path(widget.view.get_node_by_names(container_path))


## Partida guardada, leída otra vez del disco.
func _reload() -> PlayerProfile:
	assert_true(GameState.continue_game(), "la partida guardada se lee")
	return GameState.profile


static func _find_logos(node: Node, found: Array[FlashOmnitrixLogo]) -> void:
	if node is FlashOmnitrixLogo:
		found.append(node as FlashOmnitrixLogo)
	for child: Node in node.get_children():
		_find_logos(child, found)

#endregion


#region Tienda

func test_shop_shows_the_offers_and_your_items() -> void:
	_start(100)
	var shop := _open_shop()
	assert_eq(_flow.factory.get_top_screen(), shop)
	assert_eq(_text(shop, "player_gold_info/gold_number"), "100")
	# Nivel 1: lo de nivel 1 se puede comprar; lo demás pide su nivel.
	var heal_1 := AlienRegistry.shop.get_item_entry(&"Heal_1")
	assert_eq(_label(shop, "shop/option1/itemOption/base"), &"idle")
	assert_eq(_text(shop, "shop/option1/itemOption/base/cost/cost"), str(heal_1.price))
	assert_eq(_text(shop, "shop/option1/itemOption/base/description/description"), tr(&"Item_Heal_1_Name").to_upper())
	assert_eq(_piece(shop, "shop/option1/itemOption/base/icon_container"), heal_1.item.get_art(ArtRoles.SHOP_ICON))
	assert_eq(_label(shop, "shop/option2/itemOption/base"), &"block")
	assert_eq(_text(shop, "shop/option2/itemOption/base/levelInfo/levelNumber"), "6")
	assert_false(_area(shop, "shop/option2/itemOption").is_visible_in_tree(), "lo bloqueado no se puede elegir")
	assert_false(shop.view.get_clip_path("shop/option1/alienOption").visible, "las primeras opciones son objetos")
	# «MIS ITEMS»: los objetos de la partida nueva, en el orden de la tienda.
	assert_eq(_label(shop, "inventory/option1"), &"on")
	assert_eq(_text(shop, "inventory/option1/amount/amount"), "X2")
	assert_eq(_label(shop, "inventory/option2"), &"off")
	var order := AlienRegistry.shop.inventory_order
	assert_eq(_piece(shop, "inventory/option%d/icon_container" % order.size()), order[-1].get_art(ArtRoles.SHOP_ICON))
	assert_eq(_label(shop, "inventory/option%d" % (order.size() + 1)), &"empty", "huecos de sobra vacíos")
	# Flechas: arriba apagada, abajo encendida.
	assert_eq(_label(shop, "upBtn/base"), &"off")
	assert_eq(_label(shop, "downBtn/base"), &"on")
	assert_false(_area(shop, "upBtn").is_visible_in_tree())
	assert_true(_area(shop, "downBtn").is_visible_in_tree())


func test_shop_list_scrolls_to_the_aliens_and_stops_at_the_ends() -> void:
	var profile := _start(100)
	profile.xp = AlienRegistry.formulas.player_level_xp(5)
	var shop := _open_shop()
	var down := _area(shop, "downBtn")
	var presses := 0
	while down.is_visible_in_tree() and presses < 50:
		down.pressed.emit()
		presses += 1
	var sold := 0
	for entry: ShopEntryData in AlienRegistry.shop.entries:
		if not entry.is_alien() or entry.alien.available:
			sold += 1
	assert_eq(presses, sold - ShopScreen.VISIBLE_OPTIONS, "una opción por pulsación hasta la última")
	assert_eq(_label(shop, "downBtn/base"), &"off")
	assert_eq(_label(shop, "upBtn/base"), &"on")
	# Abajo están los aliens: Insectoid ya es tuyo, Nosedeenian se puede comprar y Vaxasauriano
	# pide nivel 22.
	var alien_labels: Dictionary[StringName, StringName] = {}
	for slot: int in range(1, ShopScreen.VISIBLE_OPTIONS + 1):
		var option := shop.view.get_clip_path("shop/option%d/alienOption" % slot)
		if option.visible:
			var name_text := _text(shop, "shop/option%d/alienOption/base/description/description" % slot)
			alien_labels[StringName(name_text)] = option.get_clip(&"base").get_current_label()
	assert_eq(alien_labels.get(StringName(tr(&"InsectoidName").to_upper())), &"full")
	assert_eq(alien_labels.get(StringName(tr(&"NosedeenianName").to_upper())), &"idle")
	assert_eq(alien_labels.get(StringName(tr(&"VaxasaurianoName").to_upper())), &"block")
	var up := _area(shop, "upBtn")
	for i: int in presses:
		up.pressed.emit()
	assert_eq(_label(shop, "upBtn/base"), &"off", "vuelve al principio")
	assert_eq(_label(shop, "shop/option1/itemOption/base"), &"idle")


func test_buying_items_charges_the_gold_adds_them_and_saves() -> void:
	var profile := _start(120)
	var shop := _open_shop()
	var confirmation := _choose_shop_option(shop, 4, &"itemOption")
	var courage := AlienRegistry.shop.get_item_entry(&"Courage_1")
	assert_eq(_text(confirmation, "title/teamScreenTitle"), tr(&"buyConfirmationTitleShop"))
	assert_true(confirmation.view.get_clip_path("optionsContainer/optionsMc/item").visible)
	assert_false(confirmation.view.get_clip_path("optionsContainer/optionsMc/alien").visible)
	assert_eq(_piece(confirmation, "optionsContainer/optionsMc/item/icon_container"), courage.item.get_art(ArtRoles.BUY_ICON))
	assert_eq(_text(confirmation, "optionsContainer/optionsMc/item/itemChangeMc/itemChange"), "x1")
	assert_eq(_text(confirmation, "optionsContainer/goldCost/cost/cost/value"), str(courage.price))
	_press(confirmation, "optionsContainer/optionsMc/item/plus_btn")
	assert_eq(confirmation.get_amount(), 2)
	assert_eq(_text(confirmation, "optionsContainer/goldCost/cost/cost/value"), str(courage.price * 2))
	_press(confirmation, "optionsContainer/ok_btn")
	_advance_until(func() -> bool: return not confirmation.view.visible, "confirmación cerrada")
	assert_eq(profile.gold, 120 - courage.price * 2)
	assert_eq(profile.inventory.get_amount(&"Courage_1"), 2)
	assert_eq(_text(shop, "player_gold_info/gold_number"), str(profile.gold))
	assert_eq(_text(_flow.factory.map, "player_gold_info/gold_number"), str(profile.gold), "el mapa también")
	var slot := AlienRegistry.shop.inventory_order.find(courage.item) + 1
	assert_eq(_label(shop, "inventory/option%d" % slot), &"on")
	assert_eq(_text(shop, "inventory/option%d/amount/amount" % slot), "X2")
	var fx := shop.view.get_clip_path("inventory/option%d/new_fx" % slot)
	assert_true(fx.visible and fx.is_playing(), "destello en «MIS ITEMS»")
	assert_eq(_reload().inventory.get_amount(&"Courage_1"), 2, "guardado automático")


func test_buying_an_alien_gives_it_and_marks_it_as_yours() -> void:
	var profile := _start(500)
	var shop := _open_shop()
	var nosedeenian := AlienRegistry.shop.get_alien_entry(&"Nosedeenian")
	var slot := -1
	for attempt: int in 30:
		for index: int in range(1, ShopScreen.VISIBLE_OPTIONS + 1):
			if shop.view.get_clip_path("shop/option%d/alienOption" % index).visible \
					and _text(shop, "shop/option%d/alienOption/base/description/description" % index) == tr(&"NosedeenianName").to_upper():
				slot = index
		if slot >= 0:
			break
		_area(shop, "downBtn").pressed.emit()
	assert_gt(slot, 0, "Nosedeenian está en la lista")
	var confirmation := _choose_shop_option(shop, slot, &"alienOption")
	assert_true(confirmation.view.get_clip_path("optionsContainer/optionsMc/alien").visible)
	assert_eq(_piece(confirmation, "optionsContainer/optionsMc/alien/face_container"), nosedeenian.alien.get_art(ArtRoles.BUY_FACE))
	assert_eq(_text(confirmation, "optionsContainer/optionsMc/alien/descriptionMc/description"), tr(&"NosedeenianName").to_upper())
	_press(confirmation, "optionsContainer/ok_btn")
	_advance_until(func() -> bool: return not confirmation.view.visible, "confirmación cerrada")
	assert_true(profile.has_alien(&"Nosedeenian"))
	assert_eq(profile.get_alien(&"Nosedeenian").xp, nosedeenian.alien.starting_xp)
	assert_eq(profile.gold, 500 - nosedeenian.price)
	assert_eq(_label(shop, "shop/option%d/alienOption/base" % slot), &"full")
	assert_false(_area(shop, "shop/option%d/alienOption" % slot).is_visible_in_tree(), "no se puede comprar dos veces")
	assert_true(shop.view.get_clip_path("shop/option%d/alienOption/new_fx" % slot).is_playing(), "destello en la opción")
	assert_true(_reload().has_alien(&"Nosedeenian"), "guardado automático")


func test_purchase_amount_stays_between_one_and_the_maximum() -> void:
	var profile := _start(100)
	profile.inventory.add(&"Heal_1", 95)
	var shop := _open_shop()
	var confirmation := _choose_shop_option(shop, 1, &"itemOption")
	var minus := confirmation.get_button("optionsContainer/optionsMc/item/minus_btn")
	var plus := confirmation.get_button("optionsContainer/optionsMc/item/plus_btn")
	assert_true(minus.visible and plus.visible)
	assert_almost_eq(minus.flash_get_alpha(), BuyConfirmationScreen.MOD_BUTTON_DIMMED_ALPHA, 0.001, "− apagado con 1")
	assert_false(minus.hit_area.visible)
	assert_almost_eq(plus.flash_get_alpha(), 1.0, 0.001)
	confirmation.call("_on_minus_button_click")
	assert_eq(confirmation.get_amount(), 1, "no baja de 1")
	# Tienes 97: puedes comprar 2 como mucho.
	for i: int in 5:
		confirmation.call("_on_plus_button_click")
	assert_eq(confirmation.get_amount(), 2, "no pasa del máximo")
	assert_false(plus.hit_area.visible, "+ apagado en el máximo")
	# Con 98 solo cabe una más: sin + ni −.
	profile.inventory.add(&"Heal_1", 1)
	confirmation.set_up_buy_item(&"Heal_1", 40, 1)
	assert_false(minus.visible or plus.visible, "sin + ni − si solo cabe una")


func test_accept_is_disabled_when_the_gold_is_not_enough() -> void:
	var profile := _start(100)
	var shop := _open_shop()
	var confirmation := _choose_shop_option(shop, 1, &"itemOption")
	for i: int in 2:
		_press(confirmation, "optionsContainer/optionsMc/item/plus_btn")
	assert_eq(confirmation.get_total_cost(), 120)
	assert_false(confirmation.get_button("optionsContainer/ok_btn").is_enabled(), "120 > 100")
	assert_eq(_label(confirmation, "optionsContainer/goldCost/cost"), &"not_ok")
	_press(confirmation, "optionsContainer/optionsMc/item/minus_btn")
	assert_true(confirmation.get_button("optionsContainer/ok_btn").is_enabled(), "80 ≤ 100")
	assert_eq(_label(confirmation, "optionsContainer/goldCost/cost"), &"ok")
	_close(confirmation, "close_btn")
	assert_eq(profile.gold, 100, "cerrar no compra nada")
	assert_eq(profile.inventory.get_amount(&"Heal_1"), 2)
	assert_eq(_flow.factory.get_top_screen(), shop)


func test_accepting_without_gold_shows_the_no_gold_warning() -> void:
	var profile := _start(100)
	var shop := _open_shop()
	var confirmation := _choose_shop_option(shop, 1, &"itemOption")
	profile.gold = 10
	# «Aceptar» está desactivado sin oro; si llegara a pulsarse, sale el aviso.
	confirmation.call("_on_accept_button_click")
	assert_false(confirmation.view.visible, "la confirmación se oculta")
	var warning := _flow.factory.no_gold_warning
	_advance_until(func() -> bool: return warning.is_completely_faded_in(), "aviso de oro")
	assert_eq(_flow.factory.get_top_screen(), warning)
	_close(warning, "accept_btn")
	assert_eq(_flow.factory.get_top_screen(), shop)
	assert_eq(profile.inventory.get_amount(&"Heal_1"), 2, "no se compró nada")
	assert_eq(profile.gold, 10)


func test_item_info_shows_the_stats_the_item_changes() -> void:
	var profile := _start(100)
	profile.xp = AlienRegistry.formulas.player_level_xp(10)
	var shop := _open_shop()
	var info := shop.view.get_clip(&"optionInfo")
	assert_false(info.visible)
	_area(shop, "shop/option4/itemOption").hovered.emit()
	assert_true(info.visible, "ficha de Fuerza Tiranopede")
	assert_true(info.get_clip(&"statsDescription").visible)
	assert_false(info.get_clip(&"textDescription").visible)
	var icons := info.get_clip_path("statsDescription/icons")
	assert_eq(icons.get_current_label(), &"stats1")
	assert_true(icons.get_clip_path("icon1/str").visible)
	assert_false(icons.get_clip_path("icon1/hp").visible)
	assert_eq(_text(shop, "optionInfo/statsDescription/statText/shopItemStatsChange"), tr(&"Courage_1ShopDescription"))
	var option := shop.view.get_clip_path("shop/option4/itemOption")
	var expected := shop.view.to_local(option.to_global(Vector2.ZERO)) + StageFrame.from_original(AlienRegistry.config.shop_item_info_offset)
	assert_almost_eq(info.position.distance_to(expected), 0.0, 0.01, "junto a su opción")
	_area(shop, "shop/option4/itemOption").unhovered.emit()
	# Amber Ogía (sin stats) y Elixir (vida y magia) están más abajo.
	for i: int in 12:
		_area(shop, "downBtn").pressed.emit()
	var with_two_stats := false
	var with_text := false
	for slot: int in range(1, ShopScreen.VISIBLE_OPTIONS + 1):
		var item_option := shop.view.get_clip_path("shop/option%d/itemOption" % slot)
		if not item_option.visible:
			continue
		var area := _area(shop, "shop/option%d/itemOption" % slot)
		area.hovered.emit()
		var description := _text(shop, "shop/option%d/itemOption/base/description/description" % slot)
		if description == tr(&"Item_Elixir_Name").to_upper():
			with_two_stats = true
			assert_eq(icons.get_current_label(), &"stats2")
			assert_true(icons.get_clip_path("icon1/hp").visible and icons.get_clip_path("icon2/mp").visible)
		elif description == tr(&"Item_Purify_Name").to_upper():
			with_text = true
			assert_true(info.get_clip(&"textDescription").visible)
			assert_eq(_text(shop, "optionInfo/textDescription/description/description"), tr(&"PurifyShopDescription"))
		area.unhovered.emit()
	assert_true(with_two_stats and with_text, "se miraron Elixir y Amber Ogía")


func test_closing_the_shop_returns_to_the_map() -> void:
	_start(100)
	var shop := _open_shop()
	_close(shop, "accept_btn")
	assert_eq(_flow.factory.get_top_screen(), _flow.factory.map)

#endregion


#region Entrenamiento

func _open_training() -> AlienTrainingScreen:
	var training := _flow.factory.alien_training
	_open(training, func() -> void: _press(_flow.factory.map, "aliens_btn"))
	return training


## Hueco del entrenamiento de un alien (su orden en los menús).
static func _training_slot(alien_id: StringName) -> String:
	return "alienOptionsMc/alien%d" % AlienRegistry.get_alien(alien_id).menu_order


func test_training_shows_your_aliens_and_the_first_one() -> void:
	var profile := _start(100)
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Nosedeenian"))
	var training := _open_training()
	assert_eq(_text(training, "gold/value_mc/value"), "100")
	for alien: AlienData in AlienRegistry.get_aliens():
		var label := _label(training, _training_slot(alien.id))
		assert_eq(label, &"unlocked" if profile.has_alien(alien.id) else &"locked", String(alien.id))
	assert_eq(_piece(training, _training_slot(&"Insectoid") + "/picture"), AlienRegistry.get_alien(&"Insectoid").get_art(ArtRoles.TRAINING_FACE))
	assert_false(_area(training, _training_slot(&"Splixson")).is_visible_in_tree(), "los que no tienes no se eligen")
	# Primero en el orden de los menús: Insectoid (6) antes que Nosedeenian (7).
	assert_eq(training.get_selected_alien(), &"Insectoid")
	assert_eq(_text(training, "alienName/alienName"), tr(&"InsectoidName").to_upper())
	var owned := profile.get_alien(&"Insectoid")
	var formulas := AlienRegistry.formulas
	var stats := Progression.alien_stats(owned, formulas)
	assert_eq(_text(training, "alienSelectedInfo/alienLevel/levelInfo/levelNumber"), str(Progression.alien_level(owned, formulas)))
	assert_eq(_text(training, "alienSelectedInfo/alienStats/str_value/current"), str(stats.strength + owned.trained_strength))
	assert_eq(_text(training, "alienSelectedInfo/alienStats/str_value/max"), str(stats.strength + stats.max_trained_strength))
	assert_eq(_piece(training, "alienSelectedInfo/alienPicture"), AlienRegistry.get_alien(&"Insectoid").get_art(ArtRoles.TRAINING_PICTURE))
	for button_name: String in AlienTrainingScreen.TRAIN_BUTTONS:
		assert_true(training.get_button(button_name).is_enabled(), button_name)


func test_training_picture_logo_takes_the_player_watch() -> void:
	var profile := _start(100)
	profile.watch_id = &"Watch4"
	var training := _open_training()
	var logos: Array[FlashOmnitrixLogo] = []
	_find_logos(training.view.get_clip_path("alienSelectedInfo/alienPicture"), logos)
	assert_gt(logos.size(), 0, "el retrato tiene el logo del Omnitrix")
	_advance(5)
	var visible := 0
	for logo: FlashOmnitrixLogo in logos:
		if logo.is_visible_in_tree():
			visible += 1
			assert_eq(logo.get_current_label(), &"Watch4", logo.name)
	assert_gt(visible, 0, "se ve el logo")


func test_hovering_and_choosing_an_alien() -> void:
	var profile := _start(100)
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Nosedeenian"))
	var training := _open_training()
	var nosedeenian := _area(training, _training_slot(&"Nosedeenian"))
	nosedeenian.hovered.emit()
	assert_eq(_text(training, "alienName/alienName"), tr(&"NosedeenianName").to_upper(), "al pasar se ve el otro")
	nosedeenian.unhovered.emit()
	assert_eq(_text(training, "alienName/alienName"), tr(&"InsectoidName").to_upper(), "al salir vuelve el elegido")
	nosedeenian.hovered.emit()
	nosedeenian.pressed.emit()
	assert_eq(training.get_selected_alien(), &"Nosedeenian")
	assert_true(training.view.get_node_by_names(_training_slot(&"Nosedeenian") + "/selector").visible)
	assert_false(training.view.get_node_by_names(_training_slot(&"Insectoid") + "/selector").visible)
	nosedeenian.unhovered.emit()
	assert_eq(_text(training, "alienName/alienName"), tr(&"NosedeenianName").to_upper())


func test_training_a_stat_charges_the_gold_and_saves() -> void:
	var profile := _start(100)
	var training := _open_training()
	var owned := profile.get_alien(&"Insectoid")
	var before := owned.trained_strength
	var available := Training.max_points(profile, &"Insectoid", AlienStats.Trainable.STRENGTH, AlienRegistry.formulas)
	assert_gt(available, 1)
	var confirmation := _flow.factory.buy_confirmation
	_open(confirmation, func() -> void: _press(training, "train_str_btn"))
	assert_eq(_text(confirmation, "title/teamScreenTitle"), tr(&"buyConfirmationTitleTrainining"))
	assert_eq(_label(confirmation, "optionsContainer/optionsMc/stat/statIcon"), &"str")
	assert_eq(_text(confirmation, "optionsContainer/optionsMc/stat/statChangeMc/statChange"), "+1")
	assert_eq(confirmation.get_total_cost(), Training.cost(1, AlienRegistry.formulas))
	_press(confirmation, "optionsContainer/optionsMc/stat/plus_btn")
	assert_eq(_text(confirmation, "optionsContainer/optionsMc/stat/statChangeMc/statChange"), "+2")
	_press(confirmation, "optionsContainer/ok_btn")
	_advance_until(func() -> bool: return not confirmation.view.visible, "confirmación cerrada")
	var cost := Training.cost(2, AlienRegistry.formulas)
	assert_eq(owned.trained_strength, before + 2)
	assert_eq(profile.gold, 100 - cost)
	assert_eq(_text(training, "gold/value_mc/value"), str(profile.gold))
	var delta := training.view.get_clip_path("alienSelectedInfo/alienStats/delta_str")
	assert_true(delta.visible)
	assert_eq(_text(training, "alienSelectedInfo/alienStats/delta_str/container/value"), "+2")
	assert_eq(_reload().get_alien(&"Insectoid").trained_strength, before + 2, "guardado automático")


func test_a_stat_at_its_maximum_cannot_be_trained() -> void:
	var profile := _start(1000)
	var owned := profile.get_alien(&"Insectoid")
	var stats := Progression.alien_stats(owned, AlienRegistry.formulas)
	owned.trained_defense = stats.max_trained_defense
	var training := _open_training()
	assert_false(training.get_button("train_def_btn").is_enabled(), "defensa al máximo")
	assert_true(training.get_button("train_str_btn").is_enabled())


func test_closing_the_training_updates_the_map_gold() -> void:
	var profile := _start(100)
	var training := _open_training()
	profile.gold = 55
	_close(training, "close_btn")
	assert_eq(_text(_flow.factory.map, "player_gold_info/gold_number"), "55")
	assert_eq(_flow.factory.get_top_screen(), _flow.factory.map)

#endregion


#region Reloj

func _open_watch_selection() -> WatchSelectionScreen:
	var watches := _flow.factory.watch_selection
	_open(watches, func() -> void: _flow.factory.map.call("_on_watch_click"))
	return watches


func test_watch_selection_shows_the_watches_and_marks_yours() -> void:
	var profile := _start(100)
	profile.watch_id = &"Watch3"
	var watches := _open_watch_selection()
	var list := AlienRegistry.get_watches()
	for index: int in list.size():
		var slot := "watchContainer/Watch%d" % (index + 1)
		assert_eq(_piece(watches, slot + "/watchBase"), list[index].get_art(ArtRoles.WATCH_SELECTION_OPTION))
		assert_eq(_text(watches, slot + "/watchName/name_txt"), tr(list[index].name_key))
		assert_eq(_label(watches, slot), &"selected" if list[index].id == &"Watch3" else &"idle")
	assert_eq(_piece(watches, "wrist/watch"), AlienRegistry.get_watch(&"Watch3").get_art(ArtRoles.WATCH_SELECTION_WRIST))


func test_choosing_a_watch_changes_it_in_the_map_and_saves() -> void:
	var profile := _start(100)
	var watches := _open_watch_selection()
	var fifth := _area(watches, "watchContainer/Watch5")
	fifth.hovered.emit()
	assert_eq(_piece(watches, "wrist/watch"), AlienRegistry.get_watch(&"Watch5").get_art(ArtRoles.WATCH_SELECTION_WRIST), "en la muñeca el que se mira")
	fifth.unhovered.emit()
	assert_eq(_piece(watches, "wrist/watch"), AlienRegistry.get_watch(profile.watch_id).get_art(ArtRoles.WATCH_SELECTION_WRIST))
	fifth.pressed.emit()
	assert_eq(watches.get_selected_watch(), &"Watch5")
	assert_eq(_label(watches, "watchContainer/Watch5"), &"selected")
	assert_eq(_label(watches, "watchContainer/Watch1"), &"idle")
	assert_eq(profile.watch_id, &"Watch1", "hasta aceptar no cambia")
	_close(watches, "accept_btn")
	assert_eq(profile.watch_id, &"Watch5")
	assert_eq(_piece(_flow.factory.map, "watch/watch/watch/base"), AlienRegistry.get_watch(&"Watch5").get_art(ArtRoles.MAP_WATCH))
	assert_eq(_reload().watch_id, &"Watch5", "guardado automático")


func test_closing_the_watch_selection_keeps_your_watch() -> void:
	var profile := _start(100)
	var watches := _open_watch_selection()
	_area(watches, "watchContainer/Watch2").pressed.emit()
	_close(watches, "close_btn")
	assert_eq(profile.watch_id, &"Watch1")
	assert_eq(SaveManager.load_game().data.get("watch", ""), "Watch1", "no se guarda otro reloj")

#endregion


#region Teclado y mando

func test_keyboard_starts_on_the_main_choice_of_each_window() -> void:
	var profile := _start(100)
	var shop := _open_shop()
	assert_eq(shop.get_default_focus(), _area(shop, "shop/option1/itemOption"), "tienda: la primera opción comprable")
	var confirmation := _choose_shop_option(shop, 1, &"itemOption")
	assert_eq(confirmation.get_default_focus(), confirmation.get_button("optionsContainer/ok_btn").hit_area, "compra: aceptar")
	profile.gold = 0
	confirmation.call("_update_purchase_info")
	assert_eq(confirmation.get_default_focus(), confirmation.get_button("close_btn").hit_area, "sin oro: cerrar")
	profile.gold = 100
	_close(confirmation, "close_btn")
	_close(shop, "close_btn")
	var training := _open_training()
	assert_eq(training.get_default_focus(), training.get_button("train_str_btn").hit_area, "entrenamiento: entrenar fuerza")
	_close(training, "close_btn")
	var watches := _open_watch_selection()
	assert_eq(watches.get_default_focus(), _area(watches, "watchContainer/Watch1"), "reloj: el tuyo")
	_close(watches, "close_btn")
	var cards := _flow.factory.cards_screen
	_open(cards, func() -> void: _flow.factory.map.call("_on_medals_click"))
	assert_eq(cards.get_default_focus(), cards.get_button("accept_btn").hit_area, "cartas: aceptar")
	assert_eq(_flow.factory.no_gold_warning.get_default_focus(), _flow.factory.no_gold_warning.get_button("accept_btn").hit_area)

#endregion


#region Cartas

func test_cards_show_the_won_ones_and_lock_the_rest() -> void:
	var profile := _start(100)
	var tournaments := AlienRegistry.get_tournaments()
	profile.medals.append(tournaments[0].card_id)
	profile.medals.append(tournaments[2].card_id)
	var cards := _flow.factory.cards_screen
	_open(cards, func() -> void: _flow.factory.map.call("_on_medals_click"))
	for index: int in tournaments.size():
		var slot := "cardsContainer/Card%d" % (index + 1)
		var won := profile.has_medal(tournaments[index].card_id)
		assert_eq(_label(cards, slot), &"idle" if won else &"locked", slot)
		assert_eq(_text(cards, slot + "/blockNumber/blockNumber"), str(index + 1))
		assert_eq(_piece(cards, slot + "/base"), tournaments[index].get_art(ArtRoles.CARDS_SCREEN_CARD))
		var card := FlashArt.get_piece(cards.view.get_node_by_names(slot + "/base")) as FlashClip
		assert_eq(card.get_text(&"cardName").text, tr(tournaments[index].card_name_key).to_upper())
	var won_area := _area(cards, "cardsContainer/Card1")
	var locked_area := _area(cards, "cardsContainer/Card2")
	assert_eq(won_area.mouse_filter, Control.MOUSE_FILTER_STOP, "las ganadas reaccionan al ratón")
	assert_eq(locked_area.mouse_filter, Control.MOUSE_FILTER_IGNORE, "las bloqueadas no")
	won_area.hovered.emit()
	assert_eq(_label(cards, "cardsContainer/Card1"), &"over")
	_close(cards, "close_btn")
	assert_eq(_flow.factory.get_top_screen(), _flow.factory.map)

#endregion


#region Tecla de premios de prueba

## La tecla R sigue dando premios después de cerrar cualquier ventana del mapa, también mientras el
## mapa se recoloca. Al cerrarse una ventana, el mapa reproduce PopUpOUT y se para al final, no en
## FadedIn (encontrado en el equipo del director el 2026-11-20: R no hacía nada tras abrir la
## tienda o el entrenamiento).
func test_debug_rewards_work_after_closing_each_window() -> void:
	var profile := _start(100)
	var map := _flow.factory.map
	var windows: Array[ScreenWidget] = [
		_flow.factory.shop, _flow.factory.alien_training, _flow.factory.watch_selection, _flow.factory.cards_screen,
	]
	var openers: Array[Callable] = [
		func() -> void: _press(map, "shop_btn"),
		func() -> void: _press(map, "aliens_btn"),
		func() -> void: map.call("_on_watch_click"),
		func() -> void: map.call("_on_medals_click"),
	]
	for index: int in windows.size():
		var widget := windows[index]
		_open(widget, openers[index])
		assert_false(_flow.debug_grant_rewards(), "con %s encima no da premios" % widget.name)
		_close(widget, "close_btn")
		assert_eq(map.view.get_current_label(), MapScreen.LABEL_POP_UP_OUT, "el mapa vuelve con PopUpOUT")
		assert_true(map.is_open(), "el mapa cuenta como abierto tras cerrar %s" % widget.name)
		var gold := profile.gold
		assert_true(_flow.debug_grant_rewards(), "R da premios tras cerrar %s" % widget.name)
		_collect_rewards()
		assert_eq(profile.gold, gold + GameFlow.DEBUG_REWARD_GOLD, "oro cobrado tras cerrar %s" % widget.name)
		assert_true(profile.pending_rewards.is_empty())
		assert_eq(_flow.factory.get_top_screen(), map)


## Acepta una tras otra las ventanas de premio y espera a que el último llegue a su sitio. Entre un
## premio y el siguiente la ventana no llega a ocultarse: se cierra y vuelve a entrar en el mismo paso.
func _collect_rewards() -> void:
	var reward := _flow.factory.map_reward
	for index: int in 10:
		_advance_until(func() -> bool: return reward.is_completely_faded_in() or not reward.view.visible, "ventana de premio")
		if not reward.view.visible:
			break
		_press(reward, "accept_btn")
		_advance(1)
	_advance(90)

#endregion
