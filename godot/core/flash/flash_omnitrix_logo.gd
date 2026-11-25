class_name FlashOmnitrixLogo
extends FlashClip
## Logo del Omnitrix dentro del arte de un alien en las pantallas: porta players.aliens.OmnitrixAsset
## del original (hito 6, D-051).
##
## En el original, el retrato animado de un alien en las pantallas (AlienViewScreen) guardaba el
## reloj del jugador (omnitrixIndex), y cada logo del Omnitrix que contenía, al crearse, buscaba
## ese retrato entre sus antecesores y se quedaba en el fotograma de ese reloj (Watch1…Watch8).
## Aquí el retrato es el contenedor de una pieza de arte (D-047): la pantalla le pone el reloj con
## [method set_watch] antes de poner la pieza, y cada logo lo lee al crearse.
##
## Si ningún antecesor es un retrato (los de la pantalla VS o el jefe de la selección de torneo no
## lo son), el original pedía el fotograma de un reloj nulo, que no existe, y el logo se quedaba en
## su primer fotograma (Watch1). Aquí también se queda en el primero.
##
## La herramienta de importación pone este script en los clips de las clases que heredan de
## OmnitrixAsset (OmnitrixLogo, OmnitrixLogo2…; [member FlashConverter.class_scripts]).

## Metadato del contenedor con el reloj (omnitrixIndex de AlienViewScreen).
const WATCH_META: StringName = &"omnitrix_index"
## Reloj por defecto de un retrato (AlienViewScreen) al que no se le pone ninguno. Todas las
## pantallas del original que usan retratos ponen el del jugador.
const DEFAULT_WATCH: StringName = &"Watch2"


## Pone el reloj en [param container]: los logos que se creen dentro lo usarán
## (setOmnitrixIndex).
static func set_watch(container: Node, watch_id: StringName) -> void:
	if container != null:
		container.set_meta(WATCH_META, watch_id)


## Reloj que indica el antecesor más cercano de [param node], o vacío si ninguno lo indica.
static func find_watch(node: Node) -> StringName:
	var current := node.get_parent() if node != null else null
	while current != null:
		if current.has_meta(WATCH_META):
			return StringName(str(current.get_meta(WATCH_META)))
		current = current.get_parent()
	return &""


## Constructor de OmnitrixAsset: se queda en el fotograma del reloj.
func _flash_init() -> void:
	var watch_id := find_watch(self)
	if not watch_id.is_empty() and has_label(watch_id):
		goto_and_stop(watch_id)
