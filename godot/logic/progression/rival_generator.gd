@abstract
class_name RivalGenerator
extends RefCounted
## Equipos rivales de la IA (AlienInfoFactory y QuickBattle del original; DISEÑO §5.6; D-016).
##
## Candidatos: los aliens disponibles cuyo nivel mínimo para aparecer no supera el nivel más alto
## entre tus aliens, sin los que un torneo ya fija por nombre. Se sortean con su peso
## (spawn_weight) y sin repetir dentro de un equipo; D-016: solo cuando se agotan los candidatos se
## permite repetir, y GameRules.rivals_always_allow_repeats permite repetir siempre. En los torneos,
## cada alien sorteado ve su peso dividido por 2 para el resto del torneo.
##
## Consume los números aleatorios en el mismo orden que el original.


## Un alien que puede salir como rival, con su peso actual en el sorteo.
class Candidate:
	extends RefCounted
	var alien: AlienData
	var chance: int = 0
	var selected: bool = false


## Candidatos a rival en el orden del original (GeneratePossibleAliensList). B8: los ids se comparan
## enteros, no como subcadena.
static func candidates(max_alien_level: int, excluded: Array[StringName] = []) -> Array[Candidate]:
	var result: Array[Candidate] = []
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.available and alien.min_level_to_appear <= max_alien_level and not excluded.has(alien.id):
			result.append(_candidate(alien))
	return result


## Rivales de una pelea rápida (GetQuickFightAliensInfo y QuickBattle.RandomizeAliensInfos): uno por
## cada alien de tu equipo, con un nivel parecido al suyo, sin entrenamiento y en orden barajado.
static func quick_battle_team(team: Array[AlienSpec], max_alien_level: int, rng: SeededRng, formulas: GameFormulas) -> Array[AlienSpec]:
	var allow_repeats := formulas.rules.rivals_always_allow_repeats
	var pool := _pool(max_alien_level, [])
	var total := _total_chance(pool)
	var rivals: Array[AlienSpec] = []
	for member: AlienSpec in team:
		var level := formulas.quick_rival_level(member.level, rng)
		if _all_selected(pool):
			# D-016: se agotaron los candidatos (el original se quedaba sin alien): se puede repetir.
			_reset(pool)
			total = _total_chance(pool)
		var chosen := _draw(pool, rng.ceil_roll(total))
		if not allow_repeats:
			total -= chosen.chance
			chosen.selected = true
		rivals.append(AlienSpec.create(chosen.alien, level, true))
	for i: int in rivals.size():
		var j := rng.pick_index(rivals.size())
		var swap := rivals[j]
		rivals[j] = rivals[i]
		rivals[i] = swap
	return rivals


## Rivales de todas las peleas de un torneo, que se sortean al empezarlo
## (GetTournamentFightAliensInfos). Cada elemento es un Array[AlienSpec] con el equipo de una pelea.
## Las posiciones fijas se respetan; las aleatorias se sortean y el entrenamiento es la fracción del
## máximo que indican los datos.
static func tournament_teams(tournament: TournamentData, max_alien_level: int, rng: SeededRng, formulas: GameFormulas) -> Array[Array]:
	var allow_repeats := formulas.rules.rivals_always_allow_repeats
	var pool := _pool(max_alien_level, fixed_aliens(tournament))
	var teams: Array[Array] = []
	for fight: TournamentFightData in tournament.fights:
		_reset(pool)
		var team: Array[AlienSpec] = []
		for slot: RivalSlotData in fight.rivals:
			var alien := slot.alien
			if slot.is_random():
				if _all_selected(pool):
					_reset(pool)
				var chosen := _draw(pool, rng.ceil_roll(_total_chance(pool)))
				chosen.chance = maxi(As3Math.to_int(chosen.chance / 2.0), 1)
				if not allow_repeats:
					chosen.selected = true
				alien = chosen.alien
			var spec := AlienSpec.create(alien, slot.level, true)
			var stats := spec.get_stats(formulas)
			spec.trained_strength = formulas.rival_trained_points(stats.max_trained_strength, slot.trained_strength)
			spec.trained_defense = formulas.rival_trained_points(stats.max_trained_defense, slot.trained_defense)
			spec.trained_agility = formulas.rival_trained_points(stats.max_trained_agility, slot.trained_agility)
			team.append(spec)
		teams.append(team)
	return teams


## Aliens que el torneo fija por nombre en alguna pelea; no salen en las posiciones aleatorias.
static func fixed_aliens(tournament: TournamentData) -> Array[StringName]:
	var result: Array[StringName] = []
	for fight: TournamentFightData in tournament.fights:
		for slot: RivalSlotData in fight.rivals:
			if not slot.is_random() and not result.has(slot.alien.id):
				result.append(slot.alien.id)
	return result


## Candidatos; si no hay ninguno (datos que no deja ningún alien posible), avisa y usa todos los
## aliens disponibles para que la pelea se pueda jugar.
static func _pool(max_alien_level: int, excluded: Array[StringName]) -> Array[Candidate]:
	var pool := candidates(max_alien_level, excluded)
	if not pool.is_empty():
		return pool
	GameLog.warning("RivalGenerator: ningún alien puede salir como rival (nivel %d); se usan todos los disponibles." % max_alien_level)
	for alien: AlienData in AlienRegistry.get_available_aliens():
		pool.append(_candidate(alien))
	if pool.is_empty():
		for alien: AlienData in AlienRegistry.get_aliens():
			pool.append(_candidate(alien))
	return pool


static func _candidate(alien: AlienData) -> Candidate:
	var candidate := Candidate.new()
	candidate.alien = alien
	candidate.chance = alien.spawn_weight
	return candidate


## Sorteo ponderado del original: se resta el peso de cada candidato no elegido hasta llegar a 0.
static func _draw(pool: Array[Candidate], pick: int) -> Candidate:
	var remaining := pick
	var last: Candidate = null
	for candidate: Candidate in pool:
		if candidate.selected:
			continue
		last = candidate
		remaining -= candidate.chance
		if remaining <= 0:
			return candidate
	return last


static func _total_chance(pool: Array[Candidate]) -> int:
	var total := 0
	for candidate: Candidate in pool:
		if not candidate.selected:
			total += candidate.chance
	return total


static func _all_selected(pool: Array[Candidate]) -> bool:
	for candidate: Candidate in pool:
		if not candidate.selected:
			return false
	return true


static func _reset(pool: Array[Candidate]) -> void:
	for candidate: Candidate in pool:
		candidate.selected = false
