extends Control
## Prueba del HUD de combate (hito 5, parte 2).
##
## Uso: abre battle_hud_preview.tscn y pulsa F6. Juegas con el jugador 1 contra la IA usando el HUD
## convertido del original, con ratón, teclado o mando (flechas o cruceta para moverte, Intro o A
## para elegir, Escape o B para cerrar un menú).
##
## No usa la escena de combate: los aliens no se ven y lo que pasa en cada tanda de eventos se
## aplica al HUD de golpe y se escribe en el registro de la derecha. Los botones de «Animaciones»
## lanzan a mano las del HUD que usa la escena de combate (cartel de habilidad, golpes, efectos,
## cambios de stats) para verlas sin esperar a que ocurran. Las peleas completas se juegan con el
## lanzador (res://tools/battle_launcher/, D-049).

## Ancho del panel de la derecha.
const PANEL_WIDTH: float = 470.0
const MARGIN: float = 12.0
## Equipos de cada pelea de prueba (entre los aliens disponibles, que tienen arte).
const TEAM_SIZE: int = 3
const PLAYER_LEVEL: int = 6
const RIVAL_LEVEL: int = 5
## Objetos del jugador en las peleas de prueba.
const TEST_INVENTORY: Dictionary[StringName, int] = {
	&"Heal_1": 3, &"Recharge_1": 2, &"Courage_1": 2, &"Hardness_1": 1, &"Purify": 1, &"Revive": 1,
	&"Switch": 1, &"Invulnerability": 1,
}

var _stage: Control
var _stage_root: Node2D
var _background: Node
var _hud: BattleHud
var _log: RichTextLabel
var _status: Label
var _engine: BattleEngine
var _runner: BattleRunner
var _local: LocalInputProvider
var _formatter: BattleLogFormatter
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	FlashClock.reset(false)
	_rng.randomize()
	_build_interface()
	_new_battle()


func _exit_tree() -> void:
	FlashClock.reset(false)


#region Interfaz

func _build_interface() -> void:
	var area := get_viewport_rect().size
	var stage_scale := minf((area.x - PANEL_WIDTH - MARGIN * 3.0) / StageFrame.STAGE_SIZE.x, (area.y - MARGIN * 2.0) / StageFrame.STAGE_SIZE.y)
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.08, 0.08, 0.1)
	backdrop.size = area
	add_child(backdrop)
	_stage = Control.new()
	_stage.position = Vector2(MARGIN, MARGIN)
	_stage.size = StageFrame.STAGE_SIZE * stage_scale
	_stage.clip_contents = true
	add_child(_stage)
	_stage_root = Node2D.new()
	_stage_root.scale = Vector2(stage_scale, stage_scale)
	_stage.add_child(_stage_root)
	var panel := VBoxContainer.new()
	panel.position = Vector2(area.x - PANEL_WIDTH - MARGIN, MARGIN)
	panel.size = Vector2(PANEL_WIDTH, area.y - MARGIN * 2.0)
	panel.add_theme_constant_override("separation", 8)
	add_child(panel)
	var title := Label.new()
	title.text = "Prueba del HUD de combate"
	title.add_theme_font_size_override("font_size", 26)
	panel.add_child(title)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_status)
	panel.add_child(_make_button("Nueva pelea", _new_battle))
	var section := Label.new()
	section.text = "Animaciones (no cambian la pelea):"
	panel.add_child(section)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	panel.add_child(grid)
	for entry: Array in [
		["Cartel de ataque", _demo_skill.bind(true)],
		["Cartel de defensa", _demo_skill.bind(false)],
		["Golpe", _demo_hit.bind(false)],
		["Golpe crítico", _demo_hit.bind(true)],
		["Esquiva", _demo_dodge],
		["Efecto al rival", _demo_effect.bind(&"Poison", 2)],
		["Efecto propio", _demo_effect.bind(&"HP_regeneration", 1)],
		["Golpe de efectos", _demo_effects_hit],
		["Quitar efectos", _demo_effects_gone],
		["Stats + / −", _demo_stats],
	]:
		var button := _make_button(entry[0], entry[1])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(button)
	var log_title := Label.new()
	log_title.text = "Registro de la pelea:"
	panel.add_child(log_title)
	_log = RichTextLabel.new()
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.scroll_following = true
	_log.selection_enabled = true
	panel.add_child(_log)


func _make_button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	# Los botones del panel no se quedan con el foco: el teclado y el mando son para el HUD.
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(callback)
	return button


func _write(line: String) -> void:
	_log.append_text(line + "\n")

#endregion


#region Pelea

