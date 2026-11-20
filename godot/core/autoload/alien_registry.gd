extends Node
## Catálogo del contenido del juego (principio 1; D-033): aliens, efectos, objetos, torneos,
## escenarios, insignias, relojes, tienda, balance, reglas, partida nueva y configuración general.
##
## Al arrancar carga los Resources de res://data/ y registra los textos del juego
## (res://data/texts/*.translation) en el idioma de GameConfig (D-034). El resto del juego pide el
## contenido aquí por id y nunca carga los .tres por su ruta.
##
## Añadir contenido es añadir su .tres en la carpeta que le toca (por ejemplo, un alien nuevo en
## res://data/aliens/): no hace falta tocar código. Los Resources son de solo lectura; el estado
## de una partida o de una pelea vive en otros objetos y guarda solo los ids.

## Carpeta de datos del juego.
const DEFAULT_DATA_DIR: String = "res://data"

## Constantes de balance (balance/balance.tres).
var balance: BalanceData
## Opciones de reglas de las decisiones B1–B9 (balance/rules.tres).
var rules: GameRules
## Cómo empieza una partida nueva (balance/new_game.tres).
var new_game: NewGameData
## Tienda (shop/shop.tres).
var shop: ShopData
## Configuración general (config/game_config.tres).
var config: GameConfig
## Fórmulas del juego que indica el balance (D-010, D-037). Null si el balance o las reglas no
## se pudieron cargar.
var formulas: GameFormulas

var _data_dir: String = ""
var _errors: PackedStringArray = []
var _aliens: Dictionary[StringName, AlienData] = {}
var _effects: Dictionary[StringName, EffectData] = {}
var _items: Dictionary[StringName, ItemData] = {}
var _tournaments: Dictionary[StringName, TournamentData] = {}
var _stages: Dictionary[StringName, StageData] = {}
var _badges: Dictionary[StringName, BadgeData] = {}
var _watches: Dictionary[StringName, WatchData] = {}
var _alien_list: Array[AlienData] = []
var _effect_list: Array[EffectData] = []
var _item_list: Array[ItemData] = []
var _tournament_list: Array[TournamentData] = []
var _stage_list: Array[StageData] = []
var _badge_list: Array[BadgeData] = []
var _watch_list: Array[WatchData] = []


func _init() -> void:
	load_content(DEFAULT_DATA_DIR)


func _ready() -> void:
	register_texts()


## Carga, o vuelve a cargar, todo el contenido de una carpeta de datos. Devuelve true si no hubo
## errores. Los errores se notifican juntos en un solo mensaje de GameLog y quedan en
## get_load_errors().
func load_content(data_dir: String) -> bool:
	_clear()
	_data_dir = data_dir
	_effect_list.assign(_load_folder("effects", EffectData, "efecto"))
	_stage_list.assign(_load_folder("stages", StageData, "escenario"))
	_item_list.assign(_load_folder("items", ItemData, "objeto"))
	_alien_list.assign(_load_folder("aliens", AlienData, "alien"))
	_tournament_list.assign(_load_folder("tournaments", TournamentData, "torneo"))
	_badge_list.assign(_load_folder("badges", BadgeData, "insignia"))
	_watch_list.assign(_load_folder("watches", WatchData, "reloj"))
	_effects.assign(_index(_effect_list))
	_stages.assign(_index(_stage_list))
	_items.assign(_index(_item_list))
	_aliens.assign(_index(_alien_list))
	_tournaments.assign(_index(_tournament_list))
	_badges.assign(_index(_badge_list))
	_watches.assign(_index(_watch_list))
	balance = _load_single("balance/balance.tres", BalanceData) as BalanceData
	rules = _load_single("balance/rules.tres", GameRules) as GameRules
	new_game = _load_single("balance/new_game.tres", NewGameData) as NewGameData
	shop = _load_single("shop/shop.tres", ShopData) as ShopData
	config = _load_single("config/game_config.tres", GameConfig) as GameConfig
	if balance != null and rules != null:
		formulas = GameFormulas.create(balance, rules)
	_validate()
	if not _errors.is_empty():
		GameLog.error("AlienRegistry: errores al cargar %s (%d):\n- %s" % [data_dir, _errors.size(), "\n- ".join(_errors)])
	return _errors.is_empty()


## Registra en TranslationServer los textos de <carpeta de datos>/texts/ y fija el idioma de
## GameConfig. Devuelve el número de traducciones registradas.
func register_texts() -> int:
	var folder := _data_dir.path_join("texts")
	var registered := 0
	if DirAccess.dir_exists_absolute(folder):
		for entry: String in ResourceLoader.list_directory(folder):
			if entry.get_extension() != "translation":
				continue
			var translation := load(folder.path_join(entry)) as Translation
			if translation == null:
				GameLog.error("AlienRegistry: no se pudo cargar el texto %s." % folder.path_join(entry))
				continue
			TranslationServer.add_translation(translation)
			registered += 1
	if registered == 0:
		GameLog.error("AlienRegistry: no hay textos en %s." % folder)
	if config != null and not config.default_locale.is_empty():
		TranslationServer.set_locale(config.default_locale)
	return registered


