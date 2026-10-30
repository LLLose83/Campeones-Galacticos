class_name BattleRunner
extends RefCounted
## Conecta una pelea (BattleEngine) con quien decide en cada bando (un InputProvider por jugador:
## jugador local, IA y, más adelante, táctil o red) (principio 3; D-025).
##
## Cuando la pelea necesita una decisión, la pide al proveedor de ese jugador; cuando el proveedor
## responde, se la entrega a la pelea. Funciona igual con proveedores que responden en el acto (la
## IA) y con los que responden más tarde (la interfaz): las respuestas se procesan en un bucle, sin
## llamadas anidadas, así que una pelea IA contra IA se juega entera sin agotar la pila.
##
## Cada vez que la pelea produce eventos los anuncia con [signal advanced]. Con
## [member hold_after_events] activado se detiene tras cada tanda de eventos hasta que la escena
## los muestra y llama a [method resume] (D-025: la escena avisa a la lógica cuando termina).

## La pelea produjo eventos, en el orden en que hay que mostrarlos.
signal advanced(events: Array[BattleEvent])
## La pelea terminó.
signal finished(result: BattleResult)

## Pelea.
var engine: BattleEngine
## Si está activado, tras cada tanda de eventos no se pide la siguiente decisión hasta
## [method resume].
var hold_after_events: bool = false
## Máximo de decisiones antes de detener una pelea que no termina (protección del simulador).
## 0 = sin límite.
var max_decisions: int = 0

var _providers: Array[InputProvider] = []
var _queue: Array[Dictionary] = []
var _busy: bool = false
var _holding: bool = false
var _dispatched: ActionRequest = null
var _decisions: int = 0
var _aborted: bool = false
var _finished_emitted: bool = false


func _init(battle_engine: BattleEngine, provider_1: InputProvider, provider_2: InputProvider) -> void:
	engine = battle_engine
	_providers = [provider_1, provider_2]
	provider_1.action_provided.connect(_on_action_provided.bind(1))
	provider_2.action_provided.connect(_on_action_provided.bind(2))


## Empieza la pelea y la hace avanzar hasta la primera decisión que no llega en el acto.
func start() -> void:
	if not engine.is_started():
		engine.start()
	_pump()


## Continúa tras [signal advanced] cuando [member hold_after_events] está activado.
func resume() -> void:
	_holding = false
	_pump()


func is_finished() -> bool:
	return engine.is_finished()


## true si se detuvo por superar [member max_decisions].
func was_aborted() -> bool:
	return _aborted


## Decisiones entregadas a la pelea.
func get_decision_count() -> int:
	return _decisions


func get_provider(player: int) -> InputProvider:
	return _providers[player - 1]


## Juega la pelea entera; solo sirve si los dos proveedores responden en el acto (IA contra IA).
## Devuelve el resultado, o null si no terminó.
func run_to_end() -> BattleResult:
	hold_after_events = false
	start()
	while _holding and not engine.is_finished() and not _aborted:
		resume()
	return engine.get_result()


func _on_action_provided(action: PlayerAction, player: int) -> void:
	_queue.append({"player": player, "action": action})
	_pump()


## Bucle principal: anuncia eventos, entrega decisiones y pide las siguientes.
func _pump() -> void:
	if _busy:
		return
	_busy = true
	while not _aborted:
		if engine.has_events():
			advanced.emit(engine.take_events())
			if hold_after_events:
				_holding = true
		if engine.is_finished():
			_cancel_requests()
			if not _finished_emitted:
				_finished_emitted = true
				finished.emit(engine.get_result())
			break
		if _holding:
			break
		if not _queue.is_empty():
			_submit(_queue.pop_front())
			continue
		var request := engine.get_pending_request()
		if request == null or request == _dispatched:
			break
		_dispatched = request
		get_provider(request.player_number).request_action(request)
	_busy = false


func _submit(entry: Dictionary) -> void:
	var player: int = entry["player"]
	var action: PlayerAction = entry["action"]
	var request := engine.get_pending_request()
	if request == null or request.player_number != player:
		GameLog.warning("BattleRunner: el jugador %d respondió sin que le tocara: %s" % [player, action])
		return
	if not engine.submit(action):
		# La pelea la rechazó: se le vuelve a pedir la decisión.
		_dispatched = null
		return
	_dispatched = null
	_decisions += 1
	if max_decisions > 0 and _decisions >= max_decisions and not engine.is_finished():
		GameLog.warning("BattleRunner: la pelea no terminó tras %d decisiones; se detiene." % _decisions)
		_aborted = true
		_cancel_requests()


func _cancel_requests() -> void:
	for provider: InputProvider in _providers:
		provider.cancel_request()
