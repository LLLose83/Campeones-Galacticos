class_name BattleSetup
extends RefCounted
## Todo lo que necesita una pelea para empezar (D-025): los dos bandos, el escenario, el tipo de
## pelea (decide las recompensas), las reglas, las fórmulas y la semilla.
##
## Lo crean QuickBattle.create_setup y TournamentRun.create_battle_setup; el simulador y las pruebas
## lo arman a mano. BattleEngine.new(setup) crea la pelea.

## Tipo de pelea.
enum Mode {
	QUICK_BATTLE, ## Pelea rápida.
	TOURNAMENT, ## Pelea de torneo: recompensas × 1,5.
	EXHIBITION, ## Pelea libre (simulador y pruebas): no da recompensas.
}

var mode: Mode = Mode.EXHIBITION
## Escenario (solo cuenta para la presentación).
var stage: StageData
## Bando del jugador 1 (izquierda; siempre empieza).
var player_1: BattleSideSetup = BattleSideSetup.new()
## Bando del jugador 2 (derecha; la IA en el juego).
var player_2: BattleSideSetup = BattleSideSetup.new()
## Reglas (B1–B9).
var rules: GameRules
## Fórmulas.
var formulas: GameFormulas
## Semilla del generador aleatorio de la pelea: con la misma semilla y las mismas decisiones, la
## pelea se repite igual.
var rng_seed: int = 0


## Bando de un jugador (1 o 2).
func get_side(player: int) -> BattleSideSetup:
	return player_1 if player == 1 else player_2


func is_tournament() -> bool:
	return mode == Mode.TOURNAMENT
