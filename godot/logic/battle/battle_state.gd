class_name BattleState
extends RefCounted
## Todo el estado de una pelea (Battle del original, sin la vista ni la máquina de estados): los dos
## bandos, el jugador en turno, las acciones que le quedan, las bonificaciones de recompensa y el
## generador aleatorio (D-025).
##
## Lo modifica BattleEngine y lo leen los comportamientos de los efectos, la IA y la interfaz. No
## depende de nodos.

## Preparación con la que empezó (reglas, fórmulas, tipo de pelea).
var setup: BattleSetup
## Generador aleatorio de la pelea. Solo lo usan las reglas: la IA tiene el suyo, así que con la
## misma semilla y las mismas decisiones la pelea se repite igual.
var rng: SeededRng
## Bandos 1 y 2.
var side_1: BattleSide
var side_2: BattleSide
## Jugador en turno: 1 o 2.
var active_player: int = 1
## Turnos empezados (cada turno de cada jugador cuenta uno).
var turn: int = 0
## Acciones que le quedan al jugador en turno (1, o 2 con Galvan-Tec).
var actions_left: int = 0
## Bonificaciones de recompensa en % (objetos de XP y de oro).
var xp_bonus: int = 100
var gold_bonus: int = 100
## Objetos usados en el turno en curso (para los de "una vez por turno").
var items_used_this_turn: Array[StringName] = []

## Reglas (B1–B9).
var rules: GameRules:
	get:
		return setup.rules
## Fórmulas.
var formulas: GameFormulas:
	get:
		return setup.formulas


static func create(battle_setup: BattleSetup) -> BattleState:
	var state := BattleState.new()
	state.setup = battle_setup
	state.rng = SeededRng.with_seed(battle_setup.rng_seed)
	state.side_1 = BattleSide.create(battle_setup.player_1, 1, battle_setup.formulas)
	state.side_2 = BattleSide.create(battle_setup.player_2, 2, battle_setup.formulas)
	return state


## El rival de un jugador.
static func opponent_of(player: int) -> int:
	return 2 if player == 1 else 1


func get_side(player: int) -> BattleSide:
	return side_1 if player == 1 else side_2


func get_active_side() -> BattleSide:
	return get_side(active_player)


func get_enemy_side() -> BattleSide:
	return get_side(opponent_of(active_player))


## Alien en combate del jugador en turno.
func get_active_alien() -> BattleAlien:
	return get_active_side().get_active_alien()


## Alien en combate del rival del jugador en turno.
func get_enemy_alien() -> BattleAlien:
	return get_enemy_side().get_active_alien()


func to_dict() -> Dictionary:
	return {
		"active_player": active_player,
		"turn": turn,
		"actions_left": actions_left,
		"xp_bonus": xp_bonus,
		"gold_bonus": gold_bonus,
		"items_used_this_turn": IdList.to_strings(items_used_this_turn),
		"side_1": side_1.to_dict(),
		"side_2": side_2.to_dict(),
		"rng": rng.to_dict(),
	}
