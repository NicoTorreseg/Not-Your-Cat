shader_type spatial;
render_mode diffuse_lambert, specular_disabled, vertex_lighting;
// Cortinas, afiches y menus: tienen dibujo, pero no luz propia.
global uniform float faroles;
uniform sampler2D dibujo : source_color, filter_linear_mipmap;

void fragment() {
	ALBEDO = texture(dibujo, UV).rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * vec3(1.0, 0.6, 0.3) * COLOR.a * 1.2 * faroles;
}
