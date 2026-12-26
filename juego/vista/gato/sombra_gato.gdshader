shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mix, fog_disabled;
// Negro que se va aclarando hacia el borde. Se mezcla con transparencia comun: multiplicar depende
// de como guarda los colores cada celular, y en algunos dejaba ver el cuadrado entero.
uniform float fuerza = 0.55;

void fragment() {
	float lejos = length(UV - 0.5) * 2.0;
	ALBEDO = vec3(0.0);
	ALPHA = fuerza * (1.0 - smoothstep(0.12, 0.96, lejos));
}
