class_name FlashShaders
extends RefCounted
## Materiales para los efectos de Flash en los clips convertidos (D-046).
##
## - Grupo: un clip o texto con filtros o con un modo de fusión se dibuja primero en una imagen
##   aparte (modo grupo de Godot, como CanvasGroup) y un sombreador la compone con su
##   transformación de color combinada ([FlashGroup]). Los desenfoques se aproximan con un gaussiano
##   de la misma varianza que el desenfoque de caja de Flash, sobre los mipmaps de esa imagen. Los
##   filtros encadenados se aproximan en una sola pasada.
## - Hoja: una forma con un modo de fusión que necesita lo que hay detrás (pantalla, superponer…)
##   lee la pantalla; una forma o un texto con suma de color usa un sombreador que suma, y uno con
##   una matriz de color repartida por un clip de encima ([FlashGroup], D-050), uno que la aplica.
##
## Los sombreadores se generan según la forma del efecto y se guardan para reutilizarlos. Cada grupo
## tiene su propio material (lleva su color); los de las hojas se comparten.

## Pasos por eje del gaussiano (7 × 7 muestras).
const GAUSS_TAPS: int = 3

## Píxeles de pantalla por unidad del escenario (la escala del escenario en la ventana). Los clips
## raíz la actualizan; los filtros se miden en la pantalla, como en Flash.
static var px_per_unit: float = 1.0
static var _shaders: Dictionary[String, Shader] = {}
## Material de cada efecto con sus parámetros; los grupos usan una copia.
static var _group_templates: Dictionary[FlashEffectData, ShaderMaterial] = {}
## Copias en uso (para actualizar la escala de pantalla).
static var _group_materials: Array[WeakRef] = []
static var _leaf_materials: Dictionary[String, ShaderMaterial] = {}
static var _warned: Dictionary[String, bool] = {}


## Actualiza la escala de pantalla de los filtros.
static func set_px_per_unit(value: float) -> void:
	if is_equal_approx(value, px_per_unit):
		return
	px_per_unit = value
	var alive: Array[WeakRef] = []
	for material_ref: WeakRef in _group_materials:
		var material := material_ref.get_ref() as ShaderMaterial
		if material != null:
			material.set_shader_parameter(&"px_per_unit", px_per_unit)
			alive.append(material_ref)
	_group_materials = alive
	for template: ShaderMaterial in _group_templates.values():
		template.set_shader_parameter(&"px_per_unit", px_per_unit)


## Material nuevo para dibujar un grupo con este efecto (cada grupo lleva el suyo, con su color:
## [method FlashGroup.set_group_color]).
static func get_group_material(effect: FlashEffectData) -> ShaderMaterial:
	var template: ShaderMaterial = _group_templates.get(effect)
	if template == null:
		var filters := effect.get_active_filters()
		var blend := group_blend(effect.blend)
		var signature := "g|%d|" % blend
		for filter: FlashFilterData in filters:
			signature += filter.get_signature() + ","
		var shader := _get_shader(signature, func() -> String: return _group_code(blend, filters))
		template = ShaderMaterial.new()
		template.shader = shader
		template.set_shader_parameter(&"px_per_unit", px_per_unit)
		for i: int in filters.size():
			_set_filter_parameters(template, i, filters[i])
		_group_templates[effect] = template
	var material := template.duplicate() as ShaderMaterial
	material.set_shader_parameter(&"px_per_unit", px_per_unit)
	if _group_materials.size() > 2048:
		var alive: Array[WeakRef] = []
		for material_ref: WeakRef in _group_materials:
			if material_ref.get_ref() != null:
				alive.append(material_ref)
		_group_materials = alive
	_group_materials.append(weakref(material))
	return material


## Material para una forma o un texto con suma de color y, si hace falta, un modo de fusión que lee
## la pantalla. Devuelve null si no hace falta ninguno.
static func get_leaf_material(blend: FlashEffectData.Blend, color_add: Color) -> ShaderMaterial:
	var reads_screen := leaf_blend_reads_screen(blend)
	var fixed_blend := _leaf_fixed_blend(blend)
	if not reads_screen and fixed_blend.is_empty() and _is_zero(color_add):
		return null
	var key := "%d|%s" % [blend, color_add]
	if _leaf_materials.has(key):
		return _leaf_materials[key]
	var signature := "l|%d" % blend
	var shader := _get_shader(signature, func() -> String: return _leaf_code(blend))
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(&"color_add", color_add)
	if _leaf_materials.size() > 512:
		_leaf_materials.clear()
	_leaf_materials[key] = material
	return material


