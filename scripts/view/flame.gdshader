shader_type spatial;
// Particules de feu dessinées face à la caméra, en dégradés doux.
// shape 0 : langue de flamme (pointe en haut), 1 : boule de feu (jet), 2 : fumée, 3 : étincelle.
// COLOR.a (rampe des particules) règle l'opacité ; INSTANCE_CUSTOM.y est l'âge (0 à 1).
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform int shape = 0;
uniform float speed = 1.0;

varying float seed;
varying float age;

const vec3 SOOT = vec3(0.13, 0.1, 0.09);

void vertex() {
	seed = fract(float(INSTANCE_ID) * 0.6180339 + INSTANCE_CUSTOM.z);
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	// Face à la caméra, en gardant la taille de la particule.
	mat4 bb = mat4(INV_VIEW_MATRIX[0] * sc.x, INV_VIEW_MATRIX[1] * sc.y, INV_VIEW_MATRIX[2] * sc.z, MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

// Du plus froid au plus chaud : rouge sombre, orange, jaune, blanc-jaune.
vec3 ramp(float i) {
	vec3 c = mix(vec3(0.5, 0.05, 0.02), vec3(1.45, 0.4, 0.06), smoothstep(0.0, 0.32, i));
	c = mix(c, vec3(1.8, 0.95, 0.2), smoothstep(0.34, 0.68, i));
	c = mix(c, vec3(1.95, 1.55, 0.75), smoothstep(0.85, 1.1, i));
	return c;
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
		float w = 0.5 * pow(max(1.0 - h, 0.0), 0.7) * smoothstep(-0.12, 0.25, h);
		float d = abs(x + wob) / max(w, 0.001);
		float i = (1.0 - d) * (1.05 - h * 0.8) - (n2 - 0.5) * 0.5 * h - age * 0.45;
		if (i <= 0.0) discard;
		col = ramp(i);
		a = COLOR.a * smoothstep(0.0, 0.1, i);
	} else if (shape == 1) {
		// Boule de feu du lance-flammes : chaude au centre, lambeaux au bord, puis fumée.
		vec2 q = UV - 0.5;
		float n = texture(noise_tex, UV * 0.4 + vec2(seed * 7.0, -t * 0.8)).r;
		float n2 = texture(noise_tex, UV * 1.1 + vec2(-seed * 3.0, -t * 1.6)).r;
		float i = 1.0 - length(q) * 2.0 - (n - 0.5) * 0.55 - (n2 - 0.5) * 0.3 - age * 0.6;
		if (i <= 0.0) discard;
		col = mix(ramp(i * 1.25), SOOT, smoothstep(0.5, 0.85, age));
		a = COLOR.a * smoothstep(0.0, 0.12, i);
	} else if (shape == 2) {
		// Fumée : boule cotonneuse aux bords doux, éclairée par le haut, rougie par le feu en bas.
		vec2 q = UV - 0.5;
		float n = texture(noise_tex, UV * 0.5 + vec2(seed * 9.0, -t * 0.18)).r;
		float n2 = texture(noise_tex, UV * 1.3 + vec2(seed * 4.0, -t * 0.3)).r;
		float v = 1.0 - length(q) * 2.0 - (n - 0.5) * 0.6 - (n2 - 0.5) * 0.25;
		if (v <= 0.0) discard;
		float lit = smoothstep(0.75, 0.15, UV.y + (n - 0.5) * 0.3);
		col = COLOR.rgb * mix(0.7, 1.25, lit);
		col = mix(col, vec3(1.1, 0.4, 0.1), (1.0 - smoothstep(0.0, 0.4, age)) * smoothstep(0.35, 0.95, UV.y) * 0.55);
		a = COLOR.a * smoothstep(0.0, 0.4, v);
	} else {
		// Étincelle : point brillant qui scintille.
		float r = length(UV - 0.5) * 2.0;
		if (r > 1.0) discard;
		float tw = 0.75 + 0.25 * sin(TIME * 40.0 + seed * 60.0);
		col = mix(vec3(2.2, 1.6, 0.7), vec3(1.5, 0.45, 0.08), smoothstep(0.1, 1.0, r)) * tw;
		a = COLOR.a * (1.0 - smoothstep(0.5, 1.0, r));
	}
	ALBEDO = col;
	ALPHA = a;
}
