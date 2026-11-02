extends GutTest
## Fondos de combate convertidos de Flash (hito 5, D-044, D-046): cada escenario enlaza su escena,
## la escena es un clip con su línea de tiempo y se reproduce sin errores. La comparación con los
## renders de JPEXS se hace en el entorno de desarrollo (CHANGELOG 0.5.0).

## Escenario → fotogramas del bucle más largo y clips con nombre de clase.
const EXPECTED: Dictionary[StringName, int] = {&"background1": 709, &"background2": 709, &"background3": 709}


func before_each() -> void:
	FlashClock.reset(true)


func after_each() -> void:
	FlashClock.reset(false)


func test_every_stage_links_its_background() -> void:
	var stages := AlienRegistry.get_stages()
	assert_eq(stages.size(), 3)
	for stage: StageData in stages:
		assert_true(stage.has_scene(), "%s tiene fondo" % stage.id)
		assert_eq(stage.scene_path, "res://assets/sprites/stages/%s/background_asset.tscn" % stage.id)


func test_backgrounds_are_clips_with_their_animation() -> void:
	for stage: StageData in AlienRegistry.get_stages():
		var clip := stage.instantiate_scene()
		assert_not_null(clip, str(stage.id))
		if clip == null:
			continue
		add_child_autofree(clip)
		assert_not_null(clip.timeline, "%s: línea de tiempo" % stage.id)
		assert_eq(clip.get_total_frames(), 1, "%s: BackgroundAsset tiene un solo fotograma" % stage.id)
		assert_eq(_longest_loop(clip), EXPECTED[stage.id], "%s: el bucle más largo" % stage.id)
		assert_eq(clip.modulate, Color.WHITE)


func test_backgrounds_play_without_errors() -> void:
	for stage: StageData in AlienRegistry.get_stages():
		var clip := stage.instantiate_scene()
		if clip == null:
			fail_test("%s sin fondo" % stage.id)
			continue
		add_child_autofree(clip)
		var visible_before := _visible_shapes(clip)
		FlashClip.advance_tree(clip, 120)
		assert_gt(visible_before, 0, "%s: se ve algo" % stage.id)
		assert_gt(_visible_shapes(clip), 0, "%s: se sigue viendo tras 4 s" % stage.id)


func test_background_textures_exist() -> void:
	for stage: StageData in AlienRegistry.get_stages():
		var directory := stage.scene_path.get_base_dir()
		var pages := 0
		for file_name: String in DirAccess.get_files_at(directory):
			if file_name.get_extension() == "png":
				pages += 1
				assert_true(FileAccess.file_exists(directory.path_join(file_name + ".import")), file_name)
		assert_gt(pages, 0, "%s: hojas de imágenes" % stage.id)


static func _longest_loop(node: Node) -> int:
	var result := 0
	if node is FlashClip and (node as FlashClip).timeline != null:
		result = (node as FlashClip).get_total_frames()
	for child: Node in node.get_children():
		result = maxi(result, _longest_loop(child))
	return result


static func _visible_shapes(node: Node) -> int:
	var count := 0
	for child: Node in node.get_children():
		if child is CanvasItem and not (child as CanvasItem).visible:
			continue
		if child is FlashShape:
			count += 1
		count += _visible_shapes(child)
	return count
