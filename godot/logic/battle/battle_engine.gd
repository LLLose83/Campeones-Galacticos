class_name BattleEngine
extends RefCounted
## Las reglas del combate: la máquina de estados del original (Battle y BattleState_*), sin vista
## ni esperas (DISEÑO §6; D-025, D-040).
##
## Resuelve cada paso al instante y deja en una lista los eventos que la escena tiene que mostrar.
## Cuando alguien tiene que decidir, se detiene con una petición (ActionRequest) que lleva todas las
## acciones válidas; la decisión se entrega con [method submit].
##
## [codeblock]
## var engine := BattleEngine.new(setup)
## engine.start()
## while not engine.is_finished():
##     var request := engine.get_pending_request()  # quién decide y entre qué opciones
##     engine.submit(request.options[0])
##     for event: BattleEvent in engine.take_events():
##         print(event)
## var result := engine.get_result()
## [/codeblock]
##
## En el juego no se usa directamente: BattleRunner lo conecta con el InputProvider de cada
## jugador. El azar sale de BattleState.rng y se consume en el mismo orden que el original; la IA
## usa otro generador, así que con la misma semilla y las mismas decisiones la pelea se repite
## igual.

## Pasos de la máquina de estados (los BattleState_* del original).
enum Step {
	BEGIN_TURN, ## Empieza el turno del jugador activo.
	DEFEATED_ALIEN, ## Su alien cayó en el turno del rival: elige el siguiente.
	EFFECTS_1, ## Inicio del turno (STATE_UPDATE_EFFECTS_1).
	EFFECTS_2, ## Antes del menú (STATE_UPDATE_EFFECTS_2).
	ACTION_MENU, ## Espera la acción.
	ATTACK,
	DEFENSE,
	ITEM,
	ITEM_EFFECTS, ## Efectos del objeto (STATE_UPDATE_ITEM_EFFECTS).
	SWAP,
	EFFECTS_3, ## Tras la acción: gasta una acción (STATE_UPDATE_EFFECTS_3).
	EFFECTS_4, ## Fin del turno (STATE_UPDATE_EFFECTS_4).
	DEFEATED_ALIEN_2, ## Su alien cayó por sus propios efectos: elige el siguiente.
	END_TURN, ## Pasa el turno al rival.
	FINISHED, ## La pelea terminó.
}

## Estado de la pelea. Lo pueden leer la interfaz y la IA; solo lo cambia este objeto.
var state: BattleState

var _step: Step = Step.BEGIN_TURN
var _previous_step: Step = Step.BEGIN_TURN
var _started: bool = false
var _events: Array[BattleEvent] = []
var _request: ActionRequest = null
## Opción de la petición actual que usa el objeto de emergencia (D-015), o null.
var _emergency_action: PlayerAction = null
var _chosen_skill: SkillData = null
## Efectos de la habilidad usada, que se procesan en el siguiente momento de efectos
## (SetNewEffectsToProcess del original).
var _pending_effects: Array[BattleEffect] = []
var _item: ItemData = null
var _item_target: int = -1
var _item_is_free: bool = false
var _item_effects: Array[BattleEffect] = []
var _swap_player: int = 1
var _swap_index: int = 0
var _swap_reason: StringName = BattleEvent.SWAP_VOLUNTARY
var _result: BattleResult = null


func _init(setup: BattleSetup) -> void:
	state = BattleState.create(setup)


#region API

## Empieza la pelea: el jugador 1 tiene el primer turno.
func start() -> void:
	if _started:
		return
	_started = true
	_emit(BattleEvent.Kind.BATTLE_STARTED, 0, -1, {
		"active_1": state.side_1.active_index,
		"active_2": state.side_2.active_index,
	})
	_set_step(Step.BEGIN_TURN)
	_run()


## La petición que espera una decisión, o null.
func get_pending_request() -> ActionRequest:
	return _request


