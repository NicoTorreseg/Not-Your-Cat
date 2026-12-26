shader_type spatial;
render_mode diffuse_lambert, specular_disabled, vertex_lighting;
// Las paredes del barrio. El color ya trae las sombras de los rincones; el alfa, cuanto lo
// alumbran los faroles, que asi no cuestan nada.
global uniform float faroles;
uniform vec3 calida : source_color = vec3(1.0, 0.66, 0.36);
uniform float fuerza = 1.7;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying vec3 lugar;
varying vec3 cara;

void vertex() {
	lugar = VERTEX;
	cara = abs(NORMAL);
}

void fragment() {
	// Manchas y chorreado: sin esto una pared lisa parece de plastico.
	vec2 pared = cara.y > 0.6 ? lugar.xz : vec2(cara.x > 0.6 ? lugar.z : lugar.x, lugar.y * 0.45);
	float mancha = texture(ruido, pared * 0.21).r * 0.6 + texture(ruido, pared * 0.83).r * 0.4;
	vec3 color = COLOR.rgb * (0.80 + 0.42 * mancha);
	ALBEDO = color;
	ROUGHNESS = 1.0;
	EMISSION = color * calida * COLOR.a * fuerza * faroles;
}
