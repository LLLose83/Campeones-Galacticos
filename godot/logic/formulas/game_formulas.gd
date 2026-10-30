@abstract
class_name GameFormulas
extends RefCounted
## Fórmulas del juego (D-010, D-037): niveles, stats, ataque, entrenamiento, recompensas y niveles
## de los rivales (DISEÑO §5).
##
## El combate, la progresión y la interfaz piden aquí los números y nunca repiten una fórmula. Las
## constantes salen de los datos ([member balance] y [member rules]) y el script se elige por datos
## ([member BalanceData.formulas_script]). Las del original están en [OriginalFormulas]; para
## cambiar una fórmula basta con un script que extienda OriginalFormulas, redefina esa función y se
## indique en balance.tres. El cálculo de cada efecto está en su script de res://logic/effects/.
##
## El juego usa la instancia de [member AlienRegistry.formulas]; las pruebas pueden crear otras con
## [method create].

const DEFAULT_SCRIPT: String = "res://logic/formulas/original_formulas.gd"

## Constantes de balance.
var balance: BalanceData
## Opciones de reglas (B1–B9).
var rules: GameRules


## Crea las fórmulas que indican los datos. Si el script indicado no sirve, avisa y usa las del
## original.
static func create(balance_data: BalanceData, game_rules: GameRules) -> GameFormulas:
	var path := DEFAULT_SCRIPT
	if balance_data != null and not balance_data.formulas_script.is_empty():
		path = balance_data.formulas_script
	var formulas := _instantiate(path)
	if formulas == null:
		GameLog.error("GameFormulas: %s no es un script de fórmulas; se usan las del original." % path)
		formulas = _instantiate(DEFAULT_SCRIPT)
	formulas.balance = balance_data
	formulas.rules = game_rules
	return formulas


static func _instantiate(path: String) -> GameFormulas:
	if not ResourceLoader.exists(path):
		return null
	var script := load(path) as GDScript
	if script == null or script.is_abstract():
		return null
	var instance: Object = script.new()
	if instance is GameFormulas:
		return instance as GameFormulas
	return null


#region Niveles (DISEÑO §5.1)

## Nivel máximo de aliens y jugador.
@abstract func max_level() -> int

## Nivel de un alien con esa XP (de 1 a [method max_level]).
@abstract func alien_level(xp: int) -> int

## XP con la que un alien deja el nivel [param level] (con 0 da 0, el inicio del nivel 1).
@abstract func alien_level_xp(level: int) -> int

## Nivel del jugador con esa XP.
@abstract func player_level(xp: int) -> int

## XP con la que el jugador deja el nivel [param level].
@abstract func player_level_xp(level: int) -> int

#endregion

#region Stats (DISEÑO §5.2)

## Stats base de un alien a un nivel. Con [param rival] se aplica la reducción de los rivales
## ([member BalanceData.rival_stat_reductions]).
@abstract func alien_stats(alien: AlienData, level: int, rival: bool) -> AlienStats

#endregion

#region Ataque (DISEÑO §5.4)

## Probabilidad de esquivar un ataque (de 0 a 1). Los stats son los totales del combate.
@abstract func evasion_chance(attacker_agility: int, victim_agility: int) -> float

## Probabilidad de crítico (de 0 a 1).
@abstract func critical_chance(attacker_agility: int, victim_agility: int) -> float

## Daño de un ataque que acierta: fuerza y nivel del atacante, defensa de la víctima, poder de la
## habilidad, si es crítico y la reducción de daño de la víctima (en %).
@abstract func attack_damage(attacker_strength: int, attacker_level: int, victim_defense: int, power: float, critical: bool, damage_reduction: int) -> int

#endregion

#region Entrenamiento (DISEÑO §5.3)

## Oro que cuesta entrenar [param points] puntos.
@abstract func training_cost(points: int) -> int

#endregion

#region Recompensas (DISEÑO §5.5)

## Multiplicador de las recompensas de una pelea rápida o de torneo.
@abstract func battle_reward_multiplier(tournament: bool) -> float

## Oro por derrotar a un rival de ese valor y nivel.
@abstract func rival_gold(money_value: int, level: int, multiplier: float) -> int

## XP (de jugador y de aliens) por derrotar a un rival de ese valor y nivel.
@abstract func rival_xp(xp_value: int, level: int, multiplier: float) -> int

## Aplica a una recompensa la bonificación de la pelea en % (100 = sin cambio).
@abstract func apply_reward_bonus(value: int, bonus: int) -> int

## XP de alien que recibe cada alien de un equipo de [param team_size] aliens.
@abstract func alien_xp_share(alien_xp: int, team_size: int) -> int

#endregion

#region Rivales (DISEÑO §5.6)

## Nivel del rival de pelea rápida que se genera para un alien tuyo de ese nivel.
@abstract func quick_rival_level(player_alien_level: int, rng: SeededRng) -> int

## Puntos entrenados de un rival de torneo: una fracción del máximo entrenable de su nivel.
@abstract func rival_trained_points(max_trained: int, fraction: float) -> int

#endregion
