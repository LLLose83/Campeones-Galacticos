class_name PendingRewards
extends RefCounted
## Premios ganados que se entregan al volver al mapa (newRewards del original; DISEÑO §3).
##
## Se entregan uno a uno, cada uno con su ventana, en este orden: XP del jugador → oro → medallas
## → aliens → objetos (UIMap.CheckNewRewards). Ver Rewards.deliver_next.

## XP de jugador pendiente.
var xp: int = 0
## Oro pendiente.
var gold: int = 0
## Cartas de héroe (medallas) pendientes, en orden.
var medals: Array[StringName] = []
## Aliens pendientes.
var aliens: Array[StringName] = []
## Objetos pendientes, una unidad por elemento.
var items: Array[StringName] = []


static func from_dict(data: Dictionary) -> PendingRewards:
	var pending := PendingRewards.new()
	pending.xp = maxi(int(data.get("xp", 0)), 0)
	pending.gold = maxi(int(data.get("gold", 0)), 0)
	pending.medals = IdList.from_variant(data.get("medals", []))
	pending.aliens = IdList.from_variant(data.get("aliens", []))
	pending.items = IdList.from_variant(data.get("items", []))
	return pending


func is_empty() -> bool:
	return xp <= 0 and gold <= 0 and medals.is_empty() and aliens.is_empty() and items.is_empty()


func to_dict() -> Dictionary:
	return {
		"xp": xp,
		"gold": gold,
		"medals": IdList.to_strings(medals),
		"aliens": IdList.to_strings(aliens),
		"items": IdList.to_strings(items),
	}

