shader_type spatial;
// Ojo de dibujo animado: los brillos estan pintados, para que la mirada sea tierna con cualquier luz.
uniform sampler2D mapa : hint_default_white, filter_linear_mipmap;  // R iris, G pupila, B brillos
uniform vec3 iris : source_color = vec3(0.73, 0.81, 0.29);
uniform float pupilas : hint_range(0.0, 1.0) = 0.0;  // 1: enormes, para pedir
const float BORDE_IRIS = 0.36;

void fragment() {
	// Agrandar la pupila es estirar el centro del iris sin mover su borde ni los brillos.
	vec2 centro = UV - 0.5;
	float quieto = smoothstep(0.0, BORDE_IRIS, length(centro));
	float estirar = mix(1.0 / (1.0 + 0.95 * pupilas), 1.0, quieto * quieto);
	vec3 m = vec3(texture(mapa, 0.5 + centro * estirar).rg, texture(mapa, UV).b);
	ALBEDO = mix(iris * (m.r / 0.8) * 1.15 + 0.004, vec3(1.0), m.b);
	EMISSION = ALBEDO * 0.12 + vec3(m.b * 0.55);
	ROUGHNESS = 0.25;
	SPECULAR = 0.3;
}
