class_name BattleGame
extends RefCounted
## La partida de peleas en curso: una pelea rápida o un torneo (battle.BattleGame, battle.QuickBattle
## y battle.Tournament del original, y lo que GameManager hacía con ellas; hito 6, parte 3; D-051).
##
## La crea [GameFlow] cuando eliges equipo y dura hasta volver al mapa. Prepara cada pelea
## ([BattleSetup]), dice su música y calcula sus recompensas; un torneo lleva su avance en
## [member run] y su cuadro en [member bracket]. Es lógica: no conoce las pantallas.
##
## «Reintentar» una pelea rápida perdida repite los mismos rivales, el mismo escenario y el mismo
## reloj rival, como el original (GameManager.Reset), pero con una semilla nueva.

enum Type {
	QUICK_BATTLE, ## Pelea rápida (BattleGame.GAME_QUICK_BATTLE).
	TOURNAMENT, ## Torneo (BattleGame.GAME_TOURNAMENT).
}

var type: Type = Type.QUICK_BATTLE
## Tu equipo, en orden (Player.AliensChosen).
var team: Array[StringName] = []
## Avance del torneo (solo en torneos).
var run: TournamentRun = null
## Cuadro del torneo (solo en torneos).
var bracket: TournamentBracket = null
## Pelea que se juega o se va a jugar.
var current_setup: BattleSetup = null
## El torneo ya sumó sus premios de ganador a los pendientes.
var completion_rewarded: bool = false
## Lo que ganó cada alien del equipo en la última pelea ganada, en orden (para la pantalla de
## victoria).
var last_gains: Array[Rewards.AlienXpGain] = []

## Primera preparación de la pelea rápida: sus rivales, escenario y reloj se repiten al reintentar.
var _quick_setup: BattleSetup = null


## Pelea rápida con [param team_ids] (GameManager.CreateQuickBattle). El equipo debe ser válido
## ([method QuickBattle.check_team]).
static func create_quick_battle(team_ids: Array[StringName]) -> BattleGame:
	var game := BattleGame.new()
	game.type = Type.QUICK_BATTLE
	game.team = team_ids.duplicate()
	return game


## Torneo con [param team_ids] (GameManager.CreateTournament): sortea los rivales de todas sus peleas
## y su cuadro con el azar de la partida. El equipo debe ser válido
## ([method TournamentRules.check_team]).
static func create_tournament(profile: PlayerProfile, tournament: TournamentData, team_ids: Array[StringName], rng: SeededRng, formulas: GameFormulas) -> BattleGame:
	var game := BattleGame.new()
	game.type = Type.TOURNAMENT
	game.team = team_ids.duplicate()
	game.run = TournamentRun.start(profile, tournament, team_ids, rng, formulas)
	game.bracket = TournamentBracket.create(game.run, profile, rng, formulas)
	return game


func is_tournament() -> bool:
	return type == Type.TOURNAMENT


## Prepara la pelea que toca y la deja en [member current_setup]: en un torneo, la pelea actual;
## en una pelea rápida, rivales nuevos la primera vez y los mismos al reintentar. [param rng] es el
## azar de la partida y da la semilla de la pelea.
func prepare_battle(profile: PlayerProfile, rng: SeededRng, formulas: GameFormulas) -> BattleSetup:
	if is_tournament():
		current_setup = run.create_battle_setup(profile, rng, formulas)
	elif _quick_setup == null:
		_quick_setup = QuickBattle.create_setup(profile, team, rng, formulas)
		current_setup = _quick_setup
	else:
		current_setup = _retry_setup(profile, rng, formulas)
	return current_setup


## La misma pelea rápida con tu equipo como está ahora y una semilla nueva (GameManager.Reset).
func _retry_setup(profile: PlayerProfile, rng: SeededRng, formulas: GameFormulas) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.mode = _quick_setup.mode
	setup.rules = _quick_setup.rules
	setup.formulas = _quick_setup.formulas
	setup.stage = _quick_setup.stage
	setup.player_1.team = Progression.team_specs(profile, team, formulas)
	setup.player_1.inventory = profile.inventory
	setup.player_1.watch_id = profile.watch_id
	setup.player_2.team = _quick_setup.player_2.team
	setup.player_2.inventory = Inventory.new(profile.inventory.max_amount)
	setup.player_2.emergency_item = _quick_setup.player_2.emergency_item
	setup.player_2.watch_id = _quick_setup.player_2.watch_id
	setup.rng_seed = rng.next_seed()
	return setup


## Música de la pelea (playMusic): la de pelea rápida, la de torneo o, en la última pelea de un
## torneo, la de la final.
func get_music() -> StringName:
	if not is_tournament():
		return &"MusicBattle"
	return &"MusicTournamentFinal" if run.is_last_fight() else &"MusicTournament"


## Recompensas de la pelea actual ganada (Battle.GetRewards), con sus bonificaciones.
func get_battle_rewards(result: BattleResult, formulas: GameFormulas) -> Rewards.BattleRewards:
	var rivals: Array[AlienSpec] = current_setup.player_2.team if current_setup != null else []
	var xp_bonus := result.xp_bonus if result != null else 100
	var gold_bonus := result.gold_bonus if result != null else 100
	return Rewards.for_battle(rivals, is_tournament(), xp_bonus, gold_bonus, formulas)


## Cobra la cuota del torneo si toca y devuelve lo cobrado (UITournamentSelection.ChargeFee; D-023).
func charge_fee(profile: PlayerProfile, rules: GameRules) -> int:
	return run.charge_fee(profile, rules) if is_tournament() else 0


## Registra la pelea actual como ganada: en un torneo, pasa a la siguiente o lo gana
## (GameManager.CheckNextBattle y AdvanceTournament).
func record_win() -> void:
	if is_tournament():
		run.record_win()


## Registra la pelea actual como perdida: un torneo termina.
func record_loss() -> void:
	if is_tournament():
		run.record_loss()


## Se ganó el torneo (Tournament.tournamentFinished).
func is_tournament_won() -> bool:
	return is_tournament() and run.state == TournamentRun.State.WON


## Suma a los pendientes los premios de ganar el torneo, una sola vez (UIFixture.UpdateRewards).
## Devuelve true si los sumó ahora.
func add_completion_rewards(profile: PlayerProfile) -> bool:
	if not is_tournament_won() or completion_rewarded:
		return false
	Rewards.add_tournament_completion(profile, run.tournament)
	completion_rewarded = true
	return true
