@tool
class_name DataImporter
extends RefCounted
## Importa los datos del juego original y genera el contenido de res://data/ (D-011, D-033).
##
## Lee config.json, config.xml y texts-eng.xml de una carpeta de origen y escribe:
## - un .tres por alien, efecto, objeto, torneo, escenario, insignia y reloj;
## - balance.tres, rules.tres y new_game.tres en balance/, shop.tres en shop/ y game_config.tres
##   en config/;
## - texts/texts.csv con los textos en español (Godot lo convierte en traducción al importarlo).
##
## Después de importar, los .tres son la fuente de verdad y se editan en el inspector. Por eso el
## importador no escribe nada si ya hay datos, salvo que se le pida (overwrite). Nunca borra
## archivos: el contenido añadido a mano (por ejemplo, un alien nuevo) se conserva.
##
## Las animaciones de cada alien (campo view_path, hito 4), el fondo de cada escenario (campo
## scene_path, hito 5) y el arte de la interfaz de cada contenido (campo art, D-047) no salen de
## estos archivos: los crea la herramienta de assets. Si se sobrescribe un contenido que ya los
## tenía, se conservan.
##
## Lo que no está en los archivos de datos sale del código del original y está transcrito aquí:
## los 24 tipos de efecto, los objetos especiales y sus límites de uso, los 8 relojes, el reloj y
## el alien iniciales, el máximo de unidades por objeto y los valores de GameRules.
##
## No lanza errores del motor: todo problema queda en el DataImportReport que devuelve run().

const DEFAULT_SOURCE_DIR: String = "res://tools/data_import/source"
const DEFAULT_OUTPUT_DIR: String = "res://data"
const CONFIG_JSON: String = "config.json"
const CONFIG_XML: String = "config.xml"
const TEXTS_XML: String = "texts-eng.xml"

## Idioma de los textos: texts-eng.xml está en español pese a su nombre (DISEÑO §14.6).
const TEXTS_LOCALE: String = "es"
## Archivo de textos generado, relativo a la carpeta de salida.
const TEXTS_FILE: String = "texts/texts.csv"
## Claves de texts-eng.xml que no son textos visibles (D-034): listas de códigos (Fase 3) y
## opciones de Flash.
const EXCLUDED_TEXT_PREFIXES: Array[String] = ["codes-"]
const EXCLUDED_TEXT_KEYS: Array[String] = ["ContextMenuItems", "frame_label_default"]
## Correcciones de texto. B7: el original llama "Limpieza" a Drain, igual que a Wipe.
const TEXT_FIXES: Dictionary[String, String] = {"Effect_Drain": "Drenar"}

## Valores especiales de config.json.
const RANDOM_ALIEN: String = "Random"
const NO_REFERENCE: String = "none"

## Escenarios del original (DISEÑO §14.5).
const STAGE_IDS: Array[StringName] = [&"background1", &"background2", &"background3"]

# Valores del código del original (GameManager.CreateNewPlayer, Battle.CanItemBeUsed, Inventory).
const STARTING_WATCH: StringName = &"Watch1"
## Relojes del original: Watch1–Watch8 (WatchSelectionScreen).
const WATCH_COUNT: int = 8
const DEFAULT_FIRST_ALIEN: StringName = &"Insectoid"
const MAX_ITEM_AMOUNT: int = 99
const ITEM_SPECIALS: Dictionary[StringName, int] = {
	&"Switch": ItemData.Special.SWITCH_ALIEN,
	&"SwitchE": ItemData.Special.SWITCH_OPPONENT_ALIEN,
}
const ITEM_USE_LIMITS: Dictionary[StringName, int] = {
	&"Invulnerability": ItemData.UseLimit.ONCE_PER_TURN,
	&"Doubleaction": ItemData.UseLimit.ONCE_PER_TURN,
	&"Bonusxp": ItemData.UseLimit.ONCE_PER_BATTLE,
	&"Bonusgold": ItemData.UseLimit.ONCE_PER_BATTLE,
}

# Valores iniciales de GameRules: el comportamiento elegido en cada decisión.
## B4 · D-014: daño mínimo del original.
const RULES_MIN_DAMAGE: int = 1
## B5 · D-015: objeto de emergencia de la IA.
const RULES_AI_EMERGENCY_ITEM: StringName = &"Purify"

# Columnas de la tabla de efectos.
const _SELF: int = EffectData.Target.SELF
const _OPPONENT: int = EffectData.Target.OPPONENT
const _E1: int = EffectData.Phase.E1
const _E2: int = EffectData.Phase.E2
const _E3: int = EffectData.Phase.E3
const _E4: int = EffectData.Phase.E4
const _ITEM: int = EffectData.Phase.ITEM
const _NO_STAT: int = EffectData.Stat.NONE
const _HP: int = EffectData.Stat.HP
const _MP: int = EffectData.Stat.MP
const _STR: int = EffectData.Stat.STRENGTH
const _DEF: int = EffectData.Stat.DEFENSE
const _AGL: int = EffectData.Stat.AGILITY
const _IMMEDIATE: int = 1
const _STATE: int = 2
const _ANNOUNCEABLE: int = 4
const _UNIQUE: int = 8
const _IGNORES_CHANCE: int = 16
const _LOWERS_STAT: int = 32

