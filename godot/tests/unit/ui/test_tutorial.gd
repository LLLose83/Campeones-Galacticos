extends FlowTestCase
## Tutorial (hito 6, parte 4; DISEÑO §3.1, D-051 y D-052): Ben y sus pasos, la elección del reloj y
## del primer alien, la pelea rápida, el entrenamiento y el torneo del tutorial, las felicitaciones
## y el guardado de cada sección. Cada prueba empieza en una sección, continuando una partida guardada
## en ella, como al volver al juego. Las peleas no se juegan: su final se simula.


func _save_dir() -> String:
	return "user://test_saves_tutorial"


#region Ayudas

## Guarda una partida con el tutorial en la sección [param section] (reloj elegido desde la sección 1
## y Splixson desde la 2) y la continúa desde el menú. Devuelve la partida cargada.
func _continue_at_section(section: int, gold: int = -1) -> PlayerProfile:
	var saved := GameState.new_game(true)
	if section >= 1:
		saved.watch_id = &"Watch3"
	if section >= 2:
		Progression.add_alien(saved, AlienRegistry.get_alien(&"Splixson"))
	if gold >= 0:
		saved.gold = gold
	saved.tutorial_section = section
	GameState.save_game()
	_continue_game()
	return GameState.profile


## Texto del paso que se ve, por el nombre de su campo.
func _step_text(text_name: String) -> String:
	var step_view := _flow.tutorial.get_step_view()
	var text := step_view.find_child(text_name, true, false) as FlashText if step_view != null else null
	assert_not_null(text, text_name)
	return text.text if text != null else ""


## Los botones del mapa que responden.
func _enabled_map_buttons() -> PackedStringArray:
	var result: PackedStringArray = []
	for button_name: String in MapScreen.AREA_BUTTONS:
		if _flow.factory.map.get_button(button_name).is_enabled():
			result.append(button_name)
	return result


func _key_action(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event

#endregion


#region Reloj y primer alien

func test_ben_welcomes_you_and_asks_for_a_watch() -> void:
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	_press(factory.main_menu, "play_btn")
	var map := factory.map
	var tutorial := _flow.tutorial
	_advance_until_step(TutorialManager.STEP_INTRODUCTION)
	var steps := tutorial.get_view().get_timeline_children()
	assert_eq(steps.size(), 14, "un hijo por paso")
	assert_eq(tutorial.get_step_view(), steps[TutorialManager.STEP_INTRODUCTION])
	assert_eq(_step_text("TutorialStepIntroText"), tr(&"TutorialStepIntroText"))
	assert_true(tutorial.is_blocking(), "Ben tapa el mapa")
	assert_true(tutorial.get_view().get_node("TutorialBlocker").visible, "también al ratón")
	assert_true(map.is_focus_blocked(), "y al teclado")
	_accept_tutorial_step()
	_advance_until_step(TutorialManager.STEP_WATCH_SELECTION_INTRO)
	assert_eq(_step_text("TutorialStepWatchText"), tr(&"TutorialStepWatchText"))
	assert_false(steps[TutorialManager.STEP_INTRODUCTION].visible, "el paso anterior se oculta")
	_accept_tutorial_step()
	var watches := factory.watch_selection
	_advance_until(func() -> bool: return watches.view.visible and watches.is_completely_faded_in(), "selección de reloj")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_WATCH_SELECTION)
	assert_false(tutorial.is_blocking(), "el paso del reloj no tiene vista")
	assert_false(map.view.get_child_by_name(&"watch").visible, "el reloj del mapa todavía no se ve")
	assert_false(watches.view.get_child_by_name(&"close_btn").visible, "en el tutorial no se cierra sin elegir")
	for area: FlashButton in watches._slot_areas:
		if watches._slot_watches[watches._slot_areas[area]] == &"Watch3":
			area.pressed.emit()
	_press(watches, "accept_btn")
	var profile := GameState.profile
	assert_eq(profile.watch_id, &"Watch3")
	assert_eq(tutorial.get_section(), 1, "empieza la sección del primer alien")
	assert_eq(_saved_profile().tutorial_section, 1, "y se guarda")
	_advance_until_step(TutorialManager.STEP_ALIEN_SELECTION_INTRO)
	assert_true(map.view.get_child_by_name(&"watch").visible, "con el reloj elegido, el mapa lo muestra")
	assert_true(map.get_clip("player_lvl_info").visible, "y el nivel")


