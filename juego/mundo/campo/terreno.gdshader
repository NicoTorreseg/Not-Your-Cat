shader_type spatial;
// El dibujo del suelo visto de lejos, mas un grano fino para cuando el gato esta cerca.
render_mode specular_disabled;
uniform sampler2D colores : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec2 metros = UV * vec2(96.0, 80.0);
	float grano = texture(ruido, metros * 0.9).r * 0.6 + texture(ruido, metros * 0.23).r * 0.4;
	ALBEDO = texture(colores, UV).rgb * (0.72 + 0.56 * grano);
	ROUGHNESS = 1.0;
}