## Tipos de efecto transcritos de players/effects/Effect_*.as (InitializeEffect y DoesEffect) y de
## EffectsFactory, en el orden de EffectsFactory. Columnas: id, a quién afecta, fase en que actúa,
## fase en que se consume desde habilidad, ídem desde objeto, turnos base, banderas, stat que
## señala la interfaz e ids de los efectos que lo bloquean.
const EFFECT_TYPES: Array[Array] = [
	[&"Heal", _SELF, _E3, _E3, _E3, 0, _IMMEDIATE | _ANNOUNCEABLE, _HP, []],
	[&"Courage", _SELF, _E3, _E3, _E3, 0, 0, _STR, []],
	[&"Hardness", _SELF, _E3, _E2, _E2, 0, 0, _DEF, []],
	[&"Adrenalin", _SELF, _E3, _E3, _E1, 0, 0, _AGL, []],
	[&"Purify", _SELF, _E3, _E3, _E3, 0, _IMMEDIATE | _ANNOUNCEABLE, _NO_STAT, []],
	[&"Damage_Reduction", _SELF, _E3, _E2, _E2, 0, _IGNORES_CHANCE, _NO_STAT, []],
	[&"Defense_Recharge", _SELF, _E3, _E3, _E3, 0, _IMMEDIATE | _IGNORES_CHANCE, _NO_STAT, []],
	[&"HP_regeneration", _SELF, _E1, _E1, _E1, 0, _STATE | _ANNOUNCEABLE | _UNIQUE, _HP, []],
	[&"Poison", _OPPONENT, _E4, _E4, _E4, 0, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, []],
	[&"Burn", _OPPONENT, _E4, _E4, _E4, 0, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, []],
	[&"Blind", _OPPONENT, _E3, _E3, _E3, 1, _LOWERS_STAT, _STR, []],
	[&"Weakening", _OPPONENT, _E3, _E2, _E2, 1, _LOWERS_STAT, _DEF, []],
	[&"Brake", _OPPONENT, _E3, _E3, _E3, 1, _LOWERS_STAT, _AGL, []],
	[&"Taunt", _OPPONENT, _E3, _E1, _E1, 1, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, [&"Paralyze"]],
	[&"Paralyze", _OPPONENT, _E3, _E1, _E1, 1, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, [&"Taunt"]],
	[&"Trapped", _OPPONENT, _E3, _E1, _E1, 1, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, []],
	[&"Drain", _OPPONENT, _E3, _E3, _E3, 0, _IMMEDIATE | _LOWERS_STAT, _MP, []],
	[&"Wipe", _OPPONENT, _E3, _E3, _E3, 0, _IMMEDIATE | _ANNOUNCEABLE, _NO_STAT, []],
	[&"Recharge", _SELF, _E3, _E3, _E3, 0, _IMMEDIATE | _ANNOUNCEABLE | _IGNORES_CHANCE, _MP, []],
	[&"Invulnerability", _SELF, _E3, _E2, _E2, 0, _STATE | _ANNOUNCEABLE | _UNIQUE, _NO_STAT, []],
	[&"Bonusxp", _SELF, _ITEM, _ITEM, _ITEM, 0, _IMMEDIATE, _NO_STAT, []],
	[&"Bonusgold", _SELF, _ITEM, _ITEM, _ITEM, 0, _IMMEDIATE, _NO_STAT, []],
	[&"Revive", _SELF, _ITEM, _ITEM, _ITEM, 0, _IMMEDIATE | _IGNORES_CHANCE, _NO_STAT, []],
	[&"Doubleaction", _SELF, _ITEM, _ITEM, _ITEM, 0, _IMMEDIATE | _ANNOUNCEABLE | _IGNORES_CHANCE, _NO_STAT, []],
]

var _report: DataImportReport
var _output_dir: String = ""
var _config_terms: Dictionary[String, String] = {}
var _texts: Dictionary[String, String] = {}
var _effects: Dictionary[StringName, EffectData] = {}
var _stages: Dictionary[StringName, StageData] = {}
var _items: Dictionary[StringName, ItemData] = {}
var _aliens: Dictionary[StringName, AlienData] = {}


