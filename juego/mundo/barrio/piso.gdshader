shader_type spatial;
render_mode diffuse_lambert, specular_disabled, vertex_lighting;
// El suelo del barrio: un solo dibujo y la luz de los faroles que cae encima.
global uniform float faroles;
uniform sampler2D dibujo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D luz : source_color, filter_linear_mipmap;
uniform float fuerza = 1.6;

void fragment() {
	ALBEDO = texture(dibujo, UV).rgb;
	ROUGHNESS = 1.0;
	EMISSION = (ALBEDO + 0.04) * texture(luz, UV).rgb * fuerza * faroles;
}
