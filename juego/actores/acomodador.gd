class_name Acomodador
extends RefCounted
## Pone a dos que van a hablar uno frente al otro, a una distancia de charla y con el piso
## firme. Se usa mientras la pantalla esta a oscuras, asi no se ve el cambio.

const CERCA := 0.85
const LEJOS := 1.7
const CHARLA := 1.05
## Mas desnivel que esto ya no es la misma superficie: solo se miran.
const MISMO_PISO := 1.3
const ANGULOS := 16
const PECHO := 0.3
const DESNIVEL := 0.4
const RADIO := 0.17


## Que `quien` y `otro` se miren. A `quien` se lo corre si hace falta; `otro` no se mueve.
static func de_frente(quien: Gato, otro: Node3D) -> void:
	var lugar := quien.global_position
	if otro is Gato and absf(lugar.y - otro.global_position.y) < MISMO_PISO:
		var lejos := lugar.distance_to(otro.global_position)
		if lejos < CERCA or lejos > LEJOS or not _esta_libre(lugar, otro.global_position, otro):
			lugar = lugar_de_charla(otro, lugar, CHARLA)
	poner(quien, lugar, otro.global_position)
	if otro is Gato:
		poner(otro as Gato, otro.global_position, lugar)


## Un lugar libre alrededor de `otro`, lo mas cerca posible de donde ya estaba.
static func lugar_de_charla(otro: Node3D, desde: Vector3, distancia: float) -> Vector3:
	var centro := otro.global_position
	var hacia := (desde - centro) * Vector3(1, 0, 1)
	hacia = hacia.normalized() if hacia.length() > 0.05 else Vector3.FORWARD
	for i in ANGULOS:
		# Primero de frente, y despues un poco para cada lado.
		var giro := TAU / ANGULOS * ceilf(i / 2.0) * (1.0 if i % 2 == 0 else -1.0)
		var punto := centro + hacia.rotated(Vector3.UP, giro) * distancia
		var piso := _piso(punto, otro)
		if piso != Vector3.INF and _esta_libre(piso, centro, otro):
			return piso
	return desde


static func poner(gato: Gato, lugar: Vector3, mirando: Vector3) -> void:
	var foto := FotoActor.new()
	foto.posicion = lugar
	var hacia := mirando - lugar
	foto.rumbo = atan2(hacia.x, hacia.z)
	gato.restaurar(foto)
	gato.manos.llevar()


static func _piso(punto: Vector3, de: Node3D) -> Vector3:
	var alto := Vector3.UP * DESNIVEL
	var rayo := PhysicsRayQueryParameters3D.create(punto + alto, punto - alto, Tipos.Capa.MUNDO)
	var choque := de.get_world_3d().direct_space_state.intersect_ray(rayo)
	return choque["position"] if not choque.is_empty() else Vector3.INF


## Que entre un gato parado y que entre los dos no haya nada.
static func _esta_libre(lugar: Vector3, centro: Vector3, de: Node3D) -> bool:
	var espacio := de.get_world_3d().direct_space_state
	var bola := SphereShape3D.new()
	bola.radius = RADIO
	var consulta := PhysicsShapeQueryParameters3D.new()
	consulta.shape = bola
	consulta.collision_mask = Tipos.Capa.MUNDO
	consulta.transform.origin = lugar + Vector3.UP * PECHO
	if not espacio.intersect_shape(consulta, 1).is_empty():
		return false
	var alto := Vector3.UP * PECHO
	var rayo := PhysicsRayQueryParameters3D.create(lugar + alto, centro + alto, Tipos.Capa.MUNDO)
	return espacio.intersect_ray(rayo).is_empty()
