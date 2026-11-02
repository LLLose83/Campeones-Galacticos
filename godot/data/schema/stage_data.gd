@tool
class_name StageData
extends ContentData
## Escenario de combate (background1–background3; DISEÑO §14.5). Cada pelea de torneo fija el
## suyo y la pelea rápida elige uno al azar.
##
## Su arte es el fondo del original convertido de Flash con la herramienta de importación de
## assets (hito 5, D-044, D-046): una escena con su animación, en el escenario de 1700 × 1100.

## Escena del fondo, o vacío si no tiene. Es una ruta y no una referencia para no cargar los
## fondos al arrancar: se cargan al usarlos. La pone la herramienta de assets.
@export_file("*.tscn") var scene_path: String = ""


## true si el escenario tiene su fondo convertido.
func has_scene() -> bool:
	return not scene_path.is_empty() and ResourceLoader.exists(scene_path)


## Crea el fondo (un FlashClip que empieza a reproducirse al entrar en el árbol), o null si no
## tiene o no se puede cargar.
func instantiate_scene() -> FlashClip:
	if not has_scene():
		return null
	var packed := ResourceLoader.load(scene_path) as PackedScene
	return packed.instantiate() as FlashClip if packed != null else null
