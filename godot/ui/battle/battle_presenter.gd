class_name BattlePresenter
extends Node
## Muestra la pelea (hito 5, D-049): la parte visual de Battle y de los BattleState_* del original.
##
## La lógica (BattleEngine) resuelve cada paso al instante y BattleRunner entrega los eventos por
## tandas, de una decisión a la siguiente (D-025). El presentador reproduce cada tanda con las
## secuencias y los tiempos del original (DISEÑO §6.4) y, al acabarla, deja seguir a la pelea:
## - Intro: el HUD presenta los aliens y los dos entran.
## - Inicio de turno: el marcador del jugador entra; la IA espera 1 s antes de actuar.
## - Momentos de efectos E1–E4: efectos nuevos, efectos que actúan, PV y MP, efectos que se van y
##   stats, y 1 s de espera si cambió algún stat.
## - Ataque: cartel de la habilidad, animación de ataque y, en su impacto, el golpe o la esquiva con
##   su cartel y la barra de PV; 0,2 s de espera.
## - Defensa: cartel, pose de defensa y barra de MP; 0,2 s de espera.
## - Objetos: sus efectos sobre el alien elegido, en combate o en el menú de aliens; 1 s de espera.
## - Cambio de alien: el que está sale (si sigue vivo) y entra el nuevo.
## - Fin de turno: el marcador sale y pasa 1 s.
##
## Lo que muestra el HUD de cada alien ([BattleHudAlien]) se actualiza con los datos de cada evento:
## el estado de la pelea ya va por delante (D-048). Si algo que se espera no termina nunca (una
## animación sin su evento de fin), un vigilante sigue adelante a los pocos segundos y lo avisa en el
## registro: la pelea no se queda parada.

## Ya se mostró el final de la pelea. [param winner]: 1 o 2.
signal battle_shown(winner: int)

## Pausa de la IA al empezar su turno (BattleState_BeginTurn).
const AI_THINK_TIME: float = 1.0
## Espera tras un ataque o una defensa (HoldState de BattleState_Attack y BattleState_Defense).
const HOLD_AFTER_ACTION: float = 0.2
## Espera tras mostrar cambios de stats o los efectos de un objeto (STATE_HOLDING).
const HOLD_AFTER_STATS: float = 1.0
## Espera del fin de turno (BattleState_EndTurn), a la vez que sale el marcador.
const END_TURN_TIME: float = 1.0
## Posición de los marcadores de turno: (240, 400) px del original, para los dos jugadores.
const MARKER_POSITION: Vector2 = Vector2(480.0, 800.0)
## Tiempo real máximo de cada espera antes de seguir sin ella.
const WATCHDOG_TIME: float = 15.0
const ALIEN_VIEW_SCENE: String = "res://entities/alien_view/alien_view.tscn"
## Eventos de un momento de efectos (los que siguen a EFFECTS_PHASE).
const PHASE_EVENTS: Array[BattleEvent.Kind] = [
	BattleEvent.Kind.EFFECT_APPLIED, BattleEvent.Kind.EFFECT_TRIGGERED, BattleEvent.Kind.VITALS_CHANGED,
	BattleEvent.Kind.ALIEN_DEFEATED, BattleEvent.Kind.EFFECT_REMOVED, BattleEvent.Kind.ATTRIBUTES_CHANGED,
]

## Música de la pelea (QuickBattle.playMusic y Tournament.playMusic).
var music_id: StringName = &"MusicBattle"

var _hud: BattleHud
var _runner: BattleRunner
var _state: BattleState
var _layer: Node2D
## Actores de cada jugador, por su posición en el equipo.
var _actors: Array[Array] = [[], []]
## Ids de los efectos de la lista de cada alien, como los va mostrando la escena.
var _effect_lists: Array[Array] = [[], []]
## Tandas de eventos pendientes de mostrar.
var _queue: Array[Array] = []
var _playing: bool = false
var _finished: bool = false
## Quien espera un evento de los marcadores: [jugador, evento, función].
var _marker_waiters: Array[Array] = []
## El jugador 1 maneja el HUD (sus menús de objetos y de aliens).
var _local_player: bool = true


