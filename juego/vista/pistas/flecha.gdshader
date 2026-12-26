shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mix, cull_disabled, fog_disabled;
// Tres puntas translucidas que suben: por aca se trepa.
uniform vec3 color : source_color = vec3(1.0, 0.97, 0.86);

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float sube = UV.y * 3.0 + TIME * 0.9;
	float punta = fract(sube - x * 0.34);
	float llena = smoothstep(0.18, 0.24, punta) * (1.0 - smoothstep(0.62, 0.68, punta));
	float bordes = smoothstep(0.0, 0.22, UV.y) * (1.0 - smoothstep(0.80, 1.0, UV.y));
	ALBEDO = color;
	ALPHA = llena * bordes * (1.0 - smoothstep(0.86, 0.94, x)) * 0.40;
}
