class_name BattleLogFormatter
extends RefCounted
## Escribe en español los eventos de una pelea (BattleEvent) para el registro del simulador
## (hito 3). Los nombres salen de los textos del juego; los efectos que el original no nombra usan
## los nombres de DISEÑO §7.
##
## Las líneas de efectos llevan delante el momento en que ocurren: [E1]…[E4] o [Objeto].

## Nombres de los efectos que no tienen texto en el original.
const EFFECT_NAMES: Dictionary[StringName, String] = {
	&"Courage": "Valor",
	&"Hardness": "Dureza",
	&"Adrenalin": "Adrenalina",
	&"Blind": "Ceguera",
	&"Weakening": "Debilitar",
	&"Brake": "Freno",
	&"Damage_Reduction": "Reducción de daño",
	&"Defense_Recharge": "Recarga de defensa",
	&"Invulnerability": "Invulnerabilidad",
	&"Bonusxp": "XP adicional",
	&"Bonusgold": "Bono de oro",
	&"Revive": "Revivir",
	&"Doubleaction": "Acción doble",
}

## Motivos de un cambio de alien.
const SWAP_REASONS: Dictionary[StringName, String] = {
	BattleEvent.SWAP_VOLUNTARY: "cambio",
	BattleEvent.SWAP_REPLACEMENT: "reemplazo",
	BattleEvent.SWAP_ITEM: "Omnitrix",
	BattleEvent.SWAP_ENEMY_ITEM: "Prototecnología",
}

## Eventos que forman parte de un momento de efectos.
const PHASE_CONTENT: Array[BattleEvent.Kind] = [
	BattleEvent.Kind.EFFECT_APPLIED,
	BattleEvent.Kind.EFFECT_TRIGGERED,
	BattleEvent.Kind.EFFECT_REMOVED,
	BattleEvent.Kind.VITALS_CHANGED,
	BattleEvent.Kind.ATTRIBUTES_CHANGED,
	BattleEvent.Kind.ALIEN_DEFEATED,
]

## Estado de la pelea, para los nombres y los máximos de PV y MP.
var state: BattleState

var _phase_label: String = ""


func _init(battle_state: BattleState) -> void:
	state = battle_state


## Líneas de una tanda de eventos (los que no se escriben no dejan línea).
func format_events(events: Array[BattleEvent]) -> PackedStringArray:
	var lines := PackedStringArray()
	for event: BattleEvent in events:
		var line := format_event(event)
		if not line.is_empty():
			lines.append(line)
	return lines


## Una línea para un evento, o "" si no se escribe.
func format_event(event: BattleEvent) -> String:
	if event.kind == BattleEvent.Kind.EFFECTS_PHASE:
		_phase_label = _phase_name(event.get_value("phase", EffectData.Phase.E1))
		return ""
	if not event.kind in PHASE_CONTENT:
		_phase_label = ""
	var prefix := "    [%s] " % _phase_label if not _phase_label.is_empty() else "    "
	match event.kind:
		BattleEvent.Kind.BATTLE_STARTED:
			return "Empieza la pelea: %s contra %s." % [
				alien_name(1, int(event.get_value("active_1", 0))),
				alien_name(2, int(event.get_value("active_2", 0))),
			]
		BattleEvent.Kind.TURN_STARTED:
			return "\nTurno %d · jugador %d · %s" % [int(event.get_value("turn", 0)), event.player, alien_name(event.player, event.alien_index)]
		BattleEvent.Kind.SKILL_USED:
			return _skill_used(event)
		BattleEvent.Kind.ATTACK_HIT:
			var victim := _alien(event)
			return "    %s recibe %d de daño%s. PV %d/%d" % [
				alien_name(event.player, event.alien_index),
				int(event.get_value("damage", 0)),
				" (crítico)" if event.get_value("critical", false) else "",
				int(event.get_value("hp", 0)),
				victim.max_hp,
			]
		BattleEvent.Kind.ATTACK_MISSED:
			return "    %s esquiva el ataque." % alien_name(event.player, event.alien_index)
		BattleEvent.Kind.ITEM_USED:
			return "  El jugador %d usa %s sobre %s%s." % [
				event.player,
				item_name(event.get_value("item", &"")),
				alien_name(event.player, event.alien_index),
				" (emergencia, gratis)" if event.get_value("emergency", false) else "",
			]
		BattleEvent.Kind.EFFECT_APPLIED:
			var turns := _turns_text(int(event.get_value("turns", 0))) if event.get_value("listed", false) else "inmediato"
			return "%s%s sobre %s: potencia %d, %s" % [prefix, effect_name(event.get_value("effect", &"")), alien_name(event.player, event.alien_index), int(event.get_value("power", 0)), turns]
		BattleEvent.Kind.EFFECT_TRIGGERED:
			return "%s%s actúa sobre %s: potencia %d" % [prefix, effect_name(event.get_value("effect", &"")), alien_name(event.player, event.alien_index), int(event.get_value("power", 0))]
		BattleEvent.Kind.EFFECT_REMOVED:
			var verb := "Se anula" if event.get_value("reason", &"") == BattleEvent.REASON_WIPED else "Termina"
			return "%s%s %s en %s" % [prefix, verb, effect_name(event.get_value("effect", &"")), alien_name(event.player, event.alien_index)]
		BattleEvent.Kind.VITALS_CHANGED:
			return "%s%s: %s" % [prefix, alien_name(event.player, event.alien_index), _vitals(event)]
		BattleEvent.Kind.ATTRIBUTES_CHANGED:
			return "%s%s: %s" % [prefix, alien_name(event.player, event.alien_index), _attributes(event)]
		BattleEvent.Kind.ALIEN_DEFEATED:
			return "%s%s queda fuera de combate." % [prefix, alien_name(event.player, event.alien_index)]
		BattleEvent.Kind.ALIEN_SWAPPED:
			return "  Entra %s por %s (%s)." % [
				alien_name(event.player, event.alien_index),
				alien_name(event.player, int(event.get_value("from", 0))),
				SWAP_REASONS.get(event.get_value("reason", &""), "cambio"),
			]
		BattleEvent.Kind.TURN_PASSED:
			return "  %s no puede actuar y pasa el turno." % alien_name(event.player, event.alien_index)
		BattleEvent.Kind.BATTLE_ENDED:
			return "\nGana el jugador %d." % int(event.get_value("winner", 0))
	return ""


