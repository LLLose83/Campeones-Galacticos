class_name PlayerProfile
extends RefCounted
## Perfil del jugador: todo lo que se guarda de una partida (DISEÑO §12; D-024, D-038).
##
## Solo contiene estado; las reglas que lo cambian están en Progression, Training, Shop, Rewards y
## TournamentRun. El nivel del jugador y el de sus aliens no se guardan: se calculan con la XP.
## [method to_dict] da los datos que guarda SaveManager (hito 6) y [method from_dict] los recupera.

## Reloj elegido: Watch1…Watch8 (solo cambia el color del Omnitrix).
var watch_id: StringName = &"Watch1"
## XP del jugador.
var xp: int = 0
## Oro. Nunca baja de 0, como en el original (Player.gold).
var gold: int = 0:
	set(value):
		gold = maxi(value, 0)
## Cartas de héroe (medallas) ganadas, en orden.
var medals: Array[StringName] = []
## Aliens del jugador, en el orden en que los consiguió.
var aliens: Array[OwnedAlien] = []
## Objetos.
var inventory: Inventory = Inventory.new()
## Premios por entregar al volver al mapa.
var pending_rewards: PendingRewards = PendingRewards.new()
## Tutorial terminado (tutorialFinished).
var tutorial_finished: bool = false
## Sección del tutorial en la que está (tutorialSection; DISEÑO §3.1).
var tutorial_section: int = 0
## Logros locales conseguidos (D-020; hito 6).
var badges: Array[StringName] = []


## Reconstruye un perfil guardado con [method to_dict]. Los datos que falten toman su valor por
## defecto y las entradas sin id se descartan.
static func from_dict(data: Dictionary, max_item_amount: int = 99) -> PlayerProfile:
	var profile := PlayerProfile.new()
	profile.watch_id = StringName(str(data.get("watch", "Watch1")))
	profile.xp = maxi(int(data.get("xp", 0)), 0)
	profile.gold = int(data.get("gold", 0))
	profile.medals = IdList.from_variant(data.get("medals", []))
	var aliens_data: Variant = data.get("aliens", [])
	if aliens_data is Array:
		for entry: Variant in aliens_data:
			if entry is Dictionary:
				var owned := OwnedAlien.from_dict(entry)
				if owned != null and profile.get_alien(owned.alien_id) == null:
					profile.aliens.append(owned)
	var inventory_data: Variant = data.get("inventory", [])
	profile.inventory = Inventory.from_array(inventory_data if inventory_data is Array else [], max_item_amount)
	var pending_data: Variant = data.get("pending_rewards", {})
	profile.pending_rewards = PendingRewards.from_dict(pending_data if pending_data is Dictionary else {})
	var tutorial_data: Variant = data.get("tutorial", {})
	if tutorial_data is Dictionary:
		profile.tutorial_finished = bool((tutorial_data as Dictionary).get("finished", false))
		profile.tutorial_section = int((tutorial_data as Dictionary).get("section", 0))
	profile.badges = IdList.from_variant(data.get("badges", []))
	return profile


## El alien del jugador con ese id, o null si no lo tiene.
func get_alien(alien_id: StringName) -> OwnedAlien:
	for owned: OwnedAlien in aliens:
		if owned.alien_id == alien_id:
			return owned
	return null


func has_alien(alien_id: StringName) -> bool:
	return get_alien(alien_id) != null


## Ids de los aliens del jugador, en orden.
func get_alien_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for owned: OwnedAlien in aliens:
		ids.append(owned.alien_id)
	return ids


func has_medal(card_id: StringName) -> bool:
	return medals.has(card_id)


func to_dict() -> Dictionary:
	var aliens_data: Array[Dictionary] = []
	for owned: OwnedAlien in aliens:
		aliens_data.append(owned.to_dict())
	return {
		"watch": String(watch_id),
		"xp": xp,
		"gold": gold,
		"medals": IdList.to_strings(medals),
		"aliens": aliens_data,
		"inventory": inventory.to_array(),
		"pending_rewards": pending_rewards.to_dict(),
		"tutorial": {"finished": tutorial_finished, "section": tutorial_section},
		"badges": IdList.to_strings(badges),
	}
