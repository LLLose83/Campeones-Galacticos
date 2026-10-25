@tool
class_name BadgeData
extends ContentData
## Insignia, que en el remake es un logro local (badge_name_* de config.xml; DISEÑO §11; D-020).
##
## El id describe la condición; la lógica que la comprueba llega en el hito 6.

## Nombre que tenía en la API de Cartoon Network (por ejemplo "PrimerPaso"). Solo como referencia.
@export var original_name: String = ""
## Clave del nombre visible (textos del remake).
@export var name_key: StringName
## Clave de la descripción visible (textos del remake).
@export var description_key: StringName
