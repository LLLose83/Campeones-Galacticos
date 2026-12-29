extends FlowTestCase
## Peleas (hito 6, parte 3; D-051, D-052, D-023 y D-053): selección de equipo, pantalla VS con su
## carga, pausa y salida, victoria con sus premios, derrota con reintentar, selección de torneo con
## requisitos y cuota, cuadro, peleas seguidas y campeón, con el guardado automático. Usa las
## pantallas convertidas, el reloj de Flash en modo manual y una carpeta de partidas propia. Salvo
## en la última prueba, la pelea no se juega: su final se simula con el resultado que daría.


func _save_dir() -> String:
	return "user://test_saves_fights"


#region Selección de equipo

func test_team_selection_builds_the_team_slot_by_slot() -> void:
	_start()
	var team := _open_quick_battle()
	assert_eq(team.game_type, BattleGame.Type.QUICK_BATTLE)
	assert_true(team.get_team().is_empty(), "con varios aliens, el equipo empieza vacío")
	assert_false(team.get_button("play_btn").is_enabled(), "sin aliens no se puede participar")
	assert_true(team.get_clip("alienSelectedInfo").visible, "ficha del primer alien")
	_choose(team, [&"Pyronite", &"Tetramand"])
	assert_eq(team.get_team(), [&"Pyronite", &"Tetramand"] as Array[StringName])
	assert_eq(team.get_selection_target(), 3)
	assert_true(team.get_button("play_btn").is_enabled())
	_choose(team, [&"Pyronite"])
	assert_eq(team.get_team().size(), 2, "un alien no entra dos veces")
	# La cruz del primer hueco lo quita y el segundo se adelanta.
	var cross := TeamSelectionScreen._area_of(team._cross_areas, 1)
	cross.pressed.emit()
	assert_eq(team.get_team(), [&"Tetramand"] as Array[StringName])
	assert_eq(team.get_selection_target(), 2)
	assert_eq(team._team_slot(1).get_current_label(), TeamSelectionScreen.LABEL_SELECTED)
	assert_eq(team._team_slot(2).get_current_label(), TeamSelectionScreen.LABEL_NOT_SELECTED)
	# Un hueco con alien se marca para cambiarlo.
	TeamSelectionScreen._area_of(team._slot_areas, 1).pressed.emit()
	_choose(team, [&"Insectoid"])
	assert_eq(team.get_team(), [&"Insectoid"] as Array[StringName], "el alien marcado se cambia")


func test_tournament_team_respects_its_limits_and_required_alien() -> void:
	var profile := _start(500, 6)
	Progression.add_alien(profile, AlienRegistry.get_alien(&"Aracnochimpance"))
	var selection := _open_tournament(3)
	assert_eq(selection.get_tournament().id, &"Tournament3")
	var team := _flow.factory.team_selection
	_press(selection, "playContainer/accept_btn")
	_advance_until(func() -> bool: return team.view.visible and team.is_completely_faded_in(), "equipo del torneo")
	assert_eq(team.game_type, BattleGame.Type.TOURNAMENT)
	assert_eq(team.get_team(), [&"Aracnochimpance"] as Array[StringName], "el alien que pide va fijo el primero")
	assert_false(team._team_slot(1).get_clip(&"cross_mc").visible, "y no se puede quitar")
	assert_true(team.get_button("play_btn").is_enabled())
	_choose(team, [&"Pyronite", &"Tetramand", &"Insectoid"])
	assert_eq(team.get_team().size(), 3, "máximo 3 en el torneo 3")
	assert_almost_eq(team._team_slot(4).flash_get_alpha(), TeamSelectionScreen.UNUSED_SLOT_ALPHA, 0.01, "el cuarto hueco, apagado")
	assert_true(TeamSelectionScreen._area_of(team._slot_areas, 4).disabled, "y no responde")

#endregion


#region Pelea rápida

