shader_type sky;
// Tarde dorada: horizonte calido, sol con halo y nubes quietas (asi se calcula una sola vez).
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 arriba : source_color = vec3(0.36, 0.58, 0.80);
uniform vec3 horizonte : source_color = vec3(0.97, 0.86, 0.68);
uniform vec3 nube_luz : source_color = vec3(1.0, 0.95, 0.85);
uniform vec3 nube_sombra : source_color = vec3(0.80, 0.70, 0.68);

float espesor(vec2 p) {
	float n = texture(ruido, p).r * 0.55 + texture(ruido, p * 2.3 + 0.37).r * 0.3;
	return n + texture(ruido, p * 5.1 + 0.11).r * 0.15;
}

void sky() {
	float alto = max(EYEDIR.y, 0.0);
	vec3 color = mix(horizonte, arriba, pow(smoothstep(0.0, 0.75, alto), 0.62));
	float al_sol = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	color += LIGHT0_COLOR * (pow(al_sol, 10.0) * 0.22 + smoothstep(0.9988, 0.9994, al_sol));
	if (EYEDIR.y > 0.01) {
		vec2 p = EYEDIR.xz / (EYEDIR.y + 0.16) * 0.13;
		float nube = espesor(p);
		float tapa = smoothstep(0.50, 0.66, nube) * smoothstep(0.015, 0.14, EYEDIR.y);
		float luz = clamp(0.62 + (nube - espesor(p + LIGHT0_DIRECTION.xz * 0.018)) * 5.0, 0.0, 1.0);
		color = mix(color, mix(nube_sombra, nube_luz, luz) + pow(al_sol, 6.0) * 0.12, tapa * 0.9);
	}
	COLOR = color;
}
