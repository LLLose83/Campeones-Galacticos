@abstract
class_name Progression
extends RefCounted
## Reglas del perfil del jugador: partida nueva, niveles y stats, aliens nuevos y equipos
## (GameManager.CreateNewPlayer, Player y AlienInfoFactory del original; DISEÑO §3, §5 y §11).
##
## Funciones estáticas sobre un PlayerProfile. Las que dependen de una fórmula reciben las
## fórmulas del juego (AlienRegistry.formulas).

## Los 8 relojes (DISEÑO §11). Solo cambian el color del Omnitrix en las animaciones.
const WATCH_IDS: Array[StringName] = [&"Watch1", &"Watch2", &"Watch3", &"Watch4", &"Watch5", &"Watch6", &"Watch7", &"Watch8"]


## Perfil de una partida nueva (DISEÑO §3): reloj, XP, oro y objetos iniciales. Si el tutorial está
## desactivado recibe ya el primer alien; si no, lo elige en el tutorial.
static func new_profile(new_game: NewGameData, tutorial_enabled: bool, max_item_amount: int) -> PlayerProfile:
	var profile := PlayerProfile.new()
	if not new_game.starting_watch.is_empty():
		profile.watch_id = new_game.starting_watch
	profile.xp = new_game.starting_xp
	profile.gold = new_game.starting_gold
	profile.inventory = Inventory.new(max_item_amount)
	for item: ItemData in new_game.starting_items:
		if item != null:
			profile.inventory.add(item.id)
	if not tutorial_enabled and new_game.default_first_alien != null:
		add_alien(profile, new_game.default_first_alien)
	return profile


## Nivel del jugador.
static func player_level(profile: PlayerProfile, formulas: GameFormulas) -> int:
	return formulas.player_level(profile.xp)


## Nivel de un alien del jugador.
static func alien_level(owned: OwnedAlien, formulas: GameFormulas) -> int:
	return formulas.alien_level(owned.xp)


## Stats base de un alien del jugador a su nivel. Null si la especie no existe.
static func alien_stats(owned: OwnedAlien, formulas: GameFormulas) -> AlienStats:
	var alien := AlienRegistry.get_alien(owned.alien_id)
	if alien == null:
		return null
	return formulas.alien_stats(alien, alien_level(owned, formulas), false)


## Nivel más alto entre los aliens del jugador (decide qué rivales pueden salir; DISEÑO §5.6). −1 si
## no tiene ninguno, como Player.GetMaxAlienLevel.
static func max_alien_level(profile: PlayerProfile, formulas: GameFormulas) -> int:
	var best := -1
	for owned: OwnedAlien in profile.aliens:
		best = maxi(best, alien_level(owned, formulas))
	return best


## Líder de un equipo: el alien de más nivel; a igual nivel, el primero (Player.GetTeamLeaderID).
## Es el que representa al jugador en el cuadro de un torneo.
static func team_leader_id(profile: PlayerProfile, team: Array[StringName], formulas: GameFormulas) -> StringName:
	var leader: StringName = &""
	var best := -1
	for alien_id: StringName in team:
		var owned := profile.get_alien(alien_id)
		if owned == null:
			continue
		var level := alien_level(owned, formulas)
		if level > best:
			best = level
			leader = alien_id
	return leader


## Da un alien al jugador con la XP y el entrenamiento con que llega (playeraliensoffset;
## Player.AddNewAlien). Devuelve false si ya lo tenía: el original no lo comprueba, pero nunca da
## dos veces el mismo alien (D-038).
static func add_alien(profile: PlayerProfile, alien: AlienData) -> bool:
	if alien == null or profile.has_alien(alien.id):
		return false
	profile.aliens.append(OwnedAlien.create(
		alien.id,
		alien.starting_xp,
		alien.starting_trained_strength,
		alien.starting_trained_defense,
		alien.starting_trained_agility
	))
	return true


## Cambia el reloj del jugador (UIWatchSelectionScreen.OnAcceptButtonClick). Devuelve false, sin
## cambiar nada, si el reloj no está en los datos.
static func set_watch(profile: PlayerProfile, watch_id: StringName) -> bool:
	if not AlienRegistry.has_watch(watch_id):
		return false
	profile.watch_id = watch_id
	return true


## true si el jugador tiene todos los aliens disponibles (insignia "Coleccionista").
static func has_all_available_aliens(profile: PlayerProfile) -> bool:
	for alien: AlienData in AlienRegistry.get_available_aliens():
		if not profile.has_alien(alien.id):
			return false
	return true


## Líder del equipo en el cuadro del torneo: el alien de más nivel; con empate, el primero
## (Player.GetTeamLeaderID).
static func team_leader(profile: PlayerProfile, team: Array[StringName], formulas: GameFormulas) -> StringName:
	var best_level := -1
	var leader: StringName = &""
	for alien_id: StringName in team:
		var owned := profile.get_alien(alien_id)
		if owned == null:
			continue
		var level := alien_level(owned, formulas)
		if level > best_level:
			best_level = level
			leader = alien_id
	return leader


## Los aliens del equipo listos para una pelea, en el orden elegido. Omite los ids que el jugador
## no tiene o cuya especie no existe.
static func team_specs(profile: PlayerProfile, team: Array[StringName], formulas: GameFormulas) -> Array[AlienSpec]:
	var specs: Array[AlienSpec] = []
	for alien_id: StringName in team:
		var owned := profile.get_alien(alien_id)
		var alien := AlienRegistry.get_alien(alien_id)
		if owned == null or alien == null:
			continue
		var spec := AlienSpec.create(alien, alien_level(owned, formulas))
		spec.xp = owned.xp
		spec.trained_strength = owned.trained_strength
		spec.trained_defense = owned.trained_defense
		spec.trained_agility = owned.trained_agility
		specs.append(spec)
	return specs


## Reloj al azar para un rival, distinto del tuyo (QuickBattle.GenerateWatchID).
static func random_rival_watch(player_watch: StringName, rng: SeededRng) -> StringName:
	var watches: Array[StringName] = []
	for watch: StringName in WATCH_IDS:
		if watch != player_watch:
			watches.append(watch)
	return watches[rng.pick_index(watches.size())]
