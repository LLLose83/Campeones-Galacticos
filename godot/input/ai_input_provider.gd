class_name AIInputProvider
extends InputProvider
## La IA como participante del combate (principio 3): responde a cada petición en el acto con
## AIDecider.
##
## Lee el estado de la pelea para decidir, pero no lo cambia. Tiene su propio generador aleatorio:
## así el de la pelea depende solo de las decisiones tomadas y una pelea se puede repetir con la
## misma semilla.

## Estado de la pelea que observa.
var state: BattleState
## Generador aleatorio de las decisiones.
var rng: SeededRng


func _init(battle_state: BattleState = null, decision_rng: SeededRng = null) -> void:
	state = battle_state
	rng = decision_rng if decision_rng != null else SeededRng.new()


func _on_request(request: ActionRequest) -> void:
	if state == null:
		GameLog.error("AIInputProvider: no tiene el estado de la pelea; no puede decidir.")
		return
	_deliver(AIDecider.choose(request, state, rng))
