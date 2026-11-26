extends GutTest
## Pantallas convertidas (hito 6, partes 1 a 3): qué SWF se convierten ([ScreenSources]), que su
## arte y sus clases están en el proyecto, qué piezas se enlazan con los datos, el logo del Omnitrix
## de los retratos y las constantes de evento de los scripts de fotograma
## (new Event(UIWidget.FADE_IN)).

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


func test_part_2_screens_are_converted() -> void:
	for swf: String in ["shopscreen", "buyscreen", "nogoldscreen", "trainaliensscreen", "watchselectionscreen", "tournamentcardsscreen"]:
		assert_not_null(ScreenSources.find(swf), "%s en la parte 2" % swf)
	assert_eq(ScreenSources.CLASS_SCRIPTS.get("OmnitrixAsset", ""), "res://core/flash/flash_omnitrix_logo.gd")


func test_part_3_screens_are_converted() -> void:
	for swf: String in ["teamselectionscreen", "hud", "exit", "battlewonscreen", "battlelostscreen", "tournamentselection", "tournamentfixture"]:
		assert_not_null(ScreenSources.find(swf), "%s en la parte 3" % swf)
	var transitions := ScreenSources.find("transitions")
	assert_true("LevelLoadingTransitionAsset" in transitions.roots, "la pantalla VS sale de transitions")
	assert_true(ResourceLoader.exists(HudManager.SCENE), HudManager.SCENE)


func test_part_4_screens_are_converted() -> void:
	for swf: String in ["tutorial", "firstalienscreen", "firstalienconfirmation"]:
		assert_not_null(ScreenSources.find(swf), "%s en la parte 4" % swf)
	assert_true(ResourceLoader.exists(TutorialManager.VIEW_SCENE), TutorialManager.VIEW_SCENE)
	assert_eq(ScreenSources.all().size(), 22, "game.swf (pantalla de carga) y las 21 SWF de pantallas: todas menos la de códigos (Fase 3)")
	assert_null(ScreenSources.find("codescreen"))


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


func test_part_2_art_is_linked_in_the_data() -> void:
	var sold_aliens: Array[AlienData] = []
	var sold_items: Array[ItemData] = []
	for entry: ShopEntryData in AlienRegistry.shop.entries:
		if entry.is_alien():
			if entry.alien.available:
				sold_aliens.append(entry.alien)
		else:
			sold_items.append(entry.item)
	_assert_art(sold_aliens, ArtRoles.SHOP_FACE)
	_assert_art(sold_aliens, ArtRoles.BUY_FACE)
	_assert_art(sold_items, ArtRoles.SHOP_ICON)
	_assert_art(sold_items, ArtRoles.BUY_ICON)
	_assert_art(AlienRegistry.shop.inventory_order, ArtRoles.SHOP_ICON)
	_assert_art(AlienRegistry.get_available_aliens(), ArtRoles.TRAINING_FACE)
	_assert_art(AlienRegistry.get_available_aliens(), ArtRoles.TRAINING_PICTURE)
	_assert_art(AlienRegistry.get_watches(), ArtRoles.WATCH_SELECTION_OPTION)
	_assert_art(AlienRegistry.get_watches(), ArtRoles.WATCH_SELECTION_WRIST)
	_assert_art(AlienRegistry.get_tournaments(), ArtRoles.CARDS_SCREEN_CARD)


func test_part_3_art_is_linked_in_the_data() -> void:
	# Cualquier alien puede ser tuyo o rival: todos llevan las piezas de las peleas.
	var aliens := AlienRegistry.get_aliens()
	for role: StringName in [ArtRoles.TEAM_OPTION_FACE, ArtRoles.TEAM_SLOT_FACE, ArtRoles.TEAM_PICTURE,
			ArtRoles.VERSUS_PICTURE, ArtRoles.VERSUS_FACE, ArtRoles.GAME_WON_PICTURE,
			ArtRoles.TOURNAMENT_SELECTION_FACE, ArtRoles.FIXTURE_FACE]:
		_assert_art(aliens, role)
	_assert_art(AlienRegistry.get_watches(), ArtRoles.FIXTURE_WATCH)
	_assert_art(AlienRegistry.get_tournaments(), ArtRoles.TOURNAMENT_SELECTION_BASE)
	_assert_art(AlienRegistry.get_tournaments(), ArtRoles.TOURNAMENT_SELECTION_BOSS)
	var reward_items: Array[ItemData] = []
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		if tournament.reward_item != null and not (tournament.reward_item in reward_items):
			reward_items.append(tournament.reward_item)
	_assert_art(reward_items, ArtRoles.TOURNAMENT_SELECTION_ICON)


func test_part_4_art_is_linked_in_the_data() -> void:
	# Los aliens para elegir salen de los datos: todos llevan su retrato.
	_assert_art(AlienRegistry.get_aliens(), ArtRoles.FIRST_ALIEN_PICTURE)
	_assert_art(AlienRegistry.get_aliens(), ArtRoles.FIRST_ALIEN_CONFIRMATION_PICTURE)


## Cada retrato con el reloj del jugador (entrenamiento y primer alien) lleva el logo del Omnitrix
## con un fotograma por reloj.
func test_training_pictures_carry_the_omnitrix_logo() -> void:
	for role: StringName in [ArtRoles.TRAINING_PICTURE, ArtRoles.FIRST_ALIEN_PICTURE, ArtRoles.FIRST_ALIEN_CONFIRMATION_PICTURE]:
		for alien: AlienData in AlienRegistry.get_available_aliens():
			var piece := (load(alien.get_art(role)) as PackedScene).instantiate()
			var logos: Array[FlashOmnitrixLogo] = []
			_find_logos(piece, logos)
			assert_gt(logos.size(), 0, "%s: %s" % [role, alien.id])
			for logo: FlashOmnitrixLogo in logos:
				for watch: WatchData in AlienRegistry.get_watches():
					assert_true(logo.has_label(watch.id), "%s: %s: %s" % [role, alien.id, watch.id])
			piece.free()


static func _find_logos(node: Node, found: Array[FlashOmnitrixLogo]) -> void:
	if node is FlashOmnitrixLogo:
		found.append(node as FlashOmnitrixLogo)
	for child: Node in node.get_children():
		_find_logos(child, found)


func test_omnitrix_logo_reads_the_watch_of_its_container() -> void:
	var container := Node2D.new()
	var middle := Node2D.new()
	var child := Node2D.new()
	container.add_child(middle)
	middle.add_child(child)
	assert_eq(FlashOmnitrixLogo.find_watch(child), &"", "sin retrato encima, ningún reloj: se queda en Watch1")
	FlashOmnitrixLogo.set_watch(container, &"Watch7")
	assert_eq(FlashOmnitrixLogo.find_watch(child), &"Watch7")
	container.free()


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
