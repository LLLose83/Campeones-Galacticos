extends GutTest
## Pruebas de As3Math: conversiones con la semántica de ActionScript 3 (D-010).

# [valor, resultado esperado de int(valor) en AS3]
const TO_INT_CASES: Array = [
	[0.0, 0],
	[2.9, 2],
	[-2.9, -2],
	[-0.5, 0],
	[6.4, 6],
	[0.8 * 125.0, 100],
	[2147483647.0, 2147483647],
	[2147483648.0, -2147483648],
	[4294967297.5, 1],
	[-2147483649.0, 2147483647],
]

# [valor, resultado esperado de Math.round(valor) en AS3]
const ROUND_CASES: Array = [
	[2.4, 2.0],
	[2.5, 3.0],
	[-2.5, -2.0],
	[-2.6, -3.0],
	[0.5, 1.0],
	[-0.5, 0.0],
]


func test_to_int_truncates_like_as3(case: Array = use_parameters(TO_INT_CASES)) -> void:
	assert_eq(As3Math.to_int(case[0]), case[1], "int(%s)" % case[0])


func test_to_int_turns_nan_and_infinity_into_zero() -> void:
	assert_eq(As3Math.to_int(NAN), 0)
	assert_eq(As3Math.to_int(INF), 0)
	assert_eq(As3Math.to_int(-INF), 0)


func test_round_half_up_matches_math_round(case: Array = use_parameters(ROUND_CASES)) -> void:
	assert_eq(As3Math.round_half_up(case[0]), case[1], "Math.round(%s)" % case[0])
