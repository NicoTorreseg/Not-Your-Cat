shader_type spatial;
uniform sampler2D mapa : hint_default_white, filter_linear_mipmap;  // R iris, G pupila
uniform vec3 iris : source_color = vec3(0.79, 0.54, 0.12);

void fragment() {
	ALBEDO = iris * texture(mapa, UV).r * 1.25 + 0.002;
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
}
