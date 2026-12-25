class_name Director
extends RefCounted
## Cumple lo que pide la historia: "capitan en Encuentro", "banda corre 0.9", "hana va TechoKenji".
## Es el unico que sabe traducir esas palabras a perros y gatos.

const TODOS := "banda"
const HANA := "hana"
const AL_LADO := 0.9
const CAIDA := 3.5
const ANGULOS := 8
## Por encima de los toldos y los carteles; el balcon del refugio ya cuenta.
const ALTO_DE_TECHO := 5.5

## Los gatos de la historia. No entran en Presentes: los perros no los persiguen.
var hana: Gato
## Si lo atrapan, vuelve al ultimo techo que piso: asi no hay que cruzar todo el barrio otra vez.
var _recuerda_techos := false
var _vecindario: Vecindario
var _gato: Gato
## Convierte el nombre de una marca o de un objeto en algo de la zona.
var _lugar: Callable
var _cosa: Callable


func _init(vecindario: Vecindario, gato: Gato, lugar: Callable, cosa: Callable) -> void:
	_vecindario = vecindario
	_gato = gato
	_lugar = lugar
	_cosa = cosa


func paso(delta: float) -> Array[FotoActor]:
	if _recuerda_techos and _esta_en_un_techo():
		_gato.guarida = _gato.global_transform
	if hana == null or not hana.visible:
		return []
	hana.paso(delta)
	return [hana.foto()]


## Que actor es ese nombre, para saber a quien mostrar cuando habla. 0 si no esta.
func numero_de(nombre: String) -> int:
	if nombre == HANA:
		return hana.numero
	var perro := _vecindario.perro(nombre)
	if perro != null:
		return perro.numero
	var vecino := _vecindario.vecino(nombre)
	return vecino.numero if vecino != null else _gato.numero


func cumplir(orden: PackedStringArray) -> void:
	match orden[0]:
		"gato":
			_ordenar_gato(orden)
		HANA:
			_ordenar_hana(orden)
		"cae":
			_dejar_caer(orden)
		_:
			for perro in _perros(orden[0]):
				_ordenar_perro(perro, orden)


func _perros(nombre: String) -> Array[Perro]:
	if nombre == TODOS:
		return _vecindario.banda.todos()
	var uno := _vecindario.perro(nombre)
	return [uno] if uno != null else []


func _ordenar_perro(perro: Perro, orden: PackedStringArray) -> void:
	match orden[1]:
		"en":
			perro.ponerse(_lugar.call(orden[2]))
		"mira":
			perro.plantarse(_gato)
		"corre":
			_vecindario.banda.interesarse(_gato)
			_vecindario.banda.brio = float(orden[2]) if orden.size() > 2 else 1.0
			perro.perseguir(_gato)
		"espera":
			perro.presa = _gato
			perro.hacer(Tipos.Conducta.ESPERA)
		"suelta":
			_vecindario.banda.brio = 1.0
			perro.hacer(Tipos.Conducta.PATRULLA)


func _esta_en_un_techo() -> bool:
	var pisa := _gato.movimiento_actual() == Tipos.Movimiento.SUELO and _gato.is_on_floor()
	return pisa and _gato.global_position.y > ALTO_DE_TECHO


func _ordenar_gato(orden: PackedStringArray) -> void:
	_recuerda_techos = orden[1] == "recuerda"
	if _recuerda_techos:
		return
	var destino: Transform3D = _lugar.call(orden[2])
	if orden[1] == "vuelve_a":
		_gato.guarida = destino
	else:
		_poner(_gato, destino)


func _ordenar_hana(orden: PackedStringArray) -> void:
	hana.visible = orden[1] != "se_va"
	match orden[1]:
		"en":
			_poner(hana, _lugar.call(orden[2]))
		"al_lado":
			_poner(hana, _al_lado())
		"va":
			var camino: Array[Vector3] = []
			for nombre in orden.slice(2):
				camino.append((_lugar.call(nombre) as Transform3D).origin)
			(hana.fuente as GuiaGato).conducir(hana, camino)


func _poner(gato: Gato, lugar: Transform3D) -> void:
	var foto := FotoActor.new()
	foto.posicion = lugar.origin
	foto.rumbo = lugar.basis.get_euler().y
	gato.restaurar(foto)
	if gato == hana:
		(hana.fuente as GuiaGato).conducir(hana, [])


## Un lugar libre pegado al gato, a su misma altura y mirandolo.
func _al_lado() -> Transform3D:
	var centro := _gato.global_position
	var espacio := _gato.get_world_3d().direct_space_state
	for i in ANGULOS:
		var hacia := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / ANGULOS)
		var pecho := centro + Vector3.UP * 0.3
		var punto := pecho + hacia * AL_LADO
		var tapa := PhysicsRayQueryParameters3D.create(pecho, punto, Tipos.Capa.MUNDO)
		var piso := PhysicsRayQueryParameters3D.create(
			punto, punto + Vector3.DOWN * 0.5, Tipos.Capa.MUNDO
		)
		if espacio.intersect_ray(tapa).is_empty() and not espacio.intersect_ray(piso).is_empty():
			return Transform3D(
				Basis(Vector3.UP, atan2(-hacia.x, -hacia.z)), centro + hacia * AL_LADO
			)
	return _gato.global_transform


## Algo que se cae de arriba: "cae Balde Corte2".
func _dejar_caer(orden: PackedStringArray) -> void:
	var cosa: RigidBody3D = _cosa.call(StringName(orden[1].to_lower()))
	if cosa == null:
		return
	var donde: Transform3D = _lugar.call(orden[2])
	cosa.global_position = donde.origin + Vector3.UP * CAIDA
	cosa.linear_velocity = Vector3.DOWN
	cosa.angular_velocity = Vector3(2, 1, 3)
	cosa.sleeping = false