## Material para una forma o un texto con una transformación de color que mezcla canales (la de
## [method FlashGroup.chain] cuando un clip de encima reparte una matriz de color) y su modo de
## fusión.
static func get_leaf_matrix_material(blend: FlashEffectData.Blend, color: PackedFloat32Array) -> ShaderMaterial:
	var key := "m%d|%s" % [blend, color]
	if _leaf_materials.has(key):
		return _leaf_materials[key]
	var signature := "lm|%d" % blend
	var shader := _get_shader(signature, func() -> String: return _leaf_code(blend, true))
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter(&"color_matrix", FlashGroup.get_projection(color))
	material.set_shader_parameter(&"color_offset", FlashGroup.get_offset(color))
	if _leaf_materials.size() > 512:
		_leaf_materials.clear()
	_leaf_materials[key] = material
	return material


## true si el modo de fusión de una forma necesita leer lo que hay detrás.
static func leaf_blend_reads_screen(blend: FlashEffectData.Blend) -> bool:
	return blend in [FlashEffectData.Blend.SCREEN, FlashEffectData.Blend.LIGHTEN, FlashEffectData.Blend.DARKEN,
		FlashEffectData.Blend.DIFFERENCE, FlashEffectData.Blend.INVERT, FlashEffectData.Blend.OVERLAY, FlashEffectData.Blend.HARDLIGHT]


## Varianza de un desenfoque de caja de Flash de [param size] unidades y [param passes] pasadas,
## expresada como desviación típica (en las mismas unidades).
static func box_blur_sigma(size: float, passes: int) -> float:
	if size < 1.0:
		return 0.0
	return sqrt(float(maxi(passes, 1)) * (size * size - 1.0) / 12.0)


static func _is_zero(color: Color) -> bool:
	return is_zero_approx(color.r) and is_zero_approx(color.g) and is_zero_approx(color.b)


static func _get_shader(signature: String, build: Callable) -> Shader:
	if _shaders.has(signature):
		return _shaders[signature]
	var shader := Shader.new()
	shader.code = build.call()
	_shaders[signature] = shader
	return shader


## Modo de fusión con el que se dibuja un grupo. Los que necesitan lo que hay detrás (pantalla,
## superponer…) no se pueden hacer en un grupo y se dibujan como normal; si el clip solo tiene una
## forma, [FlashClip] le pasa el modo a la forma.
static func group_blend(blend: FlashEffectData.Blend) -> FlashEffectData.Blend:
	match blend:
		FlashEffectData.Blend.NORMAL, FlashEffectData.Blend.LAYER, FlashEffectData.Blend.MULTIPLY, \
		FlashEffectData.Blend.ADD, FlashEffectData.Blend.SUBTRACT:
			return blend
	var key := "grupo %s" % FlashEffectData.Blend.keys()[blend]
	if not _warned.has(key):
		_warned[key] = true
		GameLog.warning("FlashShaders: el modo de fusión %s en un clip con varias partes se dibuja como normal." % FlashEffectData.Blend.keys()[blend])
	return FlashEffectData.Blend.NORMAL


static func _leaf_fixed_blend(blend: FlashEffectData.Blend) -> String:
	match blend:
		FlashEffectData.Blend.MULTIPLY:
			return "blend_mul"
		FlashEffectData.Blend.ADD:
			return "blend_add"
		FlashEffectData.Blend.SUBTRACT:
			return "blend_sub"
	return ""


static func _set_filter_parameters(material: ShaderMaterial, index: int, filter: FlashFilterData) -> void:
	var prefix := "f%d_" % index
	var sigma := Vector2(box_blur_sigma(filter.blur.x, filter.passes), box_blur_sigma(filter.blur.y, filter.passes))
	material.set_shader_parameter(prefix + "sigma", sigma)
	material.set_shader_parameter(prefix + "strength", filter.strength)
	material.set_shader_parameter(prefix + "color", filter.color)
	material.set_shader_parameter(prefix + "highlight", filter.highlight_color)
	material.set_shader_parameter(prefix + "offset", Vector2.from_angle(filter.angle) * filter.distance)
	if filter.type == FlashFilterData.Type.COLOR_MATRIX:
		var m := filter.matrix if filter.matrix.size() == 20 else FlashFilterData.IDENTITY_MATRIX
		# Columna j de la matriz de GLSL = coeficientes del canal de entrada j.
		var projection := Projection(
			Vector4(m[0], m[5], m[10], m[15]),
			Vector4(m[1], m[6], m[11], m[16]),
			Vector4(m[2], m[7], m[12], m[17]),
			Vector4(m[3], m[8], m[13], m[18]))
		material.set_shader_parameter(prefix + "matrix", projection)
		material.set_shader_parameter(prefix + "matrix_offset", Vector4(m[4], m[9], m[14], m[19]) / 255.0)
	if filter.type in [FlashFilterData.Type.GRADIENT_BEVEL, FlashFilterData.Type.GRADIENT_GLOW]:
		var colors: Array[Color] = []
		var ratios: Array[float] = []
		for i: int in 3:
			var source := mini(i, filter.gradient_colors.size() - 1)
			colors.append(filter.gradient_colors[source] if source >= 0 else Color(0, 0, 0, 0))
			ratios.append(filter.gradient_ratios[source] if source >= 0 and source < filter.gradient_ratios.size() else float(i) / 2.0)
		material.set_shader_parameter(prefix + "g0", colors[0])
		material.set_shader_parameter(prefix + "g1", colors[1])
		material.set_shader_parameter(prefix + "g2", colors[2])
		material.set_shader_parameter(prefix + "gr", Vector3(ratios[0], ratios[1], ratios[2]))


