shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never, blend_mix, cull_disabled, fog_disabled;
// Columna de luz que mira siempre a la camara, girando solo sobre su eje.
uniform vec3 color : source_color = vec3(1.0, 0.88, 0.5);

void vertex() {
	vec3 costado = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 frente = cross(costado, vec3(0.0, 1.0, 0.0));
	mat4 mundo = mat4(vec4(costado, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(frente, 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * mundo;
}

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0;
	float haz = pow(1.0 - x, 2.0) * UV.y;
	vec2 grano = vec2(UV.x * 7.0, UV.y * 13.0 + TIME * 0.9);
	vec2 celda = floor(grano);
	float azar = fract(sin(dot(celda, vec2(12.9, 78.2))) * 43758.5);
	float chispa = (1.0 - smoothstep(0.0, 0.22, length(fract(grano) - 0.5))) * step(0.72, azar);
	ALBEDO = mix(color, vec3(1.0), chispa);
	ALPHA = clamp(haz * 0.34 + chispa * haz * 1.6, 0.0, 0.9);
}
