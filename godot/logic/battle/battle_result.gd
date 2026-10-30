class_name BattleResult
extends RefCounted
## Resultado de una pelea terminada: quién ganó y lo que necesitan las recompensas y las insignias
## (Battle.BattleIsOver y Battle.GetRewards).

## Jugador ganador: 1 o 2. Gana el jugador 1 si le queda algún alien vivo.
var winner: int = 0
## Turnos empezados (cada turno de cada jugador cuenta uno).
var turns: int = 0
## Bonificaciones de recompensa en % que dejaron los objetos (Rewards.for_battle).
var xp_bonus: int = 100
var gold_bonus: int = 100
## Tamaño de cada equipo (insignia "Maestro": ganar con 1 alien contra 3 o más; hito 6).
var team_size_1: int = 0
var team_size_2: int = 0
## Aliens que quedan vivos en cada equipo.
var alive_1: int = 0
var alive_2: int = 0


func player_1_won() -> bool:
	return winner == 1


func to_dict() -> Dictionary:
	return {
		"winner": winner,
		"turns": turns,
		"xp_bonus": xp_bonus,
		"gold_bonus": gold_bonus,
		"team_size_1": team_size_1,
		"team_size_2": team_size_2,
		"alive_1": alive_1,
		"alive_2": alive_2,
	}
