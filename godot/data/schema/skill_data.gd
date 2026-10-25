@tool
class_name SkillData
extends Resource
## Habilidad de un alien (skills en config.json, DISEÑO §4 y §9). Se guarda dentro del archivo de
## su alien.

## Tipo de habilidad. Los valores son los del original (type).
enum Kind {
	ATTACK = 1, ## Ataque.
	DEFENSE = 2, ## Defensa: reduce el daño recibido hasta tu siguiente turno (DISEÑO §6.1).
}

## Id dentro del alien: Attack1–Attack4 o Defense1–Defense4.
@export var id: StringName
## Clave del nombre visible: <IdDelAlien><IdDeLaHabilidad>, por ejemplo "PyroniteAttack2". Vacía
## en los aliens sin arte, que no tienen nombres de habilidades.
@export var name_key: StringName
## Ataque o defensa.
@export var kind: Kind = Kind.ATTACK
## Nivel del alien a partir del cual la tiene (level).
@export_range(1, 99) var required_level: int = 1
## Ataque: multiplicador del daño (DISEÑO §5.4). Defensa: porcentaje de reducción del daño.
@export var power: float = 0.0
## Coste en MP (mpcost).
@export var mp_cost: int = 0
## Sonidos al usarla (soundinfo).
@export var sounds: Array[SoundCueData] = []
## Efectos que intenta aplicar (effects).
@export var effects: Array[EffectApplicationData] = []


## true si es un ataque.
func is_attack() -> bool:
	return kind == Kind.ATTACK
