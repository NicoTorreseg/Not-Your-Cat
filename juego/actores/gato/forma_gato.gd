class_name FormaGato
extends RefCounted
## Lo que ocupa un gato: cuerpo y cabeza. Agazapado es mas bajo y pasa por debajo de mas cosas.

const RADIO := 0.1
const ALTO := 0.27
const CABEZA := Vector3(0.0, 0.2, 0.12)
const RADIO_CABEZA := 0.07
const ALTO_AGAZAPADO := 0.2
const CABEZA_AGAZAPADA := Vector3(0.0, 0.11, 0.12)

var _cuerpo := CapsuleShape3D.new()
var _nodo_cuerpo := CollisionShape3D.new()
var _nodo_cabeza := CollisionShape3D.new()


func _init(gato: CharacterBody3D) -> void:
	_cuerpo.radius = RADIO
	_nodo_cuerpo.shape = _cuerpo
	# La cabeza sobresale del cuerpo: sin esto atravesaria las paredes.
	var cabeza := SphereShape3D.new()
	cabeza.radius = RADIO_CABEZA
	_nodo_cabeza.shape = cabeza
	gato.add_child(_nodo_cuerpo)
	gato.add_child(_nodo_cabeza)
	agazapar(false)


func agazapar(si: bool) -> void:
	_cuerpo.height = ALTO_AGAZAPADO if si else ALTO
	_nodo_cuerpo.position = Vector3.UP * _cuerpo.height * 0.5
	_nodo_cabeza.position = CABEZA_AGAZAPADA if si else CABEZA
