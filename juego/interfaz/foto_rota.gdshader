shader_type canvas_item;
// Papel viejo partido en cinco. Cada pedazo es la zona mas cercana a su centro, con el borde
// desparejo; los que faltan no se dibujan.
uniform int pedazos = 0;
const vec2 CENTROS[5] = vec2[5](vec2(0.40, 0.36), vec2(0.14, 0.86), vec2(0.90, 0.22), vec2(0.50, 0.95), vec2(0.84, 0.74));

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV + (vec2(ruido(UV * 26.0), ruido(UV * 26.0 + 9.0)) - 0.5) * 0.045;
	float cerca = 9.0;
	float segundo = 9.0;
	int cual = 0;
	for (int i = 0; i < 5; i++) {
		float d = distance(p, CENTROS[i]);
		if (d < cerca) {
			segundo = cerca;
			cerca = d;
			cual = i;
		} else if (d < segundo) {
			segundo = d;
		}
	}
	float corte = segundo - cerca;
	vec3 color = texture(TEXTURE, (UV - 0.5) * 1.09 + 0.5).rgb;
	float gris = dot(color, vec3(0.35, 0.5, 0.15));
	color = mix(vec3(gris) * vec3(1.12, 0.98, 0.80), color, 0.42);
	color = mix(color, vec3(0.97, 0.94, 0.87), 1.0 - smoothstep(0.004, 0.014, corte));
	vec2 orilla = min(UV, 1.0 - UV);
	float marco = 1.0 - step(0.045, min(orilla.x * 1.44, orilla.y));
	color = mix(color, vec3(0.97, 0.94, 0.87), marco);
	color *= 0.93 + 0.10 * ruido(UV * 60.0);
	COLOR = vec4(color, step(float(cual), float(pedazos)) * COLOR.a);
}