## Prepara la presentación: crea los aliens de los dos equipos (aún fuera de la escena) y coloca
## los marcadores de turno en [param layer], la capa del juego. [param local_player] indica si el
## jugador 1 juega con el HUD.
func setup(hud: BattleHud, runner: BattleRunner, layer: Node2D, local_player: bool = true) -> void:
	_hud = hud
	_runner = runner
	_state = runner.engine.state
	_layer = layer
	_local_player = local_player
	var packed := load(ALIEN_VIEW_SCENE) as PackedScene
	for player: int in [1, 2]:
		var side := _state.get_side(player)
		var actors: Array[BattleAlienActor] = []
		for alien: BattleAlien in side.aliens:
			var view := packed.instantiate() as AlienView
			view.name = "Alien%d_%d" % [player, alien.index + 1]
			var data := alien.get_data()
			view.setup(data.load_view() if data.has_view() else null, side.watch_id, tr(data.name_key))
			actors.append(BattleAlienActor.new(view, hud.get_alien(player, alien.index), layer))
		_actors[player - 1] = actors
		var marker := hud.get_alien_marker(player)
		marker.position = MARKER_POSITION
		marker.visible = false
		if marker.get_parent() == null:
			layer.add_child(marker)
		layer.move_child(marker, 0)
		marker.flash_event.connect(_on_marker_event.bind(player))
	_rebuild_effect_lists()
	hud.effects_displayer.idle_refresh_requested.connect(_on_idle_refresh)
	runner.advanced.connect(_on_advanced)


## Actor del alien [param index] de un jugador.
func get_actor(player: int, index: int) -> BattleAlienActor:
	var actors: Array = _actors[player - 1]
	return actors[index] as BattleAlienActor if index >= 0 and index < actors.size() else null


## Actor del alien en combate de un jugador (según lo que se ha mostrado).
func get_active_actor(player: int) -> BattleAlienActor:
	return get_actor(player, _hud.get_active_index(player))


## true mientras reproduce una tanda.
func is_playing() -> bool:
	return _playing


## true cuando ya mostró el final de la pelea.
func is_finished() -> bool:
	return _finished


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		# Las vistas de los aliens que no están en la escena (salieron, cayeron o no entraron nunca).
		for actors: Array in _actors:
			for actor: BattleAlienActor in actors:
				actor.clear_waiters()
				if is_instance_valid(actor.view) and actor.view.get_parent() == null:
					actor.view.free()


#region Tandas

func _on_advanced(events: Array[BattleEvent]) -> void:
	_queue.append(events)
	if not _playing:
		_play_queue()


func _play_queue() -> void:
	_playing = true
	while not _queue.is_empty() and not _finished:
		var events: Array[BattleEvent] = _queue.pop_front()
		await _play_batch(events)
	_playing = false
	if _finished or not is_inside_tree():
		return
	# La pelea ya está donde la dejó la tanda: lo que muestra el HUD se copia del estado (no cambia
	# nada si se mostró todo) y se pide la siguiente decisión.
	_hud.sync_from_state()
	_rebuild_effect_lists()
	_runner.resume.call_deferred()


