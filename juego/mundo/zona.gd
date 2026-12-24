class_name Zona
extends Node3D
## Un lugar del juego y lo que hay en el. Cada zona es una escena en mundo/zonas/: lo que se
## agrega ahi adentro se conecta solo.

## Mas abajo que esto se considera caido al agua.
@export var altura_agua := -0.5
@export var inicio: Marker3D
@export var guarida: Marker3D
@export var sol: DirectionalLight3D
## Donde arranca la historia, en plena persecucion.
@export var escape: Marker3D

var bus := BusHechos.new()
var _objetos: Array[Objeto] = []


func _ready() -> void:
	for objeto: Objeto in find_children("*", "Objeto", true, false):
		_objetos.append(objeto)
		objeto.identificar(_objetos.size())
		objeto.sucedio.connect(bus.publicar)
	for fijo: FijoGolpeable in find_children("*", "FijoGolpeable", true, false):
		fijo.sucedio.connect(bus.publicar)


func paso(delta: float) -> void:
	for objeto in _objetos:
		objeto.paso(delta, altura_agua)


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


func objeto_numero(numero: int) -> Objeto:
	return _objetos[numero - 1] if numero >= 1 and numero <= _objetos.size() else null


func esta_en_el_agua(lugar: Vector3) -> bool:
	return lugar.y < altura_agua


func punto_inicial() -> Transform3D:
	return inicio.global_transform if inicio != null else Transform3D.IDENTITY


func lugar_guarida() -> Transform3D:
	return guarida.global_transform if guarida != null else punto_inicial()


## Convierte los nombres de una rutina en lugares. Un nombre que no esta se avisa.
func lugares(nombres: PackedStringArray) -> Array[Transform3D]:
	var lista: Array[Transform3D] = []
	for nombre in nombres:
		var marca := find_child(nombre) as Marker3D
		if marca == null:
			push_error("%s: falta el lugar '%s'" % [name, nombre])
			continue
		lista.append(marca.global_transform)
	return lista


func aplicar_calidad(datos: DatosCalidad) -> void:
	if sol == null:
		return
	sol.shadow_enabled = datos.sombras
	sol.directional_shadow_max_distance = datos.distancia_sombras
