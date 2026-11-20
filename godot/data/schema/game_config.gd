@tool
class_name GameConfig
extends Resource
## Configuración general (config.xml del original; DISEÑO §2).
##
## Solo se conservan las opciones que usa el remake. Las de depuración, carga de SWF, tracking y la
## API de insignias de Cartoon Network se descartan (las insignias pasan a BadgeData, D-020).

## Idioma de los textos al arrancar. Los del original están en español (D-034).
@export var default_locale: String = ""
## Tutorial activo en las partidas nuevas (tutorial_active).
@export var tutorial_enabled: bool = false
## Saltar la animación de entrada del menú (skip_menu_intro).
@export var skip_menu_intro: bool = false

@export_group("Audio")
## Volumen general (master_volume).
@export var master_volume: float = 0.0
## Volumen de cada sonido por id (Volume_<id>). Un sonido que no aparece suena a volumen 1.
@export var sound_volumes: Dictionary[StringName, float] = {}

@export_group("HUD de combate")
## Cuánto se esconden hacia el borde los paneles de stats del HUD, en píxeles del original
## (StatsDeltaX).
@export var hud_stats_slide: float = 210.0
## Cuánto se esconden los botones de cambio de alien (SwapsDeltaX).
@export var hud_swaps_slide: float = 160.0

@export_group("Tienda")
## Desplazamiento de la ficha de un objeto respecto a su opción al pasar el ratón, en píxeles del
## original (ItemInfoOffsetX e ItemInfoOffsetY).
@export var shop_item_info_offset: Vector2 = Vector2(-2.0, -4.0)

@export_group("Tutorial")
## Voz de Ben en cada introducción del tutorial: clave del original → id del sonido
## (Tutorial*BenVoice).
@export var tutorial_voices: Dictionary[StringName, StringName] = {}


## Volumen configurado para un sonido; 1 si no tiene.
func get_sound_volume(sound_id: StringName) -> float:
	return float(sound_volumes.get(sound_id, 1.0))
