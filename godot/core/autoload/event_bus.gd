extends Node
## Bus de eventos global (principio 4).
##
## Los sistemas anuncian aquí hechos del juego y los demás reaccionan sin conocerse entre sí:
## la interfaz, el audio, los logros y los torneos se escuchan a través del bus.
##
## Convenciones:
## - Cada señal describe algo que YA ocurrió, en pasado ([code]game_saved[/code],
##   [code]screen_changed[/code]).
## - Solo se declaran aquí los eventos que interesan a varios sistemas. Las señales propias de un
##   nodo siguen en ese nodo.
## - Cada hito añade los eventos que necesita; no se declaran eventos sin uso.
##
## Uso: [code]EventBus.game_saved.connect(_on_game_saved)[/code] y
## [code]EventBus.game_saved.emit(slot)[/code].

# Las señales se emiten desde otros scripts, así que se silencia el aviso "señal sin usar".
@warning_ignore_start("unused_signal")

## Se mostró una pantalla en el escenario. [param screen_id] es el nombre de su nodo raíz.
signal screen_changed(screen_id: StringName)

## Se activó o desactivó el silencio general.
signal mute_changed(muted: bool)

## La partida se guardó en la ranura [param slot].
signal game_saved(slot: int)

## No se pudo guardar la partida en la ranura [param slot].
signal save_failed(slot: int, error_message: String)

## Se consiguió el logro [param badge_id] (una insignia del original, D-054). Lo emite [Badges] y lo
## muestra el aviso de logros.
signal badge_earned(badge_id: StringName)

@warning_ignore_restore("unused_signal")