func test_the_first_alien_is_chosen_and_confirmed() -> void:
	var profile := _continue_at_section(1)
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	_advance_until_step(TutorialManager.STEP_ALIEN_SELECTION_INTRO)
	assert_eq(_step_text("TutorialStepAlienText"), tr(&"TutorialStepAlienText"))
	_accept_tutorial_step()
	var selection := factory.first_alien_selection
	_advance_until(func() -> bool: return selection.view.visible and selection.is_completely_faded_in(), "elección del primer alien")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_ALIEN_SELECTION)
	assert_eq(selection.get_slot_aliens(), [&"Insectoid", &"Nosedeenian", &"Splixson"] as Array[StringName], "firstAliensForSelection")
	var formulas := AlienRegistry.formulas
	for slot: int in 3:
		var alien := AlienRegistry.get_alien(selection.get_slot_aliens()[slot])
		var option := selection.view.get_clip(StringName("alien%d" % (slot + 1)))
		assert_eq((option.get_node_by_names("alienName/alienName") as FlashText).text, tr(alien.name_key).to_upper())
		var picture := option.get_clip(&"alienPicture")
		assert_eq(FlashArt.get_piece_path(picture), alien.get_art(ArtRoles.FIRST_ALIEN_PICTURE), "retrato de %s" % alien.id)
		assert_eq(FlashOmnitrixLogo.find_watch(FlashArt.get_piece(picture)), &"Watch3", "con tu reloj")
		var stats := formulas.alien_stats(alien, 1, false)
		var strength := option.get_node_by_names("alienStats/str_value") as FlashClip
		assert_eq(strength.get_text(&"current").text, str(stats.strength), "fuerza a nivel 1")
		assert_eq(strength.get_text(&"max").text, str(stats.strength + stats.max_trained_strength))
	assert_eq(selection.get_default_focus(), (selection.view.get_node_by_names("alien1/select_btn") as FlashRolloutButton).hit_area, "el teclado empieza en el primero")
	(selection.view.get_node_by_names("alien3/select_btn") as FlashRolloutButton).hit_area.pressed.emit()
	var confirmation := factory.first_alien_confirmation
	_advance_until(func() -> bool: return confirmation.view.visible and confirmation.is_completely_faded_in(), "confirmación")
	assert_false(selection.view.visible, "la elección se cierra")
	assert_eq((confirmation.view.get_node_by_names("alien/alienName/alienName") as FlashText).text, tr(&"SplixsonName").to_upper())
	assert_eq(confirmation.get_text(FirstAlienConfirmationScreen.TITLE).label.get_line_count(), 1, "«TU SELECCION ES» en una línea, como en el original")
	assert_eq(FlashArt.get_piece_path(confirmation.view.get_node_by_names("alien/alienPicture")), AlienRegistry.get_alien(&"Splixson").get_art(ArtRoles.FIRST_ALIEN_CONFIRMATION_PICTURE))
	assert_false(profile.has_alien(&"Splixson"), "todavía no es tuyo")
	_press(confirmation, "alien/select_btn")
	assert_true(profile.has_alien(&"Splixson"), "confirmado")
	var saved := _saved_profile()
	assert_true(saved.has_alien(&"Splixson"), "se guarda")
	assert_eq(saved.tutorial_section, 2)
	_advance_until_step(TutorialManager.STEP_FIGHT_INTRO)
	assert_false(confirmation.view.visible)
	assert_eq(_enabled_map_buttons(), PackedStringArray(["quick_fight_btn"]), "solo la pelea rápida")

#endregion


#region Pelea rápida

