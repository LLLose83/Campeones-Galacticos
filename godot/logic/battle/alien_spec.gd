class_name AlienSpec
extends RefCounted
## Un alien listo para una pelea: especie, nivel y entrenamiento (AlienInfo del original).
##
## Lo crean el perfil del jugador (Progression.team_specs) y el generador de rivales
## (RivalGenerator). La pelea crea con él un BattleAlien con los PV y MP llenos.

## Especie.
var alien: AlienData
## Nivel.
var level: int = 1
## XP (solo los aliens del jugador).
var xp: int = 0
## Puntos entrenados de fuerza.
var trained_strength: int = 0
## Puntos entrenados de defensa.
var trained_defense: int = 0
## Puntos entrenados de agilidad.
var trained_agility: int = 0
## Es un rival de la IA: sus stats llevan la reducción de BalanceData.rival_stat_reductions.
var rival: bool = false


static func create(alien_data: AlienData, alien_level: int, is_rival: bool = false) -> AlienSpec:
	var spec := AlienSpec.new()
	spec.alien = alien_data
	spec.level = alien_level
	spec.rival = is_rival
	return spec


func get_trained(stat: AlienStats.Trainable) -> int:
	match stat:
		AlienStats.Trainable.STRENGTH:
			return trained_strength
		AlienStats.Trainable.DEFENSE:
			return trained_defense
		_:
			return trained_agility


func set_trained(stat: AlienStats.Trainable, value: int) -> void:
	match stat:
		AlienStats.Trainable.STRENGTH:
			trained_strength = value
		AlienStats.Trainable.DEFENSE:
			trained_defense = value
		_:
			trained_agility = value


## Stats base de este alien a su nivel.
func get_stats(formulas: GameFormulas) -> AlienStats:
	return formulas.alien_stats(alien, level, rival)


func to_dict() -> Dictionary:
	return {
		"alien": String(alien.id) if alien != null else "",
		"level": level,
		"xp": xp,
		"trained_strength": trained_strength,
		"trained_defense": trained_defense,
		"trained_agility": trained_agility,
		"rival": rival,
	}
