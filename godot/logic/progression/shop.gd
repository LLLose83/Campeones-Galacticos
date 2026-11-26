@abstract
class_name Shop
extends RefCounted
## Tienda (UIShop y UIBuyConfirmation del original; DISEÑO §8 y §11).
##
## Vende objetos (de 1 hasta completar 99 unidades) y aliens. Cada opción pide un nivel de
## jugador; un alien que ya tienes no se puede comprar y solo se venden los aliens disponibles.

## Estado de una opción de la tienda para el jugador.
enum OfferState {
	AVAILABLE, ## Se puede comprar.
	LOCKED, ## Falta nivel de jugador.
	OWNED, ## Alien que ya tiene.
	FULL, ## Objeto con el máximo de unidades.
}

enum Result {
	OK, ## Comprado.
	LOCKED, ## Falta nivel de jugador.
	OWNED, ## Ya tiene el alien.
	FULL, ## Ya tiene el máximo de unidades.
	INVALID_AMOUNT, ## Cantidad fuera de rango.
	NOT_ENOUGH_GOLD, ## No le alcanza el oro.
	NOT_SOLD, ## La opción no está en la tienda.
}


## Una opción de la tienda tal como la ve el jugador.
class Offer:
	extends RefCounted
	## Opción de la tienda.
	var entry: ShopEntryData
	var state: OfferState = OfferState.AVAILABLE
	## Unidades que puede comprar como máximo (1 para los aliens; 0 si no puede comprar).
	var max_amount: int = 0


## Opciones de la tienda en su orden, sin los aliens no disponibles (UIShop.FiltrateAvailableAliens).
static func get_offers(profile: PlayerProfile, shop: ShopData, formulas: GameFormulas) -> Array[Offer]:
	var offers: Array[Offer] = []
	for entry: ShopEntryData in shop.entries:
		if entry.is_alien() and not entry.alien.available:
			continue
		offers.append(get_offer(profile, entry, formulas))
	return offers


## Estado de una opción para el jugador (UIShop.SetUpItemOption y SetUpAlienOption).
static func get_offer(profile: PlayerProfile, entry: ShopEntryData, formulas: GameFormulas) -> Offer:
	var offer := Offer.new()
	offer.entry = entry
	if entry.is_alien():
		if profile.has_alien(entry.alien.id):
			offer.state = OfferState.OWNED
		elif entry.required_player_level > Progression.player_level(profile, formulas):
			offer.state = OfferState.LOCKED
		else:
			offer.max_amount = 1
	else:
		var owned_units := profile.inventory.get_amount(entry.item.id)
		if owned_units >= profile.inventory.max_amount:
			offer.state = OfferState.FULL
		elif entry.required_player_level > Progression.player_level(profile, formulas):
			offer.state = OfferState.LOCKED
		else:
			offer.max_amount = profile.inventory.max_amount - owned_units
	return offer


## Compra [param amount] unidades de una opción de la tienda.
static func buy(profile: PlayerProfile, shop: ShopData, entry: ShopEntryData, amount: int, formulas: GameFormulas) -> Result:
	if not shop.entries.has(entry):
		return Result.NOT_SOLD
	if entry.is_alien() and not entry.alien.available:
		return Result.NOT_SOLD
	var offer := get_offer(profile, entry, formulas)
	match offer.state:
		OfferState.LOCKED:
			return Result.LOCKED
		OfferState.OWNED:
			return Result.OWNED
		OfferState.FULL:
			return Result.FULL
	if amount < 1 or amount > offer.max_amount:
		return Result.INVALID_AMOUNT
	var price := entry.price * amount
	if profile.gold < price:
		return Result.NOT_ENOUGH_GOLD
	profile.gold -= price
	if entry.is_alien():
		Progression.add_alien(profile, entry.alien)
	else:
		profile.inventory.add(entry.item.id, amount)
		Badges.check_items(profile)
	return Result.OK