func test_the_tutorial_quick_battle_must_be_won() -> void:
	_continue_at_section(2)
	var map := _flow.factory.map
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	_advance_until_step(TutorialManager.STEP_FIGHT_INTRO)
	assert_eq(_step_text("TutorialStepFightText"), tr(&"TutorialStepFightText"))
	_accept_tutorial_step()
	assert_false(tutorial.is_blocking(), "tras aceptar, el mapa responde")
	_advance(30)
	assert_true(tutorial.get_step_view().visible, "la flecha se queda señalando la pelea rápida")
	assert_true(map._medals_area.disabled and map._watch_area.disabled, "las cartas y el reloj, tapados")
	_press(map, "quick_fight_btn")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_FIGHT)
	assert_false(tutorial.get_view().get_timeline_children()[TutorialManager.STEP_FIGHT_INTRO].visible, "la flecha se va")
	var team := factory.team_selection
	_advance_until(func() -> bool: return team.view.visible and team.is_completely_faded_in(), "selección de equipo")
	assert_false(team.view.get_child_by_name(&"close_btn").visible, "sin cerrar")
	assert_eq(team.get_team(), [&"Splixson"] as Array[StringName], "tu único alien")
	_press(team, "play_btn")
	var vs := factory.level_loading_transition
	_advance_until(func() -> bool: return vs.is_completely_faded_in(), "pantalla VS")
	assert_false(vs.view.get_child_by_name(&"back_btn").visible, "sin volver")
	await _continue_from_vs()
	assert_false(_flow.hud_manager.view.get_child_by_name(&"exit_btn").visible, "sin salir de la pelea")
	_finish_battle(false)
	var lost := factory.game_lost
	_advance_until(func() -> bool: return lost.is_completely_faded_in(), "derrota")
	assert_false(lost.get_button("q_map_btn").is_enabled(), "en el tutorial no se vuelve al mapa")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_FIGHT, "perder no termina el paso")
	_press(lost, "q_retry_btn")
	_advance_until(func() -> bool: return _flow.battle_screen != null and not _flow.is_paused(), "otra vez la pelea")
	_finish_battle(true)
	assert_eq(tutorial.get_step(), TutorialManager.STEP_TRAINING_INTRO)
	assert_eq(_saved_profile().tutorial_section, 3, "ganada: empieza la sección del entrenamiento y se guarda")
	_continue_after_win()
	_advance_until(_back_on_map, "vuelta al mapa")
	assert_eq(_collect_map_rewards(), PackedStringArray(["xp", "gold"]))
	_advance_until_step(TutorialManager.STEP_TRAINING_INTRO)
	assert_eq(_step_text("TutorialStepTrainingText"), tr(&"TutorialStepTrainingText"))
	assert_eq(_enabled_map_buttons(), PackedStringArray(["aliens_btn"]), "solo el entrenamiento")

#endregion


#region Entrenamiento

func test_the_tutorial_training_closes_by_itself() -> void:
	var profile := _continue_at_section(3, 100)
	var map := _flow.factory.map
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	_advance_until_step(TutorialManager.STEP_TRAINING_INTRO)
	_accept_tutorial_step()
	_advance(30)
	_press(map, "aliens_btn")
	var training := factory.alien_training
	_advance_until(func() -> bool: return training.view.visible and training.is_completely_faded_in(), "entrenamiento")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_TRAINING)
	var arrows := tutorial.get_view().get_timeline_children()[TutorialManager.STEP_TRAINING]
	assert_eq(tutorial.get_step_view(), arrows)
	assert_true(arrows.visible, "las flechas señalan los botones de entrenar")
	assert_false(tutorial.is_blocking(), "y dejan usarlos")
	assert_false(training.view.get_child_by_name(&"close_btn").visible)
	assert_false(training.view.get_child_by_name(&"play_btn").visible)
	_press(training, "train_str_btn")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_TRAINING_EMPTY)
	assert_false(arrows.visible, "las flechas se van")
	var confirmation := factory.buy_confirmation
	_advance_until(func() -> bool: return confirmation.view.visible and confirmation.is_completely_faded_in(), "confirmación")
	assert_false(confirmation.view.get_child_by_name(&"close_btn").visible, "sin cerrar")
	_press(confirmation, "optionsContainer/ok_btn")
	# La confirmación entrena al cerrarse; la barra sube (medio segundo) y la pantalla se cierra sola
	# 45 fotogramas después.
	await wait_until(func() -> bool:
		_advance(1)
		return tutorial.must_show(TutorialManager.STEP_TOURNAMENT_INTRO) and not training.view.visible, 10.0, "el entrenamiento se cierra solo")
	assert_eq(profile.get_alien(&"Splixson").trained_strength, 1, "un punto de fuerza")
	var saved := _saved_profile()
	assert_eq(saved.tutorial_section, 4, "empieza la sección del torneo y se guarda")
	assert_eq(saved.get_alien(&"Splixson").trained_strength, 1)
	_advance_until_step(TutorialManager.STEP_TOURNAMENT_INTRO)
	assert_eq(_step_text("TutorialStepTournamentText"), tr(&"TutorialStepTournamentText"))
	assert_eq(_enabled_map_buttons(), PackedStringArray(["tournament_btn"]), "solo los torneos")

