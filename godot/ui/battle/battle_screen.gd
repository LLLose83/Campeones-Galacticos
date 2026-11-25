class_name BattleScreen
extends Node2D
## Pantalla de combate (hito 5, D-049): el fondo del escenario, los aliens con los marcadores de
## turno y el HUD, en el escenario de 1700 × 1100 unidades ([StageFrame]).
##
## [codeblock]
## var screen := stage_frame.show_screen(BATTLE_SCREEN) as BattleScreen
## screen.battle_finished.connect(_on_battle_finished)
## screen.start(setup)
## [/codeblock]
## Crea la pelea (BattleEngine), la conecta con quien decide en cada bando (BattleRunner) y la
## muestra con [BattlePresenter]. El juego la prepara mientras se ve la pantalla VS
## ([method prepare]) y la empieza al destaparla ([method begin]). Por defecto el jugador 1 juega con el HUD (LocalInputProvider) y
## el 2 es la IA; se pueden pasar otros proveedores (por ejemplo, IA contra IA). Cuando se ha visto
## el final de la pelea avisa con [signal battle_finished]; las pantallas de victoria y derrota
## las abre [GameFlow] (hito 6, parte 3).

## Se vio el final de la pelea.
signal battle_finished(result: BattleResult)

const SCENE_PATH: String = "res://ui/battle/battle_screen.tscn"
## Color de fondo si el escenario no tiene su fondo convertido.
const PLACEHOLDER_BACKGROUND: Color = Color(0.1, 0.16, 0.14)

var engine: BattleEngine
var runner: BattleRunner
var hud: BattleHud
var presenter: BattlePresenter
## Proveedor del jugador 1 cuando juega con el HUD (null si es otro).
var local_provider: LocalInputProvider

var _game_layer: Node2D
var _begun: bool = false


## Empieza la pelea de [param setup]: [method prepare] y [method begin] seguidos.
func start(setup: BattleSetup, music_id: StringName = &"", provider_1: InputProvider = null, provider_2: InputProvider = null) -> void:
	prepare(setup, music_id, provider_1, provider_2)
	begin()


## Prepara la pelea de [param setup] sin empezarla (Battle.PrepareBattle): el fondo, la capa del
## juego, el HUD y quién decide en cada bando. Hasta [method begin] solo se ve el fondo.
## [param music_id] vacío elige la del tipo de pelea ([method default_music]). Sin proveedores, el
## jugador 1 juega con el HUD y el 2 es la IA, con un generador propio que sale de la semilla de la
## pelea (la misma semilla repite la pelea si se eligen las mismas acciones).
func prepare(setup: BattleSetup, music_id: StringName = &"", provider_1: InputProvider = null, provider_2: InputProvider = null) -> void:
	engine = BattleEngine.new(setup)
	_add_background(setup.stage)
	_game_layer = Node2D.new()
	_game_layer.name = "GameLayer"
	add_child(_game_layer)
	hud = BattleHud.new()
	hud.name = "BattleHud"
	add_child(hud)
	if provider_1 == null:
		provider_1 = LocalInputProvider.new()
	local_provider = provider_1 as LocalInputProvider
	if provider_2 == null:
		provider_2 = AIInputProvider.new(engine.state, SeededRng.with_seed(setup.rng_seed + 1))
	# Una IA que llega sin el estado de la pelea (aún no existía) lo recibe ahora.
	for provider: InputProvider in [provider_1, provider_2]:
		var ai := provider as AIInputProvider
		if ai != null and ai.state == null:
			ai.state = engine.state
	hud.setup(engine.state, local_provider)
	if local_provider == null:
		# Nadie juega con el HUD: se queda bloqueado (pelea de demostración o de prueba).
		hud.set_block(true)
	runner = BattleRunner.new(engine, provider_1, provider_2)
	runner.hold_after_events = true
	presenter = BattlePresenter.new()
	presenter.name = "BattlePresenter"
	presenter.music_id = music_id if not music_id.is_empty() else default_music(setup)
	add_child(presenter)
	presenter.setup(hud, runner, _game_layer, local_provider != null)
	presenter.battle_shown.connect(_on_battle_shown)


## Empieza la pelea preparada (Battle.BeginBattle): la presentación y el primer turno.
func begin() -> void:
	if runner != null and not _begun:
		_begun = true
		runner.start()


## Música del tipo de pelea: la de pelea rápida o la de torneo (la final de torneo la elige quien
## sabe que es la última pelea).
static func default_music(setup: BattleSetup) -> StringName:
	return &"MusicTournament" if setup.is_tournament() else &"MusicBattle"


## Capa con los aliens y los marcadores de turno.
func get_game_layer() -> Node2D:
	return _game_layer


func _exit_tree() -> void:
	# Si la pantalla se cierra a mitad de pelea, no quedan efectos sonando.
	AudioManager.stop_all_sfx()


func _add_background(stage: StageData) -> void:
	var background: Node = stage.instantiate_scene() if stage != null else null
	if background == null:
		var placeholder := ColorRect.new()
		placeholder.color = PLACEHOLDER_BACKGROUND
		placeholder.size = StageFrame.STAGE_SIZE
		placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		background = placeholder
	background.name = "Background"
	add_child(background)


func _on_battle_shown(_winner: int) -> void:
	battle_finished.emit(engine.get_result())
