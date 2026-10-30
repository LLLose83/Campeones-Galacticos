extends GutTest
## Pruebas de InputProvider y LocalInputProvider (principio 3).

var _provider: LocalInputProvider
var _request: ActionRequest


func before_each() -> void:
	_provider = LocalInputProvider.new()
	var options: Array[PlayerAction] = [PlayerAction.attack(&"Scratch"), PlayerAction.swap(1)]
	_request = ActionRequest.new(ActionRequest.Kind.CHOOSE_ACTION, 1, options)
	watch_signals(_provider)


func test_request_is_forwarded_to_the_interface() -> void:
	_provider.request_action(_request)
	assert_signal_emitted_with_parameters(_provider, "request_received", [_request])
	assert_true(_provider.has_pending_request())
	assert_eq(_provider.get_pending_request(), _request)


func test_valid_choice_is_delivered_once() -> void:
	_provider.request_action(_request)
	var choice := PlayerAction.attack(&"Scratch")
	assert_true(_provider.submit(choice))
	assert_signal_emit_count(_provider, "action_provided", 1)
	assert_signal_emitted_with_parameters(_provider, "action_provided", [choice])
	assert_false(_provider.has_pending_request())


func test_invalid_choice_is_rejected_and_request_stays_pending() -> void:
	_provider.request_action(_request)
	GameLog.start_capture()
	assert_false(_provider.submit(PlayerAction.attack(&"Fireball")))
	var logged := GameLog.stop_capture()
	assert_signal_not_emitted(_provider, "action_provided")
	assert_true(_provider.has_pending_request())
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "no permitida"), 1)


func test_choice_without_request_is_rejected() -> void:
	GameLog.start_capture()
	assert_false(_provider.submit(PlayerAction.attack(&"Scratch")))
	var logged := GameLog.stop_capture()
	assert_signal_not_emitted(_provider, "action_provided")
	assert_eq(GameLog.count_entries(logged, GameLog.Level.WARNING, "sin petición pendiente"), 1)


func test_cancel_clears_request_and_notifies_interface() -> void:
	_provider.request_action(_request)
	_provider.cancel_request()
	assert_false(_provider.has_pending_request())
	assert_signal_emit_count(_provider, "request_cancelled", 1)


func test_cancel_without_request_does_nothing() -> void:
	_provider.cancel_request()
	assert_signal_not_emitted(_provider, "request_cancelled")
