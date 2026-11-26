class_name TutorialProgress
extends RefCounted
## Avance del tutorial: las secciones y los pasos de tutorial.TutorialManager del original (hito 6,
## parte 4; DISEÑO §3.1).
##
## Es la parte del original que decide en qué paso está el tutorial; lo que se ve (Ben, sus textos y
## las flechas) y qué pantalla abre cada paso lo hace [TutorialManager]. El avance se guarda en el
## perfil: la sección en curso ([member PlayerProfile.tutorial_section]) y si ya terminó
## ([member PlayerProfile.tutorial_finished]). Al continuar una partida, el tutorial vuelve al primer
## paso de su sección, como en el original.
##
## Las secciones están en el código, como en el original: cada paso abre una pantalla o activa un
## botón concretos.

## Pasos del tutorial (constantes de TutorialManager). Cada uno es también la posición de su vista
## en la escena del tutorial (getChildAt).
const STEP_INTRODUCTION: int = 0
const STEP_WATCH_SELECTION_INTRO: int = 1
const STEP_WATCH_SELECTION: int = 2
const STEP_ALIEN_SELECTION_INTRO: int = 3
const STEP_ALIEN_SELECTION: int = 4
const STEP_FIGHT_INTRO: int = 5
const STEP_FIGHT: int = 6
const STEP_TRAINING_INTRO: int = 7
const STEP_TRAINING: int = 8
const STEP_TRAINING_EMPTY: int = 9
const STEP_TOURNAMENT_INTRO: int = 10
const STEP_TOURNAMENT: int = 11
const STEP_CONGRATULATIONS: int = 12
const STEP_CONGRATULATIONS2: int = 13
## Paso que el original pone cuando el tutorial está apagado: ninguno de los de arriba.
const STEP_NONE: int = 999999999992

## Las 6 secciones y sus pasos (CreateSections): reloj, primer alien, pelea rápida, entrenamiento,
## torneo y felicitaciones. (Una constante Array[PackedInt32Array] hecha con listas no sirve en
## Godot 4.7.2: sus elementos salen con basura.)
const SECTIONS: Array[Array] = [
	[STEP_INTRODUCTION, STEP_WATCH_SELECTION_INTRO, STEP_WATCH_SELECTION],
	[STEP_ALIEN_SELECTION_INTRO, STEP_ALIEN_SELECTION],
	[STEP_FIGHT_INTRO, STEP_FIGHT],
	[STEP_TRAINING_INTRO, STEP_TRAINING, STEP_TRAINING_EMPTY],
	[STEP_TOURNAMENT_INTRO, STEP_TOURNAMENT],
	[STEP_CONGRATULATIONS, STEP_CONGRATULATIONS2],
]

## Qué cambió al dar un paso por hecho.
enum Advance {
	NONE, ## No era el paso actual (o el tutorial no está activo): nada cambia.
	STEP, ## Pasa al paso siguiente de la misma sección.
	SECTION, ## Empieza la sección siguiente: hay que guardar la partida.
	FINISHED, ## Terminó la última sección: hay que guardar la partida.
}

var _profile: PlayerProfile = null
var _active: bool = false
var _step_number: int = STEP_NONE
var _section_index: int = 0


## Avance del tutorial de [param profile] (Initialize). Con [param enabled] a false (tutorial_active
## apagado en los datos) nunca está activo. Una sección guardada que no existe se trata como un
## tutorial terminado.
static func create(profile: PlayerProfile, enabled: bool) -> TutorialProgress:
	var progress := TutorialProgress.new()
	progress._profile = profile
	if not enabled or profile == null or profile.tutorial_finished:
		return progress
	if profile.tutorial_section < 0 or profile.tutorial_section >= SECTIONS.size():
		GameLog.warning("TutorialProgress: la sección guardada %d no existe; el tutorial queda terminado." % profile.tutorial_section)
		return progress
	progress._active = true
	progress._section_index = profile.tutorial_section
	progress._step_number = first_step(progress._section_index)
	return progress


func is_active() -> bool:
	return _active


## Paso en el que está (GetStep); [constant STEP_NONE] si el tutorial no está activo.
func get_step() -> int:
	return _step_number


## Sección en la que está (GetSection).
func get_section() -> int:
	return _section_index


## true si el tutorial está en ese paso (MustShow).
func must_show(step: int) -> bool:
	return _active and _step_number == step


## Da por hecho [param step] si es el paso actual (StepComplete): pasa al siguiente y, al acabar una
## sección, la apunta en el perfil; al acabar la última, marca el tutorial como terminado.
func step_complete(step: int) -> Advance:
	if not _active or _step_number != step:
		return Advance.NONE
	_step_number += 1
	if last_step(_section_index) >= _step_number:
		return Advance.STEP
	_section_index += 1
	if _section_index == SECTIONS.size():
		_active = false
		if _profile != null:
			_profile.tutorial_finished = true
			_profile.tutorial_section = _section_index
		return Advance.FINISHED
	if _profile != null:
		_profile.tutorial_section = _section_index
	return Advance.SECTION


## Primer paso de la sección [param section].
static func first_step(section: int) -> int:
	var steps: Array = SECTIONS[section]
	return int(steps[0])


## Último paso de la sección [param section].
static func last_step(section: int) -> int:
	var steps: Array = SECTIONS[section]
	return int(steps[steps.size() - 1])
