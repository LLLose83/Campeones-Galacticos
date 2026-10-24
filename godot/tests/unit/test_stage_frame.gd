extends GutTest
## Pruebas del encuadre del escenario (D-017, D-022).

const STAGE_FRAME_SCENE: PackedScene = preload("res://ui/frame/stage_frame.tscn")
const BOOT_SCREEN_SCENE: PackedScene = preload("res://ui/boot/boot_screen.tscn")


func test_stage_fills_height_of_1920x1080_and_is_centered() -> void:
	var rect := StageFrame.compute_stage_rect(Vector2(1920.0, 1080.0))
	assert_almost_eq(rect.size.y, 1080.0, 0.001)
	assert_almost_eq(rect.size.x, 1669.0909, 0.001)
	assert_almost_eq(rect.position.x, 125.4545, 0.001)
	assert_almost_eq(rect.position.y, 0.0, 0.001)


func test_stage_at_native_size_is_not_scaled() -> void:
	var rect := StageFrame.compute_stage_rect(StageFrame.STAGE_SIZE)
	assert_eq(rect, Rect2(Vector2.ZERO, StageFrame.STAGE_SIZE))


func test_narrow_area_fits_width_instead() -> void:
	var rect := StageFrame.compute_stage_rect(Vector2(850.0, 1100.0))
	assert_almost_eq(rect.size.x, 850.0, 0.001)
	assert_almost_eq(rect.size.y, 550.0, 0.001)
	assert_almost_eq(rect.position.y, 275.0, 0.001)


func test_original_coordinates_are_doubled() -> void:
	assert_eq(StageFrame.from_original(Vector2(240.0, 393.0)), Vector2(480.0, 786.0))


func test_frame_lays_out_stage_and_side_frames() -> void:
	# El marco ocupa todo su padre (anclas a pantalla completa): se le da un padre de 1920 × 1080.
	var host := Control.new()
	host.size = Vector2(1920.0, 1080.0)
	add_child_autofree(host)
	var frame: StageFrame = STAGE_FRAME_SCENE.instantiate()
	host.add_child(frame)
	await wait_process_frames(1)
	assert_eq(frame.size, Vector2(1920.0, 1080.0))
	assert_almost_eq(frame.get_stage_scale(), 1080.0 / 1100.0, 0.0001)
	var left: Control = frame.get_node("%LeftFrame")
	var right: Control = frame.get_node("%RightFrame")
	# Cada franja se mete FRAME_OVERLAP píxeles bajo el escenario.
	assert_almost_eq(left.size.x, 125.4545 + StageFrame.FRAME_OVERLAP, 0.001)
	assert_almost_eq(right.position.x, 1794.5454 - StageFrame.FRAME_OVERLAP, 0.001)
	assert_almost_eq(right.size.x, 125.4545 + StageFrame.FRAME_OVERLAP, 0.001)


func test_show_screen_replaces_previous_screen_and_notifies() -> void:
	var frame: StageFrame = STAGE_FRAME_SCENE.instantiate()
	add_child_autofree(frame)
	watch_signals(EventBus)
	var first := frame.show_screen(BOOT_SCREEN_SCENE)
	var second := frame.show_screen(BOOT_SCREEN_SCENE)
	assert_true(first.is_queued_for_deletion())
	assert_eq(frame.get_current_screen(), second)
	assert_eq(second.get_parent(), frame.get_node("%Stage"))
	assert_signal_emit_count(EventBus, "screen_changed", 2)
