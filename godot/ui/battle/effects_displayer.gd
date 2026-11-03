class_name EffectsDisplayer
extends RefCounted
## Avisos de la pelea sobre los aliens (EffectsDisplayer del original; hito 5).
##
## Muestra los carteles que salen sobre cada alien («-50 PV», «¡ESQUIVADO!», «VENENO», «FUERZA ↑»…)
## y la animación del efecto sobre el alien (P1_fx_on_alien / P2_fx_on_alien del HUD). Los
## carteles salen uno tras otro: cada uno avisa a la mitad de su animación para que empiece el
## siguiente. También pide a los [EffectsHud] que añadan, golpeen o quiten los iconos de estado.
##
## Los carteles son clips EffectFxInAsset de un grupo de 8 que se reutilizan, como en el original.
## Se dibujan en [member fx_layer] (la capa del juego del original, bajo el HUD).
##
## Cada método llama a su función al terminar todo lo que muestra, una sola vez. A diferencia del
## original, cada llamada lleva su propia cuenta: dos avisos seguidos (por ejemplo, los cambios de
## PV de los dos aliens) no se pisan.

## Un alien que estaba en reposo debe volver a elegir su animación de reposo (la de los estados
## negativos cambia): el original llamaba aquí a SetState(ST_IDLE, true) del alien.
signal idle_refresh_requested(player: int)

## Un efecto que se muestra: cuál y sobre el alien en combate de qué jugador.
class Notice:
	extends RefCounted
	var effect: EffectData
	var player: int = 1

	func _init(shown_effect: EffectData = null, target_player: int = 1) -> void:
		effect = shown_effect
		player = target_player


## Una tanda de avisos en curso (las variables _current… del original).
class _Display:
	extends RefCounted
	var state: int = 0
	var common: Array[FlashClip] = []
	var common_index: int = 0
	var complex: Array[Notice] = []
	var complex_index: int = 0
	var fx_left: int = 0
	var huds_updating: int = 0
	var gone_players: Array[int] = []
	var on_done: Callable = Callable()
	var done: bool = false


const FX_SCENE: String = "res://assets/sprites/ui/battlehud/effect_fx_in_asset.tscn"
const POOL_SIZE: int = 8
const FX_HP: StringName = &"hp_mc"
const FX_MP: StringName = &"mp_mc"
const FX_STAT: StringName = &"stat_mc"
const FX_DODGE: StringName = &"dodge_mc"
const FX_CRITICAL: StringName = &"critical_hit_mc"
const FX_POSITIVE: StringName = &"positive_effect_mc"
const FX_NEGATIVE: StringName = &"negative_effect_mc"
## Posición de los carteles de cada jugador, en unidades del escenario ((240, 300) y (610, 300) px).
const FX_POSITIONS: Array[Vector2] = [Vector2(480, 600), Vector2(1220, 600)]
## Efectos que vuelven a actuar cada turno (los únicos que animan su icono al golpear).
const RECURRING_EFFECTS: Array[StringName] = [&"Poison", &"Burn", &"HP_regeneration"]
## Efecto que se ve sobre el alien con cada cambio de stat (CheckStatFxOnAlien).
const STAT_EFFECTS: Dictionary[StringName, StringName] = {
	&"strUp": &"Courage", &"strDown": &"Blind",
	&"defUp": &"Hardness", &"defDown": &"Weakening",
	&"aglUp": &"Adrenalin", &"aglDown": &"Brake",
}
const PURIFY_EFFECT: StringName = &"Purify"
const BURN_EFFECT: StringName = &"Burn"
const POISON_EFFECT: StringName = &"Poison"

enum _State { COMMON, NEW, APPLY, GONE, MAIN_STAT }

## Capa donde salen los carteles. Por defecto, una capa del HUD bajo su escena.
var fx_layer: Node2D:
	set(value):
		fx_layer = value
		for fx: FlashClip in _pool:
			if fx.get_parent() != null:
				fx.get_parent().remove_child(fx)
			if fx_layer != null:
				fx_layer.add_child(fx)

