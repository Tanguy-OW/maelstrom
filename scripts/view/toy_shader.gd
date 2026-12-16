class_name ToyShader
extends RefCounted
## La « peinture » commune du port-jouet : tous les modèles (Kenney, Quaternius, faits maison,
## terrain) passent par ce même matériau, pour qu'on lise un seul monde et non trois packs.
## - Couleurs ramenées dans la palette de la planche (saturation plafonnée, ni blanc pur
##   ni noir pur, teinte réchauffée) pour les modèles achetés ; nos couleurs restent exactes.
## - Lumière en deux aplats nets (ombre / lumière) et léger liseré chaud sur les bords.
## - Contour sombre d'épaisseur constante à l'écran, quelle que soit la taille du modèle.

const OUTLINES := false
const METALS := ["2a2a2e", "2b2b2e", "d4a643", "2c2e33", "f2b705"]
const OUTLINE_PX := 1.7
const OUTLINE_COLOR := Color(0.14, 0.09, 0.07)

const PAINT_CODE := """
shader_type spatial;
render_mode specular_schlick_ggx;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_tex = false;
uniform bool use_vertex = false;
uniform float grade = 0.0;
uniform float metal = 0.0;
uniform float rough = 0.8;
// Matière peinte : grain de bois et coups de pinceau, projetés depuis le monde.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float grain_strength = 1.0;
uniform float grain_scale = 1.0;

varying vec3 vcol;
varying vec3 wpos;
varying vec3 wnrm;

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
	// Couleurs de sommets données en sRGB : on les ramène en linéaire.
	vcol = pow(COLOR.rgb, vec3(2.2));
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float grain_at(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	// Étiré dans un sens : on lit des fibres de bois et des traînées de pinceau.
	float gx = texture(grain, p.zy * vec2(0.35, 1.4) * grain_scale).r;
	float gy = texture(grain, p.xz * vec2(0.35, 1.4) * grain_scale).r;
	float gz = texture(grain, p.xy * vec2(0.35, 1.4) * grain_scale).r;
	float big = texture(grain, p.xz * 0.06 * grain_scale + 0.37).r;
	return (gx * w.x + gy * w.y + gz * w.z) * 0.7 + big * 0.3;
}

void fragment() {
	vec3 c = albedo.rgb;
	if (use_tex) { c *= texture(tex, UV).rgb; }
	if (use_vertex) { c *= vcol; }
	if (grade > 0.0) {
		vec3 h = rgb2hsv(c);
		h.y = min(h.y * 1.0, 0.72);
		h.z = 0.03 + h.z * 0.9;
		vec3 g = hsv2rgb(h) * vec3(1.04, 1.0, 0.9);
		// Les blancs des packs (murailles, tours) deviennent une pierre chaude.
		float white = smoothstep(0.72, 0.92, h.z) * (1.0 - smoothstep(0.08, 0.25, h.y));
		g = mix(g, g * vec3(0.84, 0.79, 0.69), white);
		c = mix(c, g, grade);
	}
	float g = grain_at(wpos, wnrm);
	c *= mix(1.0, mix(0.78, 1.16, g), clamp(grain_strength, 0.0, 2.0) * 0.6);
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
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
static var _grain: NoiseTexture2D


static func grain_texture() -> NoiseTexture2D:
	if _grain == null:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.035
		n.fractal_octaves = 4
		n.fractal_gain = 0.55
		_grain = NoiseTexture2D.new()
		_grain.width = 256
		_grain.height = 256
		_grain.seamless = true
		_grain.generate_mipmaps = true
		_grain.noise = n
	return _grain


static func _shader(two_sided: bool = false) -> Shader:
	if two_sided:
		if _paint_shader_2s == null:
			_paint_shader_2s = Shader.new()
			_paint_shader_2s.code = PAINT_CODE.replace("render_mode specular_schlick_ggx;", "render_mode specular_disabled, cull_disabled;")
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
	m.set_shader_parameter("grain", grain_texture())
	m.set_shader_parameter("grain_strength", 1.6 if vertex and not outlined else 1.0)
	# Plus de contour noir : le volume se lit par l'occlusion, les ombres et l'écume.
	if outlined and OUTLINES:
		m.next_pass = outline()
	# Fer des canons et laiton : métal satiné.
	var hx := c.to_html(false)
	if hx in METALS:
		m.set_shader_parameter("metal", 0.8)
		m.set_shader_parameter("rough", 0.35)
	_cache[key] = m
	return m


## Conversion d'un matériau d'un pack (Kenney, Quaternius) vers la peinture commune.
static func from_standard(src: StandardMaterial3D, grade: float = 1.0) -> ShaderMaterial:
	return paint(src.albedo_color, src.albedo_texture, src.vertex_color_use_as_albedo, grade)