## Errores de la última carga.
func get_load_errors() -> PackedStringArray:
	return _errors.duplicate()


## Carpeta de datos cargada.
func get_data_dir() -> String:
	return _data_dir


#region Consultas

## Alien con ese id, o null si no existe.
func get_alien(alien_id: StringName) -> AlienData:
	return _aliens.get(alien_id)


func has_alien(alien_id: StringName) -> bool:
	return _aliens.has(alien_id)


## Todos los aliens, en el orden del original.
func get_aliens() -> Array[AlienData]:
	return _alien_list.duplicate()


## Aliens disponibles en el juego (los que aparecen como rivales y cuentan para coleccionarlos).
func get_available_aliens() -> Array[AlienData]:
	var result: Array[AlienData] = []
	for alien: AlienData in _alien_list:
		if alien.available:
			result.append(alien)
	return result


## Efecto con ese id, o null si no existe.
func get_effect(effect_id: StringName) -> EffectData:
	return _effects.get(effect_id)


## Todos los efectos, en el orden del original.
func get_effects() -> Array[EffectData]:
	return _effect_list.duplicate()


## Objeto con ese id, o null si no existe.
func get_item(item_id: StringName) -> ItemData:
	return _items.get(item_id)


func has_item(item_id: StringName) -> bool:
	return _items.has(item_id)


## Todos los objetos, en el orden del original.
func get_items() -> Array[ItemData]:
	return _item_list.duplicate()


## Torneo con ese id, o null si no existe.
func get_tournament(tournament_id: StringName) -> TournamentData:
	return _tournaments.get(tournament_id)


## Todos los torneos, en orden.
func get_tournaments() -> Array[TournamentData]:
	return _tournament_list.duplicate()


## Torneo que da esa carta de héroe (TournamentData.card_id), o null.
func get_tournament_by_card(card_id: StringName) -> TournamentData:
	for tournament: TournamentData in _tournament_list:
		if tournament.card_id == card_id:
			return tournament
	return null


## Escenario con ese id, o null si no existe.
func get_stage(stage_id: StringName) -> StageData:
	return _stages.get(stage_id)


## Todos los escenarios, en orden.
func get_stages() -> Array[StageData]:
	return _stage_list.duplicate()


## Insignia con ese id, o null si no existe.
func get_badge(badge_id: StringName) -> BadgeData:
	return _badges.get(badge_id)


## Todas las insignias, en orden.
func get_badges() -> Array[BadgeData]:
	return _badge_list.duplicate()


## Reloj con ese id, o null si no existe.
func get_watch(watch_id: StringName) -> WatchData:
	return _watches.get(watch_id) as WatchData


func has_watch(watch_id: StringName) -> bool:
	return _watches.has(watch_id)


## Relojes en el orden del original (Watch1–Watch8).
func get_watches() -> Array[WatchData]:
	return _watch_list.duplicate()

#endregion

#region Carga

func _clear() -> void:
	_errors.clear()
	_aliens.clear()
	_effects.clear()
	_items.clear()
	_tournaments.clear()
	_stages.clear()
	_badges.clear()
	_watches.clear()
	_alien_list.clear()
	_effect_list.clear()
	_item_list.clear()
	_tournament_list.clear()
	_stage_list.clear()
	_badge_list.clear()
	_watch_list.clear()
	balance = null
	rules = null
	new_game = null
	shop = null
	config = null
	formulas = null


## Carga los .tres de una carpeta que sean del tipo indicado, ordenados por sort_order e id. Un id
## repetido es un error y se queda el primero en ese orden.
func _load_folder(folder: String, type: Script, kind: String) -> Array[ContentData]:
	var result: Array[ContentData] = []
	var by_id: Dictionary[StringName, ContentData] = {}
	var path := _data_dir.path_join(folder)
	if not DirAccess.dir_exists_absolute(path):
		_errors.append("no existe la carpeta de datos %s." % path)
		return result
	for entry: String in ResourceLoader.list_directory(path):
		if entry.ends_with("/") or not entry.get_extension() in ["tres", "res"]:
			continue
		var file_path := path.path_join(entry)
		var resource := load(file_path)
		if resource == null or not is_instance_of(resource, type):
			_errors.append("%s no es un %s." % [file_path, type.get_global_name()])
			continue
		var content := resource as ContentData
		if content.id.is_empty():
			_errors.append("%s no tiene id." % file_path)
			continue
		result.append(content)
	result.sort_custom(_sorts_before)
	var unique: Array[ContentData] = []
	for content: ContentData in result:
		if by_id.has(content.id):
			_errors.append("%s repetido: %s (%s y %s)." % [kind, content.id, by_id[content.id].resource_path, content.resource_path])
			continue
		by_id[content.id] = content
		unique.append(content)
	return unique