## Entrega la decisión de la petición pendiente y sigue la pelea hasta la siguiente decisión o el
## final. Devuelve false, sin cambiar nada, si no hay petición o la acción no es una de sus
## opciones.
func submit(action: PlayerAction) -> bool:
	if _request == null:
		GameLog.warning("BattleEngine: acción sin petición pendiente: %s" % action)
		return false
	if not _request.allows(action):
		GameLog.warning("BattleEngine: acción no permitida en esta petición: %s" % action)
		return false
	var request := _request
	_request = null
	if request.kind == ActionRequest.Kind.CHOOSE_REPLACEMENT:
		_start_swap(state.active_player, action.team_index, BattleEvent.SWAP_REPLACEMENT)
	else:
		_apply_action(action)
	_emergency_action = null
	_run()
	return true


## Devuelve los eventos producidos desde la última llamada y los quita de la lista.
func take_events() -> Array[BattleEvent]:
	var events := _events
	_events = []
	return events


func has_events() -> bool:
	return not _events.is_empty()


func is_started() -> bool:
	return _started


func is_finished() -> bool:
	return _step == Step.FINISHED


## Resultado de la pelea, o null si no ha terminado.
func get_result() -> BattleResult:
	return _result


## Paso actual de la máquina de estados (para pruebas y depuración).
func get_step() -> Step:
	return _step

#endregion

#region Máquina de estados

func _set_step(next: Step) -> void:
	_previous_step = _step
	_step = next


## Avanza hasta que haga falta una decisión o termine la pelea.
func _run() -> void:
	while _request == null and _step != Step.FINISHED:
		match _step:
			Step.BEGIN_TURN:
				_begin_turn()
			Step.DEFEATED_ALIEN, Step.DEFEATED_ALIEN_2:
				_defeated_alien()
			Step.EFFECTS_1:
				_effects_phase(EffectData.Phase.E1)
			Step.EFFECTS_2:
				_effects_phase(EffectData.Phase.E2)
			Step.ACTION_MENU:
				_action_menu()
			Step.ATTACK:
				_attack()
			Step.DEFENSE:
				_defense()
			Step.ITEM:
				_use_item()
			Step.ITEM_EFFECTS:
				_item_effects_phase()
			Step.SWAP:
				_swap()
			Step.EFFECTS_3:
				_effects_phase(EffectData.Phase.E3)
			Step.EFFECTS_4:
				_effects_phase(EffectData.Phase.E4)
			Step.END_TURN:
				_end_turn()


## BattleState_BeginTurn.
func _begin_turn() -> void:
	state.turn += 1
	state.items_used_this_turn.clear()
	state.actions_left = 1
	var alien := state.get_active_alien()
	_emit(BattleEvent.Kind.TURN_STARTED, state.active_player, alien.index, {"turn": state.turn})
	_set_step(Step.EFFECTS_1 if alien.is_alive() else Step.DEFEATED_ALIEN)


## BattleState_DefeatedAlien: si le quedan aliens, su dueño elige cuál entra; si no, se acaba.
func _defeated_alien() -> void:
	var side := state.get_active_side()
	if not side.has_alive_aliens():
		_finish()
		return
	var options: Array[PlayerAction] = []
	for alien: BattleAlien in side.aliens:
		if alien.is_alive():
			options.append(PlayerAction.swap(alien.index))
	_request = ActionRequest.new(ActionRequest.Kind.CHOOSE_REPLACEMENT, state.active_player, options)


## BattleState_ActionMenu.
func _action_menu() -> void:
	_request = ActionRequest.new(ActionRequest.Kind.CHOOSE_ACTION, state.active_player, _build_action_options())


