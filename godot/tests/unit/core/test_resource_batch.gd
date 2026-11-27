extends GutTest
## Carga en segundo plano de los recursos de una pelea ([ResourceBatch], hito 6, parte 3): avance,
## rutas que faltan, y que lo pedido por un lote cancelado se recoja solo para que Godot suelte sus
## peticiones (si no, avisa al salir de objetos perdidos).

## Segundos como mucho para que termine una carga (con el renderizador por software, cargar los
## escenarios tarda más de 600 fotogramas).
const MAX_SECONDS := 60.0


## Escenarios del juego: recursos grandes que ninguna otra prueba retiene.
func _stage_paths() -> PackedStringArray:
	var paths := PackedStringArray()
	for stage: StageData in AlienRegistry.get_stages():
		if not stage.scene_path.is_empty():
			paths.append(stage.scene_path)
	return paths


func _wait_for(condition: Callable) -> void:
	var limit := Time.get_ticks_msec() + int(MAX_SECONDS * 1000.0)
	while Time.get_ticks_msec() < limit:
		if condition.call():
			return
		await get_tree().process_frame


## Las rutas de los escenarios cuando ya no están en la caché de recursos. Otra prueba (la de los
## fondos) puede dejarlas un momento en memoria; entonces la carga termina al instante y no quedan
## peticiones pendientes que comprobar. Falló así una vez con todas las pruebas seguidas (H7).
func _uncached_stage_paths() -> PackedStringArray:
	var paths := _stage_paths()
	var uncached := func() -> bool:
		for path: String in paths:
			if ResourceLoader.has_cached(path):
				return false
		return true
	await _wait_for(uncached)
	return paths


func test_loads_every_path_once_and_reports_progress() -> void:
	var paths := _stage_paths()
	assert_gt(paths.size(), 1, "hay escenarios")
	var batch := ResourceBatch.new()
	var with_repeats := paths.duplicate()
	with_repeats.append(paths[0])
	with_repeats.append("")
	batch.start(with_repeats)
	assert_eq(batch.get_paths(), paths, "sin repetidas ni vacías")
	await _wait_for(batch.poll)
	assert_true(batch.poll(), "todo cargado")
	assert_almost_eq(batch.get_percent(), 100.0, 0.001)
	for path: String in paths:
		assert_not_null(batch.loaded.get(path), path)
		assert_eq(ResourceLoader.load_threaded_get_status(path), ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "petición recogida: %s" % path)


func test_a_missing_path_does_not_block_the_batch() -> void:
	var batch := ResourceBatch.new()
	GameLog.start_capture()
	batch.start(PackedStringArray(["res://no/existe.tscn"]))
	assert_eq(GameLog.count_entries(GameLog.stop_capture(), GameLog.Level.WARNING, "no existe"), 1, "se avisa")
	assert_true(batch.poll())
	assert_true(batch.loaded.has("res://no/existe.tscn"))
	assert_null(batch.loaded["res://no/existe.tscn"])
	assert_almost_eq(batch.get_percent(), 100.0, 0.001)


func test_canceled_requests_are_collected_by_themselves() -> void:
	var paths := await _uncached_stage_paths()
	var batch := ResourceBatch.new()
	batch.start(paths)
	batch.cancel()
	assert_true(batch.is_canceled())
	assert_false(batch.poll(), "un lote cancelado no termina")
	assert_true(batch.loaded.is_empty())
	await _wait_for(func() -> bool: return ResourceBatch.get_abandoned_count() == 0)
	assert_eq(ResourceBatch.get_abandoned_count(), 0, "se recogieron")
	for path: String in paths:
		assert_eq(ResourceLoader.load_threaded_get_status(path), ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, "sin petición viva: %s" % path)


func test_a_new_batch_takes_over_an_abandoned_request() -> void:
	var paths := await _uncached_stage_paths()
	var first := ResourceBatch.new()
	first.start(paths)
	first.cancel()
	var second := ResourceBatch.new()
	second.start(paths)
	assert_eq(ResourceBatch.get_abandoned_count(), 0, "el lote nuevo se queda con lo abandonado")
	await _wait_for(second.poll)
	assert_true(second.poll())
	for path: String in paths:
		assert_not_null(second.loaded.get(path), path)
		assert_eq(ResourceLoader.load_threaded_get_status(path), ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, path)


func test_dropping_a_batch_halfway_also_collects_its_requests() -> void:
	var paths := await _uncached_stage_paths()
	_start_and_drop(paths)
	assert_eq(ResourceBatch.get_abandoned_count(), paths.size(), "al soltarse, sus peticiones quedan abandonadas")
	await _wait_for(func() -> bool: return ResourceBatch.get_abandoned_count() == 0)
	assert_eq(ResourceBatch.get_abandoned_count(), 0)
	for path: String in paths:
		assert_eq(ResourceLoader.load_threaded_get_status(path), ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, path)


## Empieza a cargar [param paths] en un lote que se suelta (sin cancelarlo) al volver de aquí: así
## se borra en ese momento (GDScript puede retener una variable local hasta más tarde).
func _start_and_drop(paths: PackedStringArray) -> void:
	var batch := ResourceBatch.new()
	batch.start(paths)
