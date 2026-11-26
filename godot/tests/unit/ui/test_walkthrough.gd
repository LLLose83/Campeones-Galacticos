extends FlowTestCase
## Recorrido del juego (hito 6, parte 4): el camino del vídeo de pruebas del original (DISEÑO §16)
## hecho con las pantallas, como lo haría el jugador, desde una partida nueva hasta ganar el Torneo
## 2. El tutorial entero (reloj, primer alien, pelea rápida, entrenamiento, Torneo 1 y
## felicitaciones), peleas rápidas hasta tener el nivel del Torneo 2, el Torneo 2 con su cuota y sus
## premios, y al final continuar la partida guardada. Las peleas empiezan de verdad (pantalla VS y
## combate), pero su final se simula con una victoria. Comprueba que cada premio que se ve en el
## mapa es lo que la lógica dio por cada pelea y por cada torneo.

## Peleas rápidas como mucho para llegar al nivel del Torneo 2.
const MAX_QUICK_BATTLES := 20
## Lo que se ve en el vídeo de pruebas del original (DISEÑO §16): la pelea rápida del tutorial da 6
## de XP y 8 de oro; el Torneo 1, 58 de XP y 136 de oro, y deja al jugador en el nivel 3 con 64 de XP
## («LVL 3 · 1/90»); el Torneo 2, 223 de XP y 345 de oro. Los rivales al azar de estas peleas valen
## todos lo mismo, así que no dependen del sorteo.
const VIDEO_QUICK_BATTLE := Vector2i(6, 8)
const VIDEO_TOURNAMENT_1 := Vector2i(58, 136)
const VIDEO_XP_AFTER_TOURNAMENT_1 := 64
const VIDEO_TOURNAMENT_2 := Vector2i(223, 345)


func _save_dir() -> String:
	return "user://test_saves_walkthrough"


#region Ayudas

## Premios que la pelea en curso dará al ganarla.
func _current_rewards() -> Rewards.BattleRewards:
	return _flow.battle_game.get_battle_rewards(null, AlienRegistry.formulas)


## Pelea rápida desde el mapa con tu único alien o, si tienes más, con [param aliens], ganada, hasta
## volver al mapa con sus premios. Devuelve la XP y el oro que dio.
func _win_quick_battle(aliens: Array[StringName]) -> Vector2i:
	var team := _open_quick_battle()
	if team.get_team().is_empty():
		_choose(team, aliens)
	_press(team, "play_btn")
	await _continue_from_vs()
	var rewards := _current_rewards()
	_finish_battle(true)
	_continue_after_win()
	_advance_until(_back_on_map, "vuelta al mapa")
	return Vector2i(rewards.player_xp, rewards.gold)


## Juega las peleas del torneo que muestra el cuadro, ganándolas, hasta el campeón. Devuelve la XP y
## el oro que dieron las peleas (sin el premio del torneo).
func _win_tournament_fights(fixture: FixtureScreen) -> Vector2i:
	var total := Vector2i.ZERO
	var fights := _flow.battle_game.run.get_fight_count()
	for fight: int in fights:
		_press_fixture_play(fixture)
		await _continue_from_vs()
		var rewards := _current_rewards()
		total += Vector2i(rewards.player_xp, rewards.gold)
		_finish_battle(true)
		_continue_after_win()
		_advance_until(func() -> bool: return fixture.view.visible and fixture.is_completely_faded_in() and not _flow.factory.simple_transition.view.visible, "cuadro tras la pelea %d" % (fight + 1))
	assert_true(_flow.battle_game.is_tournament_won(), "torneo ganado")
	return total


func _player_level() -> int:
	return Progression.player_level(GameState.profile, AlienRegistry.formulas)

#endregion