## Aplica la acción elegida en el menú (Battle.AlienUsedSkill, AlienUsedItem y SwapAlien).
func _apply_action(action: PlayerAction) -> void:
	var side := state.get_active_side()
	var alien := side.get_active_alien()
	match action.kind:
		PlayerAction.Kind.ATTACK, PlayerAction.Kind.DEFEND:
			_chosen_skill = alien.get_skill(action.skill_id)
			if _chosen_skill.mp_cost > 0:
				alien.mp -= _chosen_skill.mp_cost
			_emit(BattleEvent.Kind.SKILL_USED, alien.player, alien.index, {
				"skill": _chosen_skill.id,
				"attack": _chosen_skill.is_attack(),
				"mp_cost": _chosen_skill.mp_cost,
				"mp": alien.mp,
			})
			_set_step(Step.ATTACK if action.kind == PlayerAction.Kind.ATTACK else Step.DEFENSE)
		PlayerAction.Kind.USE_ITEM:
			_item_is_free = _emergency_action != null and action.equals(_emergency_action)
			_item = side.emergency_item if _item_is_free else AlienRegistry.get_item(action.item_id)
			_item_target = action.team_index
			_set_step(Step.ITEM)
		PlayerAction.Kind.SWAP:
			_start_swap(side.player, action.team_index, BattleEvent.SWAP_VOLUNTARY)
		PlayerAction.Kind.PASS:
			_emit(BattleEvent.Kind.TURN_PASSED, side.player, alien.index)
			_set_step(Step.EFFECTS_3)


## BattleState_Attack: acierto, efectos de la habilidad, crítico y daño (DISEÑO §5.4). El orden en
## que se consume el azar es el del original.
func _attack() -> void:
	var attacker := state.get_active_alien()
	var victim := state.get_enemy_alien()
	var formulas := state.formulas
	var evasion := formulas.evasion_chance(attacker.get_agility(), victim.get_agility())
	if state.rng.random() > evasion:
		_pending_effects = _create_skill_effects(_chosen_skill)
		var critical := state.rng.random() < formulas.critical_chance(attacker.get_agility(), victim.get_agility())
		var damage := formulas.attack_damage(attacker.get_strength(), attacker.level, victim.get_defense(), _chosen_skill.power, critical, victim.damage_reduction)
		victim.hp -= damage
		_emit(BattleEvent.Kind.ATTACK_HIT, victim.player, victim.index, {
			"damage": damage,
			"critical": critical,
			"hp": victim.hp,
		})
		if not victim.is_alive():
			_emit(BattleEvent.Kind.ALIEN_DEFEATED, victim.player, victim.index)
	else:
		_emit(BattleEvent.Kind.ATTACK_MISSED, victim.player, victim.index)
	if state.get_enemy_side().has_alive_aliens():
		_set_step(Step.EFFECTS_3)
	else:
		_finish()


## BattleState_Defense: la reducción de daño de la defensa y los efectos de la habilidad.
func _defense() -> void:
	_pending_effects = []
	var reduction := AlienRegistry.get_effect(BattleEffect.DAMAGE_REDUCTION_ID)
	if reduction != null:
		var power := As3Math.to_int(_chosen_skill.power)
		_pending_effects.append(BattleEffect.create(reduction, power, 100, 0, 0, BattleEffect.Source.SKILL, state))
	else:
		GameLog.error("BattleEngine: no existe el efecto %s; la defensa no reduce el daño." % BattleEffect.DAMAGE_REDUCTION_ID)
	_pending_effects.append_array(_create_skill_effects(_chosen_skill))
	_set_step(Step.EFFECTS_3)


## BattleState_Item: registra el uso, crea los efectos, gasta una unidad y sigue con sus efectos o
## con su comportamiento especial (Omnitrix y Prototecnología).
func _use_item() -> void:
	var side := state.get_active_side()
	state.items_used_this_turn.append(_item.id)
	side.items_used.append(_item.id)
	_emit(BattleEvent.Kind.ITEM_USED, side.player, _item_target, {"item": _item.id, "emergency": _item_is_free})
	var effects: Array[BattleEffect] = []
	for application: EffectApplicationData in _item.effects:
		if application != null and application.effect != null:
			effects.append(BattleEffect.from_application(application, BattleEffect.Source.ITEM, state))
	if not _item_is_free:
		side.inventory.use(_item.id)
	if not effects.is_empty():
		_item_effects = effects
		_set_step(Step.ITEM_EFFECTS)
		return
	match _item.special:
		ItemData.Special.SWITCH_ALIEN:
			_start_swap(side.player, _item_target, BattleEvent.SWAP_ITEM)
		ItemData.Special.SWITCH_OPPONENT_ALIEN:
			var enemy_side := state.get_enemy_side()
			_start_swap(enemy_side.player, _random_other_alive(enemy_side), BattleEvent.SWAP_ENEMY_ITEM)
		_:
			_set_step(Step.ACTION_MENU)


