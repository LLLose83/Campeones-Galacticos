@abstract
class_name TournamentRules
extends RefCounted
## Requisitos y equipo de un torneo (UITournamentSelection y UITeamSelection del original;
## DISEÑO §10).

## Requisito que el jugador no cumple.
enum Requirement {
	PLAYER_LEVEL, ## Nivel de jugador insuficiente.
	REQUIRED_ALIEN, ## No tiene el alien que pide el torneo.
	GOLD, ## No le alcanza el oro para la cuota.
}

enum TeamResult {
	OK, ## Equipo válido.
	TOO_FEW, ## Menos aliens del mínimo.
	TOO_MANY, ## Más aliens del máximo.
	NOT_OWNED, ## Algún alien no es del jugador.
	REPEATED, ## Algún alien está dos veces.
	REQUIRED_ALIEN_NOT_FIRST, ## El alien que pide el torneo no va el primero.
}


## Requisitos que no cumple el jugador. La interfaz del original deshabilita "Aceptar" por nivel y
## alien, y avisa de que falta oro al pulsarlo.
static func unmet_requirements(profile: PlayerProfile, tournament: TournamentData, formulas: GameFormulas) -> Array[Requirement]:
	var unmet: Array[Requirement] = []
	if Progression.player_level(profile, formulas) < tournament.required_player_level:
		unmet.append(Requirement.PLAYER_LEVEL)
	if tournament.required_alien != null and not profile.has_alien(tournament.required_alien.id):
		unmet.append(Requirement.REQUIRED_ALIEN)
	if profile.gold < tournament.entry_fee:
		unmet.append(Requirement.GOLD)
	return unmet


static func can_enter(profile: PlayerProfile, tournament: TournamentData, formulas: GameFormulas) -> bool:
	return unmet_requirements(profile, tournament, formulas).is_empty()


## Comprueba el equipo: entre el mínimo y el máximo del torneo, aliens del jugador sin repetir y,
## si el torneo pide un alien, ese alien el primero.
static func check_team(profile: PlayerProfile, tournament: TournamentData, team: Array[StringName]) -> TeamResult:
	if team.size() < maxi(tournament.min_team_size, 1):
		return TeamResult.TOO_FEW
	if tournament.max_team_size > 0 and team.size() > tournament.max_team_size:
		return TeamResult.TOO_MANY
	var seen: Array[StringName] = []
	for alien_id: StringName in team:
		if not profile.has_alien(alien_id):
			return TeamResult.NOT_OWNED
		if seen.has(alien_id):
			return TeamResult.REPEATED
		seen.append(alien_id)
	if tournament.required_alien != null and team[0] != tournament.required_alien.id:
		return TeamResult.REQUIRED_ALIEN_NOT_FIRST
	return TeamResult.OK


## Torneo que se muestra al abrir la selección: el primero cuya carta no tiene el jugador, o el
## último si las tiene todas (UITournamentSelection.SearchNextTournament).
static func next_tournament(profile: PlayerProfile) -> TournamentData:
	var tournaments := AlienRegistry.get_tournaments()
	for tournament: TournamentData in tournaments:
		if not profile.has_medal(tournament.card_id):
			return tournament
	return null if tournaments.is_empty() else tournaments.back()
