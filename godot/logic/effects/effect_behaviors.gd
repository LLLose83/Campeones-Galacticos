@abstract
class_name EffectBehaviors
extends RefCounted
## Catálogo de comportamientos de efectos por convención (D-039): el comportamiento "poison" está en
## res://logic/effects/poison.gd. Un efecto nuevo con un comportamiento que ya existe solo necesita
## su .tres; uno con un comportamiento nuevo, además, su script (que extiende EffectBehavior).

const BEHAVIORS_DIR: String = "res://logic/effects"

static var _cache: Dictionary[StringName, EffectBehavior] = {}


## Comportamiento con ese id. Si no existe, avisa y devuelve uno que no hace nada.
static func get_behavior(behavior_id: StringName) -> EffectBehavior:
	if _cache.has(behavior_id):
		return _cache[behavior_id]
	var behavior := _load(behavior_id)
	if behavior == null:
		GameLog.error("EffectBehaviors: no existe el comportamiento \"%s\" (%s); el efecto no hará nada." % [behavior_id, script_path(behavior_id)])
		behavior = EffectBehavior.new()
	_cache[behavior_id] = behavior
	return behavior


## true si existe el script del comportamiento.
static func exists(behavior_id: StringName) -> bool:
	return _load(behavior_id) != null


## Ruta del script de un comportamiento.
static func script_path(behavior_id: StringName) -> String:
	return BEHAVIORS_DIR.path_join("%s.gd" % behavior_id)


static func _load(behavior_id: StringName) -> EffectBehavior:
	var path := script_path(behavior_id)
	if behavior_id.is_empty() or not ResourceLoader.exists(path):
		return null
	var script := load(path) as GDScript
	if script == null or script.is_abstract():
		return null
	var instance: Object = script.new()
	return instance as EffectBehavior if instance is EffectBehavior else null
