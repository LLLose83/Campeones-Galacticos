@tool
class_name BalanceData
extends Resource
## Constantes de balance: general, alienStats y ai_alien_stats_reduction de config.json
## (DISEÑO §4 y §5). Las fórmulas del hito 3 las leen de aquí (D-010).

@export_group("Crítico y esquiva")
## Multiplicador del daño crítico (critical_multiplier).
@export var critical_multiplier: float = 0.0
## Daño que se suma al crítico (critical_base_damage).
@export var critical_base_damage: int = 0
## Probabilidad base de crítico (critical_base_chance).
@export var critical_base_chance: float = 0.0
## Probabilidad máxima de crítico (critical_max_chance).
@export var critical_max_chance: float = 0.0
## Probabilidad base de esquivar (evasion_base_chance).
@export var evasion_base_chance: float = 0.0
## Probabilidad máxima de esquivar (evasion_max_chance).
@export var evasion_max_chance: float = 0.0

@export_group("Curva de stats")
## PV base a nivel 1 (baseHP). Cada stat sigue base + (nivel − 1) × incremento (DISEÑO §5.2).
@export var base_hp: int = 0
## PV por nivel (deltaHP).
@export var delta_hp: int = 0
## MP base (baseMP).
@export var base_mp: int = 0
## MP por nivel (deltaMP).
@export var delta_mp: int = 0
## Fuerza base (baseSTR).
@export var base_strength: int = 0
## Fuerza por nivel (deltaSTR).
@export var delta_strength: int = 0
## Puntos entrenables de fuerza por nivel (trainingDeltaSTR).
@export var training_delta_strength: int = 0
## Defensa base (baseDEF).
@export var base_defense: int = 0
## Defensa por nivel (deltaDEF).
@export var delta_defense: int = 0
## Puntos entrenables de defensa por nivel (trainingDeltaDEF).
@export var training_delta_defense: int = 0
## Agilidad base (baseAGL).
@export var base_agility: int = 0
## Agilidad por nivel (deltaAGL).
@export var delta_agility: int = 0
## Puntos entrenables de agilidad por nivel (trainingDeltaAGL).
@export var training_delta_agility: int = 0

@export_group("Entrenamiento")
## Oro por punto entrenado (stat_training_cost).
@export var stat_training_cost: int = 0

@export_group("Rivales")
## Tramos de nivel con el multiplicador de stats de los rivales.
@export var rival_stat_reductions: Array[RivalStatReductionData] = []

@export_group("Inventario")
## Unidades máximas de cada objeto (código del original; DISEÑO §8).
@export var max_item_amount: int = 0


## Devuelve el tramo de reducción que corresponde al nivel, o null si ninguno lo cubre.
func get_rival_stat_reduction(level: int) -> RivalStatReductionData:
	for reduction: RivalStatReductionData in rival_stat_reductions:
		if reduction.covers_level(level):
			return reduction
	return null
