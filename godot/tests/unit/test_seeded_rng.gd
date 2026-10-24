extends GutTest
## Pruebas de SeededRng: secuencias repetibles y equivalencia con Math.random().


func _draw_values(rng: SeededRng, count: int) -> Array[float]:
	var values: Array[float] = []
	for i: int in count:
		values.append(rng.random())
	return values


func test_same_seed_gives_same_sequence() -> void:
	var first := _draw_values(SeededRng.with_seed(1234), 20)
	var second := _draw_values(SeededRng.with_seed(1234), 20)
	assert_eq(first, second)


func test_different_seeds_give_different_sequences() -> void:
	var first := _draw_values(SeededRng.with_seed(1), 20)
	var second := _draw_values(SeededRng.with_seed(2), 20)
	assert_ne(first, second)


func test_random_is_in_zero_one_range_and_never_one() -> void:
	var rng := SeededRng.with_seed(99)
	var lowest := 1.0
	var highest := 0.0
	for i: int in 100000:
		var value := rng.random()
		lowest = minf(lowest, value)
		highest = maxf(highest, value)
	assert_true(lowest >= 0.0, "mínimo %s" % lowest)
	assert_true(highest < 1.0, "máximo %s" % highest)


func test_index_stays_within_bounds_and_covers_all_values() -> void:
	var rng := SeededRng.with_seed(7)
	var seen := {}
	for i: int in 1000:
		var value := rng.index(4)
		assert_between(value, 0, 3)
		seen[value] = true
	assert_eq(seen.size(), 4)


func test_range_int_includes_both_ends() -> void:
	var rng := SeededRng.with_seed(11)
	var seen := {}
	for i: int in 1000:
		var value := rng.range_int(3, 5)
		assert_between(value, 3, 5)
		seen[value] = true
	assert_eq(seen.size(), 3)


func test_restoring_state_repeats_the_rest_of_the_sequence() -> void:
	var rng := SeededRng.with_seed(2026)
	_draw_values(rng, 5)
	var state := rng.get_state()
	var expected := _draw_values(rng, 10)
	rng.set_state(state)
	assert_eq(_draw_values(rng, 10), expected)


func test_dict_round_trip_continues_the_sequence() -> void:
	var rng := SeededRng.with_seed(-42)
	_draw_values(rng, 3)
	var saved := JSON.parse_string(JSON.stringify(rng.to_dict())) as Dictionary
	var expected := _draw_values(rng, 10)
	var restored := SeededRng.from_dict(saved)
	assert_not_null(restored)
	assert_eq(_draw_values(restored, 10), expected)


func test_from_dict_rejects_invalid_data() -> void:
	assert_null(SeededRng.from_dict({}))
	assert_null(SeededRng.from_dict({"seed": "abc", "state": "1"}))
