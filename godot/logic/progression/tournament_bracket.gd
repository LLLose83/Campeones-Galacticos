class_name TournamentBracket
extends RefCounted
## Cuadro de un torneo: los equipos de cada ronda, su líder y su reloj, y quién sigue vivo
## (UIFixture.CreateTeams, RandomizeTeamLocations, CreateRandomAliensList, CreateRandomWatchList,
## CreateProgression y TournamentTeamData del original; DISEÑO §10; D-053).
##
## Hay 2^peleas equipos. Los rivales de verdad son las peleas del torneo ([TournamentRun]): el
## rival de la pelea k va en la posición 2^k, con el líder (su último alien) y el reloj de esa
## pelea. Los demás equipos son de relleno: un líder y un reloj al azar. Después se barajan las
## posiciones sin romper el cuadro (se intercambian ramas hermanas) y se decide de antemano quién
## pasa cada ronda: tú, los rivales de las peleas y, entre dos de relleno, uno al azar. Todo con el
## azar de la partida, no en la pantalla como en el original (D-053), así se puede probar y repetir.
##
## Diferencia con el original, a propósito: los líderes de relleno no repiten el tuyo ni el de
## ningún rival. El original quería excluirlos, pero por un fallo solo excluía al de la última pelea
## (en CreateRandomAliensList, cada líder sustituía al anterior en la lista de excluidos).

## Tipo de equipo (TournamentTeamData).
enum TeamType {
	WINNER = 1, ## El rival de una pelea: llega hasta ti.
	LOSER = 2, ## Relleno.
	PLAYER = 3, ## Tu equipo.
}

## Estado de un equipo en una ronda (TournamentTeamData).
enum TeamState {
	ALIVE = 1, ## Sigue en el torneo.
	DEAD = 2, ## Perdió en esta ronda.
}


## Un equipo del cuadro (TournamentTeamData).
class Team:
	extends RefCounted
	var leader_id: StringName = &""
	var watch_id: StringName = &""
	var type: TeamType = TeamType.LOSER
	var state: TeamState = TeamState.ALIVE

	static func create(leader: StringName, watch: StringName, team_type: TeamType) -> Team:
		var team := Team.new()
		team.leader_id = leader
		team.watch_id = watch
		team.type = team_type
		return team

	## Copia del equipo para la ronda siguiente (clone).
	func copy() -> Team:
		var team := Team.create(leader_id, watch_id, type)
		team.state = state
		return team


## Equipos de cada ronda, desde la primera: la ronda k (desde 0) tiene 2^(peleas − k) equipos
## (cada elemento es un Array[Team]). Hay tantas rondas como peleas.
var rounds: Array[Array] = []
## Tu equipo en la primera ronda.
var player_team: Team = null


## Crea el cuadro de [param run]: tu líder es el alien de más nivel de tu equipo, con tu reloj; los
## rivales de las peleas llevan su último alien y el reloj de su pelea.
static func create(run: TournamentRun, profile: PlayerProfile, rng: SeededRng, formulas: GameFormulas) -> TournamentBracket:
	var bracket := TournamentBracket.new()
	var fights := run.get_fight_count()
	var total_teams := 1 << fights
	var player_leader := Progression.team_leader_id(profile, run.team, formulas)
	var leaders: Array[StringName] = []
	for index: int in fights:
		leaders.append(fight_leader_id(run, index))
	var excluded: Array[StringName] = leaders.duplicate()
	excluded.append(player_leader)
	var fillers := _random_aliens(total_teams - (fights + 1), Progression.max_alien_level(profile, formulas), excluded, rng)
	var watches := _random_watches(total_teams - 1 - fights, profile.watch_id, rng)
	var first_round: Array[Team] = []
	var fight := 1
	for position: int in range(1, total_teams + 1):
		var team: Team
		if position == 1:
			team = Team.create(player_leader, profile.watch_id, TeamType.PLAYER)
			bracket.player_team = team
		elif position == 1 << fight:
			team = Team.create(leaders[fight - 1], run.rival_watches[fight - 1], TeamType.WINNER)
			fight += 1
		else:
			team = Team.create(fillers.pop_back(), watches.pop_back(), TeamType.LOSER)
		first_round.append(team)
	_randomize_locations(first_round, rng)
	bracket.rounds.append(first_round)
	bracket._create_progression(fights, rng)
	return bracket


