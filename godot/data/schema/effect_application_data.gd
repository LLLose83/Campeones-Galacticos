@tool
class_name EffectApplicationData
extends Resource
## Un efecto que aplica una habilidad o un objeto, con sus parámetros (effects en config.json).

## Tipo de efecto.
@export var effect: EffectData
## Potencia. Desde una habilidad suele ser un porcentaje; desde un objeto, casi siempre un valor
## fijo (DISEÑO §7). El original la trunca a entero.
@export var power: int = 0
## Probabilidad de aplicarse, en %. Solo cuenta en las habilidades: los objetos aplican siempre.
@export_range(0, 100) var chance: int = 100
## Turnos mínimos (minturns). Solo cuentan en las habilidades: los de un objeto duran
## base_turns + 1.
@export_range(0, 99) var min_turns: int = 0
## Turnos máximos (maxturns).
@export_range(0, 99) var max_turns: int = 0
