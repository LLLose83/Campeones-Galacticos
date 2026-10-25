@tool
class_name TournamentData
extends ContentData
## Torneo (tournaments en config.json; DISEÑO §10).

## Clave del nombre visible: <id>_Name.
@export var name_key: StringName

@export_group("Requisitos")
## Nivel de jugador necesario (level_req).
@export var required_player_level: int = 0
## Alien que hay que tener (alien_req); va fijo en la primera posición del equipo. Vacío si no
## hace falta ninguno.
@export var required_alien: AlienData
## Cuota de entrada (gold_req). Se cobra una vez al empezar, o en cada pelea si
## GameRules.tournament_fee_per_fight está activado (D-023).
@export var entry_fee: int = 0

@export_group("Equipo")
## Mínimo de aliens en tu equipo (min_team_aliens).
@export var min_team_size: int = 0
## Máximo de aliens en tu equipo (max_team_aliens).
@export var max_team_size: int = 0

@export_group("Premios")
## Carta de héroe que se gana (card), que también es la medalla del mapa.
@export var card_id: StringName
## Clave del nombre visible de la carta: <card_id>Name.
@export var card_name_key: StringName
## Oro al ganar el torneo (reward_gold).
@export var reward_gold: int = 0
## XP de jugador al ganar el torneo (reward_xp).
@export var reward_xp: int = 0
## Objeto de premio (reward_item); vacío si no hay.
@export var reward_item: ItemData
## Alien de premio (reward_alien); vacío si no hay.
@export var reward_alien: AlienData

@export_group("Peleas")
## Peleas en orden; el cuadro tiene 2^peleas equipos (DISEÑO §10).
@export var fights: Array[TournamentFightData] = []
