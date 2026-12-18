shader_type spatial;
// Nappe de feu posée sur l'eau : bois et huile carbonisés au centre, veines de braise
// qui rayonnent et pulsent, lueur orange qui se fond dans l'eau. Disque de rayon 1 (plan de 2,6).
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform float seed = 0.0;
uniform float heat = 1.0;

void fragment() {
	vec2 q = (UV - 0.5) * 2.6;
	float r = length(q);
	float n = texture(noise_tex, UV * 0.7 + vec2(seed, seed * 0.7)).r;
	float edge = 0.8 + (n - 0.5) * 0.4;
	// Lueur sur l'eau : dégradé doux qui s'éteint loin du bord.
	float glow = exp(-max(r - edge * 0.6, 0.0) * 3.2) * 0.6 * heat * (1.0 - smoothstep(0.85, 1.28, r));
	vec3 col = vec3(1.35, 0.42, 0.09);
	float a = glow * (0.8 + 0.2 * sin(TIME * 7.0 + seed));
	// Dépôt carbonisé, au bord irrégulier et adouci.
	float slick = 1.0 - smoothstep(edge - 0.08, edge + 0.04, r);
	if (slick > 0.0) {
		float c = texture(noise_tex, UV * 1.6 + vec2(seed * 3.0, TIME * 0.03)).r;
		float vein = 1.0 - abs(c * 2.0 - 1.0);
		float pulse = 0.7 + 0.3 * sin(TIME * 2.6 + c * 10.0 + seed);
		float hot = smoothstep(0.8, 0.95, vein) * pulse * heat;
		float warm = smoothstep(0.55, 0.9, vein) * 0.45 * heat;
		vec3 char_col = mix(vec3(0.07, 0.045, 0.035), vec3(0.17, 0.08, 0.04), n);
		vec3 s = char_col + vec3(1.1, 0.3, 0.06) * warm;
		s = mix(s, vec3(2.1, 1.05, 0.3), hot);
		// Le bord de la nappe rougeoie.
		s = mix(s, vec3(1.25, 0.36, 0.07), smoothstep(edge - 0.25, edge, r) * 0.7 * heat);
		col = mix(col, s, slick);
		a = mix(a, 0.94, slick);
	}
	if (a <= 0.004) discard;
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
