extends GutTest
## Pruebas de AlienView (hito 4): etiquetas del original, eventos de impacto y fin, logo según el
## reloj, reflejo del rival y marcador provisional para los aliens sin arte.

const WORK_DIR: String = "user://test_alien_view"
const SCENE: PackedScene = preload("res://entities/alien_view/alien_view.tscn")

var _view_data: AlienViewData


func before_all() -> void:
	DirAccess.make_dir_recursive_absolute(WORK_DIR)
	var frames := _frames({&"idle": [4, true], &"attack1": [6, false]}, 8)
	var logo_animations := {&"idle": [4, true], &"idle+": [4, true], &"idle-": [4, true], &"attack1": [6, false], &"attack1+": [6, false], &"attack1-": [6, false]}
	ResourceSaver.save(frames, WORK_DIR.path_join("frames.tres"))
	ResourceSaver.save(_frames(logo_animations, 2), WORK_DIR.path_join("logo_watch1.tres"))
	ResourceSaver.save(_frames(logo_animations, 3), WORK_DIR.path_join("logo_watch2.tres"))
	_view_data = AlienViewData.new()
	_view_data.frames_path = WORK_DIR.path_join("frames.tres")
	var logo_paths: Dictionary[StringName, String] = {&"Watch1": WORK_DIR.path_join("logo_watch1.tres"), &"Watch2": WORK_DIR.path_join("logo_watch2.tres")}
	_view_data.watch_logo_paths = logo_paths
	_view_data.origin = Vector2(4.0, 8.0)
	var labels: Dictionary[StringName, StringName] = {&"idle": &"idle", &"attack1": &"attack1", &"attack3": &"attack1"}
	_view_data.labels = labels
	var idle := AlienAnimationData.new()
	idle.name = &"idle"
	idle.frame_count = 4
	idle.loops = true
	var attack := AlienAnimationData.new()
	attack.name = &"attack1"
	attack.frame_count = 6
	attack.impact_frames = PackedInt32Array([3])
	attack.end_frame = 6
	attack.end_event = &"attackEnd"
	var animations: Array[AlienAnimationData] = [idle, attack]
	_view_data.animations = animations


func after_all() -> void:
	for file_name: String in ["frames.tres", "logo_watch1.tres", "logo_watch2.tres"]:
		DirAccess.remove_absolute(WORK_DIR.path_join(file_name))


func test_label_plays_its_animation() -> void:
	var view := _alien_view()
	view.play_label(&"attack3")
	assert_eq(view.get_label(), &"attack3")
	assert_eq(_body(view).animation, &"attack1", "attack3 usa la animación de attack1")
	assert_eq(view.get_frame(), 1)
	assert_eq(view.get_frame_count(), 6)
	assert_eq(_body(view).offset, Vector2(-4.0, -8.0), "el origen va en la posición del nodo")


func test_impact_and_end_events() -> void:
	var view := _alien_view()
	watch_signals(view)
	view.play_label(&"attack3")
	_body(view).frame = 1
	assert_signal_not_emitted(view, "impact")
	_body(view).frame = 2
	assert_signal_emitted_with_parameters(view, "impact", [&"attack3", 3])
	_body(view).frame = 5
	assert_signal_emitted_with_parameters(view, "finished", [&"attack3", &"attackEnd"])
	assert_signal_emit_count(view, "finished", 1)


func test_seek_does_not_emit_events() -> void:
	var view := _alien_view()
	watch_signals(view)
	view.play_label(&"attack1")
	view.seek(3)
	view.seek(6)
	assert_eq(view.get_frame(), 6)
	assert_signal_not_emitted(view, "impact")
	assert_signal_not_emitted(view, "finished")


func test_looping_animation_has_no_end_event() -> void:
	var view := _alien_view()
	watch_signals(view)
	view.play_label(&"idle")
	for frame: int in 4:
		_body(view).frame = frame
	assert_signal_not_emitted(view, "finished")


func test_watch_logo_follows_the_body() -> void:
	var view := _alien_view()
	var layers: Array[AnimatedSprite2D] = []
	for node_name: String in ["LogoOver", "LogoAdd", "LogoSubtract"]:
		layers.append(view.get_node(node_name) as AnimatedSprite2D)
	# Los fotogramas van sin logo: también el reloj por defecto se dibuja con sus capas.
	assert_eq(view.get_watch(), AlienViewData.DEFAULT_WATCH)
	for layer: AnimatedSprite2D in layers:
		assert_true(layer.visible, "el reloj por defecto también tiene capas")
		assert_eq(layer.sprite_frames.resource_path, WORK_DIR.path_join("logo_watch1.tres"))
	view.set_watch(&"Watch2")
	assert_eq(view.get_watch(), &"Watch2")
	view.play_label(&"attack1")
	_body(view).frame = 4
	var expected: Array[StringName] = [&"attack1", &"attack1+", &"attack1-"]
	for i: int in layers.size():
		assert_true(layers[i].visible)
		assert_eq(layers[i].sprite_frames.resource_path, WORK_DIR.path_join("logo_watch2.tres"))
		assert_eq(layers[i].animation, expected[i])
		assert_eq(layers[i].frame, 4)
	view.set_watch(&"Watch3")
	for layer: AnimatedSprite2D in layers:
		assert_false(layer.visible, "reloj sin capas: no se dibuja nada encima")


## Las capas de suma y resta usan esas mezclas; la normal, la mezcla por defecto.
func test_logo_layers_use_additive_and_subtractive_blending() -> void:
	var view := _alien_view()
	assert_null(view.get_node("LogoOver").material)
	assert_eq(((view.get_node("LogoAdd") as CanvasItem).material as CanvasItemMaterial).blend_mode, CanvasItemMaterial.BLEND_MODE_ADD)
	assert_eq(((view.get_node("LogoSubtract") as CanvasItem).material as CanvasItemMaterial).blend_mode, CanvasItemMaterial.BLEND_MODE_SUB)


func test_flipped_mirrors_the_alien() -> void:
	var view := _alien_view()
	view.flipped = true
	assert_lt(view.scale.x, 0.0)
	view.flipped = false
	assert_gt(view.scale.x, 0.0)


func test_placeholder_without_art_emits_the_same_events() -> void:
	var view := SCENE.instantiate() as AlienView
	add_child_autofree(view)
	view.setup(null, &"Watch1", "Sin arte")
	assert_false(view.has_view())
	watch_signals(view)
	view.play_label(&"attack2")
	view._process(0.5)
	assert_signal_emitted_with_parameters(view, "impact", [&"attack2", AlienView.PLACEHOLDER_IMPACT_FRAME])
	view._process(0.6)
	assert_signal_emitted_with_parameters(view, "finished", [&"attack2", &"attackEnd"])
	view.play_label(&"idle")
	view._process(2.0)
	assert_signal_emit_count(view, "finished", 1, "el reposo se repite")


func _alien_view() -> AlienView:
	var view := SCENE.instantiate() as AlienView
	add_child_autofree(view)
	view.setup(_view_data)
	return view


static func _body(view: AlienView) -> AnimatedSprite2D:
	return view.get_node("Body") as AnimatedSprite2D


## SpriteFrames de prueba: animación → [fotogramas, se repite], con imágenes de un color.
static func _frames(animations: Dictionary, size: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for animation_name: StringName in animations:
		var spec: Array = animations[animation_name]
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, 30.0)
		frames.set_animation_loop(animation_name, spec[1])
		for i: int in int(spec[0]):
			var image := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
			image.fill(Color(float(i) / 8.0, 0.5, 0.5, 1.0))
			frames.add_frame(animation_name, ImageTexture.create_from_image(image))
	return frames
