class_name BattleSimulation
extends RefCounted
## Simula peleas IA contra IA con las reglas del juego y escribe su registro (hito 3).
##
## Lo usa la escena battle_simulator.tscn y se puede usar desde las pruebas. Con la misma semilla
## y los mismos parámetros, el resultado es siempre el mismo.

## Máximo de aliens por equipo (como en la pelea rápida).
const MAX_TEAM_SIZE: int = 4

## Equipo del jugador 1: "Alien nivel" separados por comas o saltos de línea, por ejemplo
## "Pyronite 10, Insectoid 5". Se aceptan el id o el nombre del alien, sin distinguir mayúsculas.
var team_1_text: String = "Pyronite 10, Insectoid 5"
## Equipo del jugador 2, con el mismo formato.
var team_2_text: String = "Tetramand 10, Splixson 5"
## Los aliens del jugador 2 llevan la reducción de stats de los rivales de la IA.
var team_2_rivals: bool = true
## El jugador 2 lleva rivales de pelea rápida sorteados para el equipo 1 (como en el juego), en
## lugar del equipo 2. Las peleas dan recompensa.
var quick_battle_rivals: bool = false
## Semilla de todo el azar (peleas, rivales e IA). 0 = una al azar.
var rng_seed: int = 1
## Peleas que se simulan.
var battles: int = 1
## Escribe todos los eventos de la primera pelea.
var detailed_log: bool = true
## Decisiones como máximo por pelea antes de darla por bloqueada.
var max_decisions: int = 2000


## Resultado de una simulación.
class Report:
	extends RefCounted
	## Registro completo, listo para leer.
	var text: String = ""
	## Errores de los parámetros (si hay alguno, no se simula nada).
	var errors: PackedStringArray = []
	## Semilla usada.
	var rng_seed: int = 0
	## Peleas ganadas por cada jugador y peleas detenidas por no terminar.
	var wins_1: int = 0
	var wins_2: int = 0
	var aborted: int = 0
	## Turnos de cada pelea terminada.
	var turns: Array[int] = []

	func is_ok() -> bool:
		return errors.is_empty()


func run() -> Report:
	var report := Report.new()
	var formulas := AlienRegistry.formulas
	var team_1 := parse_team(team_1_text, false, "equipo 1", report.errors)
	var team_2: Array[AlienSpec] = []
	if not quick_battle_rivals:
		team_2 = parse_team(team_2_text, team_2_rivals, "equipo 2", report.errors)
	if battles < 1:
		report.errors.append("el número de peleas tiene que ser 1 o más.")
	if formulas == null:
		report.errors.append("no se pudieron cargar los datos del juego.")
	if not report.is_ok():
		report.text = "No se puede simular:\n- " + "\n- ".join(report.errors)
		return report
	report.rng_seed = rng_seed if rng_seed != 0 else SeededRng.new().next_seed()
	var master := SeededRng.with_seed(report.rng_seed)
	# Array y no PackedStringArray: la función que recibe los eventos tiene que añadir a la misma
	# lista (un PackedStringArray se copiaría al capturarlo).
	var lines: Array[String] = []
	lines.append("Simulador de peleas · semilla %d · %d %s" % [report.rng_seed, battles, "pelea" if battles == 1 else "peleas"])
	for i: int in battles:
		var rivals := team_2
		if quick_battle_rivals:
			rivals = RivalGenerator.quick_battle_team(team_1, _max_level(team_1), master, formulas)
		var setup := BattleSetup.new()
		setup.mode = BattleSetup.Mode.QUICK_BATTLE if quick_battle_rivals else BattleSetup.Mode.EXHIBITION
		setup.rules = AlienRegistry.rules
		setup.formulas = formulas
		setup.rng_seed = master.next_seed()
		setup.player_1.team = team_1
		setup.player_2.team = rivals
		setup.player_2.emergency_item = AlienRegistry.rules.ai_emergency_item
		var engine := BattleEngine.new(setup)
		var runner := BattleRunner.new(engine,
				AIInputProvider.new(engine.state, SeededRng.with_seed(master.next_seed())),
				AIInputProvider.new(engine.state, SeededRng.with_seed(master.next_seed())))
		runner.max_decisions = max_decisions
		var detailed := detailed_log and i == 0
		var formatter := BattleLogFormatter.new(engine.state)
		if detailed:
			lines.append("")
			lines.append("Jugador 1:")
			_add_lines(lines, formatter.describe_team(1))
			lines.append("Jugador 2%s:" % (" (rivales de pelea rápida)" if quick_battle_rivals else ""))
			_add_lines(lines, formatter.describe_team(2))
			lines.append("")
			runner.advanced.connect(func(events: Array[BattleEvent]) -> void:
				_add_lines(lines, formatter.format_events(events)))
		var result := runner.run_to_end()
		if result == null:
			report.aborted += 1
			if detailed:
				lines.append("\nLa pelea no terminó tras %d decisiones y se detuvo." % max_decisions)
			continue
		report.turns.append(result.turns)
		if result.player_1_won():
			report.wins_1 += 1
		else:
			report.wins_2 += 1
		if detailed:
			lines.append(_result_line(result, engine.state))
			if quick_battle_rivals and result.player_1_won():
				lines.append(_rewards_line(rivals, result, team_1.size(), formulas))
	if battles > 1 or not detailed_log:
		lines.append("")
		_add_lines(lines, _summary(report))
	report.text = "\n".join(PackedStringArray(lines))
	return report


