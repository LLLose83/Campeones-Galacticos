extends GutTest
## Pantallas convertidas (hito 6, parte 1): qué SWF se convierten ([ScreenSources]), que su arte y
## sus clases están en el proyecto, qué piezas se enlazan con los datos, y las constantes de evento
## de los scripts de fotograma (new Event(UIWidget.FADE_IN)).

const SCRIPTS_DIR := "user://test_frame_scripts"


func after_each() -> void:
	if DirAccess.dir_exists_absolute(SCRIPTS_DIR.path_join("ui")):
		for file_name: String in DirAccess.get_files_at(SCRIPTS_DIR.path_join("ui")):
			DirAccess.remove_absolute(SCRIPTS_DIR.path_join("ui").path_join(file_name))
		DirAccess.remove_absolute(SCRIPTS_DIR.path_join("ui"))
		DirAccess.remove_absolute(SCRIPTS_DIR)


func test_part_1_screens_are_converted() -> void:
	var swfs: PackedStringArray = []
	for source: ScreenSources.Source in ScreenSources.all():
		swfs.append(source.swf)
		var folder := "res://assets".path_join(ScreenSources.OUTPUT_DIR).path_join(source.swf)
		for root: String in source.roots:
			var scene := folder.path_join(root.to_snake_case() + ".tscn")
			assert_true(ResourceLoader.exists(scene), scene)
	for swf: String in ["game", "splash", "transitions", "newgamewarningscreen", "map", "mapreward"]:
		assert_true(swf in swfs, "%s en la parte 1" % swf)
	assert_not_null(ScreenSources.find("map"))
	assert_null(ScreenSources.find("no_existe"))


func test_every_ported_screen_has_its_class_and_its_scene() -> void:
	for screen_id: StringName in ScreenFactory.SCREEN_SCRIPTS:
		var widget_script := load(ScreenFactory.SCREEN_SCRIPTS[screen_id]) as GDScript
		assert_not_null(widget_script, String(screen_id))
		var widget: Object = widget_script.new()
		assert_true(widget is ScreenWidget, "%s es un ScreenWidget" % screen_id)
		(widget as Node).free()
		assert_true(screen_id in ScreenFactory.LAYER_ORDER, "%s tiene su capa" % screen_id)
	for path: String in ScreenFactory.get_scene_paths():
		assert_true(ResourceLoader.exists(path), path)
	assert_eq(ScreenFactory.get_scene_paths().size(), ScreenFactory.SCREEN_SCRIPTS.size())


func test_map_and_reward_art_is_linked_in_the_data() -> void:
	_assert_art(AlienRegistry.get_watches(), ArtRoles.MAP_WATCH)
	_assert_art(AlienRegistry.get_available_aliens(), ArtRoles.MAP_REWARD_FACE)
	_assert_art(AlienRegistry.get_items(), ArtRoles.MAP_REWARD_ITEM)
	_assert_art(AlienRegistry.get_tournaments(), ArtRoles.MAP_REWARD_CARD)


func _assert_art(entries: Array, role: StringName) -> void:
	assert_gt(entries.size(), 0, String(role))
	for entry: ContentData in entries:
		var path := entry.get_art(role)
		assert_false(path.is_empty(), "%s: %s" % [role, entry.resource_path.get_file()])
		if not path.is_empty():
			assert_true(ResourceLoader.exists(path), path)


func test_event_constants_are_read_from_the_class_files() -> void:
	DirAccess.make_dir_recursive_absolute(SCRIPTS_DIR.path_join("ui"))
	var file := FileAccess.open(SCRIPTS_DIR.path_join("ui/UIWidget.as"), FileAccess.WRITE)
	file.store_string("package ui\n{\n   public class UIWidget extends Sprite\n   {\n      public static const FADE_IN:String = \"OnFadeIn\";\n      public static const FADE_OUT_OVER:String = \"OnFadeOutOver\";\n   }\n}\n")
	file.close()
	var scripts_dir := ProjectSettings.globalize_path(SCRIPTS_DIR)
	var source := "this.dispatchEvent(new Event(UIWidget.FADE_IN));\nparent.dispatchEvent(new Event( ui.UIWidget.FADE_OUT_OVER ));\ndispatchEvent(new Event(UIWidget.MISSING));"
	var resolved := FrameScripts.resolve_event_constants(source, scripts_dir)
	assert_string_contains(resolved, "new Event(\"OnFadeIn\")")
	assert_string_contains(resolved, "new Event(\"OnFadeOutOver\")")
	assert_string_contains(resolved, "new Event(UIWidget.MISSING)", "las que no encuentra se quedan como están")
	assert_eq(FrameScripts.class_constant(scripts_dir, "ui.UIWidget", "FADE_IN"), "OnFadeIn")
	assert_eq(FrameScripts.class_constant(scripts_dir, "NoExiste", "FADE_IN"), "")