## Importa desde source_dir y escribe en output_dir. Si output_dir ya tiene datos importados, no
## escribe nada salvo que overwrite sea true.
func run(source_dir: String = DEFAULT_SOURCE_DIR, output_dir: String = DEFAULT_OUTPUT_DIR, overwrite: bool = false) -> DataImportReport:
	_report = DataImportReport.new()
	_output_dir = output_dir
	_config_terms.clear()
	_texts.clear()
	_effects.clear()
	_stages.clear()
	_items.clear()
	_aliens.clear()
	if not overwrite and has_imported_data(output_dir):
		_report.add_error("Ya hay datos importados en %s. Para regenerarlos hay que pedir sobrescribir (se pierden los cambios hechos en el inspector a esos archivos)." % output_dir)
		return _report
	var config := _read_json(source_dir.path_join(CONFIG_JSON))
	_config_terms = _read_terms(source_dir.path_join(CONFIG_XML))
	_texts = _read_terms(source_dir.path_join(TEXTS_XML))
	if not _report.is_ok():
		return _report
	_import_effects()
	_import_stages(config)
	_import_items(config)
	_import_aliens(config)
	_import_tournaments(config)
	_import_shop(config)
	_import_balance(config)
	_import_new_game(config)
	_import_rules()
	_import_game_config()
	_import_badges()
	_import_watches()
	_write_texts()
	return _report


## true si la carpeta ya contiene datos importados.
static func has_imported_data(output_dir: String) -> bool:
	if FileAccess.file_exists(output_dir.path_join("balance/balance.tres")):
		return true
	var aliens_dir := output_dir.path_join("aliens")
	if not DirAccess.dir_exists_absolute(aliens_dir):
		return false
	for file_name: String in DirAccess.get_files_at(aliens_dir):
		if file_name.get_extension() == "tres":
			return true
	return false


#region Lectura de los archivos de origen

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		_report.add_error("No existe el archivo de origen %s." % path)
		return {}
	var json := JSON.new()
	var error := json.parse(FileAccess.get_file_as_string(path))
	if error != OK:
		_report.add_error("%s no es JSON válido (línea %d): %s" % [path, json.get_error_line() + 1, json.get_error_message()])
		return {}
	var data: Variant = json.data
	if not data is Dictionary:
		_report.add_error("%s no contiene un objeto JSON." % path)
		return {}
	return data


## Lee los <term key="...">valor</term> de un XML del original, en orden.
func _read_terms(path: String) -> Dictionary[String, String]:
	var terms: Dictionary[String, String] = {}
	if not FileAccess.file_exists(path):
		_report.add_error("No existe el archivo de origen %s." % path)
		return terms
	var parser := XMLParser.new()
	var error := parser.open(path)
	if error != OK:
		_report.add_error("No se pudo abrir %s (error %d)." % [path, error])
		return terms
	var key := ""
	var value := ""
	var inside_term := false
	while parser.read() == OK:
		match parser.get_node_type():
			XMLParser.NODE_ELEMENT:
				if parser.get_node_name() == "term":
					key = parser.get_named_attribute_value_safe("key")
					value = ""
					inside_term = not parser.is_empty()
					if not inside_term:
						terms[key] = ""
			XMLParser.NODE_TEXT:
				if inside_term:
					value += parser.get_node_data()
			XMLParser.NODE_CDATA:
				if inside_term:
					value += parser.get_node_name()
			XMLParser.NODE_ELEMENT_END:
				if inside_term and parser.get_node_name() == "term":
					if terms.has(key):
						_report.add_warning("Clave repetida en %s: %s." % [path.get_file(), key])
					terms[key] = value
					inside_term = false
	if terms.is_empty():
		_report.add_error("%s no tiene ningún <term>." % path)
	return terms

#endregion

#region Contenido

func _import_effects() -> void:
	var order := 0
	for row: Array in EFFECT_TYPES:
		var effect := EffectData.new()
		effect.id = row[0]
		effect.sort_order = order
		effect.name_key = _text_key("Effect_%s" % effect.id, false)
		effect.behavior = StringName(str(effect.id).to_snake_case())
		effect.target = row[1] as EffectData.Target
		effect.applies_at = row[2] as EffectData.Phase
		effect.consumed_at = row[3] as EffectData.Phase
		effect.consumed_at_from_item = row[4] as EffectData.Phase
		effect.base_turns = row[5]
		var flags: int = row[6]
		effect.immediate = flags & _IMMEDIATE != 0
		effect.is_state_effect = flags & _STATE != 0
		effect.is_announceable = flags & _ANNOUNCEABLE != 0
		effect.unique = flags & _UNIQUE != 0
		effect.ignores_chance = flags & _IGNORES_CHANCE != 0
		effect.lowers_stat = flags & _LOWERS_STAT != 0
		effect.affected_stat = row[7] as EffectData.Stat
		var blocked_by: Array[StringName] = []
		blocked_by.assign(row[8])
		effect.blocked_by = blocked_by
		_effects[effect.id] = effect
		_save(effect, "effects", &"effects")
		order += 1


func _import_stages(config: Dictionary) -> void:
	var stage_ids: Array[StringName] = STAGE_IDS.duplicate()
	for tournament: Dictionary in _dictionaries(config, "tournaments"):
		for fight: Dictionary in _dictionaries(tournament, "fightsInfos"):
			var stage_id := StringName(_string(fight, "background"))
			if not stage_ids.has(stage_id):
				_report.add_warning("El torneo %s usa un escenario que no es del original: %s." % [_string(tournament, "id"), stage_id])
				stage_ids.append(stage_id)
	var order := 0
	for stage_id: StringName in stage_ids:
		var stage := StageData.new()
		stage.id = stage_id
		stage.sort_order = order
		stage.scene_path = _existing_link("stages", stage_id, "scene_path")
		_stages[stage_id] = stage
		_save(stage, "stages", &"stages")
		order += 1


