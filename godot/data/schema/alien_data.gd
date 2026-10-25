@tool
class_name AlienData
extends ContentData
## Especie de alien (aliens en config.json; DISEÑO §9 y Anexo A).
##
## Un archivo por alien en res://data/aliens/, con sus habilidades dentro: añadir un alien es
## añadir su archivo (principio 1). Sus sprites llegan en el hito 4.

## Clave del nombre visible: <id>Name.
@export var name_key: StringName
## Disponible en el juego: puede aparecer como rival y cuenta para la insignia Coleccionista
## (availablealienslist). Los 15 aliens sin arte no lo están.
@export var available: bool = false
## Posición en los menús de aliens (AlienMenuOption de config.xml).
@export var menu_order: int = 0

@export_group("Stats")
## Porcentaje de la curva base de PV (ratios.hp; DISEÑO §5.2).
@export var hp_ratio: int = 0
## Porcentaje de la curva base de MP (ratios.mp).
@export var mp_ratio: int = 0
## Porcentaje de la curva base de fuerza (ratios.str).
@export var strength_ratio: int = 0
## Porcentaje de la curva base de defensa (ratios.def).
@export var defense_ratio: int = 0
## Porcentaje de la curva base de agilidad (ratios.ag).
@export var agility_ratio: int = 0

@export_group("Como rival")
## Oro por nivel al derrotarlo (ratios.mv; DISEÑO §5.5).
@export var money_value: int = 0
## XP por nivel al derrotarlo (ratios.xv).
@export var xp_value: int = 0
## Peso en el sorteo de rivales aleatorios (ratios.creationchance; DISEÑO §5.6).
@export var spawn_weight: int = 0
## Nivel máximo entre tus aliens necesario para que aparezca como rival (ratios.alienlevelreq).
@export var min_level_to_appear: int = 0

@export_group("Al conseguirlo")
## XP con la que llega al jugador (playeraliensoffset).
@export var starting_xp: int = 0
## Puntos de fuerza entrenados con los que llega.
@export var starting_trained_strength: int = 0
## Puntos de defensa entrenados con los que llega.
@export var starting_trained_defense: int = 0
## Puntos de agilidad entrenados con los que llega.
@export var starting_trained_agility: int = 0

@export_group("Habilidades y sonido")
## Sonido al recibir un golpe (hitsoundinfo); vacío si no tiene.
@export var hit_sound: SoundCueData
## Habilidades en el orden del original.
@export var skills: Array[SkillData] = []


## Devuelve la habilidad con ese id, o null si el alien no la tiene.
func get_skill(skill_id: StringName) -> SkillData:
	for skill: SkillData in skills:
		if skill.id == skill_id:
			return skill
	return null


## Devuelve las habilidades de un tipo, en el orden del original.
func get_skills_of_kind(kind: SkillData.Kind) -> Array[SkillData]:
	var result: Array[SkillData] = []
	for skill: SkillData in skills:
		if skill.kind == kind:
			result.append(skill)
	return result
