extends Node
## Estado de la partida en curso (principio 2): lo que se guarda y, en la Fase 6, se sincroniza.
##
## Aquí solo vive el estado; las reglas que lo cambian están en res://logic/ (Progression, Training,
## Shop, Rewards, TournamentRun…). El hito 6 crea el perfil al empezar o continuar una partida y lo
## guarda automáticamente (D-024).

## Perfil del jugador de la partida en curso; null en el menú principal.
var profile: PlayerProfile = null

## Azar para todo lo que no es una pelea: rivales de la pelea rápida, cuadros de torneo… Cada
## pelea tiene su propio generador (BattleSetup.rng_seed) para poder repetirla con la misma semilla.
var rng: SeededRng = SeededRng.new()
