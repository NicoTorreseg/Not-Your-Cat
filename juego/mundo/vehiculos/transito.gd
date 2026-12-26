class_name Transito
extends Node
## Lo que anda sobre ruedas en una zona: lo mueve en orden y dice donde volver a intentar subirse.

signal sucedio(hecho: Hecho)

## Segundos de ventaja que se le dan a quien se cayo.
const VENTAJA := 3.0

var _vehiculos: Array[Vehiculo] = []
var _conductores: Array[Conductor] = []
var _techos: Array[TechoCargado] = []
var _apoyos: Array[Node3D] = []


func conocer(zona: Node3D) -> void:
	for vehiculo: Vehiculo in zona.find_children("*", "Vehiculo", true, false):
		vehiculo.numero = Cuadro.PRIMER_VEHICULO + _vehiculos.size()
		_vehiculos.append(vehiculo)
	for conductor: Conductor in zona.find_children("*", "Conductor", true, false):
		conductor.sucedio.connect(sucedio.emit)
		_conductores.append(conductor)
	for techo: TechoCargado in zona.find_children("*", "TechoCargado", true, false):
		techo.preparar()
		_techos.append(techo)
	for apoyo: Marker3D in zona.find_children("Apoyo*", "Marker3D", true, false):
		_apoyos.append(apoyo)


func paso(delta: float) -> void:
	for conductor in _conductores:
		conductor.paso(delta)
	for vehiculo in _vehiculos:
		if not vehiculo.ausente:
			vehiculo.paso(delta)
	for techo in _techos:
		techo.paso(delta)


func fotos() -> Array[FotoActor]:
	var lista: Array[FotoActor] = []
	for vehiculo in _vehiculos:
		if not vehiculo.ausente:
			lista.append(vehiculo.foto())
	return lista


func reflejar(foto: FotoActor) -> void:
	for vehiculo in _vehiculos:
		if vehiculo.numero == foto.actor:
			vehiculo.reflejar(foto)


func vehiculo(cual := 0) -> Vehiculo:
	return _vehiculos[cual] if cual < _vehiculos.size() else null


func conductor(cual := 0) -> Conductor:
	return _conductores[cual] if cual < _conductores.size() else null


## Lo que viaja en los techos y nadie se llevo todavia.
func cosas_arriba() -> Array[Objeto]:
	var lista: Array[Objeto] = []
	for techo in _techos:
		lista.append_array(techo.quedan())
	return lista


## Mientras haya que frenarla, al que se cae se lo pone en el proximo lugar desde donde subirse.
func hay_que_volver_a_subir() -> bool:
	return _conductores.any(func(quien: Conductor) -> bool: return quien.en_apuros())


## El primer apoyo por el que la camioneta va a pasar dejando tiempo para prepararse.
func proximo_apoyo() -> Transform3D:
	var movil := _vehiculos[0]
	var ventaja := maxf(movil.quiere, movil.rapidez) * VENTAJA
	var mejor := _apoyos[0]
	var menos := INF
	for apoyo in _apoyos:
		var aca := movil.trayecto.metros_de(apoyo.global_position)
		var falta := movil.trayecto.falta(movil.metros + ventaja, aca)
		if falta < menos:
			menos = falta
			mejor = apoyo
	return mejor.global_transform
