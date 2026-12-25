class_name Vecindario
extends Node3D
## Las personas y los perros de una zona. Los crea, los mueve y les cuenta lo que pasa.

signal sucedio(hecho: Hecho)

var presentes := Presentes.new()
var _vecinos: Array[Vecino] = []


func agregar_vecino(datos: DatosVecino, rutina: Array[Transform3D]) -> void:
	var nuevo := Vecino.new(datos, presentes)
	nuevo.numero = Cuadro.PRIMER_VECINO + _vecinos.size()
	nuevo.rutina = rutina
	nuevo.sucedio.connect(sucedio.emit)
	add_child(nuevo)
	_vecinos.append(nuevo)
	presentes.entra(nuevo, CuerpoVecino.RADIO)
	if not rutina.is_empty():
		nuevo.global_position = rutina[0].origin


func vecino(clave: String) -> Vecino:
	for candidato in _vecinos:
		if candidato.datos.modelo == clave:
			return candidato
	return null


func paso(delta: float) -> Array[FotoActor]:
	var fotos: Array[FotoActor] = []
	for candidato in _vecinos:
		candidato.paso(delta)
		fotos.append(candidato.foto())
	return fotos


func enterarse(hecho: Hecho) -> void:
	for candidato in _vecinos:
		candidato.enterarse(hecho)


func olvidar(gato: Gato) -> void:
	presentes.sale_gato(gato)
	for candidato in _vecinos:
		candidato.olvidar(gato)


## Los pone como estaban en una grabacion.
func restaurar(mundo: Cuadro, gato: Gato) -> void:
	for candidato in _vecinos:
		var foto := mundo.actor(candidato.numero)
		if foto != null:
			candidato.restaurar(foto, gato)
