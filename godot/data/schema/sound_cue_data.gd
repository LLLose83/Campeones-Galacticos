@tool
class_name SoundCueData
extends Resource
## Un sonido con su volumen (soundinfo y hitsoundinfo de config.json).

## Id del sonido: nombre del archivo en res://assets/audio/sfx/ sin extensión (hito 4).
@export var sound_id: StringName
## Volumen lineal; 1 es el volumen del archivo.
@export_range(0.0, 2.0, 0.01, "or_greater") var volume: float = 1.0