func _import_items(config: Dictionary) -> void:
	var order := 0
	for data: Dictionary in _dictionaries(config, "items"):
		var item := ItemData.new()
		item.id = StringName(_string(data, "id"))
		item.sort_order = order
		item.name_key = _text_key("Item_%s_Name" % item.id, true)
		item.description_key = _text_key("%sShopDescription" % item.id, false)
		item.targetable = bool(data.get("targeteable", false))
		var effects: Array[EffectApplicationData] = []
		var effect_index := 0
		for effect_data: Dictionary in _dictionaries(data, "effects"):
			var application := _create_effect_application(effect_data, "effect_%d" % effect_index, item.id)
			if application != null:
				effects.append(application)
			effect_index += 1
		item.effects = effects
		item.special = int(ITEM_SPECIALS.get(item.id, ItemData.Special.NONE)) as ItemData.Special
		item.use_limit = int(ITEM_USE_LIMITS.get(item.id, ItemData.UseLimit.NONE)) as ItemData.UseLimit
		if _items.has(item.id):
			_report.add_error("Objeto repetido en config.json: %s." % item.id)
		_items[item.id] = item
		_save(item, "items", &"items")
		order += 1


func _import_aliens(config: Dictionary) -> void:
	var available: PackedStringArray = []
	for alien_id: String in _string(config, "availablealienslist").split(",", false):
		available.append(alien_id.strip_edges())
	var starting_info: Dictionary[String, Dictionary] = {}
	for offset: Dictionary in _dictionaries(config, "playeraliensoffset"):
		starting_info[_string(offset, "alien")] = offset
	var order := 0
	for data: Dictionary in _dictionaries(config, "aliens"):
		var alien := AlienData.new()
		alien.id = StringName(_string(data, "id"))
		alien.sort_order = order
		alien.name_key = _text_key("%sName" % alien.id, true)
		# B8: comparación exacta del id, no como subcadena.
		alien.available = available.has(str(alien.id))
		alien.menu_order = _menu_order(alien.id)
		var ratios := _dictionary(data, "ratios")
		alien.hp_ratio = _int(ratios, "hp")
		alien.mp_ratio = _int(ratios, "mp")
		alien.strength_ratio = _int(ratios, "str")
		alien.defense_ratio = _int(ratios, "def")
		alien.agility_ratio = _int(ratios, "ag")
		alien.money_value = _int(ratios, "mv")
		alien.xp_value = _int(ratios, "xv")
		alien.spawn_weight = _int(ratios, "creationchance")
		alien.min_level_to_appear = _int(ratios, "alienlevelreq")
		var start: Dictionary = starting_info.get(str(alien.id), {})
		alien.starting_xp = _int(start, "alienxp")
		alien.starting_trained_strength = _int(start, "trainedstr")
		alien.starting_trained_defense = _int(start, "traineddef")
		alien.starting_trained_agility = _int(start, "trainedag")
		alien.hit_sound = _create_sound_cue(_dictionary(data, "hitsoundinfo"), "hit_sound")
		var skills: Array[SkillData] = []
		for skill_data: Dictionary in _dictionaries(data, "skills"):
			skills.append(_create_skill(alien.id, skill_data))
		alien.skills = skills
		alien.view_path = _existing_link("aliens", alien.id, "view_path")
		if _aliens.has(alien.id):
			_report.add_error("Alien repetido en config.json: %s." % alien.id)
		_aliens[alien.id] = alien
		_save(alien, "aliens", &"aliens")
		order += 1
	for alien_id: String in available:
		if not _aliens.has(StringName(alien_id)):
			_report.add_error("availablealienslist nombra un alien que no existe: %s." % alien_id)
	for alien_id: String in starting_info:
		if not _aliens.has(StringName(alien_id)):
			_report.add_error("playeraliensoffset nombra un alien que no existe: %s." % alien_id)


## Valor de un enlace a los assets (view_path de un alien, scene_path de un escenario) si ya
## existía el archivo: lo pone la herramienta de assets. Se lee del texto para no cargar el
## archivo anterior.
func _existing_link(folder: String, content_id: StringName, property: String) -> String:
	var path := _output_dir.path_join(folder).path_join(str(content_id).to_snake_case() + ".tres")
	if not FileAccess.file_exists(path):
		return ""
	var found := RegEx.create_from_string("(?m)^%s = \"([^\"]*)\"" % property).search(FileAccess.get_file_as_string(path))
	return found.get_string(1) if found != null else ""


## Arte de la interfaz (ContentData.art, D-047) del archivo que ya hay en [param path], o vacío.
## Lo pone la herramienta de assets y se conserva al sobrescribir.
static func _existing_art(path: String) -> Dictionary[StringName, String]:
	var result: Dictionary[StringName, String] = {}
	if not FileAccess.file_exists(path):
		return result
	var existing := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as ContentData
	if existing != null:
		result.assign(existing.art)
	return result