## Líder del rival de la pelea [param index] (desde 0): su último alien (Tournament.getLeaderID).
static func fight_leader_id(run: TournamentRun, index: int) -> StringName:
	var team := run.get_rival_team(index)
	if team.is_empty() or team[team.size() - 1].alien == null:
		return &""
	return team[team.size() - 1].alien.id


## Número de rondas (las peleas del torneo).
func get_round_count() -> int:
	return rounds.size()


## Equipos de la ronda [param round_index] (desde 0).
func get_round(round_index: int) -> Array[Team]:
	var teams: Array[Team] = []
	if round_index >= 0 and round_index < rounds.size():
		teams.assign(rounds[round_index])
	return teams


## Líderes de relleno (CreateRandomAliensList): sorteo ponderado entre los aliens que pueden salir
## como rivales, sin los de [param excluded]; cada vez que sale uno, su peso se divide por 2 (como
## mínimo 1). Pueden repetirse.
static func _random_aliens(count: int, max_alien_level: int, excluded: Array[StringName], rng: SeededRng) -> Array[StringName]:
	var result: Array[StringName] = []
	if count <= 0:
		return result
	var pool := RivalGenerator.candidates(max_alien_level, excluded)
	if pool.is_empty():
		pool = RivalGenerator.candidates(max_alien_level)
	if pool.is_empty():
		for i: int in count:
			result.append(excluded[0] if not excluded.is_empty() else &"")
		return result
	for i: int in count:
		var total := 0
		for candidate: RivalGenerator.Candidate in pool:
			total += candidate.chance
		var remaining := rng.ceil_roll(total)
		var picked: RivalGenerator.Candidate = pool[pool.size() - 1]
		for candidate: RivalGenerator.Candidate in pool:
			remaining -= candidate.chance
			if remaining <= 0:
				picked = candidate
				break
		picked.chance = maxi(int(picked.chance / 2.0), 1)
		result.append(picked.alien.id)
	return result


## Relojes de relleno (CreateRandomWatchList): cualquiera menos el tuyo, con repeticiones.
static func _random_watches(count: int, player_watch: StringName, rng: SeededRng) -> Array[StringName]:
	var result: Array[StringName] = []
	for i: int in maxi(count, 0):
		result.append(Progression.random_rival_watch(player_watch, rng))
	return result


## Baraja las posiciones sin romper el cuadro (RandomizeTeamLocations): para cada tamaño de rama
## (1, 2, 4…), cada pareja de ramas hermanas se intercambia con probabilidad 1/2.
static func _randomize_locations(teams: Array[Team], rng: SeededRng) -> void:
	var size := teams.size()
	var step := 1
	while step * 2 <= size:
		var first := 1
		var last := step
		while last + step <= size:
			if rng.random() > 0.5:
				for position: int in range(first, last + 1):
					var swapped := teams[position + step - 1]
					teams[position + step - 1] = teams[position - 1]
					teams[position - 1] = swapped
			first = last + step + 1
			last += 2 * step
		step *= 2


## Decide quién pasa cada ronda (CreateProgression): tú y los rivales de las peleas siempre pasan
## (el cuadro supone que ganas todas); entre dos de relleno, uno al azar. El que pierde queda muerto
## en su ronda.
func _create_progression(fights: int, rng: SeededRng) -> void:
	for round_number: int in range(2, fights + 1):
		var previous: Array = rounds[round_number - 2]
		var next: Array[Team] = []
		var index := 0
		while index + 1 < previous.size():
			var first: Team = previous[index]
			var second: Team = previous[index + 1]
			var winner: Team
			match first.type:
				TeamType.PLAYER:
					winner = first.copy()
					second.state = TeamState.DEAD
				TeamType.WINNER:
					if second.type == TeamType.PLAYER:
						winner = second.copy()
						first.state = TeamState.DEAD
					else:
						winner = first.copy()
						second.state = TeamState.DEAD
				_:
					if second.type == TeamType.LOSER:
						if rng.random() < 0.5:
							winner = first.copy()
							second.state = TeamState.DEAD
						else:
							winner = second.copy()
							first.state = TeamState.DEAD
					else:
						winner = second.copy()
						first.state = TeamState.DEAD
			next.append(winner)
			index += 2
		rounds.append(next)
