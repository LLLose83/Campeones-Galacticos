class_name TournamentRun
extends RefCounted
## Un torneo en curso (battle/Tournament, UITournamentSelection.ChargeFee y GameManager del original;
## DISEÑO §10): el equipo, los rivales de todas las peleas, la pelea actual y la cuota.
##
## Los rivales de todas las peleas se sortean al empezar, como en el original. Si se pierde una
## pelea el torneo termina; para volver a intentarlo se empieza otro (con otros rivales y, D-023,
## pagando otra vez la cuota).

enum State {
	IN_PROGRESS, ## Quedan peleas.
	WON, ## Ganó la última pelea.
	LOST, ## Perdió una pelea.
}

## Torneo.
var tournament: TournamentData
## Ids del equipo, en orden.
var team: Array[StringName] = []
## Pelea actual, desde 0.
var fight_index: int = 0
## Equipo rival de cada pelea (cada elemento es un Array[AlienSpec]).
var rival_teams: Array[Array] = []
## Reloj del rival de cada pelea.
var rival_watches: Array[StringName] = []
## Veces que se cobró la cuota.
var fees_paid: int = 0
var state: State = State.IN_PROGRESS

## Pelea en la que se cobró la cuota por última vez (−1: ninguna).
var _fee_fight_index: int = -1


## Empieza un torneo con un equipo válido (ver TournamentRules.check_team) y sortea los rivales de
## todas sus peleas con el azar de la partida.
static func start(profile: PlayerProfile, tournament_data: TournamentData, team_ids: Array[StringName], rng: SeededRng, formulas: GameFormulas) -> TournamentRun:
	var run := TournamentRun.new()
	run.tournament = tournament_data
	run.team = team_ids.duplicate()
	run.rival_teams = RivalGenerator.tournament_teams(tournament_data, Progression.max_alien_level(profile, formulas), rng, formulas)
	for fight: TournamentFightData in tournament_data.fights:
		run.rival_watches.append(Progression.random_rival_watch(profile.watch_id, rng))
	return run


func get_fight_count() -> int:
	return tournament.fights.size()


## Número de la pelea actual, desde 1.
func get_fight_number() -> int:
	return fight_index + 1


func get_current_fight() -> TournamentFightData:
	return tournament.fights[fight_index]


func is_last_fight() -> bool:
	return fight_index == get_fight_count() - 1


func is_finished() -> bool:
	return state != State.IN_PROGRESS


## Equipo rival de una pelea (por defecto, la actual).
func get_rival_team(index: int = -1) -> Array[AlienSpec]:
	var team_specs: Array[AlienSpec] = rival_teams[fight_index if index < 0 else index]
	return team_specs


## Cobra la cuota si toca al empezar la pelea actual y devuelve lo cobrado. D-023: una sola vez, al
## empezar la primera pelea; con GameRules.tournament_fee_per_fight, en cada pelea, como el
## original. El oro no baja de 0.
func charge_fee(profile: PlayerProfile, rules: GameRules) -> int:
	if tournament.entry_fee <= 0 or _fee_fight_index == fight_index:
		return 0
	if fees_paid > 0 and not rules.tournament_fee_per_fight:
		return 0
	var before := profile.gold
	profile.gold -= tournament.entry_fee
	fees_paid += 1
	_fee_fight_index = fight_index
	return before - profile.gold


## Prepara la pelea actual. [param rng] da la semilla de la pelea.
func create_battle_setup(profile: PlayerProfile, rng: SeededRng, formulas: GameFormulas) -> BattleSetup:
	var fight := get_current_fight()
	var setup := BattleSetup.new()
	setup.mode = BattleSetup.Mode.TOURNAMENT
	setup.rules = formulas.rules
	setup.formulas = formulas
	setup.stage = fight.stage
	setup.player_1.team = Progression.team_specs(profile, team, formulas)
	setup.player_1.inventory = profile.inventory
	setup.player_1.watch_id = profile.watch_id
	setup.player_2.team = get_rival_team()
	setup.player_2.inventory = Inventory.new(profile.inventory.max_amount)
	for item: ItemData in fight.rival_items:
		if item != null:
			setup.player_2.inventory.add(item.id)
	setup.player_2.emergency_item = formulas.rules.ai_emergency_item
	setup.player_2.watch_id = rival_watches[fight_index]
	setup.rng_seed = rng.next_seed()
	return setup


## Registra la pelea actual como ganada: pasa a la siguiente o el torneo queda ganado.
func record_win() -> void:
	if is_finished():
		return
	if is_last_fight():
		state = State.WON
	else:
		fight_index += 1


## Registra la pelea actual como perdida: el torneo termina ("Estás fuera del torneo").
func record_loss() -> void:
	if not is_finished():
		state = State.LOST
