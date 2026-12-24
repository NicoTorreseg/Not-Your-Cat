shader_type spatial;
// Pasto, flores y trigo: se mueven con el viento y se abren cuando pasa el gato.
render_mode cull_disabled, specular_disabled, world_vertex_coords;
global uniform vec3 lugar_gato;
uniform float alcance = 15.0;
uniform float viento = 0.22;
varying vec3 tinte;

void vertex() {
	vec3 raiz = MODEL_MATRIX[3].xyz;
	float alto = VERTEX.y - raiz.y;
	// Al llegar al limite se achica en vez de desaparecer de golpe.
	float cerca = 1.0 - smoothstep(alcance * 0.7, alcance, distance(raiz, CAMERA_POSITION_WORLD));
	float soplo = sin(TIME * 1.7 + raiz.x * 0.55 + raiz.z * 0.35) + 0.5 * sin(TIME * 3.1 + raiz.x * 1.9);
	vec2 aparte = raiz.xz - lugar_gato.xz;
	float pisada = 1.0 - smoothstep(0.08, 0.42, length(aparte));
	pisada *= 1.0 - smoothstep(0.3, 0.6, abs(raiz.y - lugar_gato.y));
	VERTEX = mix(raiz, VERTEX, cerca);
	VERTEX.xz += vec2(soplo, soplo * 0.5) * viento * alto * cerca;
	VERTEX.xz += normalize(aparte + vec2(0.001)) * pisada * min(alto, 0.3);
	VERTEX.y -= pisada * alto * 0.45;
	tinte = mix(vec3(1.0), INSTANCE_CUSTOM.rgb, COLOR.a);
}

void fragment() {
	// Lo que se tine arranca del color del suelo y termina en una punta dorada.
	// En los bordes de triangulos muy chicos el color se puede pasar de cero.
	vec3 pintura = clamp(COLOR.rgb, 0.0, 1.0);
	float punta = smoothstep(0.62, 1.0, pintura.g) * clamp(COLOR.a, 0.0, 1.0);
	ALBEDO = pintura * max(tinte, vec3(0.0)) * mix(vec3(1.0), vec3(1.5, 1.4, 1.05), punta);
	ROUGHNESS = 1.0;
	// Se ilumina como el suelo, tambien del lado de atras.
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