## Battle.SwapAlien.
func _start_swap(player: int, team_index: int, reason: StringName) -> void:
	_swap_player = player
	_swap_index = team_index
	_swap_reason = reason
	_set_step(Step.SWAP)


## BattleState_Swap: el siguiente paso depende de dónde vino el cambio.
func _swap() -> void:
	var side := state.get_side(_swap_player)
	var from := side.active_index
	side.active_index = _swap_index
	_emit(BattleEvent.Kind.ALIEN_SWAPPED, _swap_player, _swap_index, {"from": from, "reason": _swap_reason})
	match _previous_step:
		Step.ACTION_MENU:
			_set_step(Step.EFFECTS_3)
		Step.DEFEATED_ALIEN_2:
			_set_step(Step.END_TURN)
		_:
			# Tras una derrota al empezar el turno (el alien nuevo actúa ya, sin E1 ni E2) o tras
			# un objeto.
			_set_step(Step.ACTION_MENU)


## BattleState_EndTurn.
func _end_turn() -> void:
	var alien := state.get_active_alien()
	if not alien.is_alive():
		_set_step(Step.DEFEATED_ALIEN_2)
		return
	_emit(BattleEvent.Kind.TURN_ENDED, state.active_player, alien.index)
	state.active_player = BattleState.opponent_of(state.active_player)
	_set_step(Step.BEGIN_TURN)


## Battle.BattleIsOver.
func _finish() -> void:
	_result = BattleResult.new()
	_result.winner = 1 if state.side_1.has_alive_aliens() else 2
	_result.turns = state.turn
	_result.xp_bonus = state.xp_bonus
	_result.gold_bonus = state.gold_bonus
	_result.team_size_1 = state.side_1.aliens.size()
	_result.team_size_2 = state.side_2.aliens.size()
	_result.alive_1 = state.side_1.count_alive()
	_result.alive_2 = state.side_2.count_alive()
	_request = null
	_emergency_action = null
	_pending_effects = []
	_emit(BattleEvent.Kind.BATTLE_ENDED, _result.winner, -1, {"winner": _result.winner})
	_set_step(Step.FINISHED)

#endregion

#region Efectos

