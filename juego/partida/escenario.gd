class_name Escenario
extends Node3D
## Pone en pantalla un Cuadro: una vista por actor y los sonidos de cada hecho. No sabe si el
## cuadro lo calculo este celular o llego de otro.

var _vida: DatosVida
var _vistas: Dictionary[int, Node3D] = {}
var _sonidos := SonidosPueblo.new()


func _init(vida: DatosVida) -> void:
	_vida = vida
	add_child(_sonidos)


func mostrar(cuadro: Cuadro, delta: float) -> void:
	for foto in cuadro.actores:
		_vista_para(foto).mostrar(foto, delta)
		if foto.clase == Tipos.Clase.GATO:
			_sonidos.oir_gato(foto)
	for hecho in cuadro.hechos:
		_sonidos.oir_hecho(hecho, _tono_de(hecho.quien))
	_quitar_ausentes(cuadro)


## La vista de un actor, o null si todavia no aparecio.
func vista(numero: int) -> Node3D:
	return _vistas.get(numero)


func vestir(numero: int, pelaje: String, accesorio: String) -> void:
	var gato := vista(numero) as VistaGato
	if gato != null and Catalogo.pelajes.has(pelaje):
		gato.vestir(Catalogo.pelajes[pelaje])
		gato.poner(Catalogo.accesorios.get(accesorio))


func _vista_para(foto: FotoActor) -> Node3D:
	if _vistas.has(foto.actor):
		return _vistas[foto.actor]
	var nueva: Node3D
	if foto.clase == Tipos.Clase.VECINO:
		nueva = VistaVecino.new(_datos_vecino(foto.actor).modelo)
	else:
		nueva = VistaGato.new(Catalogo.acciones)
	_vistas[foto.actor] = nueva
	add_child(nueva)
	if foto.clase == Tipos.Clase.GATO:
		vestir(foto.actor, _vida.pelaje, "")
	return nueva


func _quitar_ausentes(cuadro: Cuadro) -> void:
	for numero: int in _vistas.keys():
		if cuadro.actor(numero) == null:
			_vistas[numero].queue_free()
			_vistas.erase(numero)


func _tono_de(numero: int) -> float:
	return _datos_vecino(numero).tono_voz if numero >= Simulacion.PRIMER_VECINO else 1.0


func _datos_vecino(numero: int) -> DatosVecino:
	return Catalogo.vecinos[_vida.vecinos[numero - Simulacion.PRIMER_VECINO]]
