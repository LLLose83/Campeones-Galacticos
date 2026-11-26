extends GutTest
## Avance del tutorial (hito 6, parte 4; DISEÑO §3.1): secciones y pasos de TutorialManager del
## original, y lo que se apunta en el perfil.


func _profile() -> PlayerProfile:
	return PlayerProfile.new()


func _complete_section(progress: TutorialProgress, section: int) -> TutorialProgress.Advance:
	var advance := TutorialProgress.Advance.NONE
	var steps: Array = TutorialProgress.SECTIONS[section]
	for step: int in steps:
		advance = progress.step_complete(step)
	return advance


func test_new_tutorial_starts_at_the_introduction() -> void:
	var progress := TutorialProgress.create(_profile(), true)
	assert_true(progress.is_active())
	assert_eq(progress.get_section(), 0)
	assert_eq(progress.get_step(), TutorialProgress.STEP_INTRODUCTION)
	assert_true(progress.must_show(TutorialProgress.STEP_INTRODUCTION))
	assert_false(progress.must_show(TutorialProgress.STEP_WATCH_SELECTION))


func test_disabled_or_finished_tutorial_is_not_active() -> void:
	var disabled := TutorialProgress.create(_profile(), false)
	assert_false(disabled.is_active(), "apagado en los datos")
	assert_eq(disabled.get_step(), TutorialProgress.STEP_NONE)
	var profile := _profile()
	profile.tutorial_finished = true
	assert_false(TutorialProgress.create(profile, true).is_active(), "ya terminado")
	assert_false(TutorialProgress.create(null, true).is_active(), "sin partida")


func test_only_the_current_step_can_be_completed() -> void:
	var progress := TutorialProgress.create(_profile(), true)
	assert_eq(progress.step_complete(TutorialProgress.STEP_FIGHT), TutorialProgress.Advance.NONE, "otro paso no cuenta")
	assert_eq(progress.get_step(), TutorialProgress.STEP_INTRODUCTION)
	assert_eq(progress.step_complete(TutorialProgress.STEP_INTRODUCTION), TutorialProgress.Advance.STEP)
	assert_eq(progress.get_step(), TutorialProgress.STEP_WATCH_SELECTION_INTRO)
	assert_eq(progress.step_complete(TutorialProgress.STEP_INTRODUCTION), TutorialProgress.Advance.NONE, "dos veces el mismo, no")


func test_each_section_is_saved_in_the_profile() -> void:
	var profile := _profile()
	var progress := TutorialProgress.create(profile, true)
	var first_steps: Array[int] = [
		TutorialProgress.STEP_ALIEN_SELECTION_INTRO, TutorialProgress.STEP_FIGHT_INTRO,
		TutorialProgress.STEP_TRAINING_INTRO, TutorialProgress.STEP_TOURNAMENT_INTRO,
		TutorialProgress.STEP_CONGRATULATIONS,
	]
	for section: int in 5:
		assert_eq(_complete_section(progress, section), TutorialProgress.Advance.SECTION, "termina la sección %d" % section)
		assert_eq(profile.tutorial_section, section + 1, "se apunta la sección siguiente")
		assert_eq(progress.get_step(), first_steps[section], "primer paso de la sección %d" % (section + 1))
		assert_false(profile.tutorial_finished)
	assert_eq(_complete_section(progress, 5), TutorialProgress.Advance.FINISHED)
	assert_false(progress.is_active(), "terminado")
	assert_true(profile.tutorial_finished)
	assert_eq(profile.tutorial_section, TutorialProgress.SECTIONS.size(), "la sección queda en 6, como en el original")
	assert_eq(progress.step_complete(TutorialProgress.STEP_CONGRATULATIONS2), TutorialProgress.Advance.NONE)


func test_continuing_resumes_at_the_first_step_of_the_saved_section() -> void:
	var profile := _profile()
	profile.tutorial_section = 3
	var progress := TutorialProgress.create(profile, true)
	assert_true(progress.is_active())
	assert_eq(progress.get_step(), TutorialProgress.STEP_TRAINING_INTRO)


func test_a_saved_section_that_does_not_exist_ends_the_tutorial() -> void:
	var profile := _profile()
	profile.tutorial_section = 9
	GameLog.start_capture()
	var progress := TutorialProgress.create(profile, true)
	var messages := GameLog.stop_capture()
	assert_false(progress.is_active())
	assert_eq(messages.size(), 1, "avisa")


func test_sections_follow_the_original() -> void:
	assert_eq(TutorialProgress.SECTIONS.size(), 6)
	var steps: Array[int] = []
	for section: Array in TutorialProgress.SECTIONS:
		for step: int in section:
			steps.append(step)
	var expected: Array[int] = []
	for step: int in 14:
		expected.append(step)
	assert_eq(steps, expected, "los 14 pasos en orden")
	assert_eq(TutorialProgress.first_step(3), TutorialProgress.STEP_TRAINING_INTRO)
	assert_eq(TutorialProgress.last_step(3), TutorialProgress.STEP_TRAINING_EMPTY)
