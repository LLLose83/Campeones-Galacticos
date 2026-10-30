class_name BattleSideSetup
extends RefCounted
## Un bando de una pelea antes de empezar: su equipo, sus objetos y su reloj (BattleSetup).

## Aliens en el orden del equipo. El primero vivo empieza la pelea.
var team: Array[AlienSpec] = []
## Objetos que puede usar. El del jugador es el inventario de su perfil: lo que gasta en la pelea se
## gasta de verdad, como en el original.
var inventory: Inventory = Inventory.new()
## D-015: objeto que este bando usa gratis, sin gastar el inventario, cuando no tiene ninguna otra
## acción (la Amber Ogía de la IA). Vacío para el jugador.
var emergency_item: ItemData
## Reloj (cosmético: color del Omnitrix en las animaciones).
var watch_id: StringName = &"Watch1"
