class_name AlbumFoto
extends Node
## La foto rota: la saca una vez, con el pelaje que eligio el jugador, y la muestra cuando la
## historia lo pide con "foto 2" o la guarda con "foto no".

const GUARDAR := "no"

var _progreso: Progreso
var _foto := FotoRota.new()
var _imagen: Texture2D


func _init(progreso: Progreso, encima: Control) -> void:
	_progreso = progreso
	encima.add_child(_foto)
	encima.move_child(_foto, 0)


func cumplir(orden: PackedStringArray) -> void:
	if orden[0] != "foto":
		return
	if orden[1] == GUARDAR:
		_foto.guardar()
		return
	if _imagen == null:
		_imagen = await _revelar()
	_foto.mostrar(_imagen, int(orden[1]))


func _revelar() -> Texture2D:
	var pelaje: Pelaje = Catalogo.pelajes.get(_progreso.pelaje, Catalogo.pelajes["luna"])
	var retrato := Retrato.new(pelaje, Catalogo.acciones, Catalogo.perros["capitan"])
	add_child(retrato)
	var imagen := await retrato.revelar()
	retrato.queue_free()
	return imagen
