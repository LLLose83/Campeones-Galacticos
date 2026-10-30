@abstract
class_name AIDecider
extends RefCounted
## La IA del original (AIPlayer.ChooseAction y ChooseNextAlien; DISEÑO §6.3) con la regla de
## emergencia de D-015.
##
## Con los PV y MP de su alien y los PV del rival elige los pesos de atacar y defender; luego sortea
## un número x: ataca si x < ataque, defiende si x < defensa y, si no, cambia al primer alien vivo.
## Si lo sorteado no es posible, vuelve a sortear. La habilidad se elige al azar entre las de ese
## tipo que puede pagar. Nunca usa objetos (B6).
##
## B5 · D-015: el original se quedaba sorteando para siempre si nada de lo que podía salir era
## posible. Aquí solo sortea si algo es posible; si no, cambia de alien si puede, luego defiende o
## ataca si puede, luego usa el objeto de emergencia (Amber Ogía) y, como último recurso, pasa el
## turno.
##
## Elige siempre una de las opciones de la petición, con su propio generador aleatorio.


## Pesos (ataque, defensa) de DISEÑO §6.3.
static func weights(own_hp: float, own_mp: float, enemy_hp: float, can_attack: bool) -> Vector2:
	if not can_attack:
		return Vector2(0.0, 0.6)
	if enemy_hp < 0.3:
		return Vector2(1.0, 0.0)
	if own_hp > 0.75:
		return Vector2(0.8, 1.0)
	if own_hp > 0.4:
		return Vector2(0.3, 1.0) if own_mp < 0.2 else Vector2(0.7, 0.9)
	return Vector2(0.8, 0.0)


## La acción de la IA para una petición.
static func choose(request: ActionRequest, state: BattleState, rng: SeededRng) -> PlayerAction:
	var swaps := request.options_of_kind(PlayerAction.Kind.SWAP)
	if request.kind == ActionRequest.Kind.CHOOSE_REPLACEMENT:
		# ChooseNextAlien: el primer alien vivo (las opciones van en el orden del equipo).
		return swaps[0]
	var side := state.get_side(request.player_number)
	var own := side.get_active_alien()
	var enemy := state.get_side(BattleState.opponent_of(request.player_number)).get_active_alien()
	var attacks := request.options_of_kind(PlayerAction.Kind.ATTACK)
	var defenses := request.options_of_kind(PlayerAction.Kind.DEFEND)
	var can_attack := not own.is_blocked(PlayerAction.Kind.ATTACK)
	var weight := weights(_ratio(own.hp, own.max_hp), _ratio(own.mp, own.max_mp), _ratio(enemy.hp, enemy.max_hp), can_attack)
	var attack_weight := weight.x
	var defense_weight := weight.y
	# Zonas del sorteo: [0, ataque) ataca, [ataque, defensa) defiende y el resto cambia de alien.
	var attack_possible := attack_weight > 0.0 and not attacks.is_empty()
	var defense_possible := defense_weight > attack_weight and not defenses.is_empty()
	var swap_possible := maxf(attack_weight, defense_weight) < 1.0 and not swaps.is_empty()
	if attack_possible or defense_possible or swap_possible:
		while true:
			var roll := rng.random()
			if roll < attack_weight:
				if not attacks.is_empty():
					return attacks[rng.pick_index(attacks.size())]
			elif roll < defense_weight:
				if not defenses.is_empty():
					return defenses[rng.pick_index(defenses.size())]
			elif not swaps.is_empty():
				return swaps[0]
	return _fallback(request, side, swaps, defenses, attacks, rng)


## D-015: lo que hace la IA cuando el sorteo del original no puede dar nada posible.
static func _fallback(request: ActionRequest, side: BattleSide, swaps: Array[PlayerAction], defenses: Array[PlayerAction], attacks: Array[PlayerAction], rng: SeededRng) -> PlayerAction:
	if not swaps.is_empty():
		return swaps[0]
	if not defenses.is_empty():
		return defenses[rng.pick_index(defenses.size())]
	if not attacks.is_empty():
		return attacks[rng.pick_index(attacks.size())]
	if side.emergency_item != null:
		for option: PlayerAction in request.options_of_kind(PlayerAction.Kind.USE_ITEM):
			if option.item_id == side.emergency_item.id:
				return option
	var passes := request.options_of_kind(PlayerAction.Kind.PASS)
	if not passes.is_empty():
		return passes[0]
	# No debería ocurrir: la lógica siempre ofrece pasar cuando no hay otra acción.
	GameLog.error("AIDecider: la petición no tiene ninguna opción que la IA pueda usar.")
	return request.options[0] if not request.options.is_empty() else PlayerAction.pass_turn()


static func _ratio(current: int, maximum: int) -> float:
	return float(current) / maximum if maximum > 0 else 0.0