func test_quick_battle_goes_through_the_vs_screen_to_the_fight() -> void:
	_start()
	var team := _open_quick_battle()
	_choose(team, [&"Pyronite"])
	_press(team, "play_btn")
	var game := _flow.battle_game
	assert_not_null(game)
	assert_eq(game.team, [&"Pyronite"] as Array[StringName])
	assert_eq(game.current_setup.player_2.team.size(), 1, "un rival por alien")
	var vs := _flow.factory.level_loading_transition
	_advance_until(func() -> bool: return vs.is_completely_faded_in(), "pantalla VS")
	assert_false(_flow.factory.map.view.visible, "con la pantalla VS tapando, el mapa se oculta")
	assert_eq(vs.get_text(LevelLoadingTransitionScreen.TOURNAMENT_INFO + "/tournamentName").text, tr(&"versusQuickFight"))
	assert_false(vs.get_text(LevelLoadingTransitionScreen.TOURNAMENT_INFO + "/fightNumber").visible)
	assert_eq(vs.get_text(LevelLoadingTransitionScreen.INFO + "/p1AlienInfo/alienName/alienName_txt").text, tr(&"PyroniteName").to_upper())
	assert_false(vs.get_clip(LevelLoadingTransitionScreen.INFO + "/p1Aliens").visible, "sin más aliens no hay caras pequeñas")
	await _continue_from_vs()
	assert_not_null(_flow.battle_screen)
	assert_eq(_flow.battle_screen.engine.state.get_side(1).aliens.size(), 1)
	assert_true(_flow.hud_manager.view.visible, "el HUD de la pelea aparece")
	assert_false(vs.view.visible, "la pantalla VS se destapó")


