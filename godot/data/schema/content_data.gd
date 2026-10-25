@tool
class_name ContentData
extends Resource
## Base del contenido que AlienRegistry registra por id: aliens, efectos, objetos, torneos,
## escenarios e insignias (D-033).
##
## Los Resources de res://data/ son de solo lectura durante el juego: el estado de una partida o
## de una pelea vive en otros objetos y guarda solo el id.

## Identificador único dentro de su tipo. Es el id del original (por ejemplo "Insectoid") y es lo
## que se guarda en las partidas y se enviará por red.
@export var id: StringName
## Posición en las listas del juego (el orden del original). Con empate se ordena por id.
@export var sort_order: int = 0
