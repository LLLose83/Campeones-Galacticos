@tool
class_name TournamentFightData
extends Resource
## Una pelea de un torneo (fightsInfos; DISEÑO §10).

## Escenario de la pelea (background).
@export var stage: StageData
## Equipo rival, en orden.
@export var rivals: Array[RivalSlotData] = []
## Objetos asignados a la IA (items). La IA del original nunca los usa y en este build todas las
## listas están vacías (DISEÑO §6.3).
@export var rival_items: Array[ItemData] = []
