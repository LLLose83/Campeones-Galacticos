extends GutTest
## Estados de animación de un alien en combate (BattleAlienActor; AlienState_* del original). Las
## animaciones van a velocidad x20 (el marcador provisional dura 30 fotogramas, 1 s a velocidad
## normal).

const ALIEN_VIEW_SCENE: String = "res://entities/alien_view/alien_view.tscn"
const SPEED: float = 20.0

var _layer: Node2D
var _info: BattleHudAlien
var _was_muted: bool = false


func before_each() -> void:
	_was_muted = AudioManager.is_muted()
	AudioManager.set_muted(true)
	_layer = Node2D.new()
	add_child_autofree(_layer)


func after_each() -> void:
	AudioManager.stop_all_sfx()
	AudioManager.set_muted(_was_muted)


## Actor de [param player] con el arte de [param alien_id] o, sin él, el marcador provisional.
func _make_actor(player: int, alien_id: StringName = &"") -> BattleAlienActor:
	_info = BattleHudAlien.new()
	_info.player = player
	_info.hp = 10
	_info.max_hp = 10
	var view := (load(ALIEN_VIEW_SCENE) as PackedScene).instantiate() as AlienView
	autofree(view)
	if alien_id.is_empty():
		view.setup(null, AlienViewData.DEFAULT_WATCH, "Prueba")
	else:
		_info.data = AlienRegistry.get_alien(alien_id)
		view.setup(_info.data.load_view())
	view.set_speed(SPEED)
	return BattleAlienActor.new(view, _info, _layer)


## Espera el evento de fin [param end_event] del actor.
func _wait_end(actor: BattleAlienActor, end_event: StringName) -> bool:
	var ended := [false]
	actor.on_end(end_event, func() -> void: ended[0] = true)
	await wait_until(func() -> bool: return ended[0], 3.0, "fin de %s" % end_event)
	return ended[0]


func test_enter_places_the_view_and_ends_in_idle() -> void:
	var actor := _make_actor(2)
	actor.set_state(BattleAlienActor.State.ENTER)
	assert_true(actor.is_on_stage())
	assert_eq(actor.view.position, BattleAlienActor.POSITIONS[1], "(610, 393) px del original")
	assert_true(actor.view.flipped, "el rival mira hacia la izquierda")
	assert_eq(actor.view.get_label(), &"enter")
	assert_true(await _wait_end(actor, &"enterEnd"))
	assert_eq(actor.get_state(), BattleAlienActor.State.IDLE)
	assert_eq(actor.view.get_label(), &"idle")


func test_idle_shows_negative_states() -> void:
	var actor := _make_actor(1)
	actor.set_state(BattleAlienActor.State.ENTER)
	_info.negative_state = true
	actor.set_state(BattleAlienActor.State.IDLE)
	assert_eq(actor.view.get_label(), &"idlePoison", "con un estado negativo del rival")
	_info.negative_state = false
	actor.refresh_idle()
	assert_eq(actor.view.get_label(), &"idle")
	actor.set_state(BattleAlienActor.State.DEFENSE)
	_info.negative_state = true
	actor.refresh_idle()
	assert_eq(actor.view.get_label(), &"defenseIdle", "solo cambia el reposo")


func test_hit_in_defense_blocks_and_keeps_the_guard() -> void:
	var actor := _make_actor(1)
	actor.set_state(BattleAlienActor.State.ENTER)
	actor.set_state(BattleAlienActor.State.DEFENSE)
	actor.set_state(BattleAlienActor.State.HIT)
	assert_eq(actor.view.get_label(), &"defend", "en guardia bloquea (AlienState_Hit)")
	assert_true(await _wait_end(actor, &"hitEnd"))
	assert_eq(actor.get_state(), BattleAlienActor.State.DEFENSE)
	assert_eq(actor.view.get_label(), &"defenseIdle")


func test_hit_without_hp_falls_and_leaves_the_stage() -> void:
	var actor := _make_actor(1)
	actor.set_state(BattleAlienActor.State.ENTER)
	actor.set_state(BattleAlienActor.State.IDLE)
	_info.hp = 0
	actor.set_state(BattleAlienActor.State.HIT)
	assert_eq(actor.view.get_label(), &"hitted")
	assert_true(await _wait_end(actor, &"hitEnd"))
	assert_eq(actor.get_state(), BattleAlienActor.State.DEFEATED)
	assert_eq(actor.view.get_label(), &"killed")
	assert_true(await _wait_end(actor, &"killEnd"))
	assert_false(actor.is_on_stage(), "al caer sale de la escena")


func test_dodge_and_exit() -> void:
	var actor := _make_actor(1)
	actor.set_state(BattleAlienActor.State.ENTER)
	actor.set_state(BattleAlienActor.State.IDLE)
	actor.set_state(BattleAlienActor.State.DODGE)
	assert_eq(actor.view.get_label(), &"miss")
	assert_true(await _wait_end(actor, &"missEnd"))
	assert_eq(actor.get_state(), BattleAlienActor.State.IDLE, "vuelve al estado anterior")
	actor.set_state(BattleAlienActor.State.EXIT)
	assert_eq(actor.view.get_label(), &"out")
	assert_true(await _wait_end(actor, &"outEnd"))
	assert_false(actor.is_on_stage())


func test_attack_hits_once_and_returns_to_idle() -> void:
	var actor := _make_actor(1, &"Pyronite")
	actor.set_state(BattleAlienActor.State.ENTER)
	actor.set_state(BattleAlienActor.State.IDLE)
	var impacts := [0]
	actor.on_impact(func() -> void: impacts[0] += 1)
	var skill := _info.data.get_skills_of_kind(SkillData.Kind.ATTACK)[0]
	actor.show_attack(1, skill)
	assert_eq(actor.view.get_label(), &"attack1")
	assert_true(await _wait_end(actor, &"attackEnd"))
	assert_eq(impacts[0], 1, "un solo impacto, en el fotograma de su animación")
	assert_eq(actor.get_state(), BattleAlienActor.State.IDLE)


## Quien espera puede irse antes de que acabe la animación: si el vigilante de la escena da una
## espera por terminada (una animación muy lenta), la espera se libera. El fin de la animación ya no
## la llama (antes daba un error por llamar a un objeto liberado).
func test_a_waiter_that_is_gone_is_not_called() -> void:
	var actor := _make_actor(1)
	actor.set_state(BattleAlienActor.State.ENTER)
	var gone := _Waiter.new()
	actor.on_end(&"enterEnd", gone.done)
	gone = null
	var ended := [false]
	actor.on_end(&"enterEnd", func() -> void: ended[0] = true)
	await wait_until(func() -> bool: return ended[0], 3.0, "fin de la entrada")
	assert_true(ended[0], "los que siguen esperando se enteran")


class _Waiter:
	extends RefCounted

	func done() -> void:
		pass
