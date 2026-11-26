@abstract
class_name Training
extends RefCounted
## Entrenamiento de aliens (UIAlienTraining y UIBuyConfirmation del original; DISEÑO §5.3).
##
## Se entrena FUE, DEF o AGI punto a punto hasta el máximo del nivel actual del alien, a
## stat_training_cost oro por punto.

enum Result {
	OK, ## Entrenado.
	UNKNOWN_ALIEN, ## El jugador no tiene ese alien.
	INVALID_POINTS, ## Cero puntos o más de los que admite su nivel.
	NOT_ENOUGH_GOLD, ## No le alcanza el oro.
}


## Puntos que todavía se pueden entrenar de ese stat a su nivel actual (0 si no tiene el alien).
static func max_points(profile: PlayerProfile, alien_id: StringName, stat: AlienStats.Trainable, formulas: GameFormulas) -> int:
	var owned := profile.get_alien(alien_id)
	if owned == null:
		return 0
	var stats := Progression.alien_stats(owned, formulas)
	if stats == null:
		return 0
	return maxi(stats.get_max_trained(stat) - owned.get_trained(stat), 0)


## Oro que cuesta entrenar [param points] puntos.
static func cost(points: int, formulas: GameFormulas) -> int:
	return formulas.training_cost(points)


## Entrena [param points] puntos de un stat y cobra su coste.
static func train(profile: PlayerProfile, alien_id: StringName, stat: AlienStats.Trainable, points: int, formulas: GameFormulas) -> Result:
	var owned := profile.get_alien(alien_id)
	if owned == null or AlienRegistry.get_alien(alien_id) == null:
		return Result.UNKNOWN_ALIEN
	if points <= 0 or points > max_points(profile, alien_id, stat, formulas):
		return Result.INVALID_POINTS
	var price := cost(points, formulas)
	if profile.gold < price:
		return Result.NOT_ENOUGH_GOLD
	profile.gold -= price
	owned.set_trained(stat, owned.get_trained(stat) + points)
	Badges.check_alien_trained(profile, owned)
	return Result.OK