var _hud: BattleHud
var _pool: Array[FlashClip] = []
var _pool_index: int = 0
var _fx_on_alien: Array[FlashClip] = []
## Tanda que muestra cada cartel.
var _fx_display: Dictionary[FlashClip, _Display] = {}


func _init(hud: BattleHud, layer: Node2D) -> void:
	_hud = hud
	_fx_on_alien = [hud.view.get_clip(&"P1_fx_on_alien"), hud.view.get_clip(&"P2_fx_on_alien")]
	for fx_on_alien: FlashClip in _fx_on_alien:
		fx_on_alien.visible = false
	var packed := load(FX_SCENE) as PackedScene
	for i: int in POOL_SIZE:
		var fx := packed.instantiate() as FlashClip
		fx.name = "EffectFx%d" % (i + 1)
		fx.visible = false
		fx.flash_event.connect(_on_fx_event.bind(fx))
		_pool.append(fx)
	# Los carteles se crean ya dentro del árbol (así empiezan como los creaba el original) y se
	# ocultan cuando terminan, en vez de sacarlos de la capa.
	fx_layer = layer


## Cartel del daño de un ataque, normal o crítico (ShowAttackHit). [param hp_change] es negativo.
func show_attack_hit(player: int, hp_change: int, critical: bool, on_done: Callable = Callable()) -> void:
	var display := _start(_State.MAIN_STAT, on_done)
	display.common.append(_create_hp_critical_fx(player, hp_change) if critical else _create_hp_fx(player, hp_change))
	_run_common(display)


## Cartel de ataque esquivado (ShowAttackDodged).
func show_attack_dodged(player: int, on_done: Callable = Callable()) -> void:
	var display := _start(_State.COMMON, on_done)
	display.common.append(_create_fx(FX_DODGE, player))
	_run_common(display)


## Carteles de cambio de PV y de MP de un alien (ShowPrimaryStatsChange).
func show_primary_stats_change(player: int, hp_change: int, mp_change: int, on_done: Callable = Callable()) -> void:
	var display := _start(_State.MAIN_STAT, on_done)
	if hp_change != 0:
		display.common.append(_create_hp_fx(player, hp_change))
	if mp_change != 0:
		display.common.append(_create_mp_fx(player, mp_change))
	_run_common(display)


## Carteles de cambio de FUERZA, DEFENSA y AGILIDAD de los dos aliens en combate
## (ShowStatsChange): Vector3i(fuerza, defensa, agilidad) de cada uno.
func show_stats_change(change_1: Vector3i, change_2: Vector3i, on_done: Callable = Callable()) -> void:
	var display := _start(_State.COMMON, on_done)
	var stats: Array[String] = ["str", "def", "agl"]
	for player: int in [1, 2]:
		var change := change_1 if player == 1 else change_2
		for axis: int in 3:
			if change[axis] == 0:
				continue
			var fx := _create_fx(FX_STAT, player)
			var label := StringName(stats[axis] + ("Up" if change[axis] > 0 else "Down"))
			fx.get_clip(&"container_mc").get_clip(FX_STAT).goto_and_stop(label)
			display.common.append(fx)
	_run_common(display)


## Efectos nuevos (ShowNewEffects): los que se anuncian sacan su cartel y su animación sobre el
## alien, y los estados añaden su icono.
func show_new_effects(notices: Array[Notice], on_done: Callable = Callable()) -> void:
	var display := _start(_State.NEW, on_done)
	display.complex = notices.duplicate()
	display.fx_left = notices.size()
	if display.fx_left <= 0:
		_check_done(display)
		return
	_show_complex(display)


