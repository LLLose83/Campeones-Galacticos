class_name BattleAlienActor
extends RefCounted
## Un alien en la escena de combate: los estados de su animación (Alien.SetState y las clases
## AlienState_* del original; hito 5, D-049).
##
## Maneja un [AlienView]: entra, reposa, ataca, recibe un golpe, esquiva, defiende, cae o sale, con
## los sonidos del original. Al terminar una animación pasa solo al estado que tocaba (por ejemplo,
## tras el golpe vuelve al estado anterior, o cae si se quedó sin PV) y luego avisa a quien espera
## ese final ([method on_end]). Solo es presentación: los PV y los estados negativos los lee de su
## [BattleHudAlien], que la escena va actualizando con los eventos de la pelea.

## Estados del original (Alien.ST_*).
enum State { NONE, IDLE, DEFENSE, ATTACK, HIT, HIT_ALTER, ENTER, DODGE, EXIT, DEFEATED }

## Posiciones de los pies de cada jugador en el escenario: (240, 393) y (610, 393) px del original
## (AlienState_Enter). El rival mira hacia la izquierda.
const POSITIONS: Array[Vector2] = [Vector2(480.0, 786.0), Vector2(1220.0, 786.0)]

## La vista del alien.
var view: AlienView
## Lo que el HUD muestra de este alien (PV y estados negativos).
var info: BattleHudAlien
var player: int = 1
var index: int = 0

var _state: State = State.NONE
var _previous_state: State = State.NONE
## Ataque en curso: número de la habilidad entre las de su tipo, la habilidad (para sus sonidos) y
## si ya avisó de su impacto.
var _attack_number: int = 1
var _attack_skill: SkillData = null
var _impact_sent: bool = false
## Quien espera el final de una animación: pares [evento de fin, función].
var _end_waiters: Array[Array] = []
var _impact_waiters: Array[Callable] = []
var _layer: Node2D = null


## [param alien_view] sin padre: el actor lo pone en [param layer] al entrar y lo saca al salir o
## caer, como el original.
func _init(alien_view: AlienView, hud_alien: BattleHudAlien, layer: Node2D) -> void:
	view = alien_view
	info = hud_alien
	player = hud_alien.player
	index = hud_alien.index
	_layer = layer
	view.finished.connect(_on_view_finished)
	view.impact.connect(_on_view_impact)


func get_state() -> State:
	return _state


## true si la vista está en la escena (entró y no ha salido ni caído).
func is_on_stage() -> bool:
	return view.get_parent() != null


## Cambia de estado (Alien.SetState). Con [param force] vuelve a entrar en el mismo.
func set_state(next: State, force: bool = false) -> void:
	if next == _state and not force:
		return
	_previous_state = _state
	_state = next
	match next:
		State.ENTER:
			_enter()
		State.IDLE:
			view.play_label(&"idlePoison" if info.negative_state else &"idle")
		State.DEFENSE:
			view.play_label(&"defenseIdle")
		State.ATTACK:
			_attack()
		State.HIT:
			_hit()
		State.HIT_ALTER:
			_play_hit_sound()
			view.play_label(&"poisonHitted")
		State.DODGE:
			view.play_label(&"miss")
			AudioManager.play_sfx(&"AttackMissed")
		State.DEFEATED:
			view.play_label(&"killed")
			AudioManager.play_sfx(&"AlienDefeated")
		State.EXIT:
			view.play_label(&"out")
			AudioManager.play_sfx(&"AlienExit")


## Ataque con la habilidad número [param number] de su tipo (Alien.ShowAttack): la animación
## attack1…attack4 y los sonidos de [param skill].
func show_attack(number: int, skill: SkillData) -> void:
	_attack_skill = skill
	_attack_number = number
	set_state(State.ATTACK, true)


## Vuelve a elegir la animación de reposo si está en reposo (un estado negativo empezó o terminó).
func refresh_idle() -> void:
	if _state == State.IDLE:
		set_state(State.IDLE, true)


