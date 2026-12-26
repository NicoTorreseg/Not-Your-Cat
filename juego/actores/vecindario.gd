class_name Vecindario
extends Node3D
## Las personas y los perros de una zona. Los crea, los mueve y les cuenta lo que pasa.

signal sucedio(hecho: Hecho)

var presentes := Presentes.new()
var banda := Banda.new(presentes)
var _vecinos: Array[Vecino] = []
var _perros: Array[Perro] = []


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
	nuevo.mostrarse(not datos.ausente)


func agregar_perro(datos: DatosPerro, ronda: Array[Transform3D]) -> void:
	var nuevo := Perro.new(datos, banda)
	nuevo.numero = Cuadro.PRIMER_PERRO + _perros.size()
	nuevo.ronda = ronda
	nuevo.sucedio.connect(sucedio.emit)
	add_child(nuevo)
	_perros.append(nuevo)
	presentes.entra(nuevo, nuevo.radio())
	banda.suma(nuevo)
	if not ronda.is_empty():
		nuevo.global_position = ronda[0].origin


func vecino(clave: String) -> Vecino:
	for candidato in _vecinos:
		if candidato.datos.clave == clave:
			return candidato
	return null


func perro(clave: String) -> Perro:
	for candidato in _perros:
		if candidato.datos.modelo == clave:
			return candidato
	return null


func paso(delta: float) -> Array[FotoActor]:
	var fotos: Array[FotoActor] = []
	for candidato in _vecinos:
		if candidato.visible:
			candidato.paso(delta)
			fotos.append(candidato.foto())
	banda.paso(delta)
	for cada in _perros:
		if cada.visible:
			cada.paso(delta)
			fotos.append(cada.foto())
	return fotos


func enterarse(hecho: Hecho) -> void:
	for candidato in _vecinos:
		if not candidato.visible:
			continue
		candidato.enterarse(hecho)


func olvidar(gato: Gato) -> void:
	presentes.sale_gato(gato)
	for candidato in _vecinos:
		candidato.olvidar(gato)
	banda.olvidar(gato)


## Los pone como estaban en una grabacion.
func restaurar(mundo: Cuadro, gato: Gato) -> void:
	for candidato in _vecinos:
		var foto := mundo.actor(candidato.numero)
		if foto != null:
			candidato.restaurar(foto, gato)
	for cada in _perros:
		var foto := mundo.actor(cada.numero)
		if foto != null:
			cada.restaurar(foto)