func _play_batch(events: Array[BattleEvent]) -> void:
	var i := 0
	while i < events.size() and not _finished:
		var event := events[i]
		i += 1
		match event.kind:
			BattleEvent.Kind.BATTLE_STARTED:
				await _intro()
			BattleEvent.Kind.TURN_STARTED:
				await _begin_turn(event)
			BattleEvent.Kind.EFFECTS_PHASE:
				var group := _take_group(events, i, PHASE_EVENTS)
				i += group.size()
				if event.get_value("phase") == EffectData.Phase.ITEM:
					await _item_effects(event, group)
				else:
					await _effects_phase(event, group)
			BattleEvent.Kind.SKILL_USED:
				if event.get_value("attack", false):
					var outcome := _take_group(events, i, [BattleEvent.Kind.ATTACK_HIT, BattleEvent.Kind.ATTACK_MISSED, BattleEvent.Kind.ALIEN_DEFEATED])
					i += outcome.size()
					await _attack(event, outcome)
				else:
					await _defense(event)
			BattleEvent.Kind.ITEM_USED:
				# Sus efectos llegan en el EFFECTS_PHASE de objeto que le sigue. Omnitrix y
				# Prototecnología no tienen efectos: el cambio de alien viene a continuación.
				if i < events.size() and events[i].kind == BattleEvent.Kind.ALIEN_SWAPPED and event.player == 1 and _local_player:
					_hud.set_up_for_item_swap()
			BattleEvent.Kind.ALIEN_SWAPPED:
				await _swap(event)
			BattleEvent.Kind.TURN_PASSED:
				await _wait(HOLD_AFTER_ACTION)
			BattleEvent.Kind.TURN_ENDED:
				await _end_turn(event)
			BattleEvent.Kind.BATTLE_ENDED:
				_battle_over(event)
			_:
				# Eventos fuera de su grupo (no deberían llegar): solo se copian sus valores.
				_apply_values([event])


## Los eventos seguidos desde [param start] que son de los tipos [param kinds].
static func _take_group(events: Array[BattleEvent], start: int, kinds: Array) -> Array[BattleEvent]:
	var group: Array[BattleEvent] = []
	var i := start
	while i < events.size() and kinds.has(events[i].kind):
		group.append(events[i])
		i += 1
	return group

#endregion


#region Estados de la pelea

## BattleState_Intro: suena la música, el HUD presenta los aliens y los dos entran.
func _intro() -> void:
	if not music_id.is_empty():
		AudioManager.play_music(music_id)
	_hud.battle_intro()
	var join := _Join.new()
	for player: int in [1, 2]:
		var actor := get_active_actor(player)
		actor.on_end(&"enterEnd", join.add())
		actor.set_state(BattleAlienActor.State.ENTER)
	await _wait_join(join, "entrada de los aliens")


## BattleState_BeginTurn: el marcador del jugador entra y su alien vuelve al reposo (deja la
## defensa). Si es la IA y su alien sigue vivo, espera además 1 s.
func _begin_turn(event: BattleEvent) -> void:
	var player := event.player
	var marker := _hud.get_alien_marker(player)
	marker.visible = true
	_hud.get_alien_marker(BattleState.opponent_of(player)).visible = false
	if marker.get_parent() != null:
		marker.get_parent().move_child(marker, 0)
	AudioManager.play_sfx(&"AlienMarkerSnd")
	var actor := get_actor(player, event.alien_index)
	var alive := actor != null and actor.info.is_alive()
	if alive:
		actor.set_state(BattleAlienActor.State.IDLE)
	var join := _Join.new()
	_wait_marker(player, &"wristInOver", join.add())
	if player == 2 and alive:
		_timer_task(join, AI_THINK_TIME)
	marker.goto_and_play(&"in")
	await _wait_join(join, "entrada del marcador de turno")


