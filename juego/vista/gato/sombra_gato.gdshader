shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mul, fog_disabled;
// Oscurece lo que haya abajo en vez de pintarlo: sobre un piso oscuro, un color fijo parece una luz.
uniform float fuerza = 0.55;

void fragment() {
	float lejos = length(UV - 0.5) * 2.0;
	ALBEDO = mix(vec3(1.0), vec3(0.10, 0.10, 0.16), fuerza * smoothstep(1.0, 0.15, lejos));
}