func _create_skill(alien_id: StringName, data: Dictionary) -> SkillData:
	var skill := SkillData.new()
	skill.id = StringName(_string(data, "id"))
	skill.resource_scene_unique_id = "skill_%s" % skill.id
	skill.name_key = _text_key("%s%s" % [alien_id, skill.id], false)
	var kind := _int(data, "type")
	if kind != SkillData.Kind.ATTACK and kind != SkillData.Kind.DEFENSE:
		_report.add_error("Tipo de habilidad desconocido en %s.%s: %d." % [alien_id, skill.id, kind])
		kind = SkillData.Kind.ATTACK
	skill.kind = kind as SkillData.Kind
	skill.required_level = maxi(_int(data, "level"), 1)
	skill.power = _float(data, "power")
	skill.mp_cost = _int(data, "mpcost")
	var sounds: Array[SoundCueData] = []
	var sound_index := 0
	for sound_data: Dictionary in _dictionaries(data, "soundinfo"):
		var sound := _create_sound_cue(sound_data, "skill_%s_sound_%d" % [skill.id, sound_index])
		if sound != null:
			sounds.append(sound)
		sound_index += 1
	skill.sounds = sounds
	var effects: Array[EffectApplicationData] = []
	var effect_index := 0
	for effect_data: Dictionary in _dictionaries(data, "effects"):
		var application := _create_effect_application(effect_data, "skill_%s_effect_%d" % [skill.id, effect_index], StringName("%s.%s" % [alien_id, skill.id]))
		if application != null:
			effects.append(application)
		effect_index += 1
	skill.effects = effects
	return skill


## Un sonido vacío ("soundid": "") significa que no hay sonido: devuelve null.
func _create_sound_cue(data: Dictionary, unique_id: String) -> SoundCueData:
	var sound_id := _string(data, "soundid")
	if sound_id.is_empty():
		return null
	var sound := SoundCueData.new()
	sound.resource_scene_unique_id = unique_id
	sound.sound_id = StringName(sound_id)
	sound.volume = _float(data, "volume", 1.0)
	return sound


func _create_effect_application(data: Dictionary, unique_id: String, owner: StringName) -> EffectApplicationData:
	var effect_id := StringName(_string(data, "id"))
	var effect: EffectData = _effects.get(effect_id)
	if effect == null:
		_report.add_error("%s usa un efecto desconocido: %s." % [owner, effect_id])
		return null
	var application := EffectApplicationData.new()
	application.resource_scene_unique_id = unique_id
	application.effect = effect
	application.power = _int(data, "power")
	# Los objetos no traen probabilidad ni turnos: aplican siempre y duran base_turns + 1.
	application.chance = _int(data, "chance", 100)
	application.min_turns = _int(data, "minturns")
	application.max_turns = _int(data, "maxturns")
	return application


func _import_tournaments(config: Dictionary) -> void:
	var order := 0
	for data: Dictionary in _dictionaries(config, "tournaments"):
		var tournament := TournamentData.new()
		tournament.id = StringName(_string(data, "id"))
		tournament.sort_order = order
		tournament.name_key = _text_key("%s_Name" % tournament.id, true)
		tournament.required_player_level = _int(data, "level_req")
		tournament.required_alien = _find_alien(_string(data, "alien_req"), tournament.id)
		tournament.entry_fee = _int(data, "gold_req")
		tournament.min_team_size = _int(data, "min_team_aliens")
		tournament.max_team_size = _int(data, "max_team_aliens")
		tournament.card_id = StringName(_string(data, "card"))
		tournament.card_name_key = _text_key("%sName" % tournament.card_id, true)
		tournament.reward_gold = _int(data, "reward_gold")
		tournament.reward_xp = _int(data, "reward_xp")
		tournament.reward_item = _find_item(_string(data, "reward_item"), tournament.id)
		tournament.reward_alien = _find_alien(_string(data, "reward_alien"), tournament.id)
		var fights: Array[TournamentFightData] = []
		var fight_index := 0
		for fight_data: Dictionary in _dictionaries(data, "fightsInfos"):
			fights.append(_create_fight(tournament.id, fight_index, fight_data))
			fight_index += 1
		tournament.fights = fights
		if fights.is_empty():
			_report.add_error("El torneo %s no tiene peleas." % tournament.id)
		_save(tournament, "tournaments", &"tournaments")
		order += 1