func test_from_a_new_game_to_the_second_tournament() -> void:
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	var map := factory.map

	# Partida nueva desde el menú.
	factory.main_menu.show_faded_in()
	assert_false(factory.main_menu.get_button("continue_btn").is_enabled(), "sin partida guardada")
	_press(factory.main_menu, "play_btn")
	var profile := GameState.profile
	assert_eq(profile.gold, AlienRegistry.new_game.starting_gold)
	assert_eq(profile.inventory.get_amount(&"Heal_1"), 2, "dos curas para empezar")

	# Sección 1 del tutorial: bienvenida y reloj.
	_advance_until_step(TutorialManager.STEP_INTRODUCTION)
	_accept_tutorial_step()
	_advance_until_step(TutorialManager.STEP_WATCH_SELECTION_INTRO)
	_accept_tutorial_step()
	var watches := factory.watch_selection
	_advance_until(func() -> bool: return watches.view.visible and watches.is_completely_faded_in(), "selección de reloj")
	for area: FlashButton in watches._slot_areas:
		if watches._slot_watches[watches._slot_areas[area]] == &"Watch2":
			area.pressed.emit()
	_press(watches, "accept_btn")
	assert_eq(profile.watch_id, &"Watch2")

	# Sección 2: el primer alien.
	_advance_until_step(TutorialManager.STEP_ALIEN_SELECTION_INTRO)
	_accept_tutorial_step()
	var first_alien := factory.first_alien_selection
	_advance_until(func() -> bool: return first_alien.view.visible and first_alien.is_completely_faded_in(), "elección del primer alien")
	(first_alien.view.get_node_by_names("alien3/select_btn") as FlashRolloutButton).hit_area.pressed.emit()
	var confirmation := factory.first_alien_confirmation
	_advance_until(func() -> bool: return confirmation.view.visible and confirmation.is_completely_faded_in(), "confirmación")
	_press(confirmation, "alien/select_btn")
	assert_eq(profile.get_alien_ids(), [&"Splixson"] as Array[StringName])

	# Sección 3: la pelea rápida.
	_advance_until_step(TutorialManager.STEP_FIGHT_INTRO)
	_accept_tutorial_step()
	_advance(30)
	var xp_before := profile.xp
	var gold_before := profile.gold
	var quick := await _win_quick_battle([] as Array[StringName])
	assert_eq(quick, VIDEO_QUICK_BATTLE, "como en el vídeo")
	assert_eq(_collect_map_rewards(), PackedStringArray(["xp", "gold"]))
	assert_eq(profile.xp, xp_before + quick.x, "la XP de la pelea rápida")
	assert_eq(profile.gold, gold_before + quick.y, "y su oro")

	# Sección 4: el entrenamiento.
	_advance_until_step(TutorialManager.STEP_TRAINING_INTRO)
	_accept_tutorial_step()
	_advance(30)
	_press(map, "aliens_btn")
	var training := factory.alien_training
	_advance_until(func() -> bool: return training.view.visible and training.is_completely_faded_in(), "entrenamiento")
	_press(training, "train_str_btn")
	var buy := factory.buy_confirmation
	_advance_until(func() -> bool: return buy.view.visible and buy.is_completely_faded_in(), "confirmación del entrenamiento")
	gold_before = profile.gold
	_press(buy, "optionsContainer/ok_btn")
	await wait_until(func() -> bool:
		_advance(1)
		return tutorial.must_show(TutorialManager.STEP_TOURNAMENT_INTRO) and not training.view.visible, 10.0, "el entrenamiento se cierra solo")
	assert_eq(profile.get_alien(&"Splixson").trained_strength, 1)
	assert_eq(profile.gold, gold_before - Training.cost(1, AlienRegistry.formulas), "el entrenamiento cuesta oro")

	# Sección 5: el Torneo 1.
	_advance_until_step(TutorialManager.STEP_TOURNAMENT_INTRO)
	_accept_tutorial_step()
	_advance(30)
	_press(map, "tournament_btn")
	var selection := factory.tournament_selection
	_advance_until(func() -> bool: return selection.view.visible and selection.is_completely_faded_in(), "selección de torneo")
	var tournament_1 := AlienRegistry.get_tournament(&"Tournament1")
	assert_eq(selection.get_tournament(), tournament_1)
	var fixture := _enter_tournament(selection, [] as Array[StringName])
	xp_before = profile.xp
	gold_before = profile.gold
	var fights_1 := await _win_tournament_fights(fixture)
	assert_true(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "«Primer paso»")
	_press_fixture_play(fixture)
	_advance_until(_back_on_map, "vuelta al mapa tras el Torneo 1")
	assert_eq(_collect_map_rewards(), PackedStringArray(["xp", "gold", "medal", "alien"]))
	assert_eq(profile.xp, xp_before + fights_1.x + tournament_1.reward_xp, "XP de las peleas y del torneo")
	assert_eq(profile.gold, gold_before + fights_1.y + tournament_1.reward_gold, "oro de las peleas y del torneo")
	assert_eq(profile.medals, [tournament_1.card_id] as Array[StringName])
	assert_true(profile.has_alien(&"Gourmand"), "el alien del Torneo 1")
	assert_eq(fights_1 + Vector2i(tournament_1.reward_xp, tournament_1.reward_gold), VIDEO_TOURNAMENT_1, "como en el vídeo")
	assert_eq(profile.xp, VIDEO_XP_AFTER_TOURNAMENT_1)
	assert_eq(map.get_text("player_lvl_info/level/level_number").text, "3", "LVL 3")
	# La barra de XP se llena (un segundo) antes de mostrar el nivel nuevo.
	await wait_until(func() -> bool: return map.get_text("player_lvl_info/lvl_value/current").text == "1", 5.0, "barra de XP del nivel 3")
	assert_eq(map.get_text("player_lvl_info/lvl_value/current").text, "1", "1/90")
	assert_eq(map.get_text("player_lvl_info/lvl_value/max").text, "90")

	# Sección 6: felicitaciones y fin del tutorial.
	_advance_until_step(TutorialManager.STEP_CONGRATULATIONS)
	_accept_tutorial_step()
	_advance_until_step(TutorialManager.STEP_CONGRATULATIONS2)
	_accept_tutorial_step()
	_advance_until(func() -> bool: return not tutorial.is_active(), "fin del tutorial")
	assert_true(_saved_profile().tutorial_finished)
	_advance(5)

	# Peleas rápidas hasta el nivel del Torneo 2 (y su cuota).
	var tournament_2 := AlienRegistry.get_tournament(&"Tournament2")
	var battles := 0
	while (_player_level() < tournament_2.required_player_level or profile.gold < tournament_2.entry_fee) and battles < MAX_QUICK_BATTLES:
		xp_before = profile.xp
		var won := await _win_quick_battle([&"Splixson"] as Array[StringName])
		_collect_map_rewards()
		assert_eq(profile.xp, xp_before + won.x)
		battles += 1
	assert_gte(_player_level(), tournament_2.required_player_level, "nivel %d tras %d peleas rápidas" % [tournament_2.required_player_level, battles])
	assert_eq(battles, 0, "como en el vídeo, el Torneo 1 ya da el nivel del Torneo 2")
	assert_eq(map.get_text("player_lvl_info/level/level_number").text, str(_player_level()), "el mapa muestra el nivel")

	# El Torneo 2: la cuota se cobra una vez y da su carta y su objeto.
	selection = _open_tournament(2)
	assert_eq(selection.get_tournament(), tournament_2)
	assert_true(selection.get_button(TournamentSelectionScreen.ACCEPT_BUTTON).is_enabled(), "cumples los requisitos")
	fixture = _enter_tournament(selection, [&"Splixson", &"Gourmand"] as Array[StringName])
	assert_eq(_flow.battle_game.team, [&"Splixson", &"Gourmand"] as Array[StringName])
	xp_before = profile.xp
	gold_before = profile.gold
	var heal_2 := profile.inventory.get_amount(&"Heal_2")
	var fights_2 := await _win_tournament_fights(fixture)
	_press_fixture_play(fixture)
	_advance_until(_back_on_map, "vuelta al mapa tras el Torneo 2")
	assert_eq(_collect_map_rewards(), PackedStringArray(["xp", "gold", "medal", "item"]), "sin alien: el Torneo 2 no da")
	assert_eq(fights_2 + Vector2i(tournament_2.reward_xp, tournament_2.reward_gold), VIDEO_TOURNAMENT_2, "como en el vídeo")
	assert_eq(profile.xp, xp_before + fights_2.x + tournament_2.reward_xp)
	assert_eq(profile.gold, gold_before - tournament_2.entry_fee + fights_2.y + tournament_2.reward_gold, "D-023: la cuota, una sola vez")
	assert_eq(profile.medals, [tournament_1.card_id, tournament_2.card_id] as Array[StringName])
	assert_eq(profile.inventory.get_amount(&"Heal_2"), heal_2 + 1, "el objeto del Torneo 2")
	assert_eq(map.get_text("player_medals_info/medals/current").text, "2")

	# Se cierra el juego y se continúa: todo sigue ahí.
	var expected := profile.to_dict()
	GameState.profile = null
	_flow.destroy_current_battle_game()
	map.hide()
	_continue_game()
	assert_eq(GameState.profile.to_dict(), expected, "la partida guardada es la del final del recorrido")
	assert_false(tutorial.is_active(), "sin tutorial")
	assert_eq(map.get_text("player_gold_info/gold_number").text, str(GameState.profile.gold))