## BattleState_UpdateEffects (E1–E4).
func _effects_phase(phase_event: BattleEvent, group: Array[BattleEvent]) -> void:
	var player := phase_event.player
	# El original aplica todo antes de mostrar nada (ApplyAffects): los valores y las listas de
	# efectos ya están cambiados cuando salen los carteles.
	_apply_values(group)
	var applied := _of_kind(group, BattleEvent.Kind.EFFECT_APPLIED)
	if not applied.is_empty():
		await _show_new_effects(_notices(applied))
	var acted: Array[BattleEvent] = []
	for event: BattleEvent in applied:
		if event.get_value("acted", false):
			acted.append(event)
	acted.append_array(_of_kind(group, BattleEvent.Kind.EFFECT_TRIGGERED))
	if not acted.is_empty():
		await _show_effects_hit(_notices(acted))
	# CheckPrimaryStatsChanges: si el alien en turno perdió PV, recibe el golpe (y cae si llegó a 0).
	var primary := _primary_changes(group)
	var own_change: Vector2i = primary.get(player, Vector2i.ZERO)
	var join := _Join.new()
	var actor := get_actor(player, phase_event.alien_index)
	if actor != null and own_change.x < 0:
		actor.on_end(&"hitEnd", join.add())
		if not actor.info.is_alive():
			_hud.get_effects_hud(player).reset()
			actor.on_end(&"killEnd", join.add())
		actor.set_state(BattleAlienActor.State.HIT_ALTER)
	_hud.primary_stats_change(primary, join.add())
	await _wait_join(join, "cambios de PV y MP")
	var removed := _of_kind(group, BattleEvent.Kind.EFFECT_REMOVED)
	if not removed.is_empty():
		await _show_effects_gone(_notices(removed))
	var animated := await _secondary_stats_change(_secondary_changes(group))
	if animated:
		await _wait(HOLD_AFTER_STATS)
	_hud.set_stats_visibility(1, false)
	_hud.set_stats_visibility(2, false)


## BattleState_Attack: cartel, animación de ataque y, en el impacto, golpe o esquiva.
func _attack(skill_event: BattleEvent, outcome: Array[BattleEvent]) -> void:
	var player := skill_event.player
	var attacker := get_actor(player, skill_event.alien_index)
	var skill := _skill_of(skill_event)
	attacker.info.mp = skill_event.get_value("mp", attacker.info.mp)
	await _show_skill(skill, player, attacker.info.data)
	var join := _Join.new()
	attacker.on_end(&"attackEnd", join.add())
	if skill != null and skill.mp_cost > 0:
		_hud.animate_mp_bar(player, join.add())
	var impact_done := join.add()
	attacker.on_impact(func() -> void:
		_attack_impact(player, outcome, join)
		impact_done.call())
	attacker.show_attack(_skill_number(player, skill_event.alien_index, skill), skill)
	await _wait_join(join, "ataque")
	await _wait(HOLD_AFTER_ACTION)


## ShowHit / ShowMiss: en el impacto del ataque.
func _attack_impact(attacker_player: int, outcome: Array[BattleEvent], join: _Join) -> void:
	var result: BattleEvent = outcome[0] if not outcome.is_empty() else null
	var victim_player := BattleState.opponent_of(attacker_player)
	var victim := get_actor(victim_player, result.alien_index) if result != null else get_active_actor(victim_player)
	if victim == null:
		return
	if result != null and result.kind == BattleEvent.Kind.ATTACK_HIT:
		var damage: int = result.get_value("damage", 0)
		victim.info.hp = result.get_value("hp", maxi(victim.info.hp - damage, 0))
		_hud.effects_displayer.show_attack_hit(victim_player, -damage, result.get_value("critical", false), join.add())
		victim.on_end(&"hitEnd", join.add())
		if not victim.info.is_alive():
			_hud.get_effects_hud(victim_player).reset()
			victim.on_end(&"killEnd", join.add())
		victim.set_state(BattleAlienActor.State.HIT)
		_hud.animate_hp_bar(victim_player, join.add())
	else:
		_hud.effects_displayer.show_attack_dodged(victim_player, join.add())
		victim.on_end(&"missEnd", join.add())
		victim.set_state(BattleAlienActor.State.DODGE)


## BattleState_Defense: cartel, pose de defensa y barra de MP.
func _defense(skill_event: BattleEvent) -> void:
	var player := skill_event.player
	var actor := get_actor(player, skill_event.alien_index)
	var skill := _skill_of(skill_event)
	actor.info.mp = skill_event.get_value("mp", actor.info.mp)
	await _show_skill(skill, player, actor.info.data)
	actor.set_state(BattleAlienActor.State.DEFENSE)
	if skill != null and skill.mp_cost > 0:
		var join := _Join.new()
		_hud.animate_mp_bar(player, join.add())
		await _wait_join(join, "barra de MP")
	await _wait(HOLD_AFTER_ACTION)


