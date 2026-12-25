shader_type spatial;
// Un solo modelo y dos texturas para todos los gatos: el color sale de datos/gatos.json.
uniform sampler2D mascaras : hint_default_black, filter_linear_mipmap;  // R rayas, G blanco, B manchas
uniform sampler2D detalle : hint_default_white, filter_linear_mipmap;   // R pelo, G piel, B sombra, A nariz (1 = nada)
uniform vec3 base : source_color = vec3(0.79, 0.5, 0.25);
uniform vec3 rayas : source_color = vec3(0.56, 0.29, 0.11);
uniform vec3 blanco : source_color = vec3(0.94, 0.87, 0.78);
uniform vec3 piel : source_color = vec3(0.79, 0.54, 0.49);
uniform vec3 nariz : source_color = vec3(0.79, 0.54, 0.49);
uniform vec3 mancha_a : source_color = vec3(0.79, 0.5, 0.25);
uniform vec3 mancha_b : source_color = vec3(0.56, 0.29, 0.11);
uniform float fuerza_rayas = 0.85;
uniform float fuerza_blanco = 0.75;
uniform float umbral_a = 2.0;
uniform float umbral_b = 2.0;
// El color del cielo que le da en el lomo. Lo pone cada zona: en una calle oscura lo separa del piso.
global uniform vec4 contraluz : source_color;

void fragment() {
	vec3 m = texture(mascaras, UV).rgb;
	vec4 d = texture(detalle, UV);
	vec3 c = mix(base, rayas, m.r * fuerza_rayas);
	c = mix(c, mancha_a, smoothstep(umbral_a - 0.015, umbral_a + 0.015, m.b));
	c = mix(c, mancha_b, smoothstep(umbral_b - 0.015, umbral_b + 0.015, m.b));
	c = mix(c, blanco, m.g * fuerza_blanco);
	c *= 0.82 + 0.36 * d.r;
	c = mix(c, piel, d.g);
	c = mix(c, nariz, clamp((1.0 - d.a) / 0.9, 0.0, 1.0)) * d.b;
	// brillo suave en el contorno, como luz atravesando el pelo
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + 0.35 * borde);
	float hacia_arriba = 0.35 + 0.65 * clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0, 1.0);
	EMISSION = contraluz.rgb * pow(borde, 2.4) * hacia_arriba;
	ROUGHNESS = 0.82;
	SPECULAR = 0.3;
}
