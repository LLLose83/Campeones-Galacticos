class_name OriginalFormulas
extends GameFormulas
## Las fórmulas del original con su mismo orden de operaciones y sus mismos truncamientos a entero
## (D-010; DISEÑO §5). Cada función indica el código del original del que sale.
##
## En AS3 cada asignación a una variable [code]int[/code] trunca (As3Math.to_int) y la división
## siempre es real; por eso aquí se divide entre floats y se trunca en los mismos puntos. Las
## pruebas de res://tests/unit/logic/test_formulas.gd comprueban los vectores de DISEÑO §17.

const MAX_LEVEL: int = 99
## LevelCalculator: XP para dejar un nivel = int(0.8 × (nivel + 1)³).
const LEVEL_CURVE_FACTOR: float = 0.8
const LEVEL_CURVE_EXPONENT: float = 3.0
## LevelCalculator.GetPlayerLevelMaxXP: el jugador necesita el triple.
const PLAYER_LEVEL_XP_MULTIPLIER: int = 3
## Battle_Attack: el daño crece un 10 % por nivel del atacante.
const DAMAGE_PER_LEVEL: float = 0.1
## QuickBattle y Tournament.getRewards.
const QUICK_BATTLE_REWARD_MULTIPLIER: float = 1.0
const TOURNAMENT_REWARD_MULTIPLIER: float = 1.5
## La XP de un rival se divide entre 7.
const REWARD_XP_DIVISOR: float = 7.0


func max_level() -> int:
	return MAX_LEVEL


## LevelCalculator.GetAlienLevel: el primer nivel cuyo umbral supera la XP.
func alien_level(xp: int) -> int:
	var level := 1
	while level < MAX_LEVEL and xp >= alien_level_xp(level):
		level += 1
	return level


## LevelCalculator.GetAlienLevelMaxXP.
func alien_level_xp(level: int) -> int:
	var base := mini(level + 1, MAX_LEVEL)
	return maxi(As3Math.to_int(LEVEL_CURVE_FACTOR * pow(base, LEVEL_CURVE_EXPONENT)), 0)


## LevelCalculator.GetPlayerLevel.
func player_level(xp: int) -> int:
	var level := 1
	while level < MAX_LEVEL and xp >= player_level_xp(level):
		level += 1
	return level


## LevelCalculator.GetPlayerLevelMaxXP: se trunca antes de multiplicar por 3.
func player_level_xp(level: int) -> int:
	var base := mini(level + 1, MAX_LEVEL)
	return maxi(As3Math.to_int(LEVEL_CURVE_FACTOR * pow(base, LEVEL_CURVE_EXPONENT)) * PLAYER_LEVEL_XP_MULTIPLIER, 0)


## AlienInfoFactory.SetUpAlienDefaultInfo. Los rivales usan el multiplicador de su tramo de nivel
## (GetRangeStatsMax); el jugador, 1.
func alien_stats(alien: AlienData, level: int, rival: bool) -> AlienStats:
	var strength_multiplier := 1.0
	var defense_multiplier := 1.0
	var agility_multiplier := 1.0
	if rival:
		var reduction := balance.get_rival_stat_reduction(level)
		if reduction != null:
			strength_multiplier = reduction.strength
			defense_multiplier = reduction.defense
			agility_multiplier = reduction.agility
	var half_level := level / 2.0
	var base_hp := As3Math.to_int(balance.base_hp + (level - 1) * balance.delta_hp + half_level)
	var base_mp := As3Math.to_int(balance.base_mp + (level - 1) * balance.delta_mp + half_level)
	var base_strength := As3Math.to_int(balance.base_strength + (level - 1) * balance.delta_strength + half_level)
	var base_defense := As3Math.to_int(balance.base_defense + (level - 1) * balance.delta_defense + half_level)
	var base_agility := As3Math.to_int(balance.base_agility + (level - 1) * balance.delta_agility + half_level)
	var trainable_strength := As3Math.to_int(level * balance.training_delta_strength + half_level)
	var trainable_defense := As3Math.to_int(level * balance.training_delta_defense + half_level)
	var trainable_agility := As3Math.to_int(level * balance.training_delta_agility + half_level)
	var stats := AlienStats.new()
	stats.max_hp = As3Math.to_int(base_hp * _ratio(alien.hp_ratio))
	stats.max_mp = As3Math.to_int(base_mp * _ratio(alien.mp_ratio))
	stats.strength = As3Math.to_int(base_strength * _ratio(alien.strength_ratio) * strength_multiplier)
	stats.defense = As3Math.to_int(base_defense * _ratio(alien.defense_ratio) * defense_multiplier)
	stats.agility = As3Math.to_int(base_agility * _ratio(alien.agility_ratio) * agility_multiplier)
	stats.max_trained_strength = As3Math.to_int(trainable_strength * _ratio(alien.strength_ratio) * strength_multiplier)
	stats.max_trained_defense = As3Math.to_int(trainable_defense * _ratio(alien.defense_ratio) * defense_multiplier)
	stats.max_trained_agility = As3Math.to_int(trainable_agility * _ratio(alien.agility_ratio) * agility_multiplier)
	return stats


