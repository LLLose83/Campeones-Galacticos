class_name BattleHudAlien
extends RefCounted
## Lo que el HUD de combate muestra de un alien (el AlienInfo del original).
##
## La lógica resuelve cada paso de la pelea al instante (D-025): cuando la escena empieza a
## mostrar una tanda de eventos, el estado de la pelea ya está al final de la tanda. Por eso el HUD
## no lee el estado mientras se reproducen los eventos: muestra estos valores, que quien reproduce
## los eventos va cambiando con los datos de cada uno. Cuando la pelea pide una decisión ya no hay
## eventos pendientes, y estos valores coinciden con el estado.

var data: AlienData
## Jugador (1 o 2) y posición en su equipo.
var player: int = 1
var index: int = 0
var level: int = 1
var hp: int = 0
var max_hp: int = 1
var mp: int = 0
var max_mp: int = 0
## Stats totales y máximos (las barras de stats).
var strength: int = 0
var max_strength: int = 1
var defense: int = 0
var max_defense: int = 1
var agility: int = 0
var max_agility: int = 1
## Ids de los estados de su lista de efectos, en orden (los iconos bajo sus barras).
var state_effects: Array[StringName] = []
## Sufre un estado negativo puesto por el rival (el icono «alterado» de los menús).
var negative_state: bool = false
## Está atrapado (no puede cambiarse).
var trapped: bool = false


## Los valores de un alien de la pelea en este momento.
static func from_battle_alien(alien: BattleAlien) -> BattleHudAlien:
	var info := BattleHudAlien.new()
	info.sync_from(alien)
	return info


## Copia los valores actuales de [param alien].
func sync_from(alien: BattleAlien) -> void:
	data = alien.get_data()
	player = alien.player
	index = alien.index
	level = alien.level
	hp = alien.hp
	max_hp = alien.max_hp
	mp = alien.mp
	max_mp = alien.max_mp
	strength = alien.get_strength()
	max_strength = alien.max_strength
	defense = alien.get_defense()
	max_defense = alien.max_defense
	agility = alien.get_agility()
	max_agility = alien.max_agility
	negative_state = alien.is_affected_by_negative_state()
	trapped = alien.has_effect(BattleHud.TRAPPED_EFFECT)
	state_effects.clear()
	for effect: BattleEffect in alien.effects:
		if effect.data.is_state_effect:
			state_effects.append(effect.get_id())


func is_alive() -> bool:
	return hp > 0


## Nombre visible.
func get_display_name() -> String:
	return tr(data.name_key) if data != null else ""


## Total y máximo de un stat: &"str", &"def" o &"agl" (los nombres de los clips del original).
func get_stat(stat: StringName) -> int:
	match stat:
		&"str":
			return strength
		&"def":
			return defense
	return agility


func get_max_stat(stat: StringName) -> int:
	match stat:
		&"str":
			return max_strength
		&"def":
			return max_defense
	return max_agility
