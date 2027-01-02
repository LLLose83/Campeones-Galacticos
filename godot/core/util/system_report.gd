@abstract
class_name SystemReport
extends RefCounted
## Línea con los datos del equipo que el juego anota al arrancar (D-065).
##
## Queda en el registro del juego (user://logs/godot.log). Sirve para saber, sin tener el equipo
## delante, en qué sistema corre el juego, con qué controlador de gráficos y qué formatos de
## textura admite. Si no admite ninguno de los comprimidos (BPTC o ASTC), Godot descomprime las
## hojas de los aliens y ocupan cuatro veces más memoria.

## Formatos de textura comprimida que usa el arte del juego: BPTC (Windows, Linux y Mac) y ASTC
## (Mac con Apple Silicon y, más adelante, Android).
const TEXTURE_FEATURES: Array[String] = ["bptc", "astc"]


## La línea del equipo en que corre el juego.
static func current() -> String:
	var textures: Array[String] = []
	for feature: String in TEXTURE_FEATURES:
		if OS.has_feature(feature):
			textures.append(feature)
	return build(
			String(ProjectSettings.get_setting("application/config/version", "")),
			("%s %s" % [OS.get_name(), OS.get_version()]).strip_edges(),
			Engine.get_architecture_name(),
			RenderingServer.get_current_rendering_driver_name(),
			RenderingServer.get_video_adapter_name(),
			textures)


## Arma la línea con los datos ya leídos.
static func build(version: String, system: String, architecture: String, driver: String,
		adapter: String, textures: Array[String]) -> String:
	return "Equipo: juego %s · %s (%s) · gráficos %s, %s · texturas %s." % [
		version,
		system,
		architecture,
		driver if not driver.is_empty() else "sin controlador",
		adapter if not adapter.is_empty() else "sin tarjeta",
		", ".join(textures) if not textures.is_empty() else "sin comprimir",
	]