## BattleState_UpdateEffects: un momento de efectos del alien activo del jugador en turno.
func _effects_phase(phase: EffectData.Phase) -> void:
	var active := state.get_active_alien()
	var enemy := state.get_enemy_alien()
	if phase == EffectData.Phase.E3:
		state.actions_left -= 1
	_emit(BattleEvent.Kind.EFFECTS_PHASE, active.player, active.index, {"phase": phase})
	var before_1 := _Snapshot.of(state.side_1.get_active_alien())
	var before_2 := _Snapshot.of(state.side_2.get_active_alien())
	var before_active := before_1 if active.player == 1 else before_2

	# CheckNewEffects: los efectos de la acción, si llegan a aplicarse.
	var new_effects: Array[BattleEffect] = []
	for effect: BattleEffect in _pending_effects:
		effect.setup(active, enemy)
		if effect.targets_self() or enemy.is_alive():
			if effect.behavior.does_effect(effect, state):
				effect.behavior.calculate(effect, state)
				new_effects.append(effect)
	_pending_effects = []

	# ApplyAffects.
	var acted: Array[bool] = []
	for effect: BattleEffect in new_effects:
		acted.append(effect.check_affect(phase, state))
	var gone: Array[BattleEffect] = []
	var gone_reasons: Array[StringName] = []
	_take_wiped(active.effects, gone, gone_reasons)
	_take_wiped(enemy.effects, gone, gone_reasons)
	var triggered: Array[BattleEffect] = []
	for effect: BattleEffect in active.effects.duplicate():
		if effect.check_affect(phase, state):
			triggered.append(effect)
	for i: int in range(active.effects.size() - 1, -1, -1):
		var effect := active.effects[i]
		effect.check_consumption(phase, state)
		if effect.hits <= 0:
			active.effects.remove_at(i)
			gone.append(effect)
			gone_reasons.append(BattleEvent.REASON_EXPIRED)
	for effect: BattleEffect in new_effects:
		if not effect.is_immediate():
			(active if effect.targets_self() else enemy).effects.append(effect)
		effect.shown = true

	# Eventos, en el orden en que los muestra el original.
	for i: int in new_effects.size():
		_emit_effect_applied(new_effects[i], acted[i])
	for effect: BattleEffect in triggered:
		_emit(BattleEvent.Kind.EFFECT_TRIGGERED, effect.target.player, effect.target.index, {
			"effect": effect.get_id(),
			"power": effect.calculated_power,
		})
	_emit_vitals(state.side_1.get_active_alien(), before_1)
	_emit_vitals(state.side_2.get_active_alien(), before_2)
	if active.hp < before_active.hp and not active.is_alive():
		_emit(BattleEvent.Kind.ALIEN_DEFEATED, active.player, active.index)
		# Como el original, aquí se comprueba si al rival le quedan aliens (nunca debería faltarle
		# ninguno). Si al jugador en turno no le quedan, se ve al final del turno.
		if not state.get_enemy_side().has_alive_aliens():
			_finish()
			return
	for i: int in gone.size():
		_emit(BattleEvent.Kind.EFFECT_REMOVED, gone[i].target.player, gone[i].target.index, {
			"effect": gone[i].get_id(),
			"reason": gone_reasons[i],
		})
	_emit_attributes(state.side_1.get_active_alien(), before_1)
	_emit_attributes(state.side_2.get_active_alien(), before_2)

	match phase:
		EffectData.Phase.E1:
			_set_step(Step.EFFECTS_2)
		EffectData.Phase.E2:
			_set_step(Step.ACTION_MENU)
		EffectData.Phase.E3:
			if state.actions_left > 0 and state.get_enemy_alien().is_alive():
				_set_step(Step.EFFECTS_2)
			else:
				_set_step(Step.EFFECTS_4)
		_:
			_set_step(Step.END_TURN)


## BattleState_UpdateItemEffects: los efectos de un objeto sobre el alien elegido. No descuentan
## turnos y no gastan la acción.
func _item_effects_phase() -> void:
	var side := state.get_active_side()
	var target := side.aliens[_item_target]
	var enemy := state.get_enemy_alien()
	_emit(BattleEvent.Kind.EFFECTS_PHASE, side.player, target.index, {"phase": EffectData.Phase.ITEM})
	var before := _Snapshot.of(target)
	var effects := _item_effects
	_item_effects = []
	for effect: BattleEffect in effects:
		# Como el original: también los efectos "al rival" de un objeto afectan al alien elegido.
		effect.setup(target, target)
		effect.behavior.calculate(effect, state)
	var acted: Array[bool] = []
	for effect: BattleEffect in effects:
		acted.append(effect.check_affect(EffectData.Phase.ITEM, state))
	var gone: Array[BattleEffect] = []
	var gone_reasons: Array[StringName] = []
	_take_wiped(target.effects, gone, gone_reasons)
	_take_wiped(enemy.effects, gone, gone_reasons)
	for effect: BattleEffect in effects:
		if not effect.is_immediate():
			(target if effect.targets_self() else enemy).effects.append(effect)
		effect.shown = true
	for i: int in effects.size():
		_emit_effect_applied(effects[i], acted[i])
	_emit_vitals(target, before)
	for i: int in gone.size():
		_emit(BattleEvent.Kind.EFFECT_REMOVED, gone[i].target.player, gone[i].target.index, {
			"effect": gone[i].get_id(),
			"reason": gone_reasons[i],
		})
	_emit_attributes(target, before)
	_set_step(Step.ACTION_MENU)


