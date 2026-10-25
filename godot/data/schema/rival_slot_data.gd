@tool
class_name RivalSlotData
extends Resource
## Un rival de una pelea de torneo (fightsInfos.aliens; DISEÑO §10).

## Alien fijo. Vacío significa aleatorio ("Random" en el original), sorteado con las reglas de
## DISEÑO §5.6.
@export var alien: AlienData
## Nivel del rival (alienLevel).
@export_range(1, 99) var level: int = 1
## Fuerza entrenada como fracción del máximo entrenable de su nivel (trainedstr).
@export_range(0.0, 2.0, 0.01) var trained_strength: float = 0.0
## Defensa entrenada como fracción del máximo (traineddef).
@export_range(0.0, 2.0, 0.01) var trained_defense: float = 0.0
## Agilidad entrenada como fracción del máximo (trainedag).
@export_range(0.0, 2.0, 0.01) var trained_agility: float = 0.0


## true si el alien se sortea.
func is_random() -> bool:
	return alien == null
