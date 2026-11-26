@abstract
class_name Rewards
extends RefCounted
## Recompensas de las peleas y los torneos y su entrega en el mapa (QuickBattle, Tournament,
## Battle.GetRewards, UIGameWon, UIFixture.UpdateRewards y UIMap.CheckNewRewards del original;
## DISEÑO §3 y §5.5).
##
## Al ganar una pelea, la XP de aliens se reparte en el momento entre todo el equipo y la XP del
## jugador y el oro quedan pendientes. Al ganar el torneo se añaden sus premios. Los pendientes se
## entregan uno a uno al volver al mapa con [method deliver_next].

## Tipo de premio entregado.
enum Kind {
	XP, ## XP del jugador.
	GOLD, ## Oro.
	MEDAL, ## Carta de héroe.
	ALIEN, ## Alien nuevo.
	ITEM, ## Una unidad de un objeto.
}


## Recompensas de una pelea ganada, ya con las bonificaciones aplicadas.
class BattleRewards:
	extends RefCounted
	## XP del jugador (queda pendiente).
	var player_xp: int = 0
	## XP que se reparte entre los aliens del equipo.
	var alien_xp: int = 0
	## Oro (queda pendiente).
	var gold: int = 0


## XP que ganó un alien del equipo, para la pantalla de victoria.
class AlienXpGain:
	extends RefCounted
	var alien_id: StringName
	var xp_before: int = 0
	var xp_after: int = 0
	var level_before: int = 0
	var level_after: int = 0


## Un premio entregado al volver al mapa.
class Delivery:
	extends RefCounted
	var kind: Kind = Kind.XP
	## Cantidad (XP y oro).
	var amount: int = 0
	## Id de la medalla, el alien o el objeto.
	var id: StringName = &""


## Recompensas por derrotar a un equipo rival (Battle.GetRewards). D-013: el oro usa su propia
## bonificación; el original usaba la de XP (B2).
static func for_battle(rivals: Array[AlienSpec], tournament: bool, xp_bonus: int, gold_bonus: int, formulas: GameFormulas) -> BattleRewards:
	var multiplier := formulas.battle_reward_multiplier(tournament)
	var gold := 0
	var xp := 0
	for rival: AlienSpec in rivals:
		gold += formulas.rival_gold(rival.alien.money_value, rival.level, multiplier)
		xp += formulas.rival_xp(rival.alien.xp_value, rival.level, multiplier)
	var rewards := BattleRewards.new()
	rewards.player_xp = formulas.apply_reward_bonus(xp, xp_bonus)
	rewards.alien_xp = formulas.apply_reward_bonus(xp, xp_bonus)
	rewards.gold = formulas.apply_reward_bonus(gold, gold_bonus)
	return rewards


## Aplica una pelea ganada (UIGameWon.UpdateRewards): la XP del jugador y el oro quedan pendientes y
## la XP de aliens se reparte a partes iguales entre todo el equipo que peleó, también los
## derrotados. Devuelve lo que ganó cada alien.
static func apply_battle_win(profile: PlayerProfile, team: Array[StringName], rewards: BattleRewards, formulas: GameFormulas) -> Array[AlienXpGain]:
	profile.pending_rewards.xp += rewards.player_xp
	profile.pending_rewards.gold += rewards.gold
	var share := formulas.alien_xp_share(rewards.alien_xp, team.size())
	var gains: Array[AlienXpGain] = []
	for alien_id: StringName in team:
		var owned := profile.get_alien(alien_id)
		if owned == null:
			continue
		var gain := AlienXpGain.new()
		gain.alien_id = alien_id
		gain.xp_before = owned.xp
		gain.level_before = formulas.alien_level(owned.xp)
		owned.xp += share
		gain.xp_after = owned.xp
		gain.level_after = formulas.alien_level(owned.xp)
		gains.append(gain)
	return gains


## Añade a los pendientes los premios de ganar un torneo (Tournament.getTournamentRewards): oro, XP
## de jugador y objeto cada vez; la carta y el alien solo si no los tiene ya. Una carta nueva puede
## dar los logros de los torneos (UIFixture.CheckAchievement).
static func add_tournament_completion(profile: PlayerProfile, tournament: TournamentData) -> void:
	var pending := profile.pending_rewards
	pending.xp += tournament.reward_xp
	pending.gold += tournament.reward_gold
	if not tournament.card_id.is_empty() and not profile.has_medal(tournament.card_id) and not pending.medals.has(tournament.card_id):
		pending.medals.append(tournament.card_id)
		Badges.check_new_medal(profile)
	var alien := tournament.reward_alien
	if alien != null and not profile.has_alien(alien.id) and not pending.aliens.has(alien.id):
		pending.aliens.append(alien.id)
	if tournament.reward_item != null:
		pending.items.append(tournament.reward_item.id)


## Entrega el siguiente premio pendiente y lo devuelve; null si no queda ninguno. Orden: XP del
## jugador, oro, medallas, aliens y objetos, cada uno en su ventana (UIMap.CheckNewRewards).
static func deliver_next(profile: PlayerProfile) -> Delivery:
	var pending := profile.pending_rewards
	var delivery := Delivery.new()
	if pending.xp > 0:
		delivery.kind = Kind.XP
		delivery.amount = pending.xp
		profile.xp += pending.xp
		pending.xp = 0
	elif pending.gold > 0:
		delivery.kind = Kind.GOLD
		delivery.amount = pending.gold
		profile.gold += pending.gold
		pending.gold = 0
	elif not pending.medals.is_empty():
		delivery.kind = Kind.MEDAL
		delivery.id = pending.medals.pop_front()
		if not profile.has_medal(delivery.id):
			profile.medals.append(delivery.id)
	elif not pending.aliens.is_empty():
		delivery.kind = Kind.ALIEN
		delivery.id = pending.aliens.pop_front()
		var alien := AlienRegistry.get_alien(delivery.id)
		if alien == null:
			GameLog.warning("Rewards: el alien de premio %s no existe; no se entrega." % delivery.id)
		else:
			Progression.add_alien(profile, alien)
	elif not pending.items.is_empty():
		delivery.kind = Kind.ITEM
		delivery.id = pending.items.pop_front()
		profile.inventory.add(delivery.id, 1)
		Badges.check_items(profile)
	else:
		return null
	return delivery
