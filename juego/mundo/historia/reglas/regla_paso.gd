class_name ReglaPaso
extends RefCounted
## Como se cumple un tipo de paso. Mira y avisa; no mueve a nadie: si hace falta que alguien haga
## algo, lo deja escrito en `pedidos`.

var paso: DatosPaso
var zona: Zona
var estado: EstadoHistoria
## Ordenes para el Director. Quien las lee las vacia.
var pedidos: Array[PackedStringArray] = []


func _init(cual: DatosPaso, donde: Zona, guardado: EstadoHistoria) -> void:
	paso = cual
	zona = donde
	estado = guardado


func cumplio(_momento: Momento) -> bool:
	return false


## Lo atraparon o retomo la partida: lo que estaba a medias arranca otra vez.
func reiniciar() -> void:
	pass


func metas(_gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	for nombre in paso.lugares:
		puntos.append(lugar(nombre))
	return puntos


## Cuantas van y cuantas son; 0 si no se cuenta nada.
func cuenta() -> Vector2i:
	return Vector2i.ZERO


## Las trabas que se estan abriendo, o null.
func pestillo() -> Pestillo:
	return null


## Cuanto falta para que se despierte, de 0 a 1. Menos que cero: no hay nadie durmiendo.
func alerta() -> float:
	return -1.0


## El gato lleva algo que ahora mismo le puede dar a alguien.
func puede_dar(_gato: FotoActor) -> bool:
	return false


func lugar(nombre: String) -> Vector3:
	return zona.lugar(nombre).origin


func cerca(nombre: String, punto: Vector3) -> bool:
	return lugar(nombre).distance_to(punto) < paso.radio


func pedir(orden: String) -> void:
	pedidos.append(orden.split(" "))
