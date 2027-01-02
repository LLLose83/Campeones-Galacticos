extends GutTest
## Línea con los datos del equipo que el juego anota al arrancar (D-065).


func test_the_line_has_the_system_the_graphics_and_the_textures() -> void:
	var line := SystemReport.build("1.1.0", "macOS 15.2", "arm64", "opengl3_angle", "Apple M1",
			["bptc", "astc"] as Array[String])
	assert_eq(line, "Equipo: juego 1.1.0 · macOS 15.2 (arm64) · gráficos opengl3_angle, Apple M1 · texturas bptc, astc.")


func test_what_is_missing_is_said() -> void:
	var line := SystemReport.build("1.1.0", "Linux", "x86_64", "", "", [] as Array[String])
	assert_eq(line, "Equipo: juego 1.1.0 · Linux (x86_64) · gráficos sin controlador, sin tarjeta · texturas sin comprimir.")


func test_the_current_line_has_the_version_and_the_system() -> void:
	var line := SystemReport.current()
	assert_string_contains(line, String(ProjectSettings.get_setting("application/config/version")))
	assert_string_contains(line, OS.get_name())