## Empieza una pelea nueva con equipos al azar.
func _new_battle() -> void:
	if _hud != null:
		_hud.queue_free()
		_hud = null
	if _background != null:
		_background.queue_free()
		_background = null
	_log.clear()
	var setup := BattleSetup.new()
	setup.rules = AlienRegistry.rules
	setup.formulas = AlienRegistry.formulas
	setup.rng_seed = _rng.randi()
	var candidates: Array[AlienData] = []
	for alien: AlienData in AlienRegistry.get_aliens():
		if alien.available:
			candidates.append(alien)
	for player: int in [1, 2]:
		var team: Array[AlienSpec] = []
		for i: int in TEAM_SIZE:
			var alien := candidates[_rng.randi_range(0, candidates.size() - 1)]
			team.append(AlienSpec.create(alien, PLAYER_LEVEL if player == 1 else RIVAL_LEVEL, player == 2))
		setup.get_side(player).team = team
	var inventory := Inventory.new()
	for item_id: StringName in TEST_INVENTORY:
		inventory.add(item_id, TEST_INVENTORY[item_id])
	setup.player_1.inventory = inventory
	setup.player_1.watch_id = StringName("Watch%d" % _rng.randi_range(1, 8))
	setup.player_2.emergency_item = AlienRegistry.rules.ai_emergency_item
	var stages := AlienRegistry.get_stages()
	if not stages.is_empty():
		var stage := stages[_rng.randi_range(0, stages.size() - 1)]
		var packed := load(stage.scene_path) as PackedScene
		if packed != null:
			_background = packed.instantiate()
			_stage_root.add_child(_background)
	_engine = BattleEngine.new(setup)
	_local = LocalInputProvider.new()
	_runner = BattleRunner.new(_engine, _local, AIInputProvider.new(_engine.state, SeededRng.with_seed(_rng.randi())))
	_runner.hold_after_events = true
	_runner.advanced.connect(_on_advanced)
	_runner.finished.connect(_on_finished)
	_formatter = BattleLogFormatter.new(_engine.state)
	_hud = BattleHud.new()
	_stage_root.add_child(_hud)
	_hud.setup(_engine.state, _local)
	_hud.battle_intro()
	for player: int in [1, 2]:
		_write("[b]Equipo %d:[/b] %s" % [player, ", ".join(_formatter.describe_team(player))])
	_status.text = "Te toca: elige con el ratón, el teclado o el mando."
	_runner.start()


## Sin escena de combate, cada tanda de eventos se escribe y se aplica al HUD de golpe.
func _on_advanced(events: Array[BattleEvent]) -> void:
	for line: String in _formatter.format_events(events):
		_write(line)
	_hud.sync_from_state()
	for player: int in [1, 2]:
		_hud.set_up_alien_info(player)
		_hud.update_swap_aliens(player)
		var ids: Array[StringName] = []
		for effect: BattleEffect in _engine.state.get_side(player).get_active_alien().effects:
			if effect.data.is_state_effect:
				ids.append(effect.get_id())
		_hud.get_effects_hud(player).set_current_effects(ids)
	_runner.resume.call_deferred()


func _on_finished(result: BattleResult) -> void:
	var won := result != null and result.winner == 1
	_status.text = "¡Ganaste!" if won else "Ganó la IA."
	_write("[b]%s[/b]" % _status.text)

#endregion


#region Animaciones de prueba

func _demo_skill(attack: bool) -> void:
	var alien := _hud.get_active_alien(1)
	for skill: SkillData in alien.data.skills:
		if skill.is_attack() == attack:
			_hud.skill_displayer.show_skill(skill, 1, alien.data, _write.bind("Cartel terminado."))
			return


func _demo_hit(critical: bool) -> void:
	var alien := _hud.get_active_alien(2)
	var damage := mini(floori(alien.max_hp / 5.0) + 1, alien.hp)
	alien.hp -= damage
	_hud.effects_displayer.show_attack_hit(2, -damage, critical, _write.bind("Aviso del golpe terminado."))
	_hud.animate_hp_bar(2)


func _demo_dodge() -> void:
	_hud.effects_displayer.show_attack_dodged(2, _write.bind("Aviso de esquiva terminado."))


func _demo_effect(effect_id: StringName, player: int) -> void:
	var notices: Array[EffectsDisplayer.Notice] = [EffectsDisplayer.Notice.new(AlienRegistry.get_effect(effect_id), player)]
	_hud.effects_displayer.show_new_effects(notices, _write.bind("Efecto nuevo mostrado."))


func _demo_effects_hit() -> void:
	_hud.effects_displayer.show_effects_hit(_shown_effects(), _write.bind("Golpe de efectos terminado."))


func _demo_effects_gone() -> void:
	_hud.effects_displayer.show_effects_gone(_shown_effects(), _write.bind("Efectos quitados."))


## Los estados que muestran ahora los iconos de los dos jugadores.
func _shown_effects() -> Array[EffectsDisplayer.Notice]:
	var notices: Array[EffectsDisplayer.Notice] = []
	for player: int in [1, 2]:
		for effect_id: StringName in _hud.get_effects_hud(player).get_effects():
			notices.append(EffectsDisplayer.Notice.new(AlienRegistry.get_effect(effect_id), player))
	return notices


func _demo_stats() -> void:
	var own := _hud.get_active_alien(1)
	var rival := _hud.get_active_alien(2)
	own.strength += 4
	rival.agility = maxi(rival.agility - 4, 0)
	var changes: Dictionary[int, Vector3i] = {1: Vector3i(4, 0, 0), 2: Vector3i(0, 0, -4)}
	_hud.secondary_stats_change(changes, func(animated: bool) -> void:
		_write("Cambio de stats terminado (animado: %s)." % animated)
		_hud.set_stats_visibility(1, false)
		_hud.set_stats_visibility(2, false))

#endregion
