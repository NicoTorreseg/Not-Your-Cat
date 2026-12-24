shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
uniform float fuerza = 0.5;

void fragment() {
	float lejos = length(UV - 0.5) * 2.0;
	ALBEDO = vec3(0.04, 0.05, 0.10);
	ALPHA = fuerza * smoothstep(1.0, 0.15, lejos);
}
