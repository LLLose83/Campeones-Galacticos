@abstract
class_name Badges
extends RefCounted
## Logros locales: las 6 insignias del original con sus condiciones (MainApp.EarnBadge y quien la
## llamaba; DISEÑO §11; D-020 y D-054; hito 6, parte 4).
##
## El original solo las enviaba a la web de Cartoon Network (y en este build ni eso: use_badges
## está apagado). Aquí se guardan en el perfil ([member PlayerProfile.badges]) y se avisa por
## [signal EventBus.badge_earned], que la interfaz muestra ([BadgeNotice]). Cada logro se consigue
## una sola vez. Las reglas que cambian la partida llaman a la comprobación que les toca, en el mismo
## momento que el original; quien las llama guarda la partida después, como siempre (D-052).
##
## Diferencias con el original, a propósito:
## - «Equipo completo» comprueba que tengas todos los objetos de la tienda; el original comparaba
##   cuántos objetos distintos tenías con cuántos vende la tienda. Con los datos del original da lo
##   mismo, porque todos los objetos que se consiguen se venden en la tienda.
## - «Primer paso» y «Campeón supremo» cuentan también las cartas que todavía esperan en el mapa. El
##   original solo contaba las ya entregadas, que en una partida normal son las mismas.

## Ids de los logros (BadgeData.id, de badge_name_* en config.xml).
const WIN_FIRST_TOURNAMENT: StringName = &"win_first_tournament"
const TRAIN_10_STAT_POINTS: StringName = &"train_10_stat_points_of_an_alien"
const BUY_ALL_SHOP_ITEMS: StringName = &"buy_all_shop_items"
const DEFEAT_1_VS_3: StringName = &"defeat_1_vs_3"
const COLLECT_ALL_ALIENS: StringName = &"collect_all_aliens"
const WIN_ALL_TOURNAMENTS: StringName = &"win_all_tournaments"
## Puntos entrenados en un alien para «Entrenador».
const TRAINED_POINTS_GOAL: int = 10
## Tamaño máximo de tu equipo y mínimo del rival para «Maestro».
const MASTER_TEAM_SIZE: int = 1
const MASTER_RIVAL_SIZE: int = 3


## Da el logro [param badge_id] si no lo tenía: lo apunta en el perfil y avisa por
## [signal EventBus.badge_earned]. Devuelve true si es nuevo. Un logro que no está en los datos no
## se da.
static func earn(profile: PlayerProfile, badge_id: StringName) -> bool:
	if profile == null or profile.badges.has(badge_id):
		return false
	if AlienRegistry.get_badge(badge_id) == null:
		GameLog.warning("Badges: el logro «%s» no está en los datos." % badge_id)
		return false
	profile.badges.append(badge_id)
	EventBus.badge_earned.emit(badge_id)
	return true


## true si el perfil tiene ese logro.
static func has_badge(profile: PlayerProfile, badge_id: StringName) -> bool:
	return profile != null and profile.badges.has(badge_id)


## Un torneo ganado dio una carta que no tenías (UIFixture.CheckAchievement): «Primer paso» si es la
## primera y «Campeón supremo» si ya están las de todos los torneos.
static func check_new_medal(profile: PlayerProfile) -> void:
	var cards: Array[StringName] = []
	for card_id: StringName in profile.medals + profile.pending_rewards.medals:
		if not cards.has(card_id):
			cards.append(card_id)
	if cards.size() == 1:
		earn(profile, WIN_FIRST_TOURNAMENT)
	var total := AlienRegistry.get_tournaments().size()
	if total > 0 and cards.size() >= total:
		var all_cards := true
		for tournament: TournamentData in AlienRegistry.get_tournaments():
			if not cards.has(tournament.card_id):
				all_cards = false
				break
		if all_cards:
			earn(profile, WIN_ALL_TOURNAMENTS)


## Se entrenó un alien (UIAlienTraining.TrainingConfirmed): «Entrenador» con 10 puntos entrenados
## entre sus tres stats.
static func check_alien_trained(profile: PlayerProfile, owned: OwnedAlien) -> void:
	if owned != null and owned.trained_strength + owned.trained_defense + owned.trained_agility >= TRAINED_POINTS_GOAL:
		earn(profile, TRAIN_10_STAT_POINTS)


## Llegó un objeto, comprado o de premio (Inventory.CheckAchievement): «Equipo completo» si tienes
## todos los objetos de la tienda, también los ya gastados.
static func check_items(profile: PlayerProfile) -> void:
	var shop := AlienRegistry.shop
	if shop == null or shop.inventory_order.is_empty():
		return
	for item: ItemData in shop.inventory_order:
		if item != null and not profile.inventory.has_entry(item.id):
			return
	earn(profile, BUY_ALL_SHOP_ITEMS)


## Ganaste una pelea (Battle.BattleIsOver): «Maestro» si tu equipo era de un alien y el rival de
## tres o más.
static func check_battle_won(profile: PlayerProfile, result: BattleResult) -> void:
	if result != null and result.player_1_won() and result.team_size_1 == MASTER_TEAM_SIZE and result.team_size_2 >= MASTER_RIVAL_SIZE:
		earn(profile, DEFEAT_1_VS_3)


## Llegó un alien nuevo (Player.AddNewAlien): «Coleccionista» si ya tienes todos los que se pueden
## conseguir.
static func check_aliens(profile: PlayerProfile) -> void:
	if Progression.has_all_available_aliens(profile):
		earn(profile, COLLECT_ALL_ALIENS)
