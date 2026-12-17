shader_type spatial;
// Silhouette d'un navire caché : dessinée seulement derrière les obstacles,
// et pas là où le navire lui-même est visible (marqué dans le stencil par ship_mark).
render_mode unshaded, depth_test_inverted, depth_draw_never, cull_back, blend_mix, shadows_disabled;
stencil_mode read, compare_not_equal, 1;

uniform vec4 col : source_color = vec4(1.0);
uniform float alpha = 0.0;

void fragment() {
	ALBEDO = col.rgb;
	ALPHA = alpha;
}
