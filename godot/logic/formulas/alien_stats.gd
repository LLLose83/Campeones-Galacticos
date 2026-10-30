class_name AlienStats
extends RefCounted
## Stats de un alien a un nivel (DISEÑO §5.2): lo que calcula GameFormulas.alien_stats().
##
## Son los valores base, sin entrenamiento ni bonificaciones de combate. El stat que usa el
## combate es base + entrenado + bonificación (BattleAlien).

## Stats que se entrenan (DISEÑO §5.3).
enum Trainable {
	STRENGTH, ## Fuerza (FUE).
	DEFENSE, ## Defensa (DEF).
	AGILITY, ## Agilidad (AGI).
}

## PV máximos.
var max_hp: int = 0
## MP máximos.
var max_mp: int = 0
## Fuerza base.
var strength: int = 0
## Defensa base.
var defense: int = 0
## Agilidad base.
var agility: int = 0
## Puntos de fuerza que se pueden entrenar a este nivel.
var max_trained_strength: int = 0
## Puntos de defensa que se pueden entrenar a este nivel.
var max_trained_defense: int = 0
## Puntos de agilidad que se pueden entrenar a este nivel.
var max_trained_agility: int = 0


## Stat base de un stat entrenable.
func get_base(stat: Trainable) -> int:
	match stat:
		Trainable.STRENGTH:
			return strength
		Trainable.DEFENSE:
			return defense
		_:
			return agility


## Máximo entrenable de un stat a este nivel.
func get_max_trained(stat: Trainable) -> int:
	match stat:
		Trainable.STRENGTH:
			return max_trained_strength
		Trainable.DEFENSE:
			return max_trained_defense
		_:
			return max_trained_agility


func to_dict() -> Dictionary:
	return {
		"max_hp": max_hp,
		"max_mp": max_mp,
		"strength": strength,
		"defense": defense,
		"agility": agility,
		"max_trained_strength": max_trained_strength,
		"max_trained_defense": max_trained_defense,
		"max_trained_agility": max_trained_agility,
	}
