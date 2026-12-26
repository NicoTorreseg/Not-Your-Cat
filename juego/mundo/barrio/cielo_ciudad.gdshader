shader_type sky;
// El cielo del barrio con la ciudad recortada en el horizonte. `noche` va de 0, atardecer, a 1.
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform sampler2D ciudad : filter_linear, repeat_enable;
uniform float noche : hint_range(0.0, 1.0) = 0.0;
uniform vec3 arriba : source_color = vec3(0.30, 0.36, 0.56);
uniform vec3 medio : source_color = vec3(0.80, 0.55, 0.52);
uniform vec3 horizonte : source_color = vec3(1.0, 0.72, 0.42);
uniform vec3 arriba_noche : source_color = vec3(0.05, 0.07, 0.17);
uniform vec3 horizonte_noche : source_color = vec3(0.22, 0.20, 0.36);

void sky() {
	float alto = max(EYEDIR.y, 0.0);
	vec3 dia = mix(mix(horizonte, medio, smoothstep(0.0, 0.22, alto)), arriba, smoothstep(0.12, 0.7, alto));
	vec3 oscuro = mix(horizonte_noche, arriba_noche, smoothstep(0.0, 0.6, alto));
	vec3 color = mix(dia, oscuro, noche);
	float al_sol = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	color += LIGHT0_COLOR * pow(al_sol, 8.0) * 0.30 * (1.0 - noche);
	vec2 p = EYEDIR.xz / (alto + 0.16) * 0.12;
	float nube = texture(ruido, p).r * 0.6 + texture(ruido, p * 2.3 + 0.37).r * 0.4;
	float tapa = smoothstep(0.50, 0.68, nube) * smoothstep(0.02, 0.2, alto);
	color = mix(color, mix(vec3(0.98, 0.66, 0.50), vec3(0.16, 0.17, 0.30), noche), tapa * 0.55);
	float vuelta = atan(EYEDIR.x, EYEDIR.z) / TAU;
	vec4 edificio = texture(ciudad, vec2(vuelta, 1.0 - alto / 0.34));
	float hay = step(0.5, edificio.r) * step(alto, 0.33);
	vec3 pared = mix(vec3(0.36, 0.30, 0.38), vec3(0.09, 0.09, 0.17), noche);
	pared = mix(pared, color, edificio.b * 0.75) + vec3(1.0, 0.78, 0.45) * edificio.g * mix(0.45, 0.8, noche);
	// Mirando desde un techo hacia abajo tambien hay ciudad, cada vez mas en sombra.
	vec3 abajo = mix(vec3(0.44, 0.34, 0.43), vec3(0.07, 0.07, 0.15), noche);
	COLOR = mix(mix(color, pared, hay), abajo, smoothstep(0.0, 0.30, -EYEDIR.y));
}
