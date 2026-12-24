shader_type spatial;
// Color liso con juntas cada medio metro: ayuda a sentir la velocidad y las alturas.
uniform vec3 color : source_color = vec3(0.7);
varying vec3 lugar;
varying vec3 cara;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	cara = abs(normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz));
}

void fragment() {
	vec2 plano = cara.y > 0.6 ? lugar.xz : (cara.x > cara.z ? lugar.zy : lugar.xy);
	vec2 celda = plano * 2.0;
	vec2 cerca = abs(fract(celda - 0.5) - 0.5) / max(fwidth(celda), vec2(0.0001));
	float junta = (1.0 - clamp(min(cerca.x, cerca.y) - 0.3, 0.0, 1.0)) * clamp(1.5 - fwidth(celda.x) * 4.0, 0.0, 1.0);
	float variacion = fract(sin(dot(floor(celda), vec2(12.9898, 78.233))) * 43758.5453);
	ALBEDO = color * (0.95 + 0.08 * variacion) * (1.0 - 0.13 * junta);
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