## Efectos que se van (ShowEffectsGone): los estados quitan su icono.
func show_effects_gone(notices: Array[Notice], on_done: Callable = Callable()) -> void:
	var display := _start(_State.GONE, on_done)
	var gone: Dictionary[int, Array] = {1: [], 2: []}
	for notice: Notice in notices:
		if notice.effect.is_state_effect:
			gone[notice.player].append(notice.effect.id)
	for player: int in [1, 2]:
		var ids: Array[StringName] = []
		ids.assign(gone[player])
		if ids.is_empty():
			continue
		display.gone_players.append(player)
		display.huds_updating += 1
		_hud.get_effects_hud(player).effects_gone(ids, _on_effects_gone_hud_finished.bind(display))
	_check_done(display)


## Efectos de la lista que vuelven a actuar (ShowEffectsHit): Veneno, Quemar y Regeneración
## animan su icono.
func show_effects_hit(notices: Array[Notice], on_done: Callable = Callable()) -> void:
	var display := _start(_State.APPLY, on_done)
	var hit: Dictionary[int, Array] = {1: [], 2: []}
	for notice: Notice in notices:
		if notice.effect.is_state_effect and RECURRING_EFFECTS.has(notice.effect.id):
			hit[notice.player].append(notice.effect.id)
	for player: int in [1, 2]:
		var ids: Array[StringName] = []
		ids.assign(hit[player])
		if ids.is_empty():
			continue
		display.huds_updating += 1
		_hud.get_effects_hud(player).effects_hit(ids, _on_hud_update_finished.bind(display))
	_check_done(display)


## Libera los carteles que no están en el árbol (al cerrar el HUD).
func free_orphans() -> void:
	for fx: FlashClip in _pool:
		if is_instance_valid(fx) and fx.get_parent() == null:
			fx.free()


func _start(state: _State, on_done: Callable) -> _Display:
	var display := _Display.new()
	display.state = state
	display.on_done = on_done
	return display


func _run_common(display: _Display) -> void:
	display.fx_left = display.common.size()
	if display.common.is_empty():
		_check_done(display)
		return
	_show_common(display)


func _get_fx_from_pool() -> FlashClip:
	var fx := _pool[_pool_index]
	_pool_index = (_pool_index + 1) % _pool.size()
	return fx


## Prepara un cartel del grupo con solo el aviso [param fx_name] visible (CreateFXIN).
func _create_fx(fx_name: StringName, player: int) -> FlashClip:
	var fx := _get_fx_from_pool()
	var container := fx.get_clip(&"container_mc")
	for child: Node2D in container.get_timeline_children():
		child.visible = false
	container.get_child_by_name(fx_name).visible = true
	fx.position = FX_POSITIONS[player - 1]
	fx.set_meta(&"player", player)
	return fx


func _create_hp_critical_fx(player: int, hp_change: int) -> FlashClip:
	var fx := _create_fx(FX_CRITICAL, player)
	var critical := fx.get_clip(&"container_mc").get_clip(FX_CRITICAL)
	critical.get_clip(FX_HP).get_text(&"hp_value_txt").text = "- " + str(-hp_change)
	return fx


func _create_hp_fx(player: int, hp_change: int) -> FlashClip:
	var fx := _create_fx(FX_HP, player)
	fx.get_clip(&"container_mc").get_clip(FX_HP).get_text(&"hp_value_txt").text = signed_text(hp_change)
	return fx


func _create_mp_fx(player: int, mp_change: int) -> FlashClip:
	var fx := _create_fx(FX_MP, player)
	fx.get_clip(&"container_mc").get_clip(FX_MP).get_text(&"mp_value_txt").text = signed_text(mp_change)
	return fx


## «- 5» o «+ 5», como los carteles del original.
static func signed_text(value: int) -> String:
	return ("- " + str(-value)) if value < 0 else ("+ " + str(value))


## Saca un cartel en la capa (ShowCommonEffect / ShowMainStatEffect).
func _play_fx(fx: FlashClip, display: _Display) -> void:
	_fx_display[fx] = display
	if fx.get_parent() != null:
		fx.get_parent().move_child(fx, -1)
	fx.visible = true
	fx.goto_and_play(&"enter")


