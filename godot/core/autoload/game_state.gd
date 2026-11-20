extends Node
## Estado de la partida en curso (principio 2): lo que se guarda y, en la Fase 6, se sincroniza.
##
## Aquí solo vive el estado; las reglas que lo cambian están en res://logic/ (Progression, Training,
## Shop, Rewards, TournamentRun…). El perfil se crea al empezar o continuar una partida
## ([method new_game], [method continue_game]) y se guarda entero, en una sola ranura, después de
## cada cambio que guardaba el original ([method save_game]; D-024, D-052).

## Perfil del jugador de la partida en curso; null en el menú principal.
var profile: PlayerProfile = null

## Azar para todo lo que no es una pelea: rivales de la pelea rápida, cuadros de torneo… Cada
## pelea tiene su propio generador (BattleSetup.rng_seed) para poder repetirla con la misma semilla.
var rng: SeededRng = SeededRng.new()


## true si hay una partida guardada que se puede continuar.
func has_saved_game() -> bool:
	return SaveManager.has_save()


## Empieza una partida nueva y la guarda (GameManager.CreateNewPlayer): reloj, XP, oro y objetos
## iniciales. Sin tutorial ([param with_tutorial] a false) el jugador recibe ya su primer alien y
## la partida queda marcada como sin tutorial pendiente; con él, lo elige en el tutorial.
func new_game(with_tutorial: bool) -> PlayerProfile:
	profile = Progression.new_profile(AlienRegistry.new_game, with_tutorial, _max_item_amount())
	if not with_tutorial:
		# El original no mira esta marca con el tutorial apagado. Aquí evita que una partida que
		# empezó sin tutorial lo reciba al continuarla en una versión que sí lo tiene.
		profile.tutorial_finished = true
	save_game()
	return profile


## Recupera la partida guardada (GameManager.CreateContinuePlayer). Devuelve false, sin tocar la
## partida en curso, si no hay ninguna o no se puede leer.
func continue_game() -> bool:
	var result := SaveManager.load_game()
	if not result.is_ok():
		GameLog.error("GameState: no se pudo cargar la partida: %s" % result.message)
		return false
	profile = PlayerProfile.from_dict(result.data, _max_item_amount())
	return true


## Guarda la partida en curso (guardado automático). Devuelve false si no hay partida o no se
## pudo guardar ([SaveManager] avisa por [signal EventBus.save_failed]).
func save_game() -> bool:
	if profile == null:
		return false
	return SaveManager.save_game(profile.to_dict()) == OK


func _max_item_amount() -> int:
	var balance := AlienRegistry.balance
	return balance.max_item_amount if balance != null and balance.max_item_amount > 0 else 99