## BattleState_UpdateItemEffects: los efectos de un objeto sobre el alien elegido. Si no está en
## combate, se ven en su opción del menú de aliens.
func _item_effects(phase_event: BattleEvent, group: Array[BattleEvent]) -> void:
	var player := phase_event.player
	var target := phase_event.alien_index
	var on_field := target == _hud.get_active_index(player)
	# Los menús del HUD solo son del jugador 1 cuando juega con él (la IA nunca usó objetos en el
	# original; aquí solo el de emergencia, siempre sobre su alien en combate).
	var with_menus := player == 1 and _local_player
	_apply_values(group)
	if with_menus:
		_hud.set_up_for_item_effects(on_field)
	var applied := _of_kind(group, BattleEvent.Kind.EFFECT_APPLIED)
	if not applied.is_empty():
		if on_field:
			await _show_new_effects(_notices(applied))
		elif with_menus:
			var join := _Join.new()
			_hud.show_fx_on_alien_option(join.add())
			await _wait_join(join, "efecto del objeto en el menú")
	var acted: Array[BattleEvent] = []
	for event: BattleEvent in applied:
		if event.get_value("acted", false):
			acted.append(event)
	if on_field and not acted.is_empty():
		await _show_effects_hit(_notices(acted))
	if on_field or with_menus:
		var primary: Vector2i = _primary_changes(group).get(player, Vector2i.ZERO)
		var join := _Join.new()
		_hud.primary_stats_change_by_item(player, target, primary, on_field, join.add())
		await _wait_join(join, "cambios de PV y MP del objeto")
	var removed := _of_kind(group, BattleEvent.Kind.EFFECT_REMOVED)
	if on_field and not removed.is_empty():
		await _show_effects_gone(_notices(removed))
	if on_field or with_menus:
		var secondary: Vector3i = _secondary_changes(group).get(player, Vector3i.ZERO)
		var join := _Join.new()
		_hud.secondary_stats_change_by_item(player, target, secondary, on_field, join.add())
		await _wait_join(join, "cambios de stats del objeto")
	await _wait(HOLD_AFTER_STATS)
	_hud.set_stats_visibility(1, false)
	_hud.set_stats_visibility(2, false)
	if with_menus:
		var join := _Join.new()
		_hud.hide_aliens_menu(on_field, join.add())
		await _wait_join(join, "salida del menú de aliens")


## BattleState_Swap: el alien que está sale (si sigue vivo) y entra el nuevo.
func _swap(event: BattleEvent) -> void:
	var player := event.player
	var from: int = event.get_value("from", _hud.get_active_index(player))
	_hud.set_swaps_visibility(1, true)
	_hud.set_swaps_visibility(2, true)
	var current := get_actor(player, from)
	if current != null and current.info.is_alive() and current.is_on_stage():
		var exit_join := _Join.new()
		current.on_end(&"outEnd", exit_join.add())
		current.set_state(BattleAlienActor.State.EXIT)
		await _wait_join(exit_join, "salida del alien")
	var next := get_actor(player, event.alien_index)
	var enter_join := _Join.new()
	next.on_end(&"enterEnd", enter_join.add())
	next.set_state(BattleAlienActor.State.ENTER)
	# Battle.SwapCompleted.
	_hud.set_active_alien(player, event.alien_index)
	_hud.set_up_alien_info(player)
	_hud.update_swap_aliens(player)
	_hud.get_effects_hud(player).set_current_effects(next.info.state_effects)
	await _wait_join(enter_join, "entrada del alien")