## Crea los efectos de una habilidad (Skill.GenerateEffects).
func _create_skill_effects(skill: SkillData) -> Array[BattleEffect]:
	var effects: Array[BattleEffect] = []
	for application: EffectApplicationData in skill.effects:
		if application != null and application.effect != null:
			effects.append(BattleEffect.from_application(application, BattleEffect.Source.SKILL, state))
	return effects


## Quita de la lista los efectos anulados, del último al primero (CheckEffectsWiped).
static func _take_wiped(effects: Array[BattleEffect], gone: Array[BattleEffect], reasons: Array[StringName]) -> void:
	for i: int in range(effects.size() - 1, -1, -1):
		if effects[i].wiped:
			gone.append(effects[i])
			reasons.append(BattleEvent.REASON_WIPED)
			effects.remove_at(i)

#endregion

#region Opciones

## Acciones válidas del jugador en turno (lo que permiten los menús del HUD y la IA del original).
func _build_action_options() -> Array[PlayerAction]:
	var side := state.get_active_side()
	var alien := side.get_active_alien()
	var options: Array[PlayerAction] = []
	if not alien.is_blocked(PlayerAction.Kind.ATTACK):
		for skill: SkillData in alien.get_affordable_skills(SkillData.Kind.ATTACK):
			options.append(PlayerAction.attack(skill.id))
	if not alien.is_blocked(PlayerAction.Kind.DEFEND):
		for skill: SkillData in alien.get_affordable_skills(SkillData.Kind.DEFENSE):
			options.append(PlayerAction.defend(skill.id))
	var has_turn_action := not options.is_empty()
	for item_id: StringName in side.inventory.get_item_ids():
		if side.inventory.get_amount(item_id) <= 0:
			continue
		var item := AlienRegistry.get_item(item_id)
		if item == null or not _can_use_item(side, item):
			continue
		for target_index: int in _item_targets(side, item):
			options.append(PlayerAction.use_item(item.id, target_index))
	if not alien.is_blocked(PlayerAction.Kind.SWAP):
		for other: BattleAlien in side.aliens:
			if other.index != side.active_index and other.is_alive():
				options.append(PlayerAction.swap(other.index))
				has_turn_action = true
	_emergency_action = null
	if not has_turn_action:
		# D-015: sin ataque, defensa ni cambio posibles, el objeto de emergencia (gratis, una vez por
		# turno) y, como red de seguridad, pasar el turno.
		var emergency := side.emergency_item
		if emergency != null and not state.items_used_this_turn.has(emergency.id) and _item_accepts(emergency, alien):
			var action := PlayerAction.use_item(emergency.id, side.active_index)
			if not _has_option(options, action):
				options.append(action)
				_emergency_action = action
		options.append(PlayerAction.pass_turn())
	return options


## Battle.CanItemBeUsed, con los límites y los requisitos de los datos.
func _can_use_item(side: BattleSide, item: ItemData) -> bool:
	match item.use_limit:
		ItemData.UseLimit.ONCE_PER_TURN:
			if state.items_used_this_turn.has(item.id):
				return false
		ItemData.UseLimit.ONCE_PER_BATTLE:
			if side.items_used.has(item.id):
				return false
	match item.special:
		ItemData.Special.SWITCH_ALIEN:
			return side.count_alive() > 1
		ItemData.Special.SWITCH_OPPONENT_ALIEN:
			return state.get_side(BattleState.opponent_of(side.player)).count_alive() > 1
	return true