#endregion


#region Torneo y felicitaciones

func test_the_tutorial_tournament_ends_with_the_congratulations() -> void:
	var profile := _continue_at_section(4)
	var map := _flow.factory.map
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	watch_signals(_flow.badge_notice)
	_advance_until_step(TutorialManager.STEP_TOURNAMENT_INTRO)
	_accept_tutorial_step()
	_advance(30)
	_press(map, "tournament_btn")
	assert_eq(tutorial.get_step(), TutorialManager.STEP_TOURNAMENT)
	assert_eq(_enabled_map_buttons().size(), 4, "al entrar, el mapa vuelve a tener todos sus botones")
	var selection := factory.tournament_selection
	_advance_until(func() -> bool: return selection.view.visible and selection.is_completely_faded_in(), "selección de torneo")
	assert_eq(selection.get_tournament().id, &"Tournament1")
	assert_false(selection.view.get_child_by_name(&"close_btn").visible)
	assert_false(selection.view.get_child_by_name(&"scrollLeft").visible, "solo el primer torneo")
	assert_false(selection.view.get_child_by_name(&"scrollRight").visible)
	var fixture := _enter_tournament(selection, [] as Array[StringName])
	assert_false(fixture.get_current_fixture().get_child_by_name(&"map_btn").visible, "en el tutorial no se abandona")
	for fight: int in range(1, 3):
		_press_fixture_play(fixture)
		await _continue_from_vs()
		_finish_battle(true)
		if fight == 1:
			assert_eq(tutorial.get_step(), TutorialManager.STEP_TOURNAMENT, "la primera pelea no termina el paso")
		_continue_after_win()
		_advance_until(func() -> bool: return fixture.view.visible and fixture.is_completely_faded_in() and not factory.simple_transition.view.visible, "cuadro tras la pelea %d" % fight)
	assert_eq(tutorial.get_step(), TutorialManager.STEP_CONGRATULATIONS, "ganada la final")
	assert_eq(_saved_profile().tutorial_section, 5)
	assert_true(Badges.has_badge(profile, Badges.WIN_FIRST_TOURNAMENT), "«Primer paso»")
	assert_signal_emitted_with_parameters(_flow.badge_notice, "notice_shown", [Badges.WIN_FIRST_TOURNAMENT])
	_press_fixture_play(fixture)
	_advance_until(_back_on_map, "vuelta al mapa")
	assert_eq(_collect_map_rewards(), PackedStringArray(["xp", "gold", "medal", "alien"]), "los premios del torneo 1, antes de Ben")
	assert_true(profile.has_alien(&"Gourmand"))
	_advance_until_step(TutorialManager.STEP_CONGRATULATIONS)
	assert_eq(_step_text("TutorialStepCongratulationsText"), tr(&"TutorialStepCongratulationsText"))
	_accept_tutorial_step()
	_advance_until_step(TutorialManager.STEP_CONGRATULATIONS2)
	assert_eq(_step_text("TutorialStepCongratulations2Text"), tr(&"TutorialStepCongratulations2Text"))
	watch_signals(tutorial)
	_accept_tutorial_step()
	_advance_until(func() -> bool: return not tutorial.is_active(), "fin del tutorial")
	assert_signal_emitted(tutorial, "finished")
	assert_null(tutorial.get_view(), "Ben se va")
	assert_true(profile.tutorial_finished)
	var saved := _saved_profile()
	assert_true(saved.tutorial_finished, "se guarda terminado")
	assert_eq(saved.tutorial_section, 6)
	_advance(5)
	assert_eq(_enabled_map_buttons().size(), 4, "todo el mapa")
	assert_false(map._medals_area.disabled, "las cartas responden")
	assert_false(map._watch_area.disabled, "y el reloj")
	assert_true(map.get_button("shop_btn").hit_area.pressed.get_connections().size() > 0, "la tienda abre")