## BattleState_EndTurn: el marcador sale y pasa 1 s (lo que dure más).
func _end_turn(event: BattleEvent) -> void:
	var join := _Join.new()
	_wait_marker(event.player, &"wristOutOver", join.add())
	_timer_task(join, END_TURN_TIME)
	_hud.get_alien_marker(event.player).goto_and_play(&"out")
	await _wait_join(join, "salida del marcador de turno")


## Battle.BattleIsOver: se apaga la música, se oculta el HUD y, si ganó el jugador, suena la de
## las pantallas.
func _battle_over(event: BattleEvent) -> void:
	_finished = true
	AudioManager.stop_music()
	_hud.hide_view()
	var winner: int = event.get_value("winner", event.player)
	if winner == 1:
		AudioManager.play_music(&"MusicScreens")
	battle_shown.emit(winner)

#endregion


#region HUD

func _show_skill(skill: SkillData, player: int, alien: AlienData) -> void:
	if skill == null:
		return
	var join := _Join.new()
	_hud.skill_displayer.show_skill(skill, player, alien, join.add())
	await _wait_join(join, "cartel de la habilidad")


func _show_new_effects(notices: Array[EffectsDisplayer.Notice]) -> void:
	var join := _Join.new()
	_hud.effects_displayer.show_new_effects(notices, join.add())
	await _wait_join(join, "efectos nuevos")


func _show_effects_hit(notices: Array[EffectsDisplayer.Notice]) -> void:
	var join := _Join.new()
	_hud.effects_displayer.show_effects_hit(notices, join.add())
	await _wait_join(join, "efectos que actúan")


func _show_effects_gone(notices: Array[EffectsDisplayer.Notice]) -> void:
	var join := _Join.new()
	_hud.effects_displayer.show_effects_gone(notices, join.add())
	await _wait_join(join, "efectos que se van")


## SecondaryStatsChange. Devuelve true si hubo algo que animar.
func _secondary_stats_change(changes: Dictionary[int, Vector3i]) -> bool:
	var result := [false]
	var join := _Join.new()
	var done := join.add()
	_hud.secondary_stats_change(changes, func(animated: bool = false) -> void:
		result[0] = animated
		done.call())
	await _wait_join(join, "cambios de stats")
	return result[0]


func _on_idle_refresh(player: int) -> void:
	var actor := get_active_actor(player)
	if actor != null:
		actor.refresh_idle()


func _on_marker_event(event_name: StringName, player: int) -> void:
	var waiting: Array[Array] = []
	var remaining: Array[Array] = []
	for waiter: Array in _marker_waiters:
		if waiter[0] == player and waiter[1] == event_name:
			waiting.append(waiter)
		else:
			remaining.append(waiter)
	_marker_waiters = remaining
	for waiter: Array in waiting:
		# La espera puede no existir ya si el vigilante la dio por terminada.
		var callback := waiter[2] as Callable
		if callback.is_valid():
			callback.call()


func _wait_marker(player: int, event_name: StringName, callback: Callable) -> void:
	_marker_waiters.append([player, event_name, callback])

#endregion


#region Valores de los eventos

