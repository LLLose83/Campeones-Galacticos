@tool
class_name RivalStatReductionData
extends Resource
## Multiplicador de los stats de los rivales según su nivel (ai_alien_stats_reduction;
## DISEÑO §5.2).

## Primer nivel del tramo (rangeMinLevel).
@export var min_level: int = 0
## Último nivel del tramo (rangeMaxLevel).
@export var max_level: int = 0
## Multiplicador de la fuerza.
@export var strength: float = 0.0
## Multiplicador de la defensa.
@export var defense: float = 0.0
## Multiplicador de la agilidad.
@export var agility: float = 0.0


## true si el nivel está dentro del tramo.
func covers_level(level: int) -> bool:
	return level >= min_level and level <= max_level
