shader_type spatial;
// Halo lumineux autour d'un feu : tache douce, ajoutée à l'image, qui palpite.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_add;

uniform vec3 tint = vec3(1.0, 0.42, 0.1);
uniform float power = 0.6;
uniform float seed = 0.0;

void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	mat4 bb = mat4(INV_VIEW_MATRIX[0] * sc.x, INV_VIEW_MATRIX[1] * sc.y, INV_VIEW_MATRIX[2] * sc.z, MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	if (r >= 1.0) discard;
	float pulse = 0.85 + 0.1 * sin(TIME * 9.0 + seed) + 0.05 * sin(TIME * 23.0 + seed * 3.0);
	float k = pow(1.0 - r, 2.2) * power * pulse;
	ALBEDO = tint * k;
	// (pas d’ALPHA : en mode ajouté, le noir n’ajoute rien)
}
