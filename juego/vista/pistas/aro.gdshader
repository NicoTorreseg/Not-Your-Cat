shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mix, cull_disabled, fog_disabled;
// Un aro de luz en el piso que late, con una onda que se abre cada tanto.
uniform vec3 color : source_color = vec3(1.0, 0.86, 0.45);

float raya(float donde, float centro, float ancho) {
	return 1.0 - smoothstep(0.0, ancho, abs(donde - centro));
}

void fragment() {
	float lejos = length(UV - 0.5) * 2.0;
	float late = 0.5 + 0.5 * sin(TIME * 3.4);
	float onda = fract(TIME * 0.55);
	float luz = raya(lejos, 0.68, 0.07) * (0.75 + 0.25 * late);
	luz += raya(lejos, 0.68 + onda * 0.27, 0.05) * (1.0 - onda) * 0.8;
	luz += (1.0 - smoothstep(0.0, 0.68, lejos)) * 0.10 + step(lejos, 0.68) * lejos * 0.22;
	ALBEDO = mix(color, vec3(1.0), 0.25 * late);
	ALPHA = clamp(luz, 0.0, 0.92) * (1.0 - smoothstep(0.94, 1.0, lejos));
}
