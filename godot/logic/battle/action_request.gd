class_name ActionRequest
extends RefCounted
## Petición de la lógica del combate a un InputProvider: "elige una de estas acciones".
##
## La lógica calcula siempre la lista completa de acciones válidas y quien decide (jugador, IA o,
## en el futuro, la red) solo puede devolver una de ellas. Así ninguna implementación de
## InputProvider necesita conocer las reglas, y una decisión inválida se rechaza sin más.

enum Kind {
	## Turno normal: atacar, defender, usar un objeto o cambiar de alien.
	CHOOSE_ACTION,
	## El alien activo cayó: elegir cuál entra. Solo admite acciones SWAP.
	CHOOSE_REPLACEMENT,
}

var kind: Kind = Kind.CHOOSE_ACTION
## Jugador al que se le pide la decisión: 1 (izquierda) o 2 (derecha), como en el original.
var player_number: int = 1
## Acciones válidas. La respuesta tiene que ser una de ellas.
var options: Array[PlayerAction] = []


func _init(
		request_kind: Kind = Kind.CHOOSE_ACTION,
		player: int = 1,
		valid_options: Array[PlayerAction] = []
) -> void:
	kind = request_kind
	player_number = player
	options = valid_options


## true si [param action] es una de las opciones válidas.
func allows(action: PlayerAction) -> bool:
	if action == null:
		return false
	for option: PlayerAction in options:
		if option.equals(action):
			return true
	return false


## Las opciones de un tipo concreto, en el orden en que se ofrecen.
func options_of_kind(action_kind: PlayerAction.Kind) -> Array[PlayerAction]:
	var result: Array[PlayerAction] = []
	for option: PlayerAction in options:
		if option.kind == action_kind:
			result.append(option)
	return result
