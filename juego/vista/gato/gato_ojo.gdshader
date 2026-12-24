shader_type spatial;
// Ojo de dibujo animado: los brillos estan pintados, para que la mirada sea tierna con cualquier luz.
uniform sampler2D mapa : hint_default_white, filter_linear_mipmap;  // R iris, G pupila, B brillos
uniform vec3 iris : source_color = vec3(0.73, 0.81, 0.29);

void fragment() {
	vec3 m = texture(mapa, UV).rgb;
	ALBEDO = mix(iris * (m.r / 0.8) * 1.15 + 0.004, vec3(1.0), m.b);
	EMISSION = ALBEDO * 0.12 + vec3(m.b * 0.55);
	ROUGHNESS = 0.25;
	SPECULAR = 0.3;
}