## BattleState_Attack.AttackLanded: max(0, (AGI víctima − AGI atacante) / 2 / 100) + base, con tope.
func evasion_chance(attacker_agility: int, victim_agility: int) -> float:
	var chance := maxf(float(victim_agility - attacker_agility) / 2.0 / 100.0, 0.0)
	chance += balance.evasion_base_chance
	return minf(chance, balance.evasion_max_chance)


## BattleState_Attack.AttackCritical.
func critical_chance(attacker_agility: int, victim_agility: int) -> float:
	var chance := maxf(float(attacker_agility - victim_agility) / 2.0 / 100.0, 0.0)
	chance += balance.critical_base_chance
	return minf(chance, balance.critical_max_chance)


## BattleState_Attack.CalculateDamage. El mínimo (1 en el original, B4) sale de
## GameRules.min_damage (D-014).
func attack_damage(attacker_strength: int, attacker_level: int, victim_defense: int, power: float, critical: bool, damage_reduction: int) -> int:
	var level_factor := 1.0 + (attacker_level - 1) * DAMAGE_PER_LEVEL
	var damage := As3Math.to_int(attacker_strength * (level_factor / victim_defense) * power)
	if critical:
		damage = As3Math.to_int(damage * balance.critical_multiplier + balance.critical_base_damage)
	damage = As3Math.to_int(damage * (float(100 - damage_reduction) / 100.0))
	var minimum := rules.min_damage if rules != null else 1
	if damage < minimum:
		damage = minimum
	return damage


## UIAlienTraining.TrainingConfirmed.
func training_cost(points: int) -> int:
	return balance.stat_training_cost * points


func battle_reward_multiplier(tournament: bool) -> float:
	return TOURNAMENT_REWARD_MULTIPLIER if tournament else QUICK_BATTLE_REWARD_MULTIPLIER


## QuickBattle/Tournament.getRewards: int(valor × nivel × multiplicador).
func rival_gold(money_value: int, level: int, multiplier: float) -> int:
	return As3Math.to_int(money_value * level * multiplier)


## QuickBattle/Tournament.getRewards: int(valor × nivel × multiplicador / 7).
func rival_xp(xp_value: int, level: int, multiplier: float) -> int:
	return As3Math.to_int(xp_value * level * multiplier / REWARD_XP_DIVISOR)


## Battle.GetRewards: int(valor × (bonificación / 100)).
func apply_reward_bonus(value: int, bonus: int) -> int:
	return As3Math.to_int(value * (bonus / 100.0))


## UIGameWon.UpdateAliensXP: int(XP / tamaño del equipo).
func alien_xp_share(alien_xp: int, team_size: int) -> int:
	if team_size <= 0:
		return 0
	return As3Math.to_int(float(alien_xp) / team_size)


## AlienInfoFactory.GetQuickFightAliensInfo (DISEÑO §5.6). Consume los mismos números aleatorios
## que el original: uno con nivel ≤ 5 y dos con más nivel.
func quick_rival_level(player_alien_level: int, rng: SeededRng) -> int:
	var level := player_alien_level
	var result: int
	if level <= 5:
		result = level - (rng.ceil_roll(3) - 1)
	elif level <= 10:
		if rng.random() < 0.5:
			result = level + (rng.ceil_roll(2) - 1)
		else:
			result = level - (rng.ceil_roll(3) - 1)
	elif rng.random() < 0.5:
		result = level + (rng.ceil_roll(3) - 1)
	else:
		result = level - (rng.ceil_roll(2) - 1)
	return clampi(result, 1, MAX_LEVEL)


## AlienInfoFactory.GetTournamentFightAliensInfos: int(máximo entrenable × fracción).
func rival_trained_points(max_trained: int, fraction: float) -> int:
	return As3Math.to_int(max_trained * fraction)


## Porcentaje de los datos como fracción, igual que [code]int(ratio) / 100[/code] en AS3.
static func _ratio(percent: int) -> float:
	return percent / 100.0
