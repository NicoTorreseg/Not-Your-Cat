class_name Cielo
extends WorldEnvironment
## La hora del barrio: atardecer, noche o amanecer. Cambia de a poco el cielo, el sol, la luz de
## fondo y cuanto alumbran los faroles.

## noche, faroles, energia del sol, color del sol, luz de fondo, su fuerza y la niebla.
const HORAS: Dictionary[String, Array] = {
	"tarde":
	[
		0.0,
		1.0,
		1.25,
		Color(1.0, 0.70, 0.46),
		Color(0.70, 0.62, 0.78),
		0.62,
		Color(0.93, 0.68, 0.55)
	],
	"noche":
	[
		1.0,
		1.5,
		0.34,
		Color(0.62, 0.72, 1.0),
		Color(0.40, 0.44, 0.74),
		0.62,
		Color(0.16, 0.16, 0.30)
	],
	"amanecer":
	[
		0.12,
		0.7,
		1.05,
		Color(1.0, 0.78, 0.66),
		Color(0.80, 0.70, 0.80),
		0.70,
		Color(0.98, 0.78, 0.74)
	],
}
const TARDA := 1.2

@export var sol: DirectionalLight3D

var hora := "tarde"
var _ahora: Array = HORAS["tarde"].duplicate()


func poner(nueva: String, de_golpe := false) -> void:
	hora = nueva
	if de_golpe:
		_aplicar(1.0, HORAS[nueva], HORAS[nueva])
		return
	var desde := _ahora.duplicate()
	var paso := create_tween()
	paso.tween_method(_aplicar.bind(desde, HORAS[nueva]), 0.0, 1.0, TARDA)


func _aplicar(parte: float, desde: Array, hasta: Array) -> void:
	for i in _ahora.size():
		_ahora[i] = lerp(desde[i], hasta[i], parte)
	(environment.sky.sky_material as ShaderMaterial).set_shader_parameter("noche", _ahora[0])
	RenderingServer.global_shader_parameter_set(&"faroles", _ahora[1])
	sol.light_energy = _ahora[2]
	sol.light_color = _ahora[3]
	environment.ambient_light_color = _ahora[4]
	environment.ambient_light_energy = _ahora[5]
	environment.fog_light_color = _ahora[6]