func test_winning_a_quick_battle_gives_its_rewards_and_saves() -> void:
	var profile := _start()
	await _start_quick_battle([&"Pyronite", &"Tetramand"] as Array[StringName])
	var formulas := AlienRegistry.formulas
	var expected := Rewards.for_battle(_flow.battle_game.current_setup.player_2.team, false, 100, 100, formulas)
	var xp_before := profile.get_alien(&"Pyronite").xp
	_finish_battle(true)
	assert_true(_flow.is_paused(), "la pelea se pausa")
	assert_eq(_flow.battle_screen.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_eq(profile.pending_rewards.gold, expected.gold, "el oro queda pendiente para el mapa")
	assert_eq(profile.pending_rewards.xp, expected.player_xp)
	var share := formulas.alien_xp_share(expected.alien_xp, 2)
	assert_eq(profile.get_alien(&"Pyronite").xp, xp_before + share, "la XP de aliens se reparte")
	assert_eq(_flow.battle_game.last_gains.size(), 2)
	var saved := _saved_profile()
	assert_not_null(saved, "se guardó la partida")
	if saved != null:
		assert_eq(saved.pending_rewards.gold, expected.gold)
		assert_eq(saved.get_alien(&"Pyronite").xp, xp_before + share)
	_continue_after_win()
	_advance_until(_back_on_map, "vuelta al mapa")
	assert_null(_flow.battle_screen, "la pelea se quita")
	assert_false(_flow.factory.game_won.view.visible)


func test_losing_a_quick_battle_offers_a_retry_against_the_same_rivals() -> void:
	_start()
	await _start_quick_battle([&"Pyronite"] as Array[StringName])
	var first := _flow.battle_game.current_setup
	_finish_battle(false)
	var lost := _flow.factory.game_lost
	_advance_until(func() -> bool: return lost.is_completely_faded_in(), "derrota")
	assert_true(lost.view.get_child_by_name(&"q_retry_btn").visible)
	assert_true(lost.view.get_child_by_name(&"q_map_btn").visible)
	assert_false(lost.view.get_child_by_name(&"t_map_btn").visible)
	assert_eq(lost.get_text(GameLostScreen.DESCRIPTION).text, tr(&"gameLostDescriptionQuickBattle"))
	_press(lost, "q_retry_btn")
	_advance_until(func() -> bool: return _flow.battle_game.current_setup != first and not _flow.is_paused(), "otra vez la pelea")
	var retry := _flow.battle_game.current_setup
	assert_eq(retry.player_2.team, first.player_2.team, "los mismos rivales")
	assert_ne(retry.rng_seed, first.rng_seed, "con otra semilla")
	assert_false(lost.view.visible)
	assert_not_null(_flow.battle_screen)


func test_exit_pauses_the_fight_and_yes_abandons_it() -> void:
	_start()
	await _start_quick_battle([&"Pyronite"] as Array[StringName])
	var exit := _flow.factory.exit
	var exit_button := _flow.hud_manager.view.get_node_by_names(HudManager.EXIT_BUTTON) as FlashRolloutButton
	exit_button.hit_area.pressed.emit()
	assert_true(_flow.is_paused())
	assert_eq(_flow.battle_screen.process_mode, Node.PROCESS_MODE_DISABLED, "la pelea se queda quieta")
	assert_eq(_flow.hud_manager.view.get_current_label(), HudManager.LABEL_PAUSE, "cartel de pausa")
	_advance_until(func() -> bool: return exit.is_completely_faded_in(), "ventana de salir")
	_press(exit, ExitScreen.NO_BUTTON)
	assert_false(_flow.is_paused(), "«No»: la pelea sigue")
	assert_eq(_flow.battle_screen.process_mode, Node.PROCESS_MODE_INHERIT)
	assert_eq(_flow.hud_manager.view.get_current_label(), HudManager.LABEL_IDLE)
	_advance_until(func() -> bool: return not exit.view.visible, "se cierra la ventana")
	exit_button.hit_area.pressed.emit()
	_advance_until(func() -> bool: return exit.is_completely_faded_in(), "ventana de salir")
	_press(exit, ExitScreen.YES_BUTTON)
	_advance_until(_back_on_map, "vuelta al mapa")
	assert_null(_flow.battle_screen)
	assert_eq(GameState.profile.pending_rewards.gold, 0, "sin premios")
	assert_not_null(_saved_profile(), "se guardó la partida")


func test_back_on_the_vs_screen_returns_to_the_map() -> void:
	_start()
	var team := _open_quick_battle()
	_choose(team, [&"Pyronite"])
	_press(team, "play_btn")
	var vs := _flow.factory.level_loading_transition
	_advance_until(func() -> bool: return vs.is_completely_faded_in(), "pantalla VS")
	_press(vs, LevelLoadingTransitionScreen.BACK_BUTTON)
	assert_null(_flow.battle_game, "se cancela la pelea")
	_advance_until(func() -> bool: return _back_on_map() and not vs.view.visible, "vuelta al mapa")
	assert_null(_flow.battle_screen)


## «Participar» pulsado mientras la pantalla VS todavía está entrando: la carga terminó antes que la
## animación, como al darle rápido. La pelea empieza cuando la pantalla termina de entrar. Antes se
## quedaba trabada: el «stop» de su fotograma FadedIn paraba la salida y ningún botón respondía
## (D-059).
func test_continue_while_the_vs_screen_is_still_entering_starts_the_fight() -> void:
	_start()
	var team := _open_quick_battle()
	_choose(team, [&"Pyronite"])
	_press(team, "play_btn")
	var vs := _flow.factory.level_loading_transition
	# La carga termina sin que avance el reloj de Flash, así que la pantalla sigue entrando.
	await wait_until(func() -> bool:
		_flow._process(0.0)
		return vs.get_button("continue_btn").is_enabled(), MAX_LOAD_SECONDS, "carga de la pelea")
	assert_false(vs.is_completely_faded_in(), "la pantalla VS todavía está entrando")
	_press(vs, "continue_btn")
	_advance_until(func() -> bool: return _flow.battle_screen != null and not _flow.is_paused() and not vs.view.visible, "empieza la pelea")
	assert_true(_flow.hud_manager.view.visible, "el HUD de la pelea aparece")

#endregion


#region Torneos

func test_tournament_selection_checks_level_alien_and_gold() -> void:
	var profile := _start(10, 1)
	var selection := _open_tournament(1)
	assert_eq(selection.get_tournament().id, &"Tournament1", "el primero sin carta")
	assert_false(selection.view.get_child_by_name(&"scrollLeft").visible)
	assert_true(selection.get_button("playContainer/accept_btn").is_enabled())
	_press(selection, "scrollRight")
	assert_eq(selection.get_tournament().id, &"Tournament2")
	assert_false(selection.get_button("playContainer/accept_btn").is_enabled(), "nivel 3 pedido")
	profile.xp = AlienRegistry.formulas.player_level_xp(2)
	_press(selection, "scrollLeft")
	_press(selection, "scrollRight")
	assert_true(selection.get_button("playContainer/accept_btn").is_enabled(), "con el nivel, sí")
	_press(selection, "playContainer/accept_btn")
	var no_gold := _flow.factory.no_gold_warning
	_advance_until(func() -> bool: return no_gold.is_completely_faded_in(), "aviso de oro")
	assert_true(selection.view.visible, "la selección sigue abierta")
	_press(selection, "scrollRight")
	assert_eq(selection.get_tournament().id, &"Tournament3")
	assert_false(selection.get_button("playContainer/accept_btn").is_enabled(), "le falta Aracnochimpance")
	assert_eq(selection.get_clip(TournamentSelectionScreen.REQUIREMENTS).get_current_label(), &"Requirements2")


func test_tournament_from_the_fixture_to_the_champion() -> void:
	var profile := _start(100, 3)
	var tournament := AlienRegistry.get_tournament(&"Tournament2")
	var fixture := _enter_tournament(_open_tournament(2), [&"Pyronite"] as Array[StringName])
	var game := _flow.battle_game
	assert_true(game.is_tournament())
	assert_eq(game.run.tournament, tournament)
	assert_eq(fixture.get_current_fixture().name, &"fightsfixture2", "cuadro de 2 peleas")
	assert_false(_flow.factory.map.view.visible)
	assert_eq(profile.gold, 100, "la cuota no se cobra al entrar en el cuadro")
	for fight: int in range(1, 3):
		_press_fixture_play(fixture)
		var vs := _flow.factory.level_loading_transition
		_advance_until(func() -> bool: return vs.is_completely_faded_in(), "pantalla VS %d" % fight)
		assert_eq(vs.get_text(LevelLoadingTransitionScreen.TOURNAMENT_INFO + "/fightNumber").text, "%s %d" % [tr(&"versusFight"), fight])
		await _continue_from_vs()
		assert_eq(profile.gold, 100 - tournament.entry_fee, "D-023: la cuota se cobra una vez (pelea %d)" % fight)
		assert_eq(_flow.battle_screen.presenter.music_id, &"MusicTournamentFinal" if fight == 2 else &"MusicTournament")
		_finish_battle(true)
		_continue_after_win()
		_advance_until(func() -> bool: return fixture.view.visible and fixture.is_completely_faded_in() and not _flow.factory.simple_transition.view.visible, "cuadro tras la pelea %d" % fight)
	assert_true(game.is_tournament_won())
	assert_eq(fixture.get_current_fixture().get_current_label(), FixtureScreen.LABEL_WON)
	assert_false(fixture.get_current_fixture().get_child_by_name(&"map_btn").visible)
	assert_true(profile.pending_rewards.medals.has(tournament.card_id), "la carta queda pendiente")
	var saved := _saved_profile()
	assert_true(saved != null and saved.pending_rewards.medals.has(tournament.card_id), "y se guardó")
	var gold := profile.pending_rewards.gold
	fixture.show_faded_in()
	assert_eq(profile.pending_rewards.gold, gold, "los premios del torneo, una sola vez")
	_press_fixture_play(fixture)
	_advance_until(_back_on_map, "vuelta al mapa")


func test_fixture_shows_the_rounds_played() -> void:
	_start(100, 3)
	var fixture := _enter_tournament(_open_tournament(2), [&"Pyronite"] as Array[StringName])
	var faces := fixture.get_current_fixture().get_clip(&"facesContainer")
	var bracket := _flow.battle_game.bracket
	var first_round := bracket.get_round(0)
	for index: int in first_round.size():
		var option := faces.get_clip(StringName("fight1team%d" % (index + 1)))
		assert_eq(option.get_current_label(), FixtureScreen.LABEL_ON, "ronda actual, todos encendidos")
		assert_eq(option.get_child_by_name(&"selector").visible, first_round[index].type == TournamentBracket.TeamType.PLAYER, "solo tú marcado")
	assert_eq(faces.get_clip(&"fight2team1").get_current_label(), FixtureScreen.LABEL_EMPTY, "la ronda siguiente, vacía")
	assert_eq(faces.get_clip(&"champion").get_current_label(), FixtureScreen.LABEL_EMPTY)
	_press_fixture_play(fixture)
	await _continue_from_vs()
	_finish_battle(true)
	_continue_after_win()
	_advance_until(func() -> bool: return fixture.view.visible and fixture.is_completely_faded_in() and not _flow.factory.simple_transition.view.visible, "cuadro")
	for index: int in first_round.size():
		var option := faces.get_clip(StringName("fight1team%d" % (index + 1)))
		var alive := first_round[index].state == TournamentBracket.TeamState.ALIVE
		assert_eq(option.get_current_label(), FixtureScreen.LABEL_ON if alive else FixtureScreen.LABEL_OFF, "ronda jugada")
	assert_eq(faces.get_clip(&"fight2team1").get_current_label(), FixtureScreen.LABEL_ON)


func test_losing_a_tournament_fight_ends_it() -> void:
	_start(100, 1)
	var fixture := _enter_tournament(_open_tournament(1), [&"Pyronite"] as Array[StringName])
	_press_fixture_play(fixture)
	await _continue_from_vs()
	_finish_battle(false)
	var lost := _flow.factory.game_lost
	_advance_until(func() -> bool: return lost.is_completely_faded_in(), "derrota")
	assert_false(lost.view.get_child_by_name(&"q_retry_btn").visible, "en un torneo no se reintenta")
	assert_true(lost.view.get_child_by_name(&"t_map_btn").visible)
	assert_eq(lost.get_text(GameLostScreen.DESCRIPTION).text, tr(&"gameLostDescriptionTournament"))
	assert_eq(_flow.battle_game.run.state, TournamentRun.State.LOST)
	_press(lost, "t_map_btn")
	_advance_until(_back_on_map, "vuelta al mapa")
	assert_false(fixture.view.visible)

#endregion


#region Pelea de verdad

## Una pelea rápida entera, jugada por la IA en los dos bandos, abre la victoria o la derrota.
## Va a velocidad x20, pero las animaciones de Flash avanzan como mucho 4 fotogramas por fotograma
## del motor (FlashClock): con el equipo cargado, la pelea dura más tiempo de juego. Por eso las
## esperas se miden en tiempo real (GUT las mide en tiempo de juego, que va 20 veces más rápido).
func test_a_real_fight_ends_in_victory_or_defeat() -> void:
	FlashClock.reset(false)
	Engine.time_scale = 20.0
	var real_seconds := Engine.time_scale
	_flow.player_1_provider_factory = func() -> InputProvider: return AIInputProvider.new(null, SeededRng.with_seed(4))
	_start()
	var team := _flow.factory.team_selection
	_press(_flow.factory.map, "quick_fight_btn")
	await wait_until(func() -> bool: return team.view.visible and team.is_completely_faded_in(), 10.0 * real_seconds, "selección de equipo")
	_choose(team, [&"Pyronite"])
	_press(team, "play_btn")
	var vs := _flow.factory.level_loading_transition
	await wait_until(func() -> bool: return vs.get_button("continue_btn").is_enabled() and vs.is_completely_faded_in(), MAX_LOAD_SECONDS * real_seconds, "carga")
	_press(vs, "continue_btn")
	var won := _flow.factory.game_won
	var lost := _flow.factory.game_lost
	await wait_until(func() -> bool: return won.view.visible or lost.view.visible, 120.0 * real_seconds, "final de la pelea")
	assert_true(won.view.visible or lost.view.visible, "se abre la victoria o la derrota")
	assert_true(_flow.is_paused())
	assert_false(_flow.hud_manager.view.visible, "los botones del HUD se ocultan")

#endregion
