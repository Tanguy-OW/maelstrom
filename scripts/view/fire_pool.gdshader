shader_type spatial;
// Nappe de feu posée sur l'eau : bois et huile carbonisés au centre, fissures de braise
// qui pulsent, halo orange qui déborde sur l'eau. Disque de rayon 1 (plan de 2 x 2).
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform float seed = 0.0;
uniform float heat = 1.0;

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float r = length(q);
	float n = texture(noise_tex, UV * 0.8 + vec2(seed, seed * 0.7)).r;
	float edge = 0.78 + (n - 0.5) * 0.35;
	// Halo : lueur orange sur l'eau, au-delà de la nappe.
	float halo = (1.0 - smoothstep(edge, 1.0, r)) * 0.55;
	vec3 col = vec3(1.4, 0.45, 0.1);
	float a = halo * heat;
	if (r < edge) {
		// Fissures de braise : creux du bruit, qui battent lentement.
		float c = texture(noise_tex, UV * 2.4 + vec2(seed * 3.0, TIME * 0.05)).r;
		float crack = 1.0 - abs(c * 2.0 - 1.0);
		float pulse = 0.75 + 0.25 * sin(TIME * 3.0 + c * 12.0 + seed);
		float hot = smoothstep(0.82, 0.93, crack) * pulse * heat;
		vec3 char_col = mix(vec3(0.11, 0.07, 0.05), vec3(0.22, 0.09, 0.04), n);
		col = mix(char_col, vec3(2.2, 0.9, 0.2), hot);
		// Bord rougeoyant.
		col = mix(col, vec3(1.3, 0.35, 0.08), smoothstep(edge - 0.16, edge, r) * 0.8 * heat);
		a = 0.92;
	}
	if (a <= 0.01) discard;
	ALBEDO = col;
	ALPHA = a;
}