func test_losing_the_tutorial_tournament_also_completes_it() -> void:
	_continue_at_section(4)
	var map := _flow.factory.map
	var factory := _flow.factory
	var tutorial := _flow.tutorial
	_advance_until_step(TutorialManager.STEP_TOURNAMENT_INTRO)
	_accept_tutorial_step()
	_advance(30)
	_press(map, "tournament_btn")
	var selection := factory.tournament_selection
	_advance_until(func() -> bool: return selection.view.visible and selection.is_completely_faded_in(), "selección de torneo")
	var fixture := _enter_tournament(selection, [] as Array[StringName])
	_press_fixture_play(fixture)
	await _continue_from_vs()
	_finish_battle(false)
	assert_eq(tutorial.get_step(), TutorialManager.STEP_CONGRATULATIONS, "perder el torneo también termina el paso")
	assert_eq(_saved_profile().tutorial_section, 5)
	var lost := factory.game_lost
	_advance_until(func() -> bool: return lost.is_completely_faded_in(), "derrota")
	_press(lost, "t_map_btn")
	_advance_until(_back_on_map, "vuelta al mapa")
	_advance_until_step(TutorialManager.STEP_CONGRATULATIONS)
	assert_true(tutorial.get_step_view().visible, "Ben felicita igual")

#endregion


#region Teclado, voces y continuar

func test_while_ben_waits_the_keyboard_only_reaches_his_button() -> void:
	var factory := _flow.factory
	factory.main_menu.show_faded_in()
	_press(factory.main_menu, "play_btn")
	var tutorial := _flow.tutorial
	_advance_until(func() -> bool: return tutorial.get_default_focus() != null, "botón de Ben")
	factory._input(_key_action(&"ui_down"))
	var focused := factory.get_viewport().gui_get_focus_owner()
	assert_eq(focused, tutorial.get_default_focus(), "la primera tecla enfoca el botón de Ben")
	assert_true(tutorial.contains(focused))
	# La bienvenida pasa sin salir al texto del reloj, que vuelve a esperar a que lo aceptes.
	_accept_tutorial_step()
	assert_eq(tutorial.get_step(), TutorialManager.STEP_WATCH_SELECTION_INTRO)
	assert_true(tutorial.is_blocking())
	_accept_tutorial_step()
	assert_false(tutorial.is_blocking(), "tras aceptar, Ben sale")
	assert_false(tutorial.get_view().get_node("TutorialBlocker").visible, "y el ratón vuelve a llegar")
	assert_false(factory.map.is_focus_blocked(), "y el teclado")


func test_each_intro_has_its_ben_voice() -> void:
	var config := AlienRegistry.config
	for event_name: StringName in TutorialStep.VOICE_EVENTS:
		var sound_id: StringName = config.tutorial_voices.get(event_name, &"")
		assert_false(sound_id.is_empty(), "voz de %s" % event_name)
		assert_true(ResourceLoader.exists("res://assets/audio/sfx/%s.mp3" % sound_id), "%s existe" % sound_id)
	for event_name: StringName in TutorialStep.SOUND_EVENTS:
		assert_true(ResourceLoader.exists("res://assets/audio/sfx/%s.mp3" % TutorialStep.SOUND_EVENTS[event_name]), String(event_name))


func test_continuing_resumes_the_saved_section() -> void:
	_continue_at_section(3)
	var tutorial := _flow.tutorial
	assert_true(tutorial.is_active())
	assert_eq(tutorial.get_section(), 3)
	_advance_until_step(TutorialManager.STEP_TRAINING_INTRO)
	assert_true(tutorial.get_step_view().visible)


func test_a_finished_tutorial_does_not_come_back() -> void:
	var saved := GameState.new_game(true)
	Progression.add_alien(saved, AlienRegistry.get_alien(&"Splixson"))
	saved.tutorial_finished = true
	saved.tutorial_section = 6
	GameState.save_game()
	var map := _continue_game()
	assert_false(_flow.tutorial.is_active())
	assert_null(_flow.tutorial.get_view())
	_advance(5)
	assert_eq(_enabled_map_buttons().size(), 4)
	assert_true(map.get_button("quick_fight_btn").hit_area.pressed.get_connections().size() > 0)

#endregion