#region Código de los sombreadores

const _GROUP_HEADER: String = """shader_type canvas_item;
render_mode unshaded%s;

uniform sampler2D content : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float px_per_unit = 1.0;
uniform mat4 group_matrix = mat4(1.0);
uniform vec4 group_offset = vec4(0.0);
"""

const _GAUSS_FUNCTIONS: String = """
const float GAUSS_STEP = 0.8333333;

float gauss_lod(vec2 sigma_px) {
	return clamp(floor(log2(max(min(sigma_px.x, sigma_px.y), 1.0) / 1.5)), 0.0, 6.0);
}

vec4 gauss_rgba(vec2 uv, vec2 sigma_px, vec2 pixel) {
	if (max(sigma_px.x, sigma_px.y) < 0.35) {
		return textureLod(content, uv, 0.0);
	}
	float lod = gauss_lod(sigma_px);
	vec2 step_uv = sigma_px * GAUSS_STEP * pixel;
	vec4 sum = vec4(0.0);
	float weights = 0.0;
	for (int j = -%d; j <= %d; j++) {
		for (int i = -%d; i <= %d; i++) {
			vec2 o = vec2(float(i), float(j));
			float w = exp(-0.5 * dot(o * GAUSS_STEP, o * GAUSS_STEP));
			sum += textureLod(content, uv + o * step_uv, lod) * w;
			weights += w;
		}
	}
	return sum / weights;
}

float gauss_alpha(vec2 uv, vec2 sigma_px, vec2 pixel) {
	if (max(sigma_px.x, sigma_px.y) < 0.35) {
		return textureLod(content, uv, 0.0).a;
	}
	float lod = gauss_lod(sigma_px);
	vec2 step_uv = sigma_px * GAUSS_STEP * pixel;
	float sum = 0.0;
	float weights = 0.0;
	for (int j = -%d; j <= %d; j++) {
		for (int i = -%d; i <= %d; i++) {
			vec2 o = vec2(float(i), float(j));
			float w = exp(-0.5 * dot(o * GAUSS_STEP, o * GAUSS_STEP));
			sum += textureLod(content, uv + o * step_uv, lod).a * w;
			weights += w;
		}
	}
	return sum / weights;
}

vec4 gradient3(vec4 c0, vec4 c1, vec4 c2, vec3 r, float t) {
	if (t <= r.x) return c0;
	if (t <= r.y) return mix(c0, c1, clamp((t - r.x) / max(r.y - r.x, 0.0001), 0.0, 1.0));
	if (t <= r.z) return mix(c1, c2, clamp((t - r.y) / max(r.z - r.y, 0.0001), 0.0, 1.0));
	return c2;
}
"""