func _create_fight(tournament_id: StringName, fight_index: int, data: Dictionary) -> TournamentFightData:
	var fight := TournamentFightData.new()
	fight.resource_scene_unique_id = "fight_%d" % fight_index
	var stage_id := StringName(_string(data, "background"))
	fight.stage = _stages.get(stage_id)
	var rivals: Array[RivalSlotData] = []
	var rival_index := 0
	for rival_data: Dictionary in _dictionaries(data, "aliens"):
		var rival := RivalSlotData.new()
		rival.resource_scene_unique_id = "fight_%d_rival_%d" % [fight_index, rival_index]
		var alien_id := _string(rival_data, "alienID")
		if alien_id != RANDOM_ALIEN:
			rival.alien = _find_alien(alien_id, tournament_id)
		rival.level = clampi(_int(rival_data, "alienLevel", 1), 1, 99)
		rival.trained_strength = _float(rival_data, "trainedstr")
		rival.trained_defense = _float(rival_data, "traineddef")
		rival.trained_agility = _float(rival_data, "trainedag")
		rivals.append(rival)
		rival_index += 1
	fight.rivals = rivals
	if rivals.is_empty():
		_report.add_error("La pelea %d del torneo %s no tiene rivales." % [fight_index + 1, tournament_id])
	# El formato de items no aparece en los datos (todas las listas están vacías): se aceptan ids
	# sueltos o {"item": id}, como en la sección test.
	var rival_items: Array[ItemData] = []
	for entry: Variant in _array(data, "items"):
		var item_id := str(entry) if entry is String else _string(entry as Dictionary, "item") if entry is Dictionary else ""
		var item := _find_item(item_id, tournament_id)
		if item != null:
			rival_items.append(item)
	fight.rival_items = rival_items
	return fight


func _import_shop(config: Dictionary) -> void:
	var shop_config := _dictionary(config, "shop")
	var shop := ShopData.new()
	var entries: Array[ShopEntryData] = []
	var entry_index := 0
	for data: Dictionary in _dictionaries(shop_config, "options"):
		var entry := ShopEntryData.new()
		entry.resource_scene_unique_id = "entry_%d" % entry_index
		var kind := _string(data, "type")
		match kind:
			"item":
				entry.item = _find_item(_string(data, "id"), &"shop")
			"alien":
				entry.alien = _find_alien(_string(data, "id"), &"shop")
			_:
				_report.add_error("Tipo de opción de tienda desconocido: %s." % kind)
		entry.price = _int(data, "price")
		entry.required_player_level = _int(data, "lvl")
		entries.append(entry)
		entry_index += 1
	shop.entries = entries
	var inventory_order: Array[ItemData] = []
	for item_id: Variant in _array(shop_config, "inventoryorder"):
		var item := _find_item(str(item_id), &"shop")
		if item != null:
			inventory_order.append(item)
	shop.inventory_order = inventory_order
	_save(shop, "shop", &"shop", "shop")


func _import_balance(config: Dictionary) -> void:
	var general := _dictionary(config, "general")
	var stats := _dictionary(config, "alienStats")
	var balance := BalanceData.new()
	balance.critical_multiplier = _float(general, "critical_multiplier")
	balance.critical_base_damage = _int(general, "critical_base_damage")
	balance.critical_base_chance = _float(general, "critical_base_chance")
	balance.critical_max_chance = _float(general, "critical_max_chance")
	balance.evasion_base_chance = _float(general, "evasion_base_chance")
	balance.evasion_max_chance = _float(general, "evasion_max_chance")
	balance.base_hp = _int(stats, "baseHP")
	balance.delta_hp = _int(stats, "deltaHP")
	balance.base_mp = _int(stats, "baseMP")
	balance.delta_mp = _int(stats, "deltaMP")
	balance.base_strength = _int(stats, "baseSTR")
	balance.delta_strength = _int(stats, "deltaSTR")
	balance.training_delta_strength = _int(stats, "trainingDeltaSTR")
	balance.base_defense = _int(stats, "baseDEF")
	balance.delta_defense = _int(stats, "deltaDEF")
	balance.training_delta_defense = _int(stats, "trainingDeltaDEF")
	balance.base_agility = _int(stats, "baseAGL")
	balance.delta_agility = _int(stats, "deltaAGL")
	balance.training_delta_agility = _int(stats, "trainingDeltaAGL")
	balance.stat_training_cost = _int(general, "stat_training_cost")
	var reductions: Array[RivalStatReductionData] = []
	var reduction_index := 0
	for data: Dictionary in _dictionaries(config, "ai_alien_stats_reduction"):
		var reduction := RivalStatReductionData.new()
		reduction.resource_scene_unique_id = "rival_stat_reduction_%d" % reduction_index
		reduction.min_level = _int(data, "rangeMinLevel")
		reduction.max_level = _int(data, "rangeMaxLevel")
		var multipliers := _dictionary(data, "statsMax")
		reduction.strength = _float(multipliers, "str")
		reduction.defense = _float(multipliers, "def")
		reduction.agility = _float(multipliers, "agl")
		reductions.append(reduction)
		reduction_index += 1
	balance.rival_stat_reductions = reductions
	balance.max_item_amount = MAX_ITEM_AMOUNT
	_save(balance, "balance", &"balance", "balance")


