class_name ToyShader
extends RefCounted
## La « peinture » commune du port-jouet : tous les modèles (Kenney, Quaternius, faits maison,
## terrain) passent par ce même matériau, pour qu'on lise un seul monde et non trois packs.
## - Couleurs ramenées dans la palette de la planche (saturation plafonnée, ni blanc pur
##   ni noir pur, teinte réchauffée) pour les modèles achetés ; nos couleurs restent exactes.
## - Lumière en deux aplats nets (ombre / lumière) et léger liseré chaud sur les bords.
## - Contour sombre d'épaisseur constante à l'écran, quelle que soit la taille du modèle.

const OUTLINE_PX := 1.7
const OUTLINE_COLOR := Color(0.14, 0.09, 0.07)

const PAINT_CODE := """
shader_type spatial;
render_mode specular_disabled;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_tex = false;
uniform bool use_vertex = false;
uniform float grade = 0.0;

varying vec3 vcol;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void vertex() {
	vcol = COLOR.rgb;
}

void fragment() {
	vec3 c = albedo.rgb;
	if (use_tex) { c *= texture(tex, UV).rgb; }
	if (use_vertex) { c *= vcol; }
	if (grade > 0.0) {
		vec3 h = rgb2hsv(c);
		h.y = min(h.y * 0.9, 0.62);
		h.z = 0.09 + h.z * 0.84;
		vec3 g = hsv2rgb(h) * vec3(1.04, 1.0, 0.9);
		c = mix(c, g, grade);
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float band = smoothstep(-0.02, 0.06, ndl) * 0.72 + smoothstep(0.5, 0.58, ndl) * 0.28;
	float lit = band * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR * lit / PI;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0) * 0.35 * lit;
	DIFFUSE_LIGHT += LIGHT_COLOR * vec3(1.0, 0.85, 0.6) * rim / PI;
}
"""

const OUTLINE_CODE := """
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform vec4 color : source_color = vec4(0.14, 0.09, 0.07, 1.0);
uniform float width_px = 1.7;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec3 vn = mat3(MODELVIEW_MATRIX) * NORMAL;
	vec2 dir = (PROJECTION_MATRIX * vec4(vn, 0.0)).xy;
	float l = length(dir);
	if (l > 1.0e-5) {
		dir /= l;
		float px = width_px * VIEWPORT_SIZE.y / 1080.0;
		clip.xy += dir * px * 2.0 / VIEWPORT_SIZE * clip.w;
	}
	POSITION = clip;
}

void fragment() {
	ALBEDO = color.rgb;
}
"""

static var _paint_shader: Shader
static var _paint_shader_2s: Shader
static var _outline_shader: Shader
static var _outline: ShaderMaterial
static var _cache: Dictionary = {}


static func _shader(two_sided: bool = false) -> Shader:
	if two_sided:
		if _paint_shader_2s == null:
			_paint_shader_2s = Shader.new()
			_paint_shader_2s.code = PAINT_CODE.replace("render_mode specular_disabled;", "render_mode specular_disabled, cull_disabled;")
		return _paint_shader_2s
	if _paint_shader == null:
		_paint_shader = Shader.new()
		_paint_shader.code = PAINT_CODE
	return _paint_shader


static func outline() -> ShaderMaterial:
	if _outline == null:
		_outline_shader = Shader.new()
		_outline_shader.code = OUTLINE_CODE
		_outline = ShaderMaterial.new()
		_outline.shader = _outline_shader
		_outline.set_shader_parameter("color", OUTLINE_COLOR)
		_outline.set_shader_parameter("width_px", OUTLINE_PX)
	return _outline


## Peinture d'une couleur (et éventuellement d'une texture ou des couleurs de sommets).
## grade : 0 = couleur exacte (nos modèles), 1 = ramenée dans la palette (modèles achetés).
static func paint(c: Color, tex: Texture2D = null, vertex: bool = false, grade: float = 0.0, outlined: bool = true, two_sided: bool = false) -> ShaderMaterial:
	var key := "%s|%s|%s|%.2f|%s|%s" % [c.to_html(), tex.get_instance_id() if tex else 0, vertex, grade, outlined, two_sided]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = _shader(two_sided)
	m.set_shader_parameter("albedo", c)
	if tex != null:
		m.set_shader_parameter("tex", tex)
		m.set_shader_parameter("use_tex", true)
	m.set_shader_parameter("use_vertex", vertex)
	m.set_shader_parameter("grade", grade)
	if outlined:
		m.next_pass = outline()
	_cache[key] = m
	return m


## Conversion d'un matériau d'un pack (Kenney, Quaternius) vers la peinture commune.
static func from_standard(src: StandardMaterial3D, grade: float = 1.0) -> ShaderMaterial:
	return paint(src.albedo_color, src.albedo_texture, src.vertex_color_use_as_albedo, grade)
