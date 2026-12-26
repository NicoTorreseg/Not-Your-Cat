class_name Director
extends RefCounted
## Cumple lo que pide la historia a los actores: "capitan en Encuentro", "banda corre 0.9",
## "hana va TechoKenji", "aiko mira". Es el unico que sabe traducir esas palabras a perros, gatos y
## vecinos. Lo que no entiende es para otro.

const TODOS := "banda"
const GATO := "gato"
const LUNA := "luna"
## Por encima de los toldos y los carteles; el balcon del refugio ya cuenta.
const ALTO_DE_TECHO := 5.5
const MAREO := 3.4
## Paseando por el barrio corren apenas menos que un gato: se escapa el que no se deja encerrar.
const BRIO_DE_RONDA := 0.88
const POSES: Dictionary[String, Tipos.Pose] = {
	"mira": Tipos.Pose.NADA,
	"duerme": Tipos.Pose.DORMIDO,
	"echado": Tipos.Pose.ECHADO,
	"sentado": Tipos.Pose.SENTADO,
	"feliz": Tipos.Pose.FELIZ,
	"rendido": Tipos.Pose.RENDIDO,
}

## Los gatos de la historia, por nombre. Se suman al empezar.
var elenco: Dictionary[String, PapelGato] = {}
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


func sumar(nombre: String, nuevo: Gato) -> void:
	elenco[nombre] = PapelGato.new(nuevo, _gato, _lugar)


func paso(delta: float) -> Array[FotoActor]:
	if _recuerda_techos and _esta_en_un_techo():
		_gato.guarida = _gato.global_transform
	var fotos: Array[FotoActor] = []
	for nombre in elenco:
		if elenco[nombre].gata.visible:
			elenco[nombre].paso(delta)
			fotos.append(elenco[nombre].gata.foto())
	return fotos


## Que actor es ese nombre, para saber a quien mostrar cuando habla.
func numero_de(nombre: String) -> int:
	if nombre in elenco:
		return elenco[nombre].gata.numero
	var perro := _vecindario.perro(nombre)
	if perro != null:
		return perro.numero
	if nombre == "conductor":
		return Cuadro.PRIMER_VEHICULO
	var vecino := _vecindario.vecino(nombre)
	return vecino.numero if vecino != null else _gato.numero


## Que se miren los dos que van a hablar.
func acomodar(nombre: String) -> void:
	if nombre in elenco:
		elenco[nombre].quedarse()
		Acomodador.de_frente(_gato, elenco[nombre].gata)
	elif _vecindario.perro(nombre) != null:
		Acomodador.de_frente(_gato, _vecindario.perro(nombre))
	elif _vecindario.vecino(nombre) != null:
		Acomodador.de_frente(_gato, _vecindario.vecino(nombre))
		_vecindario.vecino(nombre).mirar_a(_gato, true)


func cumplir(orden: PackedStringArray) -> void:
	if orden[0] in [GATO, LUNA] or orden[0] in elenco:
		_ordenar_gato(orden)
	elif _vecindario.vecino(orden[0]) != null:
		_ordenar_vecino(_vecindario.vecino(orden[0]), orden)
	else:
		for perro in _perros(orden[0]):
			_ordenar_perro(perro, orden)


func _perros(nombre: String) -> Array[Perro]:
	if nombre == TODOS:
		return _vecindario.banda.todos()
	var uno := _vecindario.perro(nombre)
	return [uno] if uno != null else []


func _ordenar_perro(perro: Perro, orden: PackedStringArray) -> void:
	if orden[1] != "tregua":
		perro.mostrarse(orden[1] != "se_va")
	if orden[1] in POSES:
		perro.plantarse(_gato, POSES[orden[1]])
		return
	match orden[1]:
		"en":
			perro.ponerse(_lugar.call(orden[2]))
		"va":
			perro.ir_a((_lugar.call(orden[2]) as Transform3D).origin, POSES[orden[3]])
		"corre":
			_vecindario.banda.interesarse(_gato)
			_vecindario.banda.brio = float(orden[2]) if orden.size() > 2 else 1.0
			perro.perseguir(_gato)
		"suelta":
			_vecindario.banda.brio = BRIO_DE_RONDA
			perro.hacer(Tipos.Conducta.PATRULLA)
		"oye":
			perro.investigar(Vector3(float(orden[2]), float(orden[3]), float(orden[4])))
		"choca":
			perro.marearse(MAREO)
			perro.ladrar()
		"tregua":
			perro.tregua = true
			perro.olvidar(_gato)


func _ordenar_vecino(vecino: Vecino, orden: PackedStringArray) -> void:
	vecino.mostrarse(orden[1] != "se_va")
	match orden[1]:
		"en":
			vecino.ponerse(_lugar.call(orden[2]))
		"mira":
			vecino.mirar_a(_gato, true)
		"aparta":
			vecino.mirar_a(_gato, false)
		"ablanda":
			vecino.ablandarse(_gato)


func _esta_en_un_techo() -> bool:
	var pisa := _gato.movimiento_actual() == Tipos.Movimiento.SUELO and _gato.is_on_floor()
	return pisa and _gato.global_position.y > ALTO_DE_TECHO


## Sirve para el que se juega y para los del elenco.
func _ordenar_gato(orden: PackedStringArray) -> void:
	var propio := not orden[0] in elenco
	var quien := _gato if propio else elenco[orden[0]].gata
	if orden[1] in ["hace", "toma"]:
		_actuar(quien, orden)
		return
	if orden[1] == "deja":
		quien.manos.soltar(quien.global_basis * PapelGato.AL_COSTADO)
		return
	if not propio:
		elenco[orden[0]].ordenar(orden)
		return
	_recuerda_techos = orden[1] == "recuerda"
	if orden[1] == "vuelve_a":
		_gato.guarida = _lugar.call(orden[2])
	elif orden[1] == "en":
		var destino: Transform3D = _lugar.call(orden[2])
		Acomodador.poner(_gato, destino.origin, destino.origin + destino.basis.z)


## Un gesto, o recibir algo en la boca: "hana hace beso", "hana toma pescado".
func _actuar(quien: Gato, orden: PackedStringArray) -> void:
	if orden[1] == "hace":
		quien.gesticular(Tipos.ACCIONES[orden[2]])
		return
	var cual := StringName(orden[2])
	if quien.manos.nombre_carga() == cual:
		return
	var todos: Array[Gato] = [_gato]
	for nombre in elenco:
		todos.append(elenco[nombre].gata)
	for otro in todos:
		if otro.manos.nombre_carga() == cual:
			otro.manos.soltar()
	var cosa: Node3D = _cosa.call(cual, quien.global_position)
	if cosa != null:
		quien.manos.recibir(Agarrable.de(cosa), quien.numero)