func _import_new_game(config: Dictionary) -> void:
	var general := _dictionary(config, "general")
	var new_game := NewGameData.new()
	new_game.starting_gold = _int(general, "starting_gold")
	new_game.starting_xp = _int(general, "starting_xp")
	var starting_items: Array[ItemData] = []
	for item_id: Variant in _array(general, "starting_items"):
		var item := _find_item(str(item_id), &"general.starting_items")
		if item != null:
			starting_items.append(item)
	new_game.starting_items = starting_items
	new_game.starting_watch = STARTING_WATCH
	var choices: Array[AlienData] = []
	for alien_id: Variant in _array(_dictionary(config, "firstAliensForSelection"), "ids"):
		var alien := _find_alien(str(alien_id), &"firstAliensForSelection")
		if alien != null:
			choices.append(alien)
	new_game.first_alien_choices = choices
	new_game.default_first_alien = _find_alien(str(DEFAULT_FIRST_ALIEN), &"new_game")
	_save(new_game, "balance", &"new_game", "new_game")


func _import_rules() -> void:
	var rules := GameRules.new()
	rules.min_damage = RULES_MIN_DAMAGE
	rules.ai_emergency_item = _find_item(str(RULES_AI_EMERGENCY_ITEM), &"rules")
	_save(rules, "balance", &"rules", "rules")


func _import_game_config() -> void:
	var game_config := GameConfig.new()
	game_config.default_locale = TEXTS_LOCALE
	game_config.tutorial_enabled = _term_bool("tutorial_active")
	game_config.skip_menu_intro = _term_bool("skip_menu_intro")
	game_config.master_volume = _config_terms.get("master_volume", "1").to_float()
	game_config.hud_stats_slide = _config_terms.get("StatsDeltaX", "210").to_float()
	game_config.hud_swaps_slide = _config_terms.get("SwapsDeltaX", "160").to_float()
	game_config.shop_item_info_offset = Vector2(_config_terms.get("ItemInfoOffsetX", "-2").to_float(), _config_terms.get("ItemInfoOffsetY", "-4").to_float())
	var volumes: Dictionary[StringName, float] = {}
	var voices: Dictionary[StringName, StringName] = {}
	var voice_key := RegEx.create_from_string("^Tutorial\\w+BenVoice$")
	for key: String in _config_terms:
		if key.begins_with("Volume_"):
			volumes[StringName(key.trim_prefix("Volume_"))] = _config_terms[key].to_float()
		elif voice_key.search(key) != null:
			voices[StringName(key)] = StringName(_config_terms[key].strip_edges())
	game_config.sound_volumes = volumes
	game_config.tutorial_voices = voices
	_save(game_config, "config", &"config", "game_config")


func _import_badges() -> void:
	var order := 0
	for key: String in _config_terms:
		if not key.begins_with("badge_name_"):
			continue
		var badge := BadgeData.new()
		badge.id = StringName(key.trim_prefix("badge_name_"))
		badge.sort_order = order
		badge.original_name = _config_terms[key].strip_edges()
		# Las insignias no tienen textos en el original: sus textos están en texts_remake.csv.
		badge.name_key = StringName("Badge_%s_Name" % badge.id)
		badge.description_key = StringName("Badge_%s_Description" % badge.id)
		_save(badge, "badges", &"badges")
		order += 1


func _import_watches() -> void:
	for number: int in range(1, WATCH_COUNT + 1):
		var watch := WatchData.new()
		watch.id = StringName("Watch%d" % number)
		watch.sort_order = number
		watch.name_key = _text_key("Watch%dName" % number, true)
		_save(watch, "watches", &"watches")


func _menu_order(alien_id: StringName) -> int:
	for key: String in _config_terms:
		if key.begins_with("AlienMenuOption") and _config_terms[key].strip_edges() == str(alien_id):
			return key.trim_prefix("AlienMenuOption").to_int()
	return 0


func _find_alien(alien_id: String, owner: StringName) -> AlienData:
	if alien_id.is_empty() or alien_id == NO_REFERENCE:
		return null
	var alien: AlienData = _aliens.get(StringName(alien_id))
	if alien == null:
		_report.add_error("%s nombra un alien que no existe: %s." % [owner, alien_id])
	return alien


func _find_item(item_id: String, owner: StringName) -> ItemData:
	if item_id.is_empty() or item_id == NO_REFERENCE:
		return null
	var item: ItemData = _items.get(StringName(item_id))
	if item == null:
		_report.add_error("%s nombra un objeto que no existe: %s." % [owner, item_id])
	return item

#endregion

#region Textos

## Devuelve la clave si existe en los textos del original; si no, una clave vacía.
func _text_key(key: String, required: bool) -> StringName:
	if _texts.has(key) and not _is_excluded_text(key):
		return StringName(key)
	if required:
		_report.add_warning("Falta el texto %s." % key)
	return &""


static func _is_excluded_text(key: String) -> bool:
	if EXCLUDED_TEXT_KEYS.has(key):
		return true
	for prefix: String in EXCLUDED_TEXT_PREFIXES:
		if key.begins_with(prefix):
			return true
	return false


