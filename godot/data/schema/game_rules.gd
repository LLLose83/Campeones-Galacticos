@tool
class_name GameRules
extends Resource
## Opciones de las reglas que el remake replica o corrige respecto al original (DISEÑO §15).
##
## Cada opción indica el comportamiento dudoso (B1–B9) y la decisión que la fijó. Cambiar una
## opción cambia el juego sin tocar código.

@export_group("Combate")
## B1 · D-012. Si está activado, los cambios de stats (Valor, Dureza, Adrenalina, Ceguera,
## Debilitar y Freno) se retiran cuando termina el efecto. Desactivado como en el original: duran
## toda la pelea.
@export var stat_changes_revert_on_expire: bool = false
## B4 · D-014. Daño mínimo de un golpe que acierta, también con Invulnerabilidad. 1 en el original.
@export var min_damage: int = 0

@export_group("IA")
## B5 · D-015. Objeto que usa la IA, sin gastarlo, cuando no puede atacar, defender ni cambiar de
## alien. Amber Ogía (Purify), que le quita los estados que la bloquean.
@export var ai_emergency_item: ItemData

@export_group("Rivales")
## B9 · D-016. Si está activado, los equipos rivales aleatorios pueden repetir alien aunque queden
## candidatos sin usar. Desactivado: solo se repite cuando se agotan.
@export var rivals_always_allow_repeats: bool = false

@export_group("Torneos")
## B3 · D-023. Si está activado, la cuota del torneo se cobra en cada pelea, como en el original.
## Desactivado: se cobra una vez, al empezar.
@export var tournament_fee_per_fight: bool = false
