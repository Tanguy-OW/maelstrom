shader_type spatial;
// Marque dans le stencil les pixels où le navire est visible. Ne dessine rien.
render_mode unshaded, depth_draw_never, cull_back, blend_mix, shadows_disabled;
stencil_mode write, compare_always, 1;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
