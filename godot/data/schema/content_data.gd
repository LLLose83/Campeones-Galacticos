@tool
class_name ContentData
extends Resource
## Base del contenido que AlienRegistry registra por id: aliens, efectos, objetos, torneos,
## escenarios e insignias (D-033).
##
## Los Resources de res://data/ son de solo lectura durante el juego: el estado de una partida o
## de una pelea vive en otros objetos y guarda solo el id.

## Identificador único dentro de su tipo. Es el id del original (por ejemplo "Insectoid") y es lo
## que se guarda en las partidas y se enviará por red.
@export var id: StringName
## Posición en las listas del juego (el orden del original). Con empate se ordena por id.
@export var sort_order: int = 0
## Arte de la interfaz que corresponde a este contenido (D-047): papel → escena. Por ejemplo, el
## retrato de un alien en el HUD de combate o el icono de un objeto. Lo rellena la herramienta de
## importación de assets al convertir las pantallas del original; un contenido nuevo trae el suyo
## con los mismos papeles. Son rutas, no referencias, para no cargar el arte de todo el contenido
## al arrancar. Los papeles están en [ArtRoles].
@export var art: Dictionary[StringName, String] = {}


## Escena del arte con ese papel, o "" si no tiene.
func get_art(role: StringName) -> String:
	return art.get(role, "")


func has_art(role: StringName) -> bool:
	return not get_art(role).is_empty()