## Stats de los aliens de un bando, para la cabecera del registro.
func describe_team(player: int) -> PackedStringArray:
	var lines := PackedStringArray()
	for alien: BattleAlien in state.get_side(player).aliens:
		lines.append("  %s N%d: PV %d, MP %d, FUE %d, DEF %d, AGI %d" % [
			alien_name(player, alien.index), alien.level, alien.max_hp, alien.max_mp,
			alien.get_strength(), alien.get_defense(), alien.get_agility(),
		])
	return lines


## Nombre de un alien con su bando, por ejemplo "PYRONITE (J1)". Si el equipo tiene la misma
## especie dos veces, añade su posición.
func alien_name(player: int, team_index: int) -> String:
	var side := state.get_side(player)
	var alien := side.get_alien(team_index)
	if alien == null:
		return "? (J%d)" % player
	var repeated := 0
	for other: BattleAlien in side.aliens:
		if other.get_alien_id() == alien.get_alien_id():
			repeated += 1
	var label := "J%d" % player if repeated == 1 else "J%d·%d" % [player, team_index + 1]
	return "%s (%s)" % [_text(alien.get_data().name_key, String(alien.get_alien_id())), label]


static func effect_name(effect_id: StringName) -> String:
	var data := AlienRegistry.get_effect(effect_id)
	if data != null and not data.name_key.is_empty():
		return _text(data.name_key, String(effect_id))
	return EFFECT_NAMES.get(effect_id, String(effect_id))


static func item_name(item_id: StringName) -> String:
	var data := AlienRegistry.get_item(item_id)
	return _text(data.name_key, String(item_id)) if data != null else String(item_id)


static func skill_name(alien: AlienData, skill_id: StringName) -> String:
	var skill := alien.get_skill(skill_id)
	return _text(skill.name_key, String(skill_id)) if skill != null else String(skill_id)


func _alien(event: BattleEvent) -> BattleAlien:
	return state.get_side(event.player).get_alien(event.alien_index)


func _skill_used(event: BattleEvent) -> String:
	var alien := _alien(event)
	var skill_id: StringName = event.get_value("skill", &"")
	var kind := "ataque" if event.get_value("attack", true) else "defensa"
	var cost := int(event.get_value("mp_cost", 0))
	var detail := "%s, %d MP" % [kind, cost] if cost > 0 else kind
	return "  %s usa %s (%s)." % [alien_name(event.player, event.alien_index), skill_name(alien.get_data(), skill_id), detail]


func _vitals(event: BattleEvent) -> String:
	var alien := _alien(event)
	var parts := PackedStringArray()
	var hp_delta := int(event.get_value("hp_delta", 0))
	var mp_delta := int(event.get_value("mp_delta", 0))
	if hp_delta != 0:
		parts.append("PV %s (%d/%d)" % [_signed(hp_delta), int(event.get_value("hp", 0)), alien.max_hp])
	if mp_delta != 0:
		parts.append("MP %s (%d/%d)" % [_signed(mp_delta), int(event.get_value("mp", 0)), alien.max_mp])
	return ", ".join(parts)


static func _attributes(event: BattleEvent) -> String:
	var parts := PackedStringArray()
	for entry: Array in [["FUE", "strength"], ["DEF", "defense"], ["AGI", "agility"]]:
		var delta := int(event.get_value("%s_delta" % entry[1], 0))
		if delta != 0:
			parts.append("%s %s (%d)" % [entry[0], _signed(delta), int(event.get_value(entry[1], 0))])
	return ", ".join(parts)


static func _phase_name(phase: int) -> String:
	match phase:
		EffectData.Phase.E1:
			return "E1"
		EffectData.Phase.E2:
			return "E2"
		EffectData.Phase.E3:
			return "E3"
		EffectData.Phase.E4:
			return "E4"
		_:
			return "Objeto"


static func _turns_text(turns: int) -> String:
	return "1 turno" if turns == 1 else "%d turnos" % turns


static func _signed(value: int) -> String:
	return "+%d" % value if value > 0 else str(value)


## Texto traducido de una clave, o [param fallback] si la clave está vacía o no tiene texto.
static func _text(key: StringName, fallback: String) -> String:
	if key.is_empty():
		return fallback
	var text := TranslationServer.translate(key)
	return fallback if text == String(key) else String(text)
