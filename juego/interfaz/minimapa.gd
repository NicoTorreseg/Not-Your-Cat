class_name Minimapa
extends Control
## El barrio visto desde arriba, con el gato siempre en el medio: los techos, los perros que
## estan cerca y adonde hay que ir.

const LADO := 190.0
## Puntos de pantalla por metro.
const ESCALA := 4.4
const FONDO := Color(0.16, 0.13, 0.22, 0.66)
const TECHO := Color(0.86, 0.78, 0.68, 0.55)
const PERRO := Color("ff7a5c")
const META := Color("ffd98a")
const GATO := Color("ffffff")
## Los perros se ven en el mapa solo hasta esta distancia.
const OLFATO := 24.0

var _plano := PackedFloat32Array()
var _centro := Vector3.ZERO
var _rumbo := 0.0
var _perros: Array[Vector3] = []
var _metas: Array[Vector3] = []


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(LADO, LADO)
	clip_contents = true


func conocer(plano: PackedFloat32Array) -> void:
	_plano = plano


func mostrar(propia: FotoActor, cuadro: Cuadro, metas: Array[Vector3]) -> void:
	_centro = propia.posicion
	_rumbo = propia.rumbo
	_metas = metas
	_perros.clear()
	for foto in cuadro.actores:
		if foto.clase == Tipos.Clase.PERRO and foto.posicion.distance_to(_centro) < OLFATO:
			_perros.append(foto.posicion)
	queue_redraw()


func _draw() -> void:
	draw_style_box(Estilo.caja(FONDO, 0), Rect2(Vector2.ZERO, size))
	for i in range(0, _plano.size(), 4):
		var a := _punto(Vector3(_plano[i], 0, _plano[i + 1]))
		var b := _punto(Vector3(_plano[i + 2], 0, _plano[i + 3]))
		draw_rect(Rect2(a, b - a).grow(-1.5), TECHO)
	for perro in _perros:
		draw_circle(_punto(perro), 6.0, PERRO)
	for meta in _metas:
		var lugar := _punto(meta).clamp(Vector2(12, 12), size - Vector2(12, 12))
		draw_circle(lugar, 8.0, Estilo.TINTA)
		draw_circle(lugar, 6.0, META)
	_dibujar_gato()


func _dibujar_gato() -> void:
	var medio := size * 0.5
	var adelante := Vector2(sin(_rumbo), cos(_rumbo))
	var costado := adelante.orthogonal()
	var flecha := PackedVector2Array(
		[
			medio + adelante * 11.0,
			medio - adelante * 7.0 + costado * 7.0,
			medio - adelante * 3.0,
			medio - adelante * 7.0 - costado * 7.0,
		]
	)
	draw_colored_polygon(flecha, GATO)


## El norte arriba: x hacia la derecha y z hacia abajo.
func _punto(lugar: Vector3) -> Vector2:
	return size * 0.5 + Vector2(lugar.x - _centro.x, lugar.z - _centro.z) * ESCALA
