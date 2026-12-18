shader_type spatial;
// Grande flamme continue, face à la caméra : une silhouette nette qui ondule, se resserre
// en pointe et lâche des lambeaux en haut. Couleurs en dégradé doux : rouge sombre au
// bord, orange, jaune, petit cœur blanc-jaune à la base. Pied du carré = pied de la flamme.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform float seed = 0.0;
uniform float speed = 1.0;
uniform float strength = 1.0;

void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	mat4 bb = mat4(INV_VIEW_MATRIX[0] * sc.x, INV_VIEW_MATRIX[1] * sc.y, INV_VIEW_MATRIX[2] * sc.z, MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

vec3 ramp(float i) {
	vec3 c = mix(vec3(0.5, 0.05, 0.02), vec3(1.45, 0.4, 0.06), smoothstep(0.0, 0.32, i));
	c = mix(c, vec3(1.8, 0.95, 0.2), smoothstep(0.34, 0.68, i));
	c = mix(c, vec3(1.95, 1.55, 0.75), smoothstep(0.85, 1.1, i));
	return c;
}

void fragment() {
	float t = TIME * speed + seed * 10.0;
	float h = 1.0 - UV.y;
	float x = UV.x - 0.5;
	float n1 = texture(noise_tex, vec2(UV.x * 0.55 + seed, h * 0.45 - t * 0.5)).r;
	float n2 = texture(noise_tex, vec2(UV.x * 1.2 - seed * 2.0, h * 1.0 - t * 1.05)).r;
	float n3 = texture(noise_tex, vec2(UV.x * 2.4 + seed * 3.0, h * 2.0 - t * 1.9)).r;
	// La flamme se balance, plus fort vers la pointe.
	float sway = (n1 - 0.5) * 0.55 * h * h + sin(t * 1.3 + seed * 6.0) * 0.035 * h;
	float w = 0.36 * pow(max(1.0 - h, 0.0), 0.55) * smoothstep(-0.06, 0.16, h);
	float d = abs(x - sway) / max(w, 0.001);
	float i = (1.0 - d) * (1.02 - h * 0.85) + (n2 - 0.5) * 0.6 * h + (n3 - 0.5) * 0.22 - 0.04;
	i *= strength;
	if (i <= 0.0) discard;
	ALBEDO = ramp(i);
	ALPHA = smoothstep(0.0, 0.09, i);
}
