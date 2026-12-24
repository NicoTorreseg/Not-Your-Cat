shader_type spatial;
// El rio: corre hacia el sur, hondo en el medio y con espuma contra la orilla.
render_mode cull_disabled;
uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 hondo : source_color = vec3(0.16, 0.40, 0.44);
uniform vec3 claro : source_color = vec3(0.47, 0.70, 0.64);
uniform vec3 cielo : source_color = vec3(0.96, 0.88, 0.74);
varying vec3 lugar;

void vertex() {
	lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float ancha = texture(ruido, lugar.xz * vec2(0.13, 0.06) - vec2(0.0, TIME * 0.035)).r;
	float fina = texture(ruido, lugar.xz * vec2(0.31, 0.16) + vec2(0.3, -TIME * 0.075)).r;
	float orilla = COLOR.r + (fina - 0.5) * 0.14;
	vec3 agua = mix(hondo, claro, smoothstep(0.15, 0.68, orilla) * 0.8 + (ancha - 0.5) * 0.5);
	float espuma = smoothstep(0.62, 0.70, orilla) * smoothstep(0.35, 0.6, fina);
	float chispa = texture(ruido, lugar.xz * vec2(0.9, 0.55) + vec2(0.1, -TIME * 0.11)).r;
	float brillo = smoothstep(0.72, 0.80, chispa * 0.5 + fina * 0.5) * smoothstep(0.35, 0.7, ancha);
	vec3 arriba = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	float rasante = pow(1.0 - clamp(dot(arriba, VIEW), 0.0, 1.0), 3.0);
	agua = mix(agua, cielo, rasante * 0.55 + brillo * 0.6);
	ALBEDO = mix(agua, vec3(0.95, 0.94, 0.88), espuma * 0.8);
	NORMAL = normalize(arriba);
	ROUGHNESS = 0.5;
	SPECULAR = 0.3;
}
