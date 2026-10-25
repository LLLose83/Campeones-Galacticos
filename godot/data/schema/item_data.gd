@tool
class_name ItemData
extends ContentData
## Objeto (items en config.json, DISEÑO §8).
##
## Las condiciones de uso que dependen de la pelea (Purify necesita un estado negativo, Revive un
## alien derrotado…) las comprueba la lógica del combate (hito 3).

## Comportamiento especial de los objetos que no tienen efectos.
enum Special {
	NONE,
	SWITCH_ALIEN, ## Omnitrix (Switch): cambia al alien elegido sin gastar la acción.
	SWITCH_OPPONENT_ALIEN, ## Prototecnología (SwitchE): cambia al azar el alien del rival.
}

## Cuántas veces se puede usar en una pelea (Battle.CanItemBeUsed).
enum UseLimit {
	NONE, ## Sin límite.
	ONCE_PER_TURN, ## Una vez por turno (Invulnerabilidad y Galvan-Tec).
	ONCE_PER_BATTLE, ## Una vez por pelea (bonificaciones de XP y de oro).
}

## Clave del nombre visible: Item_<id>_Name.
@export var name_key: StringName
## Clave de la descripción en la tienda: <id>ShopDescription; vacía si no tiene.
@export var description_key: StringName
## Se elige a qué alien del equipo se aplica (targeteable), también a los del banquillo.
@export var targetable: bool = false
## Efectos que aplica.
@export var effects: Array[EffectApplicationData] = []
## Comportamiento especial (Omnitrix y Prototecnología).
@export var special: Special = Special.NONE
## Límite de uso dentro de una pelea.
@export var use_limit: UseLimit = UseLimit.NONE
