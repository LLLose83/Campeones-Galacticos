extends GutTest
## Textos del juego: texts-eng.xml convertido a traducción en español (D-034) y textos del remake.


func test_locale_is_spanish() -> void:
	assert_eq(TranslationServer.get_locale(), "es")


func test_registry_registers_the_original_and_remake_texts() -> void:
	assert_eq(AlienRegistry.register_texts(), 2)


func test_original_texts_keep_their_keys() -> void:
	assert_eq(tr("strength"), "FUERZA")
	assert_eq(tr("MissHit"), "¡ESQUIVADO!")
	assert_eq(tr("Item_Purify_Name"), "AMBER OGÍA")
	assert_eq(tr("Watch8Name"), "azul")
	assert_eq(tr("TutorialStepIntroText"), "¡BIENVENIDO A CAMPEONES GALÁCTICOS!")


func test_paragraph_markup_becomes_lines() -> void:
	assert_eq(tr("game_title"), "GALACTIC\nCHAMPIONS")
	assert_eq(tr("newGameDescription"), "SE BORRARA TU AVANCE ACTUAL\n¿Deseas continuar?")
	assert_eq(tr("fixtureTournamentWon"), "¡GANADOR!")
	assert_eq(DataImporter.convert_markup("<P>A</P><P>B, C</P>"), "A\nB, C")
	assert_eq(DataImporter.convert_markup("SIN MARCAS"), "SIN MARCAS")


func test_drain_text_is_fixed() -> void:
	# B7: en el original Drain y Wipe se llaman igual ("Limpieza").
	assert_eq(tr("Effect_Drain"), "Drenar")
	assert_eq(tr("Effect_Wipe"), "Limpieza")


func test_codes_and_flash_keys_are_not_texts() -> void:
	for key: String in ["codes-gold-500", "codes-alien-Transylian", "ContextMenuItems", "frame_label_default"]:
		assert_eq(tr(key), key, key)


func test_badges_have_name_and_description() -> void:
	for badge: BadgeData in AlienRegistry.get_badges():
		assert_ne(tr(badge.name_key), String(badge.name_key), "nombre de %s" % badge.id)
		assert_ne(tr(badge.description_key), String(badge.description_key), "descripción de %s" % badge.id)
	assert_eq(tr(AlienRegistry.get_badge(&"win_all_tournaments").name_key), "CAMPEÓN SUPREMO")


func test_every_name_key_has_a_text() -> void:
	var keys: Array[StringName] = []
	for alien: AlienData in AlienRegistry.get_aliens():
		keys.append(alien.name_key)
		for skill: SkillData in alien.skills:
			keys.append(skill.name_key)
	for item: ItemData in AlienRegistry.get_items():
		keys.append(item.name_key)
		keys.append(item.description_key)
	for effect: EffectData in AlienRegistry.get_effects():
		keys.append(effect.name_key)
	for tournament: TournamentData in AlienRegistry.get_tournaments():
		keys.append(tournament.name_key)
		keys.append(tournament.card_name_key)
	var missing: Array[StringName] = []
	for key: StringName in keys:
		if not key.is_empty() and tr(key) == String(key):
			missing.append(key)
	assert_eq(missing, [] as Array[StringName])
