class_name Zona
extends Node3D
## Un lugar del juego y lo que hay en el. Cada zona es una escena en mundo/zonas/: lo que se
## agrega ahi adentro se conecta solo.

@export var altura_agua := -0.5
## Cuanto se puede meter un gato en el agua antes de darse cuenta de que es agua.
@export var hondura := 0.0
## Si se cae al agua sale por donde entro, en vez de volver al inicio.
@export var vuelve_a_la_orilla := false
@export var inicio: Marker3D
@export var guarida: Marker3D
## Donde posa el gato en la portada; si falta, en el inicio.
@export var portada: Marker3D
@export var sol: DirectionalLight3D
## Borde de luz sobre el lomo del gato, para que no se pierda en los lugares oscuros.
## Los edificios vistos desde arriba, para el mapa: de a cuatro, x y z de dos esquinas.
@export var plano := PackedFloat32Array()
@export var contraluz := Color.BLACK
## Donde arranca la historia, en plena persecucion.
@export var escape: Marker3D

var bus := BusHechos.new()
var transito := Transito.new()
var _objetos: Array[Objeto] = []
var _hallazgos: Array[Hallazgo] = []


func _ready() -> void:
	for objeto: Objeto in find_children("*", "Objeto", true, false):
		_objetos.append(objeto)
		objeto.identificar(_objetos.size())
		objeto.sucedio.connect(bus.publicar)
	for fijo: FijoGolpeable in find_children("*", "FijoGolpeable", true, false):
		fijo.sucedio.connect(bus.publicar)
	for hallazgo: Hallazgo in find_children("*", "Hallazgo", true, false):
		_hallazgos.append(hallazgo)
		hallazgo.sucedio.connect(bus.publicar)
	transito.conocer(self)
	transito.sucedio.connect(bus.publicar)
	add_child(transito)
	RenderingServer.global_shader_parameter_set(&"contraluz", contraluz)


func paso(delta: float) -> void:
	for objeto in _objetos:
		objeto.paso(delta, altura_agua)


## Un gato esta en ese lugar: por si hay una prenda escondida.
func buscar(quien: int, lugar: Vector3) -> void:
	for hallazgo in _hallazgos:
		hallazgo.revisar(quien, lugar)


func lugar_de_hallazgo(prenda: StringName) -> Vector3:
	for hallazgo in _hallazgos:
		if hallazgo.prenda == prenda:
			return hallazgo.global_position
	return Vector3.INF


## Las prendas que ya encontro no estan mas en su escondite.
func guardar_hallazgos(prendas: Array[String]) -> void:
	for hallazgo in _hallazgos:
		if String(hallazgo.prenda) in prendas:
			hallazgo.guardar()


func objetos_movidos() -> Array[FotoObjeto]:
	var fotos: Array[FotoObjeto] = []
	for objeto in _objetos:
		var foto := objeto.foto_si_cambio()
		if foto != null:
			fotos.append(foto)
	return fotos


## Para quien recien entra a la partida: como esta todo ahora.
func todos_los_objetos() -> Array[FotoObjeto]:
	var fotos: Array[FotoObjeto] = []
	for objeto in _objetos:
		fotos.append(objeto.foto())
	return fotos


func acercar_reflejos() -> void:
	for candidato in _objetos:
		candidato.acercarse_al_reflejo()


func reflejar(fotos: Array[FotoObjeto]) -> void:
	for foto in fotos:
		if foto.numero >= 1 and foto.numero <= _objetos.size():
			_objetos[foto.numero - 1].reflejar(foto)


## El primer objeto con ese nombre, o null.
func objeto(nombre: StringName) -> Objeto:
	for candidato in _objetos:
		if candidato.nombre == nombre:
			return candidato
	return null


func objetos_llamados(nombre: StringName) -> Array[Objeto]:
	return _objetos.filter(func(candidato: Objeto) -> bool: return candidato.nombre == nombre)


## Si hay varios iguales, el que esta mas cerca de ese punto.
func objeto_cerca(nombre: StringName, punto: Vector3) -> Objeto:
	var mejor: Objeto = null
	for candidato in _objetos:
		if candidato.nombre != nombre:
			continue
		var lejos := candidato.global_position.distance_to(punto)
		if mejor == null or lejos < mejor.global_position.distance_to(punto):
			mejor = candidato
	return mejor


func objeto_numero(numero: int) -> Objeto:
	return _objetos[numero - 1] if numero >= 1 and numero <= _objetos.size() else null


## Como se ve y como se muerde ese objeto. Mientras exista la copia, el de verdad no se ve.
func para_la_boca(numero: int) -> Array:
	var cual := objeto_numero(numero)
	return [cual.copia(), cual.agarre] if cual != null else []


func esta_en_el_agua(lugar: Vector3) -> bool:
	return lugar.y < altura_agua - hondura


func punto_inicial() -> Transform3D:
	return inicio.global_transform if inicio != null else Transform3D.IDENTITY


func lugar_guarida() -> Transform3D:
	return guarida.global_transform if guarida != null else punto_inicial()


func lugar(nombre: String) -> Transform3D:
	var uno := lugares([nombre])
	return punto_inicial() if uno.is_empty() else uno[0]


func lugar_portada() -> Vector3:
	return portada.global_position if portada != null else punto_inicial().origin


## Convierte los nombres de una rutina en lugares: las marcas que cuelgan de Lugares. Un
## nombre que no esta se avisa.
func lugares(nombres: PackedStringArray) -> Array[Transform3D]:
	var lista: Array[Transform3D] = []
	for nombre in nombres:
		var marca := get_node_or_null("Lugares/" + nombre) as Marker3D
		if marca == null:
			push_error("%s: falta el lugar '%s'" % [name, nombre])
			continue
		lista.append(marca.global_transform)
	return lista


func aplicar_calidad(datos: DatosCalidad) -> void:
	for pradera: Pradera in find_children("*", "Pradera", true, false):
		pradera.mostrar(datos.pasto)
	if sol == null:
		return
	sol.shadow_enabled = datos.sombras
	sol.directional_shadow_max_distance = datos.distancia_sombras
