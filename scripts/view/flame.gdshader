shader_type spatial;
// Particules de feu dessinées face à la caméra, en aplats comme le reste du diorama.
// shape 0 : langue de flamme (pointe en haut), 1 : boule de feu (jet), 2 : fumée, 3 : étincelle.
// COLOR.a (rampe des particules) règle l'opacité ; INSTANCE_CUSTOM.y est l'âge (0 à 1).
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform int shape = 0;
uniform float speed = 1.0;

varying float seed;
varying float age;

const vec3 CORE = vec3(2.2, 1.8, 0.85);
const vec3 YELLOW = vec3(2.1, 1.25, 0.28);
const vec3 ORANGE = vec3(1.55, 0.5, 0.08);
const vec3 RED = vec3(0.85, 0.16, 0.05);
const vec3 SOOT = vec3(0.16, 0.12, 0.1);

void vertex() {
	seed = fract(float(INSTANCE_ID) * 0.6180339 + INSTANCE_CUSTOM.z);
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	// Face à la caméra, en gardant la taille de la particule.
	mat4 bb = mat4(INV_VIEW_MATRIX[0] * sc.x, INV_VIEW_MATRIX[1] * sc.y, INV_VIEW_MATRIX[2] * sc.z, MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

vec3 bands(float v) {
	if (v > 0.7) return CORE;
	if (v > 0.47) return YELLOW;
	if (v > 0.22) return ORANGE;
	return RED;
}

void fragment() {
	float t = TIME * speed;
	float h = 1.0 - UV.y;
	float x = UV.x - 0.5;
	vec3 col;
	float a;
	if (shape == 0) {
		// Langue : ventre rond en bas, pointe qui ondule et se déchire en montant.
		float n = texture(noise_tex, vec2(UV.x * 0.7 + seed * 5.0, h * 0.8 - t * 1.5 + seed * 3.0)).r;
		float n2 = texture(noise_tex, vec2(UV.x * 1.6 - seed * 2.0, h * 1.7 - t * 2.6)).r;
		float wob = (n - 0.5) * 0.45 * h;
		float w = 0.6 * pow(max(1.0 - h, 0.0), 0.9) * smoothstep(-0.12, 0.25, h);
		float d = abs(x + wob) / max(w, 0.001);
		float v = (1.0 - d) - (n2 - 0.5) * 0.55 - age * 0.5 - h * 0.12;
		if (v < 0.0) discard;
		col = bands(v);
		a = COLOR.a;
	} else if (shape == 1) {
		// Boule de feu du lance-flammes : bandes rondes, puis elle noircit en fumée.
		vec2 q = UV - 0.5;
		float n = texture(noise_tex, UV * 0.3 + vec2(seed * 7.0, -t * 0.6)).r;
		float v = 1.0 - length(q) * 2.0 - (n - 0.5) * 0.45 - age * 0.5;
		if (v < 0.0) discard;
		col = mix(bands(v + 0.08), SOOT, smoothstep(0.55, 0.9, age));
		a = COLOR.a;
	} else if (shape == 2) {
		// Fumée : boule cotonneuse à deux tons, plus claire en haut à gauche.
		vec2 q = UV - 0.5;
		float n = texture(noise_tex, UV * 0.45 + vec2(seed * 9.0, -t * 0.2)).r;
		float v = 1.0 - length(q) * 2.05 - (n - 0.5) * 0.55;
		if (v < 0.0) discard;
		float lit = step(0.15, dot(normalize(q + vec2(0.0001)), vec2(-0.55, -0.83)) * length(q) * 2.0 + (n - 0.5) * 0.4);
		col = COLOR.rgb * mix(1.0, 1.45, lit);
		// Le bas de la fumée garde un reflet du feu quand elle est jeune.
		col = mix(col, ORANGE * 0.6, (1.0 - smoothstep(0.0, 0.35, age)) * smoothstep(0.1, 0.5, UV.y) * 0.6);
		a = COLOR.a * step(0.03, v);
	} else {
		// Étincelle : point brillant qui scintille.
		float r = length(UV - 0.5) * 2.0;
		if (r > 1.0) discard;
		float tw = 0.75 + 0.25 * sin(TIME * 40.0 + seed * 60.0);
		col = mix(CORE, ORANGE, smoothstep(0.2, 1.0, r)) * tw;
		a = COLOR.a;
	}
	ALBEDO = col;
	ALPHA = a;
}