static func _group_code(blend: FlashEffectData.Blend, filters: Array[FlashFilterData]) -> String:
	var render_mode := ""
	match blend:
		FlashEffectData.Blend.MULTIPLY:
			render_mode = ", blend_mul"
		FlashEffectData.Blend.ADD:
			render_mode = ", blend_add"
		FlashEffectData.Blend.SUBTRACT:
			render_mode = ", blend_sub"
	var code := _GROUP_HEADER % render_mode
	for i: int in filters.size():
		var p := "f%d_" % i
		code += "uniform vec2 %ssigma;\nuniform float %sstrength;\nuniform vec4 %scolor : source_color;\nuniform vec4 %shighlight : source_color;\nuniform vec2 %soffset;\n" % [p, p, p, p, p]
		if filters[i].type == FlashFilterData.Type.COLOR_MATRIX:
			code += "uniform mat4 %smatrix;\nuniform vec4 %smatrix_offset;\n" % [p, p]
		if filters[i].type in [FlashFilterData.Type.GRADIENT_BEVEL, FlashFilterData.Type.GRADIENT_GLOW]:
			code += "uniform vec4 %sg0 : source_color;\nuniform vec4 %sg1 : source_color;\nuniform vec4 %sg2 : source_color;\nuniform vec3 %sgr;\n" % [p, p, p, p]
	var taps := GAUSS_TAPS
	code += _GAUSS_FUNCTIONS % [taps, taps, taps, taps, taps, taps, taps, taps]
	code += "\nvoid fragment() {\n\tvec2 pixel = SCREEN_PIXEL_SIZE;\n\tvec2 uv = SCREEN_UV;\n"
	code += "\tvec4 c = textureLod(content, uv, 0.0);\n\tvec2 blur_before = vec2(0.0);\n"
	for i: int in filters.size():
		code += _filter_code(i, filters[i])
	# El contenido ya lleva el modulate de los nodos del juego que contienen el clip (Godot lo
	# hereda a los hijos); COLOR no se usa para no aplicarlo dos veces (ver FlashGroup).
	code += "\tvec3 rgb = c.a > 0.0001 ? c.rgb / c.a : vec3(0.0);\n"
	code += "\tvec4 u = clamp(group_matrix * vec4(rgb, c.a) + group_offset, 0.0, 1.0);\n"
	code += "\trgb = u.rgb;\n\tfloat alpha = u.a;\n"
	match blend:
		FlashEffectData.Blend.MULTIPLY:
			code += "\tCOLOR = vec4(mix(vec3(1.0), rgb, alpha), 1.0);\n"
		_:
			code += "\tCOLOR = vec4(rgb, alpha);\n"
	code += "}\n"
	return code


## Código de un filtro dentro de fragment(). «c» es el color actual (premultiplicado) y
## «blur_before» el desenfoque acumulado de los filtros anteriores (para encadenarlos).
static func _filter_code(index: int, filter: FlashFilterData) -> String:
	var p := "f%d_" % index
	var code := "\t{\n"
	code += "\t\tvec2 sigma = sqrt(%ssigma * %ssigma + blur_before * blur_before) * px_per_unit;\n" % [p, p]
	code += "\t\tvec2 offset_uv = %soffset * px_per_unit * pixel;\n" % p
	match filter.type:
		FlashFilterData.Type.COLOR_MATRIX:
			code += "\t\tvec4 u = c.a > 0.0001 ? vec4(c.rgb / c.a, c.a) : vec4(0.0);\n"
			code += "\t\tu = clamp(%smatrix * u + %smatrix_offset, 0.0, 1.0);\n" % [p, p]
			code += "\t\tc = vec4(u.rgb * u.a, u.a);\n"
		FlashFilterData.Type.BLUR:
			code += "\t\tc = gauss_rgba(uv, %ssigma * px_per_unit, pixel);\n" % p
			code += "\t\tblur_before = sqrt(blur_before * blur_before + %ssigma * %ssigma);\n" % [p, p]
		FlashFilterData.Type.GLOW, FlashFilterData.Type.DROP_SHADOW:
			var sample_uv := "uv - offset_uv" if filter.type == FlashFilterData.Type.DROP_SHADOW else "uv"
			code += "\t\tfloat blurred = gauss_alpha(%s, sigma, pixel);\n" % sample_uv
			if filter.inner:
				code += "\t\tfloat g = clamp((1.0 - blurred) * %sstrength, 0.0, 1.0) * %scolor.a;\n" % [p, p]
				if filter.knockout:
					code += "\t\tc = vec4(%scolor.rgb, 1.0) * g * c.a;\n" % p
				else:
					code += "\t\tc = vec4(mix(c.rgb, %scolor.rgb * c.a, g), c.a);\n" % p
			else:
				code += "\t\tfloat g = clamp(blurred * %sstrength, 0.0, 1.0) * %scolor.a;\n" % [p, p]
				code += "\t\tvec4 effect = vec4(%scolor.rgb * g, g);\n" % p
				if filter.hide_object or filter.knockout:
					code += "\t\tc = %s;\n" % ("effect * (1.0 - c.a)" if filter.knockout else "effect")
				else:
					code += "\t\tc = c + effect * (1.0 - c.a);\n"
		FlashFilterData.Type.BEVEL, FlashFilterData.Type.GRADIENT_BEVEL, FlashFilterData.Type.GRADIENT_GLOW:
			code += "\t\tfloat toward = gauss_alpha(uv - offset_uv, sigma, pixel);\n"
			code += "\t\tfloat away = gauss_alpha(uv + offset_uv, sigma, pixel);\n"
			code += "\t\tfloat d = clamp((away - toward) * %sstrength, -1.0, 1.0);\n" % p
			if filter.type == FlashFilterData.Type.BEVEL:
				code += "\t\tvec4 light = vec4(%shighlight.rgb, 1.0) * %shighlight.a * max(d, 0.0);\n" % [p, p]
				code += "\t\tvec4 dark = vec4(%scolor.rgb, 1.0) * %scolor.a * max(-d, 0.0);\n" % [p, p]
				code += "\t\tvec4 effect = light + dark;\n"
			else:
				code += "\t\tvec4 gc = gradient3(%sg0, %sg1, %sg2, %sgr, 0.5 - 0.5 * d);\n" % [p, p, p, p]
				code += "\t\tvec4 effect = vec4(gc.rgb * gc.a, gc.a);\n"
			match filter.bevel_type:
				FlashFilterData.BevelType.INNER:
					code += "\t\teffect *= c.a;\n"
				FlashFilterData.BevelType.OUTER:
					code += "\t\teffect *= 1.0 - c.a;\n"
			if filter.knockout:
				code += "\t\tc = effect;\n"
			elif filter.bevel_type == FlashFilterData.BevelType.OUTER:
				code += "\t\tc = c + effect * (1.0 - c.a);\n"
			else:
				code += "\t\tc = vec4(c.rgb * (1.0 - effect.a) + effect.rgb, max(c.a, effect.a));\n"
	code += "\t}\n"
	return code


