@tool
class_name NewGameData
extends Resource
## Cómo empieza una partida nueva (general y firstAliensForSelection de config.json, y
## GameManager.CreateNewPlayer; DISEÑO §3).

## Oro inicial (starting_gold).
@export var starting_gold: int = 0
## XP de jugador inicial (starting_xp).
@export var starting_xp: int = 0
## Objetos iniciales; un elemento por unidad (starting_items).
@export var starting_items: Array[ItemData] = []
## Reloj inicial.
@export var starting_watch: StringName
## Aliens para elegir el primero en el tutorial (firstAliensForSelection).
@export var first_alien_choices: Array[AlienData] = []
## Primer alien si el tutorial está desactivado.
@export var default_first_alien: AlienData
