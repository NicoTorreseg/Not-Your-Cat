class_name Escenario
extends Node3D
## Pone en pantalla un Cuadro: una vista por actor y los sonidos de cada hecho. No sabe si el
## cuadro lo calculo este celular o llego de otro.

const MARCA := preload("res://vista/pueblo/iconos/dormir.png")
const META := preload("res://vista/pueblo/iconos/meta.png")
const ALTURA_MARCA := 1.3
const TAMANO_MARCA := 0.0007
const CABEZA := Vector3(0, 0.42, 0)

## Busca como se ve y como se muerde la cosa con ese numero. La da la zona.
var buscar_cosa := Callable()
var _reparto: Reparto
var _acciones: Array[DatosAccion]
var _vistas: Dictionary[int, Node3D] = {}
## Pelaje y accesorio de cada gato.
var _ropa: Dictionary[int, Array] = {}
var _sonidos := SonidosPueblo.new()
var _marca := Sprite3D.new()


func _init(reparto: Reparto, acciones: Array[DatosAccion], ambiente: String) -> void:
	_reparto = reparto
	_acciones = acciones
	add_child(_sonidos)
	_sonidos.ambientar(ambiente)
	_marca.texture = MARCA
	_marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_marca.no_depth_test = true
	_marca.fixed_size = true
	_marca.pixel_size = TAMANO_MARCA
	_marca.hide()
	add_child(_marca)


## Se ve desde cualquier lado y marca donde ir: una luna si hay un sueno, una huella si es la
## historia.
func senalar(lugar: Vector3, si: bool, es_meta := false) -> void:
	_marca.texture = META if es_meta else MARCA
	_marca.position = lugar + Vector3.UP * ALTURA_MARCA
	_marca.visible = si


func mostrar(cuadro: Cuadro, delta: float) -> void:
	for foto in cuadro.actores:
		_vista_para(foto).mostrar(foto, delta)
		if foto.clase == Tipos.Clase.GATO:
			(vista(foto.actor) as VistaGato).llevar(foto.carga, buscar_cosa)
			_sonidos.oir_gato(foto)
		elif foto.clase == Tipos.Clase.PERRO:
			_sonidos.oir_perro(foto)
	for hecho in cuadro.hechos:
		_sonidos.oir_hecho(hecho, _reparto.tono(hecho.quien))
		if hecho.tipo == Hecho.Tipo.BESO:
			Corazones.soltar(self, hecho.donde + CABEZA)
		if hecho.tipo == Hecho.Tipo.LADRO and vista(hecho.quien) is VistaPerro:
			(vista(hecho.quien) as VistaPerro).ladrar()
	_quitar_ausentes(cuadro)


## La vista de un actor, o null si todavia no aparecio.
func vista(numero: int) -> Node3D:
	return _vistas.get(numero)


## La ropa se recuerda aunque el gato todavia no haya aparecido.
func vestir(numero: int, pelaje: Pelaje, accesorio: DatosAccesorio) -> void:
	_ropa[numero] = [pelaje, accesorio]
	var gato := vista(numero) as VistaGato
	if gato != null:
		gato.vestir(pelaje)
		gato.poner(accesorio)


func _vista_para(foto: FotoActor) -> Node3D:
	if _vistas.has(foto.actor):
		return _vistas[foto.actor]
	var nueva := _nueva_vista(foto)
	_vistas[foto.actor] = nueva
	add_child(nueva)
	if _ropa.has(foto.actor):
		vestir(foto.actor, _ropa[foto.actor][0], _ropa[foto.actor][1])
	return nueva


func _quitar_ausentes(cuadro: Cuadro) -> void:
	for numero: int in _vistas.keys():
		if cuadro.actor(numero) == null:
			_vistas[numero].queue_free()
			_vistas.erase(numero)


func _nueva_vista(foto: FotoActor) -> Node3D:
	match foto.clase:
		Tipos.Clase.VECINO:
			return VistaVecino.new(_reparto.vecino(foto.actor).modelo)
		Tipos.Clase.PERRO:
			return VistaPerro.new(_reparto.perro(foto.actor))
		Tipos.Clase.VEHICULO:
			return VistaVehiculo.new("camioneta")
	return VistaGato.new(_acciones)
