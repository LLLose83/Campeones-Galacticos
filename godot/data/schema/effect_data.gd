@tool
class_name EffectData
extends ContentData
## Tipo de efecto de estado (Effect_* del original, DISEÑO §7).
##
## Describe sobre quién y en qué momento del turno actúa el efecto. Lo que hace (cuánto cura, qué
## stat cambia) lo calcula el script de su comportamiento en res://logic/effects/ (hito 3). La
## potencia, la probabilidad y los turnos los pone cada habilidad u objeto (EffectApplicationData).
## Los valores salen de InitializeEffect y DoesEffect de cada clase del original.

## A quién afecta.
enum Target {
	SELF, ## Al alien que usa la habilidad o el objeto (TARGET_ME).
	OPPONENT, ## Al alien rival (TARGET_ENEMY).
}

## Momento del turno (DISEÑO §6.2).
enum Phase {
	E1, ## Inicio del turno (STATE_UPDATE_EFFECTS_1).
	E2, ## Antes del menú de acciones (STATE_UPDATE_EFFECTS_2).
	E3, ## Tras la acción (STATE_UPDATE_EFFECTS_3).
	E4, ## Fin del turno (STATE_UPDATE_EFFECTS_4).
	ITEM, ## Al usar un objeto (STATE_UPDATE_ITEM_EFFECTS).
}

## Stat que señala la interfaz al aplicar el efecto (EffectsFactory.GetStatsAfectedByEffect).
enum Stat {
	NONE,
	HP,
	MP,
	STRENGTH,
	DEFENSE,
	AGILITY,
}

## Clave del nombre visible en los textos; vacía si el original no lo muestra.
@export var name_key: StringName
## Comportamiento que lo implementa: un script por comportamiento en res://logic/effects/
## (hito 3). Varios efectos pueden compartir comportamiento con datos distintos.
@export var behavior: StringName
## A quién afecta.
@export var target: Target = Target.SELF

@export_group("Turnos")
## Fase en que empieza a actuar (_affectsAt).
@export var applies_at: Phase = Phase.E1
## Fase en que se descuenta un turno cuando viene de una habilidad (_isconsumedAt).
@export var consumed_at: Phase = Phase.E1
## Fase en que se descuenta un turno cuando viene de un objeto. Solo Adrenalin la cambia.
@export var consumed_at_from_item: Phase = Phase.E1
## Actúa una sola vez, en el momento de aplicarse (_inmediateConsumption).
@export var immediate: bool = false
## Turnos que se suman a los de la habilidad u objeto (_baseHits; DISEÑO §7, "Duración").
@export_range(0, 9) var base_turns: int = 0

@export_group("Reglas")
## Es un estado del alien (_isStateEffect). Si además afecta al rival es un estado negativo:
## cambia la animación de reposo y lo quita Purify.
@export var is_state_effect: bool = false
## Muestra su nombre en pantalla al aplicarse (_isAnnounceable).
@export var is_announceable: bool = false
## No se aplica si el alien ya lo tiene (no se acumula).
@export var unique: bool = false
## Ids de los efectos que, si el alien ya los tiene, impiden aplicarlo.
@export var blocked_by: Array[StringName] = []
## Se aplica siempre, sin tirar la probabilidad.
@export var ignores_chance: bool = false

@export_group("Interfaz")
## Stat que cambia según la interfaz.
@export var affected_stat: Stat = Stat.NONE
## true si ese stat baja (por ejemplo, Blind baja la fuerza).
@export var lowers_stat: bool = false


## true si es un estado negativo puesto por el rival (Veneno, Quemar, Paralizado, Indefenso o
## Atrapado): lo que detecta Purify y lo que cambia la animación de reposo.
func is_negative_state() -> bool:
	return is_state_effect and target == Target.OPPONENT
