class_name PlayerAction
extends RefCounted
## Una decisión de un participante del combate: atacar, defender, usar un objeto, cambiar de alien o,
## si no puede hacer nada de eso, pasar el turno.
##
## La produce un InputProvider (jugador local, IA y, más adelante, táctil o red) y la valida la
## lógica del combate comparándola con las opciones de la petición ([ActionRequest]).
## Es un dato puro: se puede comparar, registrar y enviar por red.

enum Kind {
	## Usar una habilidad de ataque.
	ATTACK,
	## Usar una habilidad de defensa.
	DEFEND,
	## Usar un objeto sobre un alien del equipo. No gasta la acción del turno (DISEÑO §6.1).
	USE_ITEM,
	## Cambiar el alien activo por otro del equipo.
	SWAP,
	## Pasar el turno. Solo se ofrece cuando no se puede atacar, defender ni cambiar de alien
	## (D-015: red de seguridad para que la pelea no se quede bloqueada).
	PASS,
}

var kind: Kind = Kind.ATTACK
## Habilidad usada (ATTACK y DEFEND).
var skill_id: StringName = &""
## Objeto usado (USE_ITEM).
var item_id: StringName = &""
## Posición en el equipo del alien que recibe el objeto (USE_ITEM) o que entra (SWAP).
## -1 cuando no se usa.
var team_index: int = -1


static func attack(skill: StringName) -> PlayerAction:
	var action := PlayerAction.new()
	action.kind = Kind.ATTACK
	action.skill_id = skill
	return action


static func defend(skill: StringName) -> PlayerAction:
	var action := PlayerAction.new()
	action.kind = Kind.DEFEND
	action.skill_id = skill
	return action


static func use_item(item: StringName, target_index: int) -> PlayerAction:
	var action := PlayerAction.new()
	action.kind = Kind.USE_ITEM
	action.item_id = item
	action.team_index = target_index
	return action


static func swap(new_index: int) -> PlayerAction:
	var action := PlayerAction.new()
	action.kind = Kind.SWAP
	action.team_index = new_index
	return action


static func pass_turn() -> PlayerAction:
	var action := PlayerAction.new()
	action.kind = Kind.PASS
	return action


## Reconstruye una acción guardada con [method to_dict]. Devuelve null si los datos no son válidos.
static func from_dict(data: Dictionary) -> PlayerAction:
	var kind_index: int = Kind.keys().find(str(data.get("kind", "")))
	if kind_index == -1:
		return null
	var action := PlayerAction.new()
	action.kind = kind_index as Kind
	action.skill_id = StringName(str(data.get("skill_id", "")))
	action.item_id = StringName(str(data.get("item_id", "")))
	action.team_index = int(data.get("team_index", -1))
	return action


## Dos acciones son iguales si coinciden en todos sus campos.
func equals(other: PlayerAction) -> bool:
	return (
		other != null
		and kind == other.kind
		and skill_id == other.skill_id
		and item_id == other.item_id
		and team_index == other.team_index
	)


func to_dict() -> Dictionary:
	return {
		"kind": Kind.keys()[kind],
		"skill_id": String(skill_id),
		"item_id": String(item_id),
		"team_index": team_index,
	}


func _to_string() -> String:
	match kind:
		Kind.ATTACK:
			return "ATTACK(%s)" % skill_id
		Kind.DEFEND:
			return "DEFEND(%s)" % skill_id
		Kind.USE_ITEM:
			return "USE_ITEM(%s -> %d)" % [item_id, team_index]
		Kind.SWAP:
			return "SWAP(%d)" % team_index
		_:
			return "PASS"
