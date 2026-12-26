class_name Director
extends RefCounted
## Cumple lo que pide la historia: "capitan en Encuentro", "banda corre 0.9", "hana va TechoKenji",
## "hana hace beso".
## Es el unico que sabe traducir esas palabras a perros y gatos.

const TODOS := "banda"
const HANA := "hana"
const CAIDA := 3.5
## Por encima de los toldos y los carteles; el balcon del refugio ya cuenta.
const ALTO_DE_TECHO := 5.5

## Se crea al empezar la historia.
var hana: PapelHana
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
	if hana == null or not hana.gata.visible:
		return []
	hana.paso(delta)
	return [hana.gata.foto()]


## Que actor es ese nombre, para saber a quien mostrar cuando habla. 0 si no esta.
func numero_de(nombre: String) -> int:
	if nombre == HANA:
		return hana.gata.numero
	var perro := _vecindario.perro(nombre)
	if perro != null:
		return perro.numero
	var vecino := _vecindario.vecino(nombre)
	return vecino.numero if vecino != null else _gato.numero


## Que se miren los dos que van a hablar.
func acomodar(nombre: String) -> void:
	if nombre == HANA:
		hana.quedarse()
		Acomodador.de_frente(_gato, hana.gata)
	elif _vecindario.perro(nombre) != null:
		Acomodador.de_frente(_gato, _vecindario.perro(nombre))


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
	if orden[1] in ["hace", "toma"]:
		_actuar(_gato, orden)
		return
	_recuerda_techos = orden[1] == "recuerda"
	if _recuerda_techos:
		return
	var destino: Transform3D = _lugar.call(orden[2])
	if orden[1] == "vuelve_a":
		_gato.guarida = destino
	else:
		_poner(_gato, destino)


func _ordenar_hana(orden: PackedStringArray) -> void:
	if orden[1] in ["hace", "toma"]:
		_actuar(hana.gata, orden)
	else:
		hana.ordenar(orden)


func _poner(gato: Gato, lugar: Transform3D) -> void:
	var foto := FotoActor.new()
	foto.posicion = lugar.origin
	foto.rumbo = lugar.basis.get_euler().y
	gato.restaurar(foto)


## Un gesto, o recibir algo en la boca: "hana hace beso", "hana toma pescado".
func _actuar(quien: Gato, orden: PackedStringArray) -> void:
	if orden[1] == "hace":
		quien.gesticular(Tipos.ACCIONES[orden[2]])
		return
	var cosa: Node3D = _cosa.call(StringName(orden[2]), quien.global_position)
	if cosa == null or quien.manos.nombre_carga() == StringName(orden[2]):
		return
	for otro: Gato in [_gato, hana.gata]:
		if otro != quien and otro.manos.nombre_carga() == StringName(orden[2]):
			otro.manos.soltar()
	quien.manos.recibir(Agarrable.de(cosa), quien.numero)


## Algo que se cae de arriba: "cae Balde Corte2".
func _dejar_caer(orden: PackedStringArray) -> void:
	var cosa: RigidBody3D = _cosa.call(StringName(orden[1].to_lower()), _gato.global_position)
	if cosa == null:
		return
	var donde: Transform3D = _lugar.call(orden[2])
	cosa.global_position = donde.origin + Vector3.UP * CAIDA
	cosa.linear_velocity = Vector3.DOWN
	cosa.angular_velocity = Vector3(2, 1, 3)
	cosa.sleeping = false
