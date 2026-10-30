@abstract
class_name QuickBattle
extends RefCounted
## Pelea rápida (battle/QuickBattle y UITeamSelection del original; DISEÑO §3 y §5.6): equipo de 1 a
## 4 aliens (1 durante el tutorial), escenario al azar, reloj del rival al azar y un rival por cada
## alien de tu equipo.

## Máximo de aliens en el equipo.
const MAX_TEAM_SIZE: int = 4

enum TeamResult {
	OK, ## Equipo válido.
	EMPTY, ## Sin aliens.
	TOO_MANY, ## Más de los permitidos.
	NOT_OWNED, ## Algún alien no es del jugador.
	REPEATED, ## Algún alien está dos veces.
}


## Comprueba el equipo elegido. Durante el tutorial solo se admite un alien.
static func check_team(profile: PlayerProfile, team: Array[StringName], tutorial_active: bool = false) -> TeamResult:
	if team.is_empty():
		return TeamResult.EMPTY
	if team.size() > (1 if tutorial_active else MAX_TEAM_SIZE):
		return TeamResult.TOO_MANY
	var seen: Array[StringName] = []
	for alien_id: StringName in team:
		if not profile.has_alien(alien_id):
			return TeamResult.NOT_OWNED
		if seen.has(alien_id):
			return TeamResult.REPEATED
		seen.append(alien_id)
	return TeamResult.OK


## Prepara una pelea rápida con el equipo elegido (que debe ser válido; ver [method check_team]).
## [param rng] es el azar de la partida (GameState.rng): sortea escenario, reloj y rivales en el
## orden del original y da la semilla de la pelea.
static func create_setup(profile: PlayerProfile, team: Array[StringName], rng: SeededRng, formulas: GameFormulas) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.mode = BattleSetup.Mode.QUICK_BATTLE
	setup.rules = formulas.rules
	setup.formulas = formulas
	var stages := AlienRegistry.get_stages()
	if not stages.is_empty():
		setup.stage = stages[rng.pick_index(stages.size())]
	setup.player_2.watch_id = Progression.random_rival_watch(profile.watch_id, rng)
	setup.player_1.team = Progression.team_specs(profile, team, formulas)
	setup.player_1.inventory = profile.inventory
	setup.player_1.watch_id = profile.watch_id
	setup.player_2.team = RivalGenerator.quick_battle_team(setup.player_1.team, Progression.max_alien_level(profile, formulas), rng, formulas)
	setup.player_2.inventory = Inventory.new(profile.inventory.max_amount)
	setup.player_2.emergency_item = formulas.rules.ai_emergency_item
	setup.rng_seed = rng.next_seed()
	return setup
