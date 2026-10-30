class_name OwnedAlien
extends RefCounted
## Un alien del jugador: su especie, su XP y lo que tiene entrenado (alien<Id>info del original).
##
## Es parte del perfil y se guarda. El nivel y los stats no se guardan: se calculan con
## GameFormulas a partir de la XP (Progression.alien_level y Progression.alien_stats).

## Id de la especie (AlienData.id).
var alien_id: StringName = &""
## XP acumulada.
var xp: int = 0
## Puntos de fuerza entrenados.
var trained_strength: int = 0
## Puntos de defensa entrenados.
var trained_defense: int = 0
## Puntos de agilidad entrenados.
var trained_agility: int = 0


static func create(id: StringName, start_xp: int = 0, strength: int = 0, defense: int = 0, agility: int = 0) -> OwnedAlien:
	var owned := OwnedAlien.new()
	owned.alien_id = id
	owned.xp = start_xp
	owned.trained_strength = strength
	owned.trained_defense = defense
	owned.trained_agility = agility
	return owned


## Reconstruye un alien guardado con [method to_dict]. Devuelve null si no tiene id.
static func from_dict(data: Dictionary) -> OwnedAlien:
	var id := str(data.get("id", ""))
	if id.is_empty():
		return null
	return create(
		StringName(id),
		int(data.get("xp", 0)),
		int(data.get("trained_strength", 0)),
		int(data.get("trained_defense", 0)),
		int(data.get("trained_agility", 0))
	)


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


## Puntos entrenados entre los tres stats (la insignia "Entrenador" pide 10).
func get_trained_total() -> int:
	return trained_strength + trained_defense + trained_agility


func copy() -> OwnedAlien:
	return create(alien_id, xp, trained_strength, trained_defense, trained_agility)


func to_dict() -> Dictionary:
	return {
		"id": String(alien_id),
		"xp": xp,
		"trained_strength": trained_strength,
		"trained_defense": trained_defense,
		"trained_agility": trained_agility,
	}