## Copia en el HUD los valores de los eventos (PV, MP, stats y listas de efectos) y hace lo que el
## original hacía al aplicar algunos efectos (Atrapado cambia los botones de cambio; Revivir los
## actualiza).
func _apply_values(events: Array[BattleEvent]) -> void:
	var touched: Dictionary[Vector2i, bool] = {}
	for event: BattleEvent in events:
		var info := _hud.get_alien(event.player, event.alien_index)
		if info == null:
			continue
		match event.kind:
			BattleEvent.Kind.VITALS_CHANGED:
				info.hp = event.get_value("hp", info.hp)
				info.mp = event.get_value("mp", info.mp)
			BattleEvent.Kind.ATTRIBUTES_CHANGED:
				info.strength = event.get_value("strength", info.strength)
				info.defense = event.get_value("defense", info.defense)
				info.agility = event.get_value("agility", info.agility)
			BattleEvent.Kind.ATTACK_HIT:
				info.hp = event.get_value("hp", info.hp)
			BattleEvent.Kind.EFFECT_APPLIED:
				if event.get_value("listed", false):
					_effect_list(event.player, event.alien_index).append(event.get_value("effect"))
					touched[Vector2i(event.player, event.alien_index)] = true
			BattleEvent.Kind.EFFECT_REMOVED:
				_effect_list(event.player, event.alien_index).erase(event.get_value("effect"))
				touched[Vector2i(event.player, event.alien_index)] = true
	for key: Vector2i in touched:
		_refresh_effect_flags(key.x, key.y)
	for event: BattleEvent in events:
		var effect_id: StringName = event.get_value("effect", &"")
		if effect_id == BattleHud.TRAPPED_EFFECT:
			if event.kind == BattleEvent.Kind.EFFECT_APPLIED and event.get_value("acted", false):
				_hud.update_swap_aliens_trapped(event.player, true)
			elif event.kind == BattleEvent.Kind.EFFECT_REMOVED:
				_hud.update_swap_aliens_trapped(event.player, false)
		elif effect_id == &"Revive" and event.kind == BattleEvent.Kind.EFFECT_APPLIED:
			_hud.update_swap_aliens(event.player)


func _effect_list(player: int, index: int) -> Array:
	var lists: Array = _effect_lists[player - 1]
	while lists.size() <= index:
		lists.append([])
	return lists[index]


## Estados, estado negativo y atrapado de un alien según su lista de efectos.
func _refresh_effect_flags(player: int, index: int) -> void:
	var info := _hud.get_alien(player, index)
	if info == null:
		return
	info.state_effects.clear()
	info.negative_state = false
	info.trapped = false
	for effect_id: StringName in _effect_list(player, index):
		var data := AlienRegistry.get_effect(effect_id)
		if data == null:
			continue
		if data.is_state_effect:
			info.state_effects.append(effect_id)
		if data.is_negative_state():
			info.negative_state = true
		if effect_id == BattleHud.TRAPPED_EFFECT:
			info.trapped = true


## Las listas de efectos de todos los aliens, del estado de la pelea.
func _rebuild_effect_lists() -> void:
	for player: int in [1, 2]:
		var lists: Array = []
		for alien: BattleAlien in _state.get_side(player).aliens:
			var ids: Array = []
			for effect: BattleEffect in alien.effects:
				ids.append(effect.get_id())
			lists.append(ids)
		_effect_lists[player - 1] = lists


## Cambios de PV y MP por jugador: Vector2i(PV, MP).
static func _primary_changes(events: Array[BattleEvent]) -> Dictionary[int, Vector2i]:
	var changes: Dictionary[int, Vector2i] = {}
	for event: BattleEvent in events:
		if event.kind != BattleEvent.Kind.VITALS_CHANGED:
			continue
		var hp_delta: int = event.get_value("hp_delta", 0)
		var mp_delta: int = event.get_value("mp_delta", 0)
		var total: Vector2i = changes.get(event.player, Vector2i.ZERO)
		changes[event.player] = total + Vector2i(hp_delta, mp_delta)
	return changes


## Cambios de FUERZA, DEFENSA y AGILIDAD por jugador.
static func _secondary_changes(events: Array[BattleEvent]) -> Dictionary[int, Vector3i]:
	var changes: Dictionary[int, Vector3i] = {}
	for event: BattleEvent in events:
		if event.kind != BattleEvent.Kind.ATTRIBUTES_CHANGED:
			continue
		var strength_delta: int = event.get_value("strength_delta", 0)
		var defense_delta: int = event.get_value("defense_delta", 0)
		var agility_delta: int = event.get_value("agility_delta", 0)
		var total: Vector3i = changes.get(event.player, Vector3i.ZERO)
		changes[event.player] = total + Vector3i(strength_delta, defense_delta, agility_delta)
	return changes


static func _of_kind(events: Array[BattleEvent], kind: BattleEvent.Kind) -> Array[BattleEvent]:
	var result: Array[BattleEvent] = []
	for event: BattleEvent in events:
		if event.kind == kind:
			result.append(event)
	return result


