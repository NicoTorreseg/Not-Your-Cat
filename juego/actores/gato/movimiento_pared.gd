class_name MovimientoPared
extends Estado
## Agarrado de una pared: sube, va de costado, se cuelga, se impulsa y, sin unas, resbala.

## Lo que tarda en clavar las unas antes de poder subir.
const AGARRARSE := 0.45
## Un impulso hacia arriba: cuanto dura y cuantos metros sube.
const IMPULSO := 0.45
const METROS_IMPULSO := 0.95
## Del origen del gato a la pared. Es la misma medida con la que se hicieron las animaciones.
const LEJOS := 0.205
const ACOMODARSE := 1.2
const EMPUJE := 0.35
const DE_COSTADO := 0.8
## Saltar para afuera: hacia atras y hacia arriba.
const SALTO_AFUERA := 2.6
const SALTO_ARRIBA := 3.7
const RESBALA := Vector2(-1.0, -3.2)
const ACELERA_RESBALANDO := 2.5
const BAJA := -1.1
const CERCA_DEL_PISO := 0.06

var _gato: Gato
var _tiempo := 0.0
var _impulso := 0.0
var _resbala := 0.0
var _rayo := PhysicsRayQueryParameters3D.new()


func _init(gato: Gato) -> void:
	_gato = gato
	_rayo.collision_mask = Tipos.Capa.MUNDO


func entrar() -> void:
	_tiempo = 0.0
	_impulso = 0.0
	_resbala = 0.0
	_gato.velocity = Vector3.ZERO
	_encarar()


func salir() -> void:
	_gato.memoria_salto.gastar()


func paso(intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	var afuera := _gato.unas.pared.normal
	var pide := _pedido(intencion.direccion, afuera)
	if intencion.pide(Tipos.Boton.SALTAR) and _impulso <= 0.0 and _gato.unas.fuerza.quedan():
		if pide.y < EMPUJE:
			return _soltarse(afuera)
		_impulso = IMPULSO
	if pide.y > EMPUJE or _impulso > 0.0:
		if _gato.sensor.hay_borde(-afuera, _gato.ajustes.alcance_trepar):
			return Tipos.Movimiento.TREPAR
	var velocidad := _velocidad(pide, delta)
	_gastar(velocidad, delta)
	if velocidad.y < 0.0 and _toca_el_piso():
		return Tipos.Movimiento.SUELO
	return _mover(velocidad, afuera, delta)


## Cuanto le queda a las unas: es lo que muestra la pantalla.
func avance() -> float:
	return _gato.unas.fuerza.parte()


## x: hacia que costado de la pared. y: hacia arriba o abajo. Empujar contra la pared es subir.
func _pedido(direccion: Vector3, afuera: Vector3) -> Vector2:
	var costado := Vector3.UP.cross(afuera)
	return Vector2(direccion.dot(costado), -direccion.dot(afuera))


func _velocidad(pide: Vector2, delta: float) -> Vector3:
	var costado := Vector3.UP.cross(_gato.unas.pared.normal)
	if _impulso > 0.0:
		_impulso -= delta
		return Vector3.UP * METROS_IMPULSO / IMPULSO
	if not _gato.unas.fuerza.quedan():
		_resbala = move_toward(minf(_resbala, RESBALA.x), RESBALA.y, ACELERA_RESBALANDO * delta)
		return Vector3.UP * _resbala
	if _tiempo < AGARRARSE:
		return Vector3.ZERO
	var ajustes := _gato.ajustes
	var sube := 0.0
	if absf(pide.y) > EMPUJE:
		sube = ajustes.velocidad_pared * minf(pide.y, 1.0) if pide.y > 0.0 else BAJA * -pide.y
	# Torcer un poco la palanca al subir no lo corre de costado.
	var de_costado := absf(pide.x) > maxf(EMPUJE, absf(pide.y) * DE_COSTADO)
	var va := pide.x * ajustes.velocidad_pared_costado if de_costado else 0.0
	return Vector3.UP * sube + costado * va


func _gastar(velocidad: Vector3, delta: float) -> void:
	var costo := _gato.unas.pared.superficie.costo
	if velocidad.y > 0.0:
		_gato.unas.fuerza.subir(velocidad.y * delta, costo)
	elif velocidad.y == 0.0:
		_gato.unas.fuerza.aguantar(delta, costo)


func _mover(velocidad: Vector3, afuera: Vector3, delta: float) -> int:
	var antes := _gato.global_position
	if not _gato.unas.pared.hay_pared(antes + velocidad * delta, -afuera):
		# Se termino de costado o hacia abajo: no se pasa. Hacia arriba, con envion, vuela.
		if _impulso <= 0.0 and _gato.unas.pared.hay_pared(antes, -afuera):
			_gato.velocity = Vector3.ZERO
			return SEGUIR
		_gato.velocity = velocidad
		return Tipos.Movimiento.AIRE
	_encarar()
	var falta := LEJOS - (antes - _gato.unas.pared.punto).dot(_gato.unas.pared.normal)
	_gato.velocity = velocidad
	_gato.velocity += _gato.unas.pared.normal * clampf(falta / delta, -ACOMODARSE, ACOMODARSE)
	_gato.move_and_slide()
	_gato.velocity = velocidad if _gato.get_slide_collision_count() == 0 else _gato.velocity
	return SEGUIR


func _soltarse(afuera: Vector3) -> int:
	_gato.rumbo = atan2(afuera.x, afuera.z)
	_gato.rotation.y = _gato.rumbo
	_gato.velocity = afuera * SALTO_AFUERA + Vector3.UP * SALTO_ARRIBA
	_gato.unas.soltar()
	return Tipos.Movimiento.AIRE


func _encarar() -> void:
	var hacia := -_gato.unas.pared.normal
	_gato.rumbo = atan2(hacia.x, hacia.z)
	_gato.rotation.y = _gato.rumbo


func _toca_el_piso() -> bool:
	_rayo.from = _gato.global_position + Vector3.UP * 0.1
	_rayo.to = _gato.global_position + Vector3.DOWN * CERCA_DEL_PISO
	return not _gato.get_world_3d().direct_space_state.intersect_ray(_rayo).is_empty()
