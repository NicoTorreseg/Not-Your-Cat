class_name Escenografia
extends RefCounted
## Lo que la historia le pide al lugar y no a los actores: "abre Toldo", "cielo noche",
## "camioneta arranca", "cae Balde Corte2".

const CAIDA := 3.5
## Debajo del piso.
const GUARDADO := Vector3(0, -2, 0)

var _zona: Zona


func _init(zona: Zona) -> void:
	_zona = zona


func cumplir(orden: PackedStringArray) -> void:
	match orden[0]:
		"abre":
			_movil(orden[1]).abrir()
		"cierra":
			_movil(orden[1]).cerrar()
		"cielo":
			var cielo := _zona.find_child("Ambiente", true, false) as Cielo
			if cielo != null:
				cielo.poner(orden[1], orden.size() > 2)
		"camioneta":
			_manejar(orden)
		"guarda":
			_guardar(StringName(orden[1]))
		"cae":
			_dejar_caer(orden)


func _movil(nombre: String) -> Movil:
	return _zona.get_node("Moviles/" + nombre) as Movil


func _manejar(orden: PackedStringArray) -> void:
	var conductor := _zona.transito.conductor()
	match orden[1]:
		"arranca":
			conductor.empezar_de_nuevo()
			conductor.descanso = 0.0
		"espera":
			conductor.esperar()
		"en":
			conductor.estacionar(_zona.lugar(orden[2]).origin)
		"rendida":
			conductor.aciertos = Conductor.ACIERTOS
		"se_va":
			conductor.irse(true)
		"vuelve":
			conductor.irse(false)
		"encierra":
			conductor.vehiculo.encerrar(orden[2] == "si")


## Ya lo tiene el jugador: no queda tirado por ahi.
func _guardar(nombre: StringName) -> void:
	for cosa in _zona.objetos_llamados(nombre):
		cosa.viajar_en(Transform3D(Basis(), GUARDADO))


## Algo que se cae de arriba: "cae Balde Corte2".
func _dejar_caer(orden: PackedStringArray) -> void:
	var donde := _zona.lugar(orden[2]).origin
	var cosa: RigidBody3D = _zona.objeto_cerca(StringName(orden[1].to_lower()), donde)
	if cosa == null:
		return
	cosa.global_position = donde + Vector3.UP * CAIDA
	cosa.linear_velocity = Vector3.DOWN
	cosa.angular_velocity = Vector3(2, 1, 3)
	cosa.sleeping = false
