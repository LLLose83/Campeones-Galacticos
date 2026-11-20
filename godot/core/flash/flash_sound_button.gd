class_name FlashSoundButton
extends FlashClip
## Botón de sonido de las pantallas convertidas: porta buttons.SoundButton del original (hito 6,
## D-051).
##
## El clip tiene dos botones ([FlashRolloutButton]): «mute», que se ve con el sonido activo y lo
## apaga, y «unmute», que se ve con el sonido apagado y lo activa. En el original cada pantalla
## registraba su botón en Sfx (AddSoundButton) y Sfx los actualizaba todos al cambiar el silencio;
## aquí cada botón pide el cambio a [AudioManager] y escucha [signal EventBus.mute_changed], así
## no hace falta registrarlos.

const MUTE_NAME: StringName = &"mute"
const UNMUTE_NAME: StringName = &"unmute"

var _mute_btn: FlashRolloutButton = null
var _unmute_btn: FlashRolloutButton = null


func _ready() -> void:
	super()
	if not EventBus.mute_changed.is_connected(sound_muted):
		EventBus.mute_changed.connect(sound_muted)


## Constructor de SoundButton.
func _flash_init() -> void:
	_mute_btn = get_child_by_name(MUTE_NAME) as FlashRolloutButton
	_unmute_btn = get_child_by_name(UNMUTE_NAME) as FlashRolloutButton
	if _mute_btn == null or _unmute_btn == null:
		GameLog.warning("FlashSoundButton %s: faltan los botones mute y unmute." % name)
		return
	_listen(_mute_btn.hit_area, _on_mute_click)
	_listen(_unmute_btn.hit_area, _on_un_mute_click)
	sound_muted(AudioManager.is_muted())


## Muestra el botón que toca según el silencio (SoundMuted).
func sound_muted(muted: bool) -> void:
	if _mute_btn == null or _unmute_btn == null:
		return
	_mute_btn.visible = not muted
	_unmute_btn.visible = muted


func _on_mute_click() -> void:
	AudioManager.set_muted(true)


func _on_un_mute_click() -> void:
	AudioManager.set_muted(false)


static func _listen(button: FlashButton, callable: Callable) -> void:
	if button != null and not button.pressed.is_connected(callable):
		button.pressed.connect(callable)
