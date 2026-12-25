shader_type spatial;
render_mode unshaded;
// Lo que esta prendido: ventanas, locales por dentro, carteles y faroles.
global uniform float faroles;
uniform sampler2D dibujo : source_color, filter_linear_mipmap, hint_default_white;
uniform float brillo = 1.0;

void fragment() {
	ALBEDO = texture(dibujo, UV).rgb * COLOR.rgb * brillo * mix(0.55, 1.0, min(faroles, 1.0));
}
