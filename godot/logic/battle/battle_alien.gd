class_name BattleAlien
extends RefCounted
## Un alien durante una pelea (Alien del original, sin la vista): PV y MP actuales, bonificaciones
## de stats, reducción de daño, habilidades desbloqueadas y efectos (DISEÑO §6; D-025).
##
## Se crea con los PV y MP llenos a partir de un AlienSpec. Lo que cambia durante la pelea vive
## aquí y no en el perfil: al terminar la pelea se descarta, como en el original.

## Jugador al que pertenece: 1 o 2.
var player: int = 1
## Posición en su equipo.
var index: int = 0
## Especie, nivel y entrenamiento con los que empezó.
var spec: AlienSpec
## Nivel.
var level: int = 1
## PV y MP máximos.
var max_hp: int = 1
var max_mp: int = 0
## Stats base: los de su nivel más lo entrenado, sin bonificaciones (totalStr del original).
var base_strength: int = 0
var base_defense: int = 0
var base_agility: int = 0
## Máximo de cada stat con todo lo entrenable (para las barras del HUD).
var max_strength: int = 0
var max_defense: int = 0
var max_agility: int = 0
## Bonificaciones de los efectos (pueden ser negativas).
var bonus_strength: int = 0
var bonus_defense: int = 0
var bonus_agility: int = 0
## Reducción de daño en % (defensa e Invulnerabilidad).
var damage_reduction: int = 0
## Habilidades que tiene a su nivel, en el orden del original.
var skills: Array[SkillData] = []
## Efectos que lo afectan, en el orden en que se aplicaron. Se conservan si el alien cae.
var effects: Array[BattleEffect] = []

## PV actuales, siempre entre 0 y [member max_hp].
var hp: int = 0:
	set(value):
		hp = clampi(value, 0, max_hp)
## MP actuales, siempre entre 0 y [member max_mp].
var mp: int = 0:
	set(value):
		mp = clampi(value, 0, max_mp)


## Crea el alien de una pelea con los PV y MP llenos.
static func create(alien_spec: AlienSpec, player_number: int, team_index: int, formulas: GameFormulas) -> BattleAlien:
	var alien := BattleAlien.new()
	alien.player = player_number
	alien.index = team_index
	alien.spec = alien_spec
	alien.level = alien_spec.level
	var stats := alien_spec.get_stats(formulas)
	alien.max_hp = stats.max_hp
	alien.max_mp = stats.max_mp
	alien.hp = stats.max_hp
	alien.mp = stats.max_mp
	alien.base_strength = stats.strength + alien_spec.trained_strength
	alien.base_defense = stats.defense + alien_spec.trained_defense
	alien.base_agility = stats.agility + alien_spec.trained_agility
	alien.max_strength = stats.strength + stats.max_trained_strength
	alien.max_defense = stats.defense + stats.max_trained_defense
	alien.max_agility = stats.agility + stats.max_trained_agility
	for skill: SkillData in alien_spec.alien.skills:
		if skill != null and skill.required_level <= alien.level:
			alien.skills.append(skill)
	return alien


func get_alien_id() -> StringName:
	return spec.alien.id


func get_data() -> AlienData:
	return spec.alien


func is_alive() -> bool:
	return hp > 0


#region Stats

## Fuerza total (base + bonificación), nunca menos de 1 (totalStrength del original).
func get_strength() -> int:
	return _at_least_one(base_strength + bonus_strength)


func get_defense() -> int:
	return _at_least_one(base_defense + bonus_defense)


func get_agility() -> int:
	return _at_least_one(base_agility + bonus_agility)


## Stat base (sin bonificaciones), el que usan los efectos que cambian stats.
func get_base_stat(stat: AlienStats.Trainable) -> int:
	match stat:
		AlienStats.Trainable.STRENGTH:
			return base_strength
		AlienStats.Trainable.DEFENSE:
			return base_defense
		_:
			return base_agility


## Stat total (base + bonificación, mínimo 1).
func get_total_stat(stat: AlienStats.Trainable) -> int:
	match stat:
		AlienStats.Trainable.STRENGTH:
			return get_strength()
		AlienStats.Trainable.DEFENSE:
			return get_defense()
		_:
			return get_agility()


## Suma [param amount] (puede ser negativo) a la bonificación de un stat.
func add_bonus(stat: AlienStats.Trainable, amount: int) -> void:
	match stat:
		AlienStats.Trainable.STRENGTH:
			bonus_strength += amount
		AlienStats.Trainable.DEFENSE:
			bonus_defense += amount
		_:
			bonus_agility += amount

#endregion

#region Habilidades

## La habilidad desbloqueada con ese id, o null.
func get_skill(skill_id: StringName) -> SkillData:
	for skill: SkillData in skills:
		if skill.id == skill_id:
			return skill
	return null


## Habilidades desbloqueadas de un tipo que puede pagar con sus MP actuales, en el orden del
## original (SearchSkillsByType).
func get_affordable_skills(kind: SkillData.Kind) -> Array[SkillData]:
	var result: Array[SkillData] = []
	for skill: SkillData in skills:
		if skill.kind == kind and skill.mp_cost <= mp:
			result.append(skill)
	return result

#endregion

#region Efectos

## true si tiene un efecto con ese id (SearchEffect).
func has_effect(effect_id: StringName) -> bool:
	for effect: BattleEffect in effects:
		if effect.get_id() == effect_id:
			return true
	return false


## true si sufre un estado negativo puesto por el rival (isAffectedByEnemyStateEffect): Veneno,
## Quemar, Paralizado, Indefenso o Atrapado. Es lo que detecta Purify.
func is_affected_by_negative_state() -> bool:
	for effect: BattleEffect in effects:
		if effect.data.is_negative_state():
			return true
	return false


## true si algún efecto le impide ese tipo de acción (Paralizado, Indefenso o Atrapado).
func is_blocked(action: PlayerAction.Kind) -> bool:
	for effect: BattleEffect in effects:
		if effect.behavior.blocks(action):
			return true
	return false

#endregion


func to_dict() -> Dictionary:
	var effect_list: Array[Dictionary] = []
	for effect: BattleEffect in effects:
		effect_list.append(effect.to_dict())
	return {
		"alien": String(get_alien_id()),
		"level": level,
		"hp": hp,
		"max_hp": max_hp,
		"mp": mp,
		"max_mp": max_mp,
		"strength": get_strength(),
		"defense": get_defense(),
		"agility": get_agility(),
		"damage_reduction": damage_reduction,
		"effects": effect_list,
	}


static func _at_least_one(value: int) -> int:
	return value if value > 0 else 1
