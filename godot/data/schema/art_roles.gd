class_name ArtRoles
extends RefCounted
## Papeles del arte de la interfaz enlazado desde los datos del contenido (D-047,
## [member ContentData.art]). La herramienta de importación de assets los rellena al convertir las
## pantallas del original; un contenido nuevo (Fase 3) trae su arte con los mismos papeles.

#region Alien (AlienData)

## Cara en la ventana de premio del mapa (alien nuevo).
const MAP_REWARD_FACE: StringName = &"map_reward_face"
## Retrato junto a las barras de PV y MP del HUD de combate.
const HUD_AVATAR: StringName = &"hud_avatar"
## Cara en el menú de aliens del HUD (cambio de alien y objetos con objetivo).
const HUD_MENU_FACE: StringName = &"hud_menu_face"
## Cara en los botones de cambio de alien del HUD.
const HUD_SWAP_FACE: StringName = &"hud_swap_face"
## Cara del cartel de una habilidad de ataque.
const HUD_ATTACK_FACE: StringName = &"hud_attack_face"
## Cara del cartel de una habilidad de defensa.
const HUD_DEFENSE_FACE: StringName = &"hud_defense_face"


## Icono de la habilidad de ataque número [param slot] (desde 1) del alien en el menú de ataque.
static func hud_attack_icon(slot: int) -> StringName:
	return StringName("hud_attack_icon_%d" % slot)


## Icono de la habilidad de defensa número [param slot] (desde 1) en el menú de defensa.
static func hud_defense_icon(slot: int) -> StringName:
	return StringName("hud_defense_icon_%d" % slot)

#endregion

#region Objeto (ItemData) y efecto (EffectData)

## Icono del objeto en la ventana de premio del mapa.
const MAP_REWARD_ITEM: StringName = &"map_reward_item"
## Icono del objeto (menú de objetos) o del estado (iconos de efectos bajo las barras).
const HUD_ICON: StringName = &"hud_icon"
## Animación del efecto sobre el alien.
const HUD_FX: StringName = &"hud_fx"

#endregion

#region Reloj (WatchData)

## Reloj en la muñeca del marcador de turno.
const HUD_MARKER: StringName = &"hud_marker"
## Reloj del mapa (abajo a la izquierda).
const MAP_WATCH: StringName = &"map_watch"

#endregion

#region Torneo (TournamentData)

## Carta de héroe del torneo en la ventana de premio del mapa.
const MAP_REWARD_CARD: StringName = &"map_reward_card"

#endregion
