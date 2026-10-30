class_name SeededRng
extends RefCounted
## Generador aleatorio con semilla, equivalente a [code]Math.random()[/code] de AS3.
##
## Cada sistema que necesita azar recibe su propio SeededRng en lugar de usar las funciones
## globales [code]randf()[/code] o [code]randi()[/code]. Así una pelea se puede repetir con la
## misma semilla (pruebas, depuración) y su estado se puede guardar o, en la Fase 6,
## sincronizar por red.
##
## [codeblock]
## var rng := SeededRng.with_seed(1234)
## var hit := rng.random() < 0.95         # como Math.random() < 0.95
## var pick := rng.index(candidates.size()) # como int(Math.random() * candidates.length)
## [/codeblock]

const _TWO_POW_32: float = 4294967296.0

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Crea un generador con una semilla al azar.
func _init() -> void:
	_rng.randomize()


## Crea un generador con una semilla fija: siempre produce la misma secuencia.
static func with_seed(seed_value: int) -> SeededRng:
	var rng := SeededRng.new()
	rng.set_seed(seed_value)
	return rng


## Reconstruye un generador guardado con [method to_dict], en el mismo punto de su secuencia.
## Devuelve null si los datos no son válidos.
static func from_dict(data: Dictionary) -> SeededRng:
	var seed_text := str(data.get("seed", ""))
	var state_text := str(data.get("state", ""))
	if not seed_text.is_valid_int() or not state_text.is_valid_int():
		return null
	var rng := SeededRng.new()
	rng.set_seed(seed_text.to_int())
	rng.set_state(state_text.to_int())
	return rng


func set_seed(seed_value: int) -> void:
	_rng.seed = seed_value


func get_seed() -> int:
	return _rng.seed


## Cambia a una semilla al azar.
func randomize_seed() -> void:
	_rng.randomize()


## Estado interno: permite continuar la secuencia exactamente donde estaba.
func get_state() -> int:
	return _rng.state


func set_state(state: int) -> void:
	_rng.state = state


## Como [code]Math.random()[/code]: un número en [0, 1). Nunca devuelve 1.
func random() -> float:
	return float(_rng.randi()) / _TWO_POW_32


## Como [code]int(Math.random() * count)[/code] en AS3: un entero en [0, count).
func index(count: int) -> int:
	return As3Math.to_int(random() * count)


## Un entero entre [param min_value] y [param max_value], ambos incluidos.
func range_int(min_value: int, max_value: int) -> int:
	return min_value + index(max_value - min_value + 1)


## Como [code]Math.ceil(Math.random() * n)[/code] de AS3, que el original usa para sortear:
## un entero de 1 a [param n], o 0 si [param n] es 0. Siempre consume un número de la secuencia,
## también con 0, igual que el original. Si [method random] diera exactamente 0 (una vez entre
## 2³² números), el original devolvería 0 y se saldría del rango; aquí se devuelve 1.
func ceil_roll(n: int) -> int:
	var value := int(ceil(random() * n))
	if n > 0 and value < 1:
		return 1
	return value


## Una semilla nueva sacada de esta secuencia, para crear otro generador (por ejemplo, el de una
## pelea a partir del de la partida).
func next_seed() -> int:
	return _rng.randi()


## Como [code]Math.ceil(Math.random() * count) - 1[/code] de AS3: una posición al azar de una lista
## de [param count] elementos (de 0 a count − 1). Devuelve −1 si la lista está vacía.
func pick_index(count: int) -> int:
	return ceil_roll(count) - 1


## Semilla y estado para guardar. Van como texto porque JSON solo guarda con exactitud
## números de hasta 53 bits y el estado del generador ocupa 64.
func to_dict() -> Dictionary:
	return {"seed": str(get_seed()), "state": str(get_state())}
