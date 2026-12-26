class_name CamaraEscena
extends Camera3D
## La camara de las conversaciones: busca un lugar desde donde se vea al que habla, con el otro
## adelante o al costado y sin nada en el medio.

const TARDA := 3.2
## Angulos alrededor de la linea que une a los dos, y distancias, en el orden en que se prueban.
const ANGULOS: Array[float] = [0.55, -0.55, 0.95, -0.95, 1.5, -1.5, 2.2, -2.2, 0.1, PI]
const DISTANCIAS: Array[float] = [1.5, 1.2, 0.9, 2.1]
const ALTURAS: Array[float] = [0.45, 0.8, 1.3, 0.2]
const CERCA_DE_PARED := 0.16
## Si estan mas lejos que esto, se encuadra solo al que habla.
## Tambien se tiene que ver el pecho, no solo la cabeza asomada.
const CUERPO := 0.2
const BAJA_LA_MIRADA := 0.17
const JUNTOS := 6.0
const DESNIVEL := 0.6
## Entre dos que estan lejos no viaja: corta.
const CORTA_DESDE := 3.2

var _buscado := Transform3D()
var _consulta := PhysicsShapeQueryParameters3D.new()


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fov = 48.0
	near = 0.05
	far = 400.0
	var bola := SphereShape3D.new()
	bola.radius = CERCA_DE_PARED
	_consulta.shape = bola
	_consulta.collision_mask = Tipos.Capa.MUNDO


func _process(delta: float) -> void:
	if current:
		global_transform = global_transform.interpolate_with(_buscado, 1.0 - exp(-TARDA * delta))


## Muestra a quien habla. `ojos` y `otro` son las cabezas de los dos.
func encuadrar(ojos: Vector3, otro: Vector3, aire := 1.0) -> void:
	_buscado = _mejor_lugar(ojos, otro, aire)
	if not current or global_position.distance_to(_buscado.origin) > CORTA_DESDE:
		global_transform = _buscado
		make_current()


## De costado, para ver a los dos a la vez. Al cambiar de plano corta: no viaja por el medio.
func encuadrar_a_los_dos(uno: Vector3, otro: Vector3) -> void:
	var medio := (uno + otro) * 0.5
	var hacia := ((otro - uno) * Vector3(1, 0, 1)).normalized()
	for angulo: float in [PI / 2, -PI / 2, PI / 3, -PI / 3, 2.3, -2.3]:
		for distancia: float in [1.25, 1.0, 0.8]:
			var lugar := medio + hacia.rotated(Vector3.UP, angulo) * distancia + Vector3.UP * 0.12
			if _se_ve_bien(lugar, uno) and _se_ve_bien(lugar, otro):
				_cortar(_mirar(lugar, medio, medio))
				return
	_cortar(_mejor_lugar(uno, otro, 1.3))


func _cortar(lugar: Transform3D) -> void:
	_buscado = lugar
	global_transform = lugar
	make_current()


func _mejor_lugar(ojos: Vector3, otro: Vector3, aire: float) -> Transform3D:
	var entre := (otro - ojos) * Vector3(1, 0, 1)
	var lejos := entre.length()
	var hacia := entre.normalized() if lejos > 0.05 else Vector3.BACK
	for distancia in DISTANCIAS:
		for altura in ALTURAS:
			for angulo in ANGULOS:
				var lugar := ojos + hacia.rotated(Vector3.UP, angulo) * distancia * aire
				lugar.y = ojos.y + altura * aire - 0.12
				if _se_ve_bien(lugar, ojos):
					return _mirar(lugar, ojos, otro if ojos.distance_to(otro) < JUNTOS else ojos)
	return _mirar(ojos + hacia * aire * 1.4 + Vector3.UP * 0.6, ojos, ojos)


func _mirar(lugar: Vector3, ojos: Vector3, otro: Vector3) -> Transform3D:
	# Un poco por debajo de la cara: abajo de todo va el cuadro con el texto.
	var baja := lugar.distance_to(ojos) * BAJA_LA_MIRADA
	# Si el otro esta en la calle y este en un techo, mirar para abajo lo sacaria de cuadro.
	otro.y = clampf(otro.y, ojos.y - DESNIVEL, ojos.y + DESNIVEL)
	var centro := ojos.lerp(otro, 0.12) + Vector3.DOWN * baja
	return Transform3D(Basis(), lugar).looking_at(centro, Vector3.UP)


## Que la camara no quede metida en una pared y que nada tape la cara.
func _se_ve_bien(lugar: Vector3, ojos: Vector3) -> bool:
	var espacio := get_world_3d().direct_space_state
	_consulta.transform.origin = lugar
	if not espacio.intersect_shape(_consulta, 1).is_empty():
		return false
	for punto: Vector3 in [ojos, ojos + Vector3.DOWN * CUERPO]:
		var rayo := PhysicsRayQueryParameters3D.create(lugar, punto, Tipos.Capa.MUNDO)
		if not espacio.intersect_ray(rayo).is_empty():
			return false
	return true
