class_name BattleEvent
extends RefCounted
## Algo que pasó en la pelea (D-025). BattleEngine los produce en el orden en que la escena de
## combate los muestra, con los tiempos del original (DISEÑO §6.4); el simulador los escribe en su
## registro.
##
## [member player] y [member alien_index] indican el alien del que trata el evento (−1 si no trata
## de ninguno). [member values] lleva los datos de cada tipo, descritos en [enum Kind]; los ids van
## como StringName.

enum Kind {
	## Empieza la pelea. values: active_1 y active_2 (posición del alien en combate de cada bando).
	BATTLE_STARTED,
	## Empieza el turno de [member player]. values: turn (turnos empezados, contando los de ambos).
	TURN_STARTED,
	## Un momento de efectos del jugador en turno. values: phase (EffectData.Phase: E1–E4, o ITEM
	## tras usar un objeto). Le siguen los eventos de efectos de ese momento.
	EFFECTS_PHASE,
	## El alien usa una habilidad (cartel de la habilidad). values: skill, attack (true si es un
	## ataque), mp_cost y mp (sus MP tras pagarla).
	SKILL_USED,
	## El ataque acierta a este alien. values: damage, critical y hp (sus PV después).
	ATTACK_HIT,
	## Este alien esquiva el ataque.
	ATTACK_MISSED,
	## [member player] usa un objeto sobre su alien [member alien_index]. values: item y emergency
	## (true si es el objeto de emergencia de D-015, que no se gasta).
	ITEM_USED,
	## Un efecto nuevo se aplica a este alien. values: effect, from_item, power (potencia
	## calculada), turns, acted (true si ya actuó) y listed (true si queda en su lista de efectos).
	EFFECT_APPLIED,
	## Un efecto de la lista del alien vuelve a actuar (Veneno, Quemar o Regeneración). values:
	## effect y power.
	EFFECT_TRIGGERED,
	## Un efecto deja la lista del alien. values: effect y reason (REASON_EXPIRED o REASON_WIPED).
	EFFECT_REMOVED,
	## Cambian los PV o los MP del alien. values: hp, mp, hp_delta y mp_delta.
	VITALS_CHANGED,
	## Cambian la FUERZA, DEFENSA o AGILIDAD totales del alien. values: strength, defense, agility,
	## strength_delta, defense_delta y agility_delta.
	ATTRIBUTES_CHANGED,
	## El alien queda con 0 PV.
	ALIEN_DEFEATED,
	## Entra en combate el alien [member alien_index] de [member player]. values: from (el que sale)
	## y reason (SWAP_VOLUNTARY, SWAP_REPLACEMENT, SWAP_ITEM o SWAP_ENEMY_ITEM).
	ALIEN_SWAPPED,
	## [member player] pasa el turno porque no tenía ninguna acción (D-015).
	TURN_PASSED,
	## Termina el turno de [member player].
	TURN_ENDED,
	## Termina la pelea. [member player] es el ganador. values: winner.
	BATTLE_ENDED,
}

## El efecto terminó sus turnos.
const REASON_EXPIRED: StringName = &"expired"
## Lo anuló Purify, Limpieza o Revivir.
const REASON_WIPED: StringName = &"wiped"
## Cambio de alien elegido en el menú (gasta la acción).
const SWAP_VOLUNTARY: StringName = &"voluntary"
## Reemplazo de un alien derrotado.
const SWAP_REPLACEMENT: StringName = &"replacement"
## Cambio con el objeto Omnitrix.
const SWAP_ITEM: StringName = &"item"
## Cambio del alien rival con la Prototecnología.
const SWAP_ENEMY_ITEM: StringName = &"enemy_item"

var kind: Kind = Kind.BATTLE_STARTED
var player: int = 0
var alien_index: int = -1
var values: Dictionary = {}


static func create(event_kind: Kind, event_player: int = 0, event_alien_index: int = -1, event_values: Dictionary = {}) -> BattleEvent:
	var event := BattleEvent.new()
	event.kind = event_kind
	event.player = event_player
	event.alien_index = event_alien_index
	event.values = event_values
	return event


func get_kind_name() -> String:
	return Kind.keys()[kind]


## Un valor de [member values], o [param fallback] si no lo tiene.
func get_value(key: String, fallback: Variant = null) -> Variant:
	return values.get(key, fallback)


## Los datos del evento con los ids como texto, listos para JSON.
func to_dict() -> Dictionary:
	var plain_values := {}
	for key: Variant in values:
		var value: Variant = values[key]
		if value is StringName:
			value = String(value)
		plain_values[str(key)] = value
	return {
		"kind": get_kind_name(),
		"player": player,
		"alien_index": alien_index,
		"values": plain_values,
	}


func _to_string() -> String:
	return "%s(P%d #%d %s)" % [get_kind_name(), player, alien_index, values]
