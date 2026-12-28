extends GutTest
## Los 8 torneos de principio a fin con la lógica (H7, lista de paridad). La IA juega en los dos
## bandos, con el equipo del jugador a nivel alto, como alguien que ya avanzó en el juego. Cada
## torneo se juega como en las pantallas: se prepara cada pelea, se cobra la cuota al empezarla
## (solo la primera vez, D-023), se suman las recompensas de cada victoria y, al ganar, los premios
## del torneo, que se entregan uno a uno como en el mapa. Si la IA pierde una pelea, el torneo se
## repite con otra semilla, como lo repetirías tú.

const PLAYER_XP: int = 10_000_000
const TEAM_XP: int = 3_000_000
const GOLD: int = 100_000
const MAX_ATTEMPTS: int = 8
const MAX_DECISIONS: int = 3000

var _formulas: GameFormulas
var _rules: GameRules


func before_all() -> void:
	_formulas = AlienRegistry.formulas
	_rules = AlienRegistry.rules


func test_every_tournament_can_be_played_and_won() -> void:
	var profile := Progression.new_profile(AlienRegistry.new_game, false, 99)
	profile.xp = PLAYER_XP
	var tournaments: Array[TournamentData] = AlienRegistry.get_tournaments()
	assert_eq(tournaments.size(), 8, "8 torneos")
	# Los aliens con arte que no son premio de ningún torneo, como si los hubieras comprado. Los
	# de premio llegan al ganar su torneo.
	var prizes: Array[AlienData] = []
	for tournament: TournamentData in tournaments:
		if tournament.reward_alien != null:
			prizes.append(tournament.reward_alien)
	for alien: AlienData in AlienRegistry.get_aliens():
		if not alien.view_path.is_empty() and not prizes.has(alien):
			Progression.add_alien(profile, alien)
	var rng := SeededRng.with_seed(7)
	for tournament: TournamentData in tournaments:
		profile.gold = GOLD
		for owned: OwnedAlien in profile.aliens:
			owned.xp = TEAM_XP  # también los recién ganados
		assert_true(TournamentRules.can_enter(profile, tournament, _formulas),
				"%s: se puede entrar" % tournament.id)
		var team := _team_for(profile, tournament)
		var won := false
		for attempt: int in MAX_ATTEMPTS:
			if _play(profile, tournament, team, rng):
				won = true
				break
		assert_true(won, "%s: ganado" % tournament.id)
		if not won:
			return
		if tournament == tournaments[0]:
			assert_true(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "Logro Primer paso.")
	assert_eq(profile.medals.size(), 8, "Las 8 cartas.")
	assert_true(Badges.has_badge(profile, Badges.WIN_ALL_TOURNAMENTS), "Logro Campeón supremo.")


## El equipo como lo pide la selección de equipo: el alien que pide el torneo primero, y los demás
## hasta su máximo.
func _team_for(profile: PlayerProfile, tournament: TournamentData) -> Array[StringName]:
	var team: Array[StringName] = []
	if tournament.required_alien != null:
		team.append(tournament.required_alien.id)
	for owned: OwnedAlien in profile.aliens:
		if team.size() >= tournament.max_team_size:
			break
		if not team.has(owned.alien_id):
			team.append(owned.alien_id)
	assert_eq(TournamentRules.check_team(profile, tournament, team), TournamentRules.TeamResult.OK,
			"%s: equipo válido" % tournament.id)
	return team


## Juega un intento del torneo. Devuelve false si la IA pierde una pelea.
func _play(profile: PlayerProfile, tournament: TournamentData, team: Array[StringName],
		rng: SeededRng) -> bool:
	var game := BattleGame.create_tournament(profile, tournament, team, rng, _formulas)
	var gold_before := profile.gold
	var fights: int = 0
	while not game.is_tournament_won():
		var setup := game.prepare_battle(profile, rng, _formulas)
		game.charge_fee(profile, _rules)  # al destaparse la pantalla VS, en cada pelea
		var result := _fight(setup, rng)
		fights += 1
		if result.winner != 1:
			game.record_loss()
			return false
		Rewards.apply_battle_win(profile, team, game.get_battle_rewards(result, _formulas), _formulas)
		game.record_win()
	var name := String(tournament.id)
	assert_eq(fights, tournament.fights.size(), "%s: sus %d peleas" % [name, tournament.fights.size()])
	assert_eq(gold_before - profile.gold, tournament.entry_fee, "%s: la cuota una sola vez" % name)
	assert_true(game.add_completion_rewards(profile), "%s: premios del torneo" % name)
	assert_false(game.add_completion_rewards(profile), "%s: los premios, una sola vez" % name)
	_check_deliveries(profile, tournament)
	return true


func _fight(setup: BattleSetup, rng: SeededRng) -> BattleResult:
	var engine := BattleEngine.new(setup)
	var ai_1 := AIInputProvider.new(engine.state, SeededRng.with_seed(rng.next_seed()))
	var ai_2 := AIInputProvider.new(engine.state, SeededRng.with_seed(rng.next_seed()))
	var runner := BattleRunner.new(engine, ai_1, ai_2)
	runner.max_decisions = MAX_DECISIONS
	return runner.run_to_end()


## Entrega los premios pendientes uno a uno, como el mapa, y comprueba los del torneo.
func _check_deliveries(profile: PlayerProfile, tournament: TournamentData) -> void:
	var gold: int = 0
	var xp: int = 0
	var ids: Array[StringName] = []
	var delivery := Rewards.deliver_next(profile)
	while delivery != null:
		match delivery.kind:
			Rewards.Kind.GOLD:
				gold += delivery.amount
			Rewards.Kind.XP:
				xp += delivery.amount
			_:
				ids.append(delivery.id)
		delivery = Rewards.deliver_next(profile)
	var name := String(tournament.id)
	assert_true(profile.pending_rewards.is_empty(), "%s: no queda nada pendiente" % name)
	assert_true(gold >= tournament.reward_gold, "%s: su oro (%d de %d)" % [name, gold, tournament.reward_gold])
	assert_true(xp >= tournament.reward_xp, "%s: su XP (%d de %d)" % [name, xp, tournament.reward_xp])
	assert_has(ids, tournament.card_id, "%s: su carta" % name)
	assert_has(profile.medals, tournament.card_id)
	if tournament.reward_item != null:
		assert_has(ids, tournament.reward_item.id, "%s: su objeto" % name)
	if tournament.reward_alien != null:
		assert_has(ids, tournament.reward_alien.id, "%s: su alien" % name)
		assert_true(profile.has_alien(tournament.reward_alien.id), "%s: ya es tuyo" % name)
	gut.p("%s: %d peleas, cuota %d, oro %d, XP %d, entregas %s" % [name, tournament.fights.size(),
			tournament.entry_fee, gold, xp, ids])
