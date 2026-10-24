extends GutTest
## Pruebas de SaveFormat: envoltorio versionado, validación y migraciones (principio 6).


func _sample_data() -> Dictionary:
	return {"gold": 69, "player_xp": 64, "aliens": ["Splixson", "Insectoid"]}


func test_wrap_adds_version_fields() -> void:
	var envelope := SaveFormat.wrap(_sample_data(), "0.1.0", "2026-10-24T18:30:00")
	assert_eq(envelope[SaveFormat.KEY_VERSION], SaveFormat.CURRENT_VERSION)
	assert_eq(envelope[SaveFormat.KEY_GAME_VERSION], "0.1.0")
	assert_eq(envelope[SaveFormat.KEY_SAVED_AT], "2026-10-24T18:30:00")
	assert_eq(envelope[SaveFormat.KEY_DATA], _sample_data())


func test_round_trip_keeps_data() -> void:
	var text := SaveFormat.to_json(SaveFormat.wrap(_sample_data(), "0.1.0", "x"))
	var result := SaveFormat.parse(text)
	assert_true(result.is_ok(), result.message)
	assert_eq(result.original_version, SaveFormat.CURRENT_VERSION)
	# JSON devuelve los números como float: se comparan convirtiéndolos.
	assert_eq(int(result.data["gold"]), 69)
	assert_eq(int(result.data["player_xp"]), 64)
	assert_eq(result.data["aliens"], ["Splixson", "Insectoid"])


func test_invalid_json_is_rejected() -> void:
	var result := SaveFormat.parse("{ esto no es json")
	assert_eq(result.error, ERR_PARSE_ERROR)
	assert_string_contains(result.message, "JSON no válido")


func test_non_object_is_rejected() -> void:
	assert_eq(SaveFormat.parse("[1, 2, 3]").error, ERR_INVALID_DATA)


func test_missing_fields_are_rejected() -> void:
	assert_eq(SaveFormat.parse("{\"data\": {}}").error, ERR_INVALID_DATA)
	assert_eq(SaveFormat.parse("{\"save_version\": 1}").error, ERR_INVALID_DATA)
	assert_eq(SaveFormat.parse("{\"save_version\": 0, \"data\": {}}").error, ERR_INVALID_DATA)


func test_newer_version_is_not_loaded() -> void:
	var text := JSON.stringify({"save_version": SaveFormat.CURRENT_VERSION + 1, "data": {}})
	var result := SaveFormat.parse(text)
	assert_eq(result.error, ERR_FILE_UNRECOGNIZED)
	assert_string_contains(result.message, "más nueva")


func test_migrations_run_in_order() -> void:
	var migrations: Dictionary[int, Callable] = {
		1: func(data: Dictionary) -> Dictionary:
			data["medals"] = 0
			return data,
		2: func(data: Dictionary) -> Dictionary:
			data["coins"] = data["gold"]
			data.erase("gold")
			return data,
	}
	var result := SaveFormat.migrate({"gold": 10}, 1, 3, migrations)
	assert_true(result.is_ok(), result.message)
	assert_eq(result.data, {"medals": 0, "coins": 10})
	assert_eq(result.original_version, 1)


func test_migration_does_not_modify_the_input() -> void:
	var migrations: Dictionary[int, Callable] = {
		1: func(data: Dictionary) -> Dictionary:
			data["added"] = true
			return data,
	}
	var original := {"gold": 10}
	SaveFormat.migrate(original, 1, 2, migrations)
	assert_eq(original, {"gold": 10})


func test_missing_migration_step_fails() -> void:
	var migrations: Dictionary[int, Callable] = {}
	var result := SaveFormat.migrate({"gold": 10}, 1, 2, migrations)
	assert_eq(result.error, ERR_UNAVAILABLE)
	assert_string_contains(result.message, "del formato 1 al 2")


func test_migration_must_return_a_dictionary() -> void:
	var migrations: Dictionary[int, Callable] = {1: func(_data: Dictionary) -> Variant: return null}
	assert_eq(SaveFormat.migrate({}, 1, 2, migrations).error, ERR_INVALID_DATA)


func test_current_version_has_every_migration_registered() -> void:
	var migrations := SaveMigrations.all()
	for version: int in range(1, SaveFormat.CURRENT_VERSION):
		assert_true(migrations.has(version), "falta la migración %d → %d" % [version, version + 1])
	pass_test("Tabla de migraciones completa para el formato %d." % SaveFormat.CURRENT_VERSION)