func _show_common(display: _Display) -> void:
	var fx := display.common[display.common_index]
	_play_fx(fx, display)
	_check_stat_fx_on_alien(fx)


func _check_stat_fx_on_alien(fx: FlashClip) -> void:
	var stat := fx.get_clip(&"container_mc").get_clip(FX_STAT)
	if not stat.visible:
		return
	var effect_id: StringName = STAT_EFFECTS.get(stat.get_current_label(), &"")
	show_fx_on_alien(fx.get_meta(&"player", 1), effect_id)


## Anuncia los efectos pendientes de la tanda hasta el siguiente que saca cartel (ShowComplexEffect).
func _show_complex(display: _Display) -> void:
	var fx: FlashClip = null
	while display.complex_index < display.complex.size() and fx == null:
		var notice := display.complex[display.complex_index]
		var effect := notice.effect
		if effect.is_announceable:
			show_fx_on_alien(notice.player, effect.id)
			var title := EffectsHud.effect_name(effect.id).to_upper()
			if effect.target == EffectData.Target.OPPONENT:
				idle_refresh_requested.emit(notice.player)
				fx = _create_fx(FX_NEGATIVE, notice.player)
				fx.get_clip(&"container_mc").get_clip(FX_NEGATIVE).get_text(&"effectName_txt").text = title
			else:
				if effect.id == PURIFY_EFFECT:
					idle_refresh_requested.emit(notice.player)
				fx = _create_fx(FX_POSITIVE, notice.player)
				fx.get_clip(&"container_mc").get_clip(FX_POSITIVE).get_text(&"effectName_txt").text = title
		else:
			display.fx_left -= 1
			display.complex_index += 1
		if effect.is_state_effect:
			display.huds_updating += 1
			_hud.get_effects_hud(notice.player).show_new_effect(effect.id, _on_hud_update_finished.bind(display))
	if fx != null:
		_play_fx(fx, display)
	else:
		_check_done(display)


## Animación del efecto sobre el alien (ShowFxOnAlien).
func show_fx_on_alien(player: int, effect_id: StringName) -> void:
	# Como en el original, Quemar también suena como Veneno (su case no tiene break).
	if effect_id == BURN_EFFECT:
		AudioManager.play_sfx(&"BurnFxOnAlienSnd")
	if effect_id == BURN_EFFECT or effect_id == POISON_EFFECT:
		AudioManager.play_sfx(&"PoisonFxOnAlienSnd")
	AudioManager.play_sfx(&"FxOnAlienSnd")
	var container := _fx_on_alien[player - 1]
	container.visible = true
	var effect := AlienRegistry.get_effect(effect_id) if not effect_id.is_empty() else null
	FlashArt.set_piece(container, effect.get_art(ArtRoles.HUD_FX) if effect != null else "", true)


func _on_fx_event(event_name: StringName, fx: FlashClip) -> void:
	var display: _Display = _fx_display.get(fx)
	if display == null:
		return
	match event_name:
		&"showNextFx":
			match display.state:
				_State.COMMON:
					display.common_index += 1
					if display.common_index < display.common.size():
						_show_common(display)
				_State.MAIN_STAT:
					AudioManager.play_sfx(&"FxPositiveNegativeOut")
					display.common_index += 1
					if display.common_index < display.common.size():
						_show_common(display)
				_:
					display.complex_index += 1
					_show_complex(display)
		&"fxEnd":
			_fx_display.erase(fx)
			fx.visible = false
			display.fx_left -= 1
			_check_done(display)


func _on_hud_update_finished(display: _Display) -> void:
	display.huds_updating -= 1
	_check_done(display)


func _on_effects_gone_hud_finished(display: _Display) -> void:
	for player: int in display.gone_players:
		idle_refresh_requested.emit(player)
	display.gone_players.clear()
	_on_hud_update_finished(display)


func _check_done(display: _Display) -> void:
	if display.done or display.fx_left > 0 or display.huds_updating > 0:
		return
	display.done = true
	if display.on_done.is_valid():
		display.on_done.call()