## Convierte el marcado de los TextField de Flash a texto de Godot: cada <P>…</P> es una línea.
static func convert_markup(text: String) -> String:
	if not text.contains("<P>"):
		return text
	var lines: PackedStringArray = []
	var paragraph := RegEx.create_from_string("<P>(.*?)</P>")
	for found: RegExMatch in paragraph.search_all(text):
		lines.append(found.get_string(1))
	return "\n".join(lines)


func _write_texts() -> void:
	var lines: PackedStringArray = ["keys," + TEXTS_LOCALE]
	for key: String in _texts:
		if _is_excluded_text(key):
			continue
		var text: String = TEXT_FIXES.get(key, _texts[key])
		lines.append(_csv_field(key) + "," + _csv_field(convert_markup(text)))
		_report.count(&"texts")
	var path := _output_dir.path_join(TEXTS_FILE)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		_report.add_error("No se pudo escribir %s (error %d)." % [path, FileAccess.get_open_error()])
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()
	_report.add_written_file(path)


static func _csv_field(text: String) -> String:
	if text.contains(",") or text.contains("\"") or text.contains("\n"):
		return "\"" + text.replace("\"", "\"\"") + "\""
	return text

#endregion

#region Escritura

## Guarda un Resource en <salida>/<carpeta>/<archivo>.tres. Sin nombre de archivo usa el id en
## snake_case.
func _save(resource: Resource, folder: String, kind: StringName, file_name: String = "") -> void:
	if file_name.is_empty():
		file_name = str((resource as ContentData).id).to_snake_case()
	var directory := _output_dir.path_join(folder)
	DirAccess.make_dir_recursive_absolute(directory)
	var path := directory.path_join(file_name + ".tres")
	# El Resource adopta su ruta antes de guardarse: así lo que se guarde después y lo use (por
	# ejemplo, un alien que usa un efecto) lo referencia como archivo externo en vez de copiarlo.
	resource.take_over_path(path)
	if resource is ContentData:
		(resource as ContentData).art = _existing_art(path)
	assign_external_ids(resource, path)
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		_report.add_error("No se pudo guardar %s (error %d)." % [path, error])
		return
	_report.add_written_file(path)
	_report.count(kind)


## Fija los ids de las referencias externas (scripts y otro contenido) dentro del archivo, para que
## importar dos veces el mismo origen produzca archivos idénticos.
static func assign_external_ids(resource: Resource, path: String) -> void:
	# Todos los scripts del esquema, también los que solo aparecen como tipo de una lista.
	for script: Script in _schema_scripts():
		script.set_id_for_path(path, _external_id(script.resource_path))
	var pending: Array[Resource] = [resource]
	var visited: Array[Resource] = []
	while not pending.is_empty():
		var current: Resource = pending.pop_back()
		if visited.has(current):
			continue
		visited.append(current)
		for property: Dictionary in current.get_property_list():
			if int(property["usage"]) & PROPERTY_USAGE_STORAGE == 0:
				continue
			var value: Variant = current.get(property["name"])
			var children: Array = value if value is Array else [value]
			for child: Variant in children:
				if not child is Resource:
					continue
				var child_resource := child as Resource
				if child_resource is Script:
					continue
				if child_resource.resource_path.is_empty() or child_resource.resource_path.contains("::"):
					pending.append(child_resource)
				elif child_resource != resource:
					child_resource.set_id_for_path(path, _external_id(child_resource.resource_path))


## Scripts del esquema de datos (res://data/schema/).
static func _schema_scripts() -> Array[Script]:
	return [
		AlienData, BadgeData, BalanceData, EffectApplicationData, EffectData, GameConfig, GameRules,
		ItemData, NewGameData, RivalSlotData, RivalStatReductionData, ShopData, ShopEntryData,
		SkillData, SoundCueData, StageData, TournamentData, TournamentFightData, WatchData,
	]


## Id de una referencia externa a partir de su ruta: res://data/effects/blind.tres → effects_blind.
static func _external_id(resource_path: String) -> String:
	return "%s_%s" % [resource_path.get_base_dir().get_file(), resource_path.get_file().get_basename()]

#endregion

#region Lectura de valores

func _term_bool(key: String) -> bool:
	return _config_terms.get(key, "").strip_edges().to_lower() == "true"


static func _dictionary(source: Dictionary, key: String) -> Dictionary:
	var value: Variant = source.get(key)
	return value if value is Dictionary else {}


static func _array(source: Dictionary, key: String) -> Array:
	var value: Variant = source.get(key)
	return value if value is Array else []


## Los elementos de una lista que son objetos JSON.
static func _dictionaries(source: Dictionary, key: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for value: Variant in _array(source, key):
		if value is Dictionary:
			result.append(value)
	return result


static func _string(source: Dictionary, key: String) -> String:
	var value: Variant = source.get(key)
	return "" if value == null else str(value)


static func _int(source: Dictionary, key: String, default_value: int = 0) -> int:
	var value: Variant = source.get(key)
	return int(value) if value is float or value is int else default_value


static func _float(source: Dictionary, key: String, default_value: float = 0.0) -> float:
	var value: Variant = source.get(key)
	return float(value) if value is float or value is int else default_value

#endregion
