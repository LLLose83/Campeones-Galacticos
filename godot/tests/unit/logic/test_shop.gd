extends GutTest
## Tienda (DISEÑO §8 y §11): nivel de jugador, máximo de 99 unidades y aliens que ya tienes.

var _formulas: GameFormulas
var _shop: ShopData
var _profile: PlayerProfile


func before_all() -> void:
	_formulas = AlienRegistry.formulas
	_shop = AlienRegistry.shop


func before_each() -> void:
	_profile = Progression.new_profile(AlienRegistry.new_game, false, 99)


func _offer(entry: ShopEntryData) -> Shop.Offer:
	return Shop.get_offer(_profile, entry, _formulas)


func test_offers_follow_the_shop_order() -> void:
	var offers := Shop.get_offers(_profile, _shop, _formulas)
	assert_eq(offers.size(), _shop.entries.size(), "todos los aliens de la tienda están disponibles")
	assert_same(offers[0].entry, _shop.entries[0])


func test_item_offer_states() -> void:
	var heal_1 := _shop.get_item_entry(&"Heal_1")
	assert_eq(_offer(heal_1).state, Shop.OfferState.AVAILABLE)
	assert_eq(_offer(heal_1).max_amount, 97, "tiene 2 de 99")
	assert_eq(_offer(_shop.get_item_entry(&"Heal_2")).state, Shop.OfferState.LOCKED, "pide nivel 6")
	_profile.inventory.add(&"Heal_1", 97)
	assert_eq(_offer(heal_1).state, Shop.OfferState.FULL)


func test_alien_offer_states() -> void:
	assert_eq(_offer(_shop.get_alien_entry(&"Insectoid")).state, Shop.OfferState.OWNED)
	assert_eq(_offer(_shop.get_alien_entry(&"Splixson")).state, Shop.OfferState.AVAILABLE)
	assert_eq(_offer(_shop.get_alien_entry(&"Pyronite")).state, Shop.OfferState.LOCKED)


func test_buying_items() -> void:
	var heal_1 := _shop.get_item_entry(&"Heal_1")
	assert_eq(Shop.buy(_profile, _shop, heal_1, 2, _formulas), Shop.Result.OK)
	assert_eq(_profile.gold, 20, "2 × 40")
	assert_eq(_profile.inventory.get_amount(&"Heal_1"), 4)
	assert_eq(Shop.buy(_profile, _shop, heal_1, 1, _formulas), Shop.Result.NOT_ENOUGH_GOLD)
	assert_eq(Shop.buy(_profile, _shop, heal_1, 0, _formulas), Shop.Result.INVALID_AMOUNT)
	assert_eq(Shop.buy(_profile, _shop, heal_1, 96, _formulas), Shop.Result.INVALID_AMOUNT, "pasaría de 99")


func test_buying_an_alien_gives_its_offsets() -> void:
	_profile.gold = 1000
	_profile.xp = _formulas.player_level_xp(9)
	assert_eq(Shop.buy(_profile, _shop, _shop.get_alien_entry(&"Pyronite"), 1, _formulas), Shop.Result.OK)
	assert_eq(_profile.gold, 100)
	assert_eq(_profile.get_alien(&"Pyronite").xp, 583)
	assert_eq(Shop.buy(_profile, _shop, _shop.get_alien_entry(&"Pyronite"), 1, _formulas), Shop.Result.OWNED)


func test_locked_and_unsold_options_cannot_be_bought() -> void:
	_profile.gold = 10000
	assert_eq(Shop.buy(_profile, _shop, _shop.get_item_entry(&"Revive"), 1, _formulas), Shop.Result.LOCKED)
	var not_sold := ShopEntryData.new()
	not_sold.item = AlienRegistry.get_item(&"Bonusxp")
	assert_eq(Shop.buy(_profile, _shop, not_sold, 1, _formulas), Shop.Result.NOT_SOLD)
	assert_eq(_profile.gold, 10000)
