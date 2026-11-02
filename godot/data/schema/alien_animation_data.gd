@tool
class_name AlienAnimationData
extends Resource
## Una animación de un alien en combate: duración, si se repite y sus eventos (D-041).
##
## Los eventos son los del original: el juego aplica el golpe en el fotograma de impacto y pasa al
## siguiente estado cuando la animación lanza su evento de fin (DISEÑO §6.4 y §14.2).

## Nombre de la animación en [member AlienViewData.frames].
@export var name: StringName
## Número de fotogramas (a 30 por segundo).
@export var frame_count: int = 0
## Se repite (reposo, reposo afectado y guardia). Las demás se quedan en su último fotograma.
@export var loops: bool = false
## Fotogramas (desde 1) en los que se lanza el impacto de un ataque. Si hay dos, solo el primero
## aplica el golpe (DISEÑO §6.4).
@export var impact_frames: PackedInt32Array = []
## Fotograma (desde 1) que lanza el evento de fin; 0 si la animación se repite.
@export var end_frame: int = 0
## Evento de fin del original: enterEnd, outEnd, attackEnd, hitEnd, missEnd o killEnd.
@export var end_event: StringName