## Aliens del equipo sobre los que se puede usar el objeto (menú de aliens del HUD del original).
## Los que no se eligen se usan sobre el alien en combate.
func _item_targets(side: BattleSide, item: ItemData) -> Array[int]:
	var targets: Array[int] = []
	if not item.targetable:
		if _item_accepts(item, side.get_active_alien()):
			targets.append(side.active_index)
		return targets
	for alien: BattleAlien in side.aliens:
		if item.special == ItemData.Special.SWITCH_ALIEN:
			if alien.is_alive() and alien.index != side.active_index:
				targets.append(alien.index)
		elif _item_accepts(item, alien):
			targets.append(alien.index)
	return targets


## true si todos los efectos del objeto aceptan a ese alien como objetivo (vivo, salvo Revivir, que
## pide uno derrotado, y Purify, que pide un estado negativo).
func _item_accepts(item: ItemData, alien: BattleAlien) -> bool:
	if item.effects.is_empty():
		return alien.is_alive()
	for application: EffectApplicationData in item.effects:
		if application == null or application.effect == null:
			continue
		if not EffectBehaviors.get_behavior(application.effect.behavior).accepts_item_target(alien, state):
			return false
	return true


## Battle.GetRandomAlienIndex: un alien vivo al azar que no sea el que está en combate.
func _random_other_alive(side: BattleSide) -> int:
	var candidates: Array[int] = []
	for alien: BattleAlien in side.aliens:
		if alien.index != side.active_index and alien.is_alive():
			candidates.append(alien.index)
	if candidates.is_empty():
		return side.active_index
	return candidates[state.rng.pick_index(candidates.size())]


static func _has_option(options: Array[PlayerAction], action: PlayerAction) -> bool:
	for option: PlayerAction in options:
		if option.equals(action):
			return true
	return false

#endregion

#region Eventos

func _emit(kind: BattleEvent.Kind, player: int = 0, alien_index: int = -1, values: Dictionary = {}) -> void:
	_events.append(BattleEvent.create(kind, player, alien_index, values))


func _emit_effect_applied(effect: BattleEffect, acted: bool) -> void:
	_emit(BattleEvent.Kind.EFFECT_APPLIED, effect.target.player, effect.target.index, {
		"effect": effect.get_id(),
		"from_item": effect.is_from_item(),
		"power": effect.calculated_power,
		"turns": effect.hits,
		"acted": acted,
		"listed": not effect.is_immediate(),
	})


func _emit_vitals(alien: BattleAlien, before: _Snapshot) -> void:
	if alien.hp == before.hp and alien.mp == before.mp:
		return
	_emit(BattleEvent.Kind.VITALS_CHANGED, alien.player, alien.index, {
		"hp": alien.hp,
		"mp": alien.mp,
		"hp_delta": alien.hp - before.hp,
		"mp_delta": alien.mp - before.mp,
	})


func _emit_attributes(alien: BattleAlien, before: _Snapshot) -> void:
	var strength := alien.get_strength()
	var defense := alien.get_defense()
	var agility := alien.get_agility()
	if strength == before.strength and defense == before.defense and agility == before.agility:
		return
	_emit(BattleEvent.Kind.ATTRIBUTES_CHANGED, alien.player, alien.index, {
		"strength": strength,
		"defense": defense,
		"agility": agility,
		"strength_delta": strength - before.strength,
		"defense_delta": defense - before.defense,
		"agility_delta": agility - before.agility,
	})

#endregion


## PV, MP y stats totales de un alien al empezar un momento de efectos (GetAliensCurrentStats).
class _Snapshot:
	extends RefCounted
	var hp: int = 0
	var mp: int = 0
	var strength: int = 0
	var defense: int = 0
	var agility: int = 0

	static func of(alien: BattleAlien) -> _Snapshot:
		var snapshot := _Snapshot.new()
		snapshot.hp = alien.hp
		snapshot.mp = alien.mp
		snapshot.strength = alien.get_strength()
		snapshot.defense = alien.get_defense()
		snapshot.agility = alien.get_agility()
		return snapshot