## Avisos para el EffectsDisplayer: el efecto de cada evento y el jugador de su alien.
static func _notices(events: Array[BattleEvent]) -> Array[EffectsDisplayer.Notice]:
	var notices: Array[EffectsDisplayer.Notice] = []
	for event: BattleEvent in events:
		var data := AlienRegistry.get_effect(event.get_value("effect", &""))
		if data != null:
			notices.append(EffectsDisplayer.Notice.new(data, event.player))
	return notices


func _skill_of(skill_event: BattleEvent) -> SkillData:
	var alien := _state.get_side(skill_event.player).aliens[skill_event.alien_index]
	return alien.get_skill(skill_event.get_value("skill", &""))


## Número de la habilidad entre las de su tipo que tiene el alien (Skill.skillNumber): elige la
## animación attack1…attack4.
func _skill_number(player: int, index: int, skill: SkillData) -> int:
	if skill == null:
		return 1
	var number := 0
	for known: SkillData in _state.get_side(player).aliens[index].skills:
		if known.kind == skill.kind:
			number += 1
			if known.id == skill.id:
				return number
	return 1

#endregion


#region Esperas

## Espera [param seconds] segundos del juego (con Engine.time_scale).
func _wait(seconds: float) -> void:
	var timer := _make_timer(seconds, false)
	await timer.timeout
	timer.queue_free()


## Añade a [param join] una espera de [param seconds] segundos.
func _timer_task(join: _Join, seconds: float) -> void:
	var done := join.add()
	var timer := _make_timer(seconds, false)
	timer.timeout.connect(func() -> void:
		timer.queue_free()
		done.call())


## Espera a que termine todo lo de [param join]; si tarda demasiado (algo no avisó de su final),
## sigue adelante y lo apunta en el registro.
func _wait_join(join: _Join, what: String) -> void:
	if join.arm():
		return
	var watchdog := _make_timer(WATCHDOG_TIME, true)
	watchdog.timeout.connect(func() -> void:
		if not join.is_done():
			GameLog.warning("BattlePresenter: «%s» no terminó en %d s; la pelea sigue. %s" % [what, int(WATCHDOG_TIME), _describe_actors()])
			join.force())
	await join.completed
	watchdog.queue_free()


## Estado de los aliens en combate, para los avisos del vigilante.
func _describe_actors() -> String:
	var parts: PackedStringArray = []
	for player: int in [1, 2]:
		var actor := get_active_actor(player)
		if actor == null:
			continue
		parts.append("J%d: estado %s, animación %s, fotograma %d de %d, en escena %s" % [player, BattleAlienActor.State.keys()[actor.get_state()], actor.view.get_label(), actor.view.get_frame(), actor.view.get_frame_count(), actor.is_on_stage()])
	return "; ".join(parts)


func _make_timer(seconds: float, real_time: bool) -> Timer:
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = maxf(seconds, 0.001)
	timer.ignore_time_scale = real_time
	add_child(timer)
	timer.start()
	return timer


## Espera varias cosas a la vez: cada [method add] da una función que avisa de que una terminó.
class _Join:
	extends RefCounted
	signal completed
	var _pending: int = 0
	var _armed: bool = false
	var _done: bool = false

	func add() -> Callable:
		_pending += 1
		return _task_done

	## Ya no se añaden más. Devuelve true si todo terminó.
	func arm() -> bool:
		_armed = true
		return _check()

	func is_done() -> bool:
		return _done

	## Da por terminado lo que falte.
	func force() -> void:
		if not _done:
			_done = true
			completed.emit()

	func _task_done(_first: Variant = null, _second: Variant = null) -> void:
		_pending -= 1
		_check()

	func _check() -> bool:
		if _done:
			return true
		if _armed and _pending <= 0:
			_done = true
			completed.emit()
			return true
		return false

#endregion
