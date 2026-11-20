class_name TutorialManager
extends RefCounted
## Tutorial del juego: tutorial.TutorialManager del original (DISEÑO §3.1).
##
## Hito 6, partes 1 a 3: el tutorial todavía no está portado (llega en la parte 4, con Ben y sus
## voces). Hasta entonces esta clase se comporta como la del original con el tutorial apagado
## (tutorial_active = false en config.xml): nunca está activo, así que una partida nueva empieza
## con el primer alien por defecto y con todo el mapa disponible. Las pantallas ya le preguntan
## en los mismos sitios que el original, de modo que la parte 4 solo cambia esta clase.

## Pasos del tutorial (constantes de TutorialManager).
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

var _active: bool = false
var _step_number: int = STEP_NONE
var _section_index: int = 0


## true si una partida nueva empezaría con el tutorial. Mientras no esté portado, nunca.
func is_available() -> bool:
	return false


## Prepara el tutorial para la partida en curso (Initialize).
func initialize() -> void:
	_active = false
	_step_number = STEP_NONE
	_section_index = 0


func is_active() -> bool:
	return _active


func get_step() -> int:
	return _step_number


func get_section() -> int:
	return _section_index


## true si el tutorial está en ese paso (MustShow).
func must_show(step: int) -> bool:
	return _active and _step_number == step


## Muestra el paso en el que está el tutorial (ShowCurrentStep).
func show_current_step() -> void:
	pass


## Da por hecho un paso si es el actual (StepComplete).
func step_complete(_step: int) -> void:
	pass


## Oculta lo que el tutorial tenga en pantalla (HideAll).
func hide_all() -> void:
	pass
