class_name As3Math
extends RefCounted
## Aritmética con la misma semántica que ActionScript 3.
##
## Las fórmulas del original (DISEÑO §5) dependen de cómo AS3 convierte y redondea los
## números. Este módulo reproduce esas conversiones para que el remake dé exactamente los
## mismos resultados (D-010). Todas las funciones son estáticas.
##
## Para quien escriba fórmulas:
## - En AS3, [code]a / b[/code] siempre es una división real. En GDScript, [code]int / int[/code]
##   trunca: convierte antes a float ([code]float(a) / b[/code]) cuando el original divide enteros.
## - [code]Math.floor[/code] y [code]Math.ceil[/code] equivalen a [code]floor()[/code] y
##   [code]ceil()[/code] de Godot.
## - [code]Math.round[/code] NO equivale a [code]round()[/code] de Godot: usa [method round_half_up].
## - [code]Math.random()[/code] se sustituye por [method SeededRng.random].

const _TWO_POW_32: float = 4294967296.0
const _TWO_POW_31: float = 2147483648.0


## Equivalente a [code]int(x)[/code] de AS3 (conversión ToInt32 de ECMAScript):
## trunca hacia cero, convierte NaN e infinito en 0 y, si el valor no cabe en 32 bits,
## da la vuelta como un entero de 32 bits con signo.
static func to_int(value: float) -> int:
	if is_nan(value) or is_inf(value):
		return 0
	var truncated: float = floor(value) if value >= 0.0 else ceil(value)
	var wrapped: float = fposmod(truncated, _TWO_POW_32)
	if wrapped >= _TWO_POW_31:
		wrapped -= _TWO_POW_32
	return int(wrapped)


## Equivalente a [code]Math.round(x)[/code] de AS3: redondea al entero más cercano y, en caso
## de empate (.5), hacia +infinito. [code]round()[/code] de Godot redondea los empates
## alejándose de cero, así que con negativos da otro resultado: -2.5 da -3 en Godot y -2 en AS3.
static func round_half_up(value: float) -> float:
	return floor(value + 0.5)