## Código del sombreador de una hoja. [param use_matrix]: aplica una transformación de color entera
## (color_matrix y color_offset) en vez de solo sumar (color_add; la multiplicación va en
## self_modulate).
static func _leaf_code(blend: FlashEffectData.Blend, use_matrix: bool = false) -> String:
	var fixed := _leaf_fixed_blend(blend)
	var code := "shader_type canvas_item;\nrender_mode unshaded%s;\n\n" % (", " + fixed if not fixed.is_empty() else "")
	if use_matrix:
		code += "uniform mat4 color_matrix = mat4(1.0);\nuniform vec4 color_offset = vec4(0.0);\n"
	else:
		code += "uniform vec4 color_add = vec4(0.0);\n"
	var reads_screen := leaf_blend_reads_screen(blend)
	if reads_screen:
		code += "uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;\n"
	code += "\nvoid fragment() {\n"
	# COLOR ya trae el color de la textura (Godot lo multiplica antes de fragment()); volver a
	# multiplicarlo oscurecía la forma.
	code += "\tvec4 source = COLOR;\n"
	if use_matrix:
		code += "\tsource = clamp(color_matrix * source + color_offset, 0.0, 1.0);\n"
	else:
		code += "\tsource.rgb = clamp(source.rgb + color_add.rgb, 0.0, 1.0);\n"
	if reads_screen:
		code += "\tvec3 dst = texture(screen_texture, SCREEN_UV).rgb;\n\tvec3 src = source.rgb;\n\tvec3 mixed;\n"
		match blend:
			FlashEffectData.Blend.SCREEN:
				code += "\tmixed = 1.0 - (1.0 - dst) * (1.0 - src);\n"
			FlashEffectData.Blend.LIGHTEN:
				code += "\tmixed = max(dst, src);\n"
			FlashEffectData.Blend.DARKEN:
				code += "\tmixed = min(dst, src);\n"
			FlashEffectData.Blend.DIFFERENCE:
				code += "\tmixed = abs(dst - src);\n"
			FlashEffectData.Blend.INVERT:
				code += "\tmixed = 1.0 - dst;\n"
			FlashEffectData.Blend.OVERLAY:
				code += "\tmixed = mix(2.0 * dst * src, 1.0 - 2.0 * (1.0 - dst) * (1.0 - src), step(0.5, dst));\n"
			FlashEffectData.Blend.HARDLIGHT:
				code += "\tmixed = mix(2.0 * dst * src, 1.0 - 2.0 * (1.0 - dst) * (1.0 - src), step(0.5, src));\n"
		code += "\tCOLOR = vec4(mixed, source.a);\n"
	elif blend == FlashEffectData.Blend.MULTIPLY:
		code += "\tCOLOR = vec4(mix(vec3(1.0), source.rgb, source.a), 1.0);\n"
	else:
		code += "\tCOLOR = source;\n"
	code += "}\n"
	return code

#endregion