## Lee un equipo con el formato de [member team_1_text]. Los errores se añaden a [param errors].
static func parse_team(text: String, rival: bool, label: String, errors: PackedStringArray) -> Array[AlienSpec]:
	var team: Array[AlienSpec] = []
	var entries := text.replace("\n", ",").split(",", false)
	for raw_entry: String in entries:
		var entry := raw_entry.strip_edges()
		if entry.is_empty():
			continue
		var parts := entry.replace(":", " ").split(" ", false)
		var alien := find_alien(parts[0])
		if alien == null:
			errors.append("%s: no existe el alien \"%s\". Aliens: %s." % [label, parts[0], ", ".join(_alien_ids())])
			continue
		if parts.size() < 2 or not parts[1].is_valid_int() or parts[1].to_int() < 1 or parts[1].to_int() > AlienRegistry.formulas.max_level():
			errors.append("%s: falta el nivel de %s, o no está entre 1 y %d (ejemplo: \"%s 10\")." % [label, alien.id, AlienRegistry.formulas.max_level(), alien.id])
			continue
		team.append(AlienSpec.create(alien, parts[1].to_int(), rival))
	if team.is_empty() and errors.is_empty():
		errors.append("%s: está vacío." % label)
	if team.size() > MAX_TEAM_SIZE:
		errors.append("%s: tiene %d aliens; el máximo es %d." % [label, team.size(), MAX_TEAM_SIZE])
	return team


## El alien cuyo id o nombre es [param name], sin distinguir mayúsculas; null si no hay ninguno.
static func find_alien(alien_name: String) -> AlienData:
	var wanted := alien_name.strip_edges().to_lower()
	for alien: AlienData in AlienRegistry.get_aliens():
		if String(alien.id).to_lower() == wanted:
			return alien
		if not alien.name_key.is_empty() and String(TranslationServer.translate(alien.name_key)).to_lower() == wanted:
			return alien
	return null


static func _add_lines(lines: Array[String], more: PackedStringArray) -> void:
	for line: String in more:
		lines.append(line)


static func _alien_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for alien: AlienData in AlienRegistry.get_aliens():
		ids.append(String(alien.id))
	return ids


static func _max_level(team: Array[AlienSpec]) -> int:
	var level := 1
	for spec: AlienSpec in team:
		level = maxi(level, spec.level)
	return level


static func _result_line(result: BattleResult, state: BattleState) -> String:
	var survivors := PackedStringArray()
	var formatter := BattleLogFormatter.new(state)
	for alien: BattleAlien in state.get_side(result.winner).aliens:
		if alien.is_alive():
			survivors.append("%s con %d/%d PV" % [formatter.alien_name(result.winner, alien.index), alien.hp, alien.max_hp])
	return "Turnos: %d. Quedan en pie: %s." % [result.turns, ", ".join(survivors)]


static func _rewards_line(rivals: Array[AlienSpec], result: BattleResult, team_size: int, formulas: GameFormulas) -> String:
	var rewards := Rewards.for_battle(rivals, false, result.xp_bonus, result.gold_bonus, formulas)
	return "Recompensa de pelea rápida: %d XP de jugador y %d de oro; cada alien del equipo gana %d XP." % [
		rewards.player_xp, rewards.gold, formulas.alien_xp_share(rewards.alien_xp, team_size),
	]


static func _summary(report: Report) -> PackedStringArray:
	var lines := PackedStringArray()
	var finished := report.wins_1 + report.wins_2
	lines.append("Resumen de %d %s:" % [finished + report.aborted, "pelea" if finished + report.aborted == 1 else "peleas"])
	if finished > 0:
		lines.append("- Gana el jugador 1: %d (%.1f %%)." % [report.wins_1, 100.0 * report.wins_1 / finished])
		lines.append("- Gana el jugador 2: %d (%.1f %%)." % [report.wins_2, 100.0 * report.wins_2 / finished])
		var total := 0
		for turns: int in report.turns:
			total += turns
		lines.append("- Turnos: media %.1f, mínimo %d, máximo %d." % [float(total) / finished, report.turns.min(), report.turns.max()])
	if report.aborted > 0:
		lines.append("- Detenidas por no terminar: %d." % report.aborted)
	return lines
