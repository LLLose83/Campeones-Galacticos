extends GutTest
## Objetos y tienda importados contra DISEÑO §8 y §11.

const DesignTables := preload("res://tests/unit/content/design_tables.gd")


func test_item_matches_design(expected: Array = use_parameters(DesignTables.ITEMS)) -> void:
	var item_id: StringName = expected[0]
	var item := AlienRegistry.get_item(item_id)
	assert_not_null(item, "Falta el objeto %s." % item_id)
	if item == null:
		return
	assert_eq(tr(item.name_key), expected[1], "nombre")
	var effects: Array = expected[2]
	assert_eq(item.effects.size(), effects.size(), "número de efectos")
	for index: int in mini(item.effects.size(), effects.size()):
		var expected_effect: Array = effects[index]
		assert_eq(item.effects[index].effect.id, expected_effect[0], "efecto %d" % (index + 1))
		assert_eq(item.effects[index].power, expected_effect[1], "potencia %d" % (index + 1))
	assert_eq(item.targetable, expected[3], "elegir alien")
	var entry := AlienRegistry.shop.get_item_entry(item_id)
	var price: int = expected[4]
	if price < 0:
		assert_null(entry, "no se vende")
	else:
		assert_not_null(entry, "se vende")
		if entry != null:
			assert_eq(entry.price, price, "precio")
			assert_eq(entry.required_player_level, expected[5], "nivel")


func test_shop_alien_matches_design(expected: Array = use_parameters(DesignTables.SHOP_ALIENS)) -> void:
	var entry := AlienRegistry.shop.get_alien_entry(expected[0])
	assert_not_null(entry, "Se vende %s." % expected[0])
	if entry != null:
		assert_true(entry.is_alien())
		assert_eq(entry.price, expected[1], "precio")
		assert_eq(entry.required_player_level, expected[2], "nivel")


func test_shop_sells_19_items_and_6_aliens() -> void:
	var items := 0
	var aliens := 0
	for entry: ShopEntryData in AlienRegistry.shop.entries:
		if entry.is_alien():
			aliens += 1
		else:
			items += 1
	assert_eq([items, aliens], [19, 6])


func test_inventory_order_lists_the_shop_items_in_order() -> void:
	var expected: Array[StringName] = []
	for row: Array in DesignTables.ITEMS:
		if int(row[4]) >= 0:
			expected.append(row[0])
	var actual: Array[StringName] = []
	for item: ItemData in AlienRegistry.shop.inventory_order:
		actual.append(item.id)
	assert_eq(actual, expected)


func test_special_items_have_no_effects() -> void:
	var switch_item := AlienRegistry.get_item(&"Switch")
	assert_eq(switch_item.special, ItemData.Special.SWITCH_ALIEN)
	assert_true(switch_item.effects.is_empty())
	var switch_opponent := AlienRegistry.get_item(&"SwitchE")
	assert_eq(switch_opponent.special, ItemData.Special.SWITCH_OPPONENT_ALIEN)
	assert_true(switch_opponent.effects.is_empty())
	assert_eq(AlienRegistry.get_item(&"Heal_1").special, ItemData.Special.NONE)


func test_use_limits_follow_design() -> void:
	var expected: Dictionary[StringName, ItemData.UseLimit] = {
		&"Invulnerability": ItemData.UseLimit.ONCE_PER_TURN,
		&"Doubleaction": ItemData.UseLimit.ONCE_PER_TURN,
		&"Bonusxp": ItemData.UseLimit.ONCE_PER_BATTLE,
		&"Bonusgold": ItemData.UseLimit.ONCE_PER_BATTLE,
	}
	for item: ItemData in AlienRegistry.get_items():
		var limit: ItemData.UseLimit = expected.get(item.id, ItemData.UseLimit.NONE)
		assert_eq(item.use_limit, limit, str(item.id))


func test_shop_descriptions() -> void:
	assert_eq(tr(AlienRegistry.get_item(&"Heal_1").description_key), "RECUPERA VIDA")
	assert_eq(tr(AlienRegistry.get_item(&"Elixir").description_key), "RECUPERA ENERGÍA Y MAGIA")
	assert_eq(tr(AlienRegistry.get_item(&"Switch").description_key), "ÚSALO PARA CAMBIAR A TUS ALIENS")
	assert_eq(AlienRegistry.get_item(&"Invulnerability").description_key, &"")