## Llama a [param callback] cuando la vista lance el evento de fin [param end_event] (enterEnd,
## attackEnd, hitEnd, missEnd, outEnd o killEnd), después de que el actor cambie de estado.
func on_end(end_event: StringName, callback: Callable) -> void:
	_end_waiters.append([end_event, callback])


## Llama a [param callback] en el primer impacto del ataque en curso.
func on_impact(callback: Callable) -> void:
	_impact_waiters.append(callback)


## Olvida a quien esperaba (al cerrar la escena).
func clear_waiters() -> void:
	_end_waiters.clear()
	_impact_waiters.clear()


## AlienState_Enter: se coloca en su sitio, encima de lo que hay en la capa.
func _enter() -> void:
	view.position = POSITIONS[player - 1]
	view.flipped = player == 2
	if view.get_parent() == null:
		_layer.add_child(view)
	else:
		view.get_parent().move_child(view, -1)
	view.play_label(&"enter")
	AudioManager.play_sfx(&"AlienEntrance")


## AlienState_Attack: se pone delante y suenan los sonidos de la habilidad.
func _attack() -> void:
	_impact_sent = false
	if view.get_parent() != null:
		view.get_parent().move_child(view, -1)
	view.play_label(StringName("attack%d" % _attack_number))
	if _attack_skill != null:
		for cue: SoundCueData in _attack_skill.sounds:
			AudioManager.play_cue(cue)


## AlienState_Hit: en guardia bloquea; si no, recibe el golpe.
func _hit() -> void:
	if view.get_label() == &"defenseIdle":
		AudioManager.play_sfx(&"AttackHitDefense")
		view.play_label(&"defend")
	else:
		AudioManager.play_sfx(&"AttackHit")
		_play_hit_sound()
		view.play_label(&"hitted")


## Alien.PlayHitSound: el sonido de daño del alien.
func _play_hit_sound() -> void:
	if info.data != null and info.data.hit_sound != null:
		AudioManager.play_cue(info.data.hit_sound)


func _on_view_impact(label: StringName, _frame: int) -> void:
	# Con dos impactos solo cuenta el primero.
	if _state != State.ATTACK or _impact_sent or not label.begins_with("attack"):
		return
	_impact_sent = true
	var waiters := _impact_waiters
	_impact_waiters = []
	for callback: Callable in waiters:
		# Quien esperaba puede haberse ido: si el vigilante de la escena dio la espera por terminada
		# (una animación muy lenta), la espera ya no existe.
		if callback.is_valid():
			callback.call()


func _on_view_finished(_label: StringName, end_event: StringName) -> void:
	match end_event:
		&"enterEnd":
			if _state == State.ENTER:
				set_state(State.IDLE)
		&"attackEnd":
			if _state == State.ATTACK:
				# Una animación de ataque sin fotograma de impacto: el golpe se da al terminar.
				if not _impact_sent:
					_on_view_impact(view.get_label(), 0)
				set_state(_previous_state)
		&"hitEnd":
			if _state == State.HIT or _state == State.HIT_ALTER:
				set_state(State.DEFEATED if not info.is_alive() else _previous_state)
		&"missEnd":
			if _state == State.DODGE:
				set_state(_previous_state)
		&"killEnd":
			if _state == State.DEFEATED:
				set_state(State.IDLE)
				_leave_stage()
		&"outEnd":
			if _state == State.EXIT:
				set_state(State.IDLE)
				_leave_stage()
	_notify_end(end_event)


func _leave_stage() -> void:
	if view.get_parent() != null:
		view.get_parent().remove_child(view)


func _notify_end(end_event: StringName) -> void:
	var waiting: Array[Array] = []
	var remaining: Array[Array] = []
	for waiter: Array in _end_waiters:
		if waiter[0] == end_event:
			waiting.append(waiter)
		else:
			remaining.append(waiter)
	_end_waiters = remaining
	for waiter: Array in waiting:
		# Como arriba: la espera puede no existir ya si el vigilante la dio por terminada.
		var callback := waiter[1] as Callable
		if callback.is_valid():
			callback.call()
