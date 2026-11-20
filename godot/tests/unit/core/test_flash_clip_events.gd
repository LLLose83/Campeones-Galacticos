extends GutTest
## Eventos de los clips como en Flash (addEventListener, removeEventListener y dispatchEvent) y la
## opacidad que pone el código (hito 6, parte 1). Usa la ventana de premio convertida: sus efectos de
## vuelo avisan al contenedor (updateXP, updateGold…) desde sus scripts de fotograma.

const REWARD_SCENE := "res://assets/sprites/ui/screens/mapreward/map_reward_asset.tscn"
## Fotograma de la ventana de premio ya abierta.
const REWARD_OPEN_FRAME := 16

var _calls: PackedStringArray = []


func before_each() -> void:
	FlashClock.reset(true)
	_calls.clear()


func after_each() -> void:
	await get_tree().process_frame
	FlashClock.reset(false)


func _new_clip() -> FlashClip:
	var clip := FlashClip.new()
	add_child_autofree(clip)
	return clip


func _record_a() -> void:
	_calls.append("a")


func _record_b() -> void:
	_calls.append("b")


func test_listener_is_called_once_even_if_added_twice() -> void:
	var clip := _new_clip()
	clip.add_event_listener(&"updateGold", _record_a)
	clip.add_event_listener(&"updateGold", _record_a)
	clip.add_event_listener(&"updateGold", _record_b)
	clip.dispatch_event(&"updateGold")
	assert_eq(",".join(_calls), "a,b")
	assert_true(clip.has_event_listener(&"updateGold", _record_a))
	assert_false(clip.has_event_listener(&"updateXP", _record_a))


func test_removed_listener_is_not_called() -> void:
	var clip := _new_clip()
	clip.add_event_listener(&"updateGold", _record_a)
	clip.add_event_listener(&"updateGold", _record_b)
	clip.remove_event_listener(&"updateGold", _record_a)
	clip.remove_event_listener(&"updateXP", _record_b)
	clip.dispatch_event(&"updateGold")
	assert_eq(",".join(_calls), "b")


func test_dispatch_also_emits_the_signal() -> void:
	var clip := _new_clip()
	watch_signals(clip)
	clip.dispatch_event(&"OnFadeInOver")
	assert_signal_emitted_with_parameters(clip, "flash_event", [&"OnFadeInOver"])


func test_listener_removed_while_dispatching_still_gets_that_event() -> void:
	var clip := _new_clip()
	var remove_b := func() -> void:
		_calls.append("a")
		clip.remove_event_listener(&"updateXP", _record_b)
	clip.add_event_listener(&"updateXP", remove_b)
	clip.add_event_listener(&"updateXP", _record_b)
	clip.dispatch_event(&"updateXP")
	clip.dispatch_event(&"updateXP")
	assert_eq(",".join(_calls), "a,b,a")


## El efecto de vuelo de la XP lanza updateXP sobre su padre (parent.dispatchEvent) al llegar.
func test_frame_scripts_reach_the_listeners_of_their_target() -> void:
	var view := (load(REWARD_SCENE) as PackedScene).instantiate() as FlashClip
	add_child_autofree(view)
	view.goto_and_stop(REWARD_OPEN_FRAME)
	var container := view.get_clip(&"fxContainer")
	assert_not_null(container, "contenedor de los efectos")
	container.add_event_listener(&"updateXP", _record_a)
	container.add_event_listener(&"updateGold", _record_b)
	var fx := container.get_clip(&"xp")
	fx.visible = true
	fx.goto_and_play(2)
	for frame: int in fx.get_total_frames() + 5:
		if not _calls.is_empty():
			break
		FlashClip.advance_tree(view, 1)
	assert_eq(",".join(_calls), "a", "solo avisa el efecto de la XP")


func test_alpha_set_by_code_stays_while_the_timeline_does_not_change_it() -> void:
	var view := (load(REWARD_SCENE) as PackedScene).instantiate() as FlashClip
	add_child_autofree(view)
	view.goto_and_stop(REWARD_OPEN_FRAME)
	var container := view.get_clip(&"fxContainer")
	assert_almost_eq(container.flash_get_alpha(), 0.0, 0.01, "en el archivo, el contenedor es transparente")
	container.flash_set_alpha(1.0)
	FlashClip.advance_tree(view, 5)
	assert_almost_eq(container.flash_get_alpha(), 1.0, 0.001)
	container.flash_set_alpha(2.0)
	assert_almost_eq(container.flash_get_alpha(), 1.0, 0.001, "la opacidad no pasa de 1")
