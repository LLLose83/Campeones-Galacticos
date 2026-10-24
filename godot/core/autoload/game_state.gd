extends Node
## Estado de la partida en curso (principio 2): lo que se guarda y, en la Fase 6, se sincroniza.
##
## Aquí solo vive el estado; las reglas que lo cambian están en res://logic/. El perfil del
## jugador (oro, XP, aliens, inventario…) se añade en el hito 3 y se guarda en el hito 6.

## Azar para todo lo que no es una pelea: rivales de la pelea rápida, cuadros de torneo…
## Cada pelea tendrá su propio generador para poder repetirla con la misma semilla.
var rng: SeededRng = SeededRng.new()
