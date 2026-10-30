class_name BattleSide
extends RefCounted
## Un bando durante la pelea: sus aliens, cuál está en combate, sus objetos y los que ya usó
## (D-025).

## Jugador: 1 (izquierda, siempre empieza) o 2.
var player: int = 1
## Aliens en el orden del equipo.
var aliens: Array[BattleAlien] = []
## Posición del alien que está en combate.
var active_index: int = 0
## Objetos que puede usar. El del jugador es el inventario de su perfil (lo gastado se gasta de
## verdad, como en el original).
var inventory: Inventory
## D-015: objeto que usa gratis cuando no tiene ninguna otra acción (Amber Ogía de la IA), o null.
var emergency_item: ItemData
## Reloj (cosmético).
var watch_id: StringName = &"Watch1"
## Objetos usados en esta pelea (para los de "una vez por pelea").
var items_used: Array[StringName] = []


## Crea el bando de una pelea a partir de su preparación. El primer alien vivo entra en combate.
static func create(setup: BattleSideSetup, player_number: int, formulas: GameFormulas) -> BattleSide:
	var side := BattleSide.new()
	side.player = player_number
	for i: int in setup.team.size():
		side.aliens.append(BattleAlien.create(setup.team[i], player_number, i, formulas))
	side.inventory = setup.inventory if setup.inventory != null else Inventory.new()
	side.emergency_item = setup.emergency_item
	side.watch_id = setup.watch_id
	side.active_index = maxi(side.first_alive_index(), 0)
	return side


## Alien en combate.
func get_active_alien() -> BattleAlien:
	return aliens[active_index]


func get_alien(team_index: int) -> BattleAlien:
	if team_index < 0 or team_index >= aliens.size():
		return null
	return aliens[team_index]


func has_alive_aliens() -> bool:
	return first_alive_index() != -1


func count_alive() -> int:
	var count := 0
	for alien: BattleAlien in aliens:
		if alien.is_alive():
			count += 1
	return count


## Posición del primer alien vivo, sin contar [param excluded]; −1 si no hay ninguno.
func first_alive_index(excluded: int = -1) -> int:
	for alien: BattleAlien in aliens:
		if alien.index != excluded and alien.is_alive():
			return alien.index
	return -1


func to_dict() -> Dictionary:
	var alien_list: Array[Dictionary] = []
	for alien: BattleAlien in aliens:
		alien_list.append(alien.to_dict())
	return {
		"player": player,
		"active_index": active_index,
		"aliens": alien_list,
		"inventory": inventory.to_array(),
		"items_used": IdList.to_strings(items_used),
	}