static func _sorts_before(a: ContentData, b: ContentData) -> bool:
	if a.sort_order != b.sort_order:
		return a.sort_order < b.sort_order
	return str(a.id) < str(b.id)


## Índice por id de una lista sin repetidos.
static func _index(list: Array) -> Dictionary[StringName, ContentData]:
	var index: Dictionary[StringName, ContentData] = {}
	for content: ContentData in list:
		index[content.id] = content
	return index


func _load_single(relative_path: String, type: Script) -> Resource:
	var path := _data_dir.path_join(relative_path)
	if not ResourceLoader.exists(path):
		_errors.append("falta %s." % path)
		return null
	var resource := load(path)
	if resource == null or not is_instance_of(resource, type):
		_errors.append("%s no es un %s." % [path, type.get_global_name()])
		return null
	return resource

#endregion

#region Validación

## Comprueba que las referencias entre contenidos apuntan a contenido registrado, que cada efecto
## tiene el script de su comportamiento (D-039) y que existen las animaciones de cada alien que
## las indica (D-041; no se cargan aquí, solo al usarlas).
func _validate() -> void:
	for list: Array in [_effect_list, _stage_list, _item_list, _alien_list, _tournament_list, _badge_list, _watch_list]:
		for content: ContentData in list:
			_check_art(content)
	for effect: EffectData in _effect_list:
		if not EffectBehaviors.exists(effect.behavior):
			_errors.append("el efecto %s usa un comportamiento que no existe: %s." % [effect.id, EffectBehaviors.script_path(effect.behavior)])
	for alien: AlienData in _alien_list:
		if alien.skills.is_empty():
			_errors.append("el alien %s no tiene habilidades." % alien.id)
		if alien.has_view() and not ResourceLoader.exists(alien.view_path):
			_errors.append("el alien %s indica unas animaciones que no existen: %s." % [alien.id, alien.view_path])
		for skill: SkillData in alien.skills:
			if skill == null:
				_errors.append("el alien %s tiene una habilidad vacía." % alien.id)
				continue
			_check_effects(skill.effects, "%s.%s" % [alien.id, skill.id])
	for item: ItemData in _item_list:
		_check_effects(item.effects, "el objeto %s" % item.id)
	for tournament: TournamentData in _tournament_list:
		_check_tournament(tournament)
	if shop != null:
		for entry: ShopEntryData in shop.entries:
			if (entry.item == null) == (entry.alien == null):
				_errors.append("una opción de la tienda debe vender un objeto o un alien.")
			_check_alien(entry.alien, "la tienda")
			_check_item(entry.item, "la tienda")
		for item: ItemData in shop.inventory_order:
			_check_item(item, "el orden del inventario")
	if new_game != null:
		for item: ItemData in new_game.starting_items:
			_check_item(item, "la partida nueva")
		for alien: AlienData in new_game.first_alien_choices:
			_check_alien(alien, "la partida nueva")
		_check_alien(new_game.default_first_alien, "la partida nueva")
	if rules != null:
		_check_item(rules.ai_emergency_item, "las reglas")


## Comprueba que existen las escenas del arte que indica el contenido (D-047; no se cargan aquí).
func _check_art(content: ContentData) -> void:
	for role: StringName in content.art:
		var path := content.art[role]
		if path.is_empty() or not ResourceLoader.exists(path):
			_errors.append("%s indica un arte «%s» que no existe: %s." % [content.resource_path.get_file(), role, path])


func _check_tournament(tournament: TournamentData) -> void:
	var context := "el torneo %s" % tournament.id
	_check_alien(tournament.required_alien, context)
	_check_alien(tournament.reward_alien, context)
	_check_item(tournament.reward_item, context)
	if tournament.fights.is_empty():
		_errors.append("%s no tiene peleas." % context)
	for fight: TournamentFightData in tournament.fights:
		if fight.stage == null or not _stages.has(fight.stage.id):
			_errors.append("%s tiene una pelea sin escenario registrado." % context)
		if fight.rivals.is_empty():
			_errors.append("%s tiene una pelea sin rivales." % context)
		for rival: RivalSlotData in fight.rivals:
			_check_alien(rival.alien, context)
		for item: ItemData in fight.rival_items:
			_check_item(item, context)


func _check_effects(applications: Array[EffectApplicationData], context: String) -> void:
	for application: EffectApplicationData in applications:
		if application == null or application.effect == null:
			_errors.append("%s tiene un efecto vacío." % context)
		elif not _effects.has(application.effect.id):
			_errors.append("%s usa un efecto no registrado: %s." % [context, application.effect.id])


## Un alien vacío es válido (por ejemplo, un rival aleatorio); uno no registrado, no.
func _check_alien(alien: AlienData, context: String) -> void:
	if alien != null and not _aliens.has(alien.id):
		_errors.append("%s usa un alien no registrado: %s." % [context, alien.id])


func _check_item(item: ItemData, context: String) -> void:
	if item != null and not _items.has(item.id):
		_errors.append("%s usa un objeto no registrado: %s." % [context, item.id])

#endregion
