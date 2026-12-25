class_name MonturaGato
extends RefCounted
## Viajar arriba de algo que se mueve: ir con el, patinar en las curvas o clavar las unas.

## Empujon, en m/s2, que las patas aguantan sin clavar nada.
const AGUANTE := 2.6
const DEJA_DE_PATINAR := 7.0
const PATINA_MAXIMO := 3.4
## Al caer arriba clava las unas: solo patina con esta parte de la velocidad que trae.
const AL_CAER := 0.35
## Si algo de la calle lo barre, este rato el techo se le va de abajo de las patas.
const BARRIDO := 0.9
const ABAJO := 0.12
const ANCHO_PATAS := 0.11
const SIN_CAMBIO := -1

var vehiculo: Montable
var agarrado := false
## En el aire, la velocidad que trae de donde salto.
var arrastre := Vector3.ZERO
var _gato: CharacterBody3D
var _lugar := Vector3.ZERO
var _patina := Vector3.ZERO
## Viene de arriba de algo y todavia no volvio a pisar.
var _en_viaje := false
var _barrido := 0.0
var _patas := PhysicsShapeQueryParameters3D.new()


func _init(gato: CharacterBody3D) -> void:
	_gato = gato
	var disco := CylinderShape3D.new()
	disco.radius = ANCHO_PATAS
	disco.height = ABAJO * 2.0
	_patas.shape = disco
	_patas.collision_mask = Tipos.Capa.VEHICULOS


func montado() -> bool:
	return vehiculo != null


## Antes de decidir nada, va con lo que tiene abajo. Si algo de la calle se le cruza, lo baja.
func acompanar(delta: float) -> float:
	_barrido = maxf(_barrido - delta, 0.0)
	if vehiculo == null:
		return 0.0
	var falta := vehiculo.cuerpo.to_global(_lugar) - _gato.global_position
	var mascara := _gato.collision_mask
	_gato.collision_mask = Tipos.Capa.MUNDO
	var choque := _gato.move_and_collide(falta)
	_gato.collision_mask = mascara
	if choque != null:
		vehiculo = null
		_patina = Vector3.ZERO
		_barrido = BARRIDO
		return 0.0
	_patinar(delta)
	return vehiculo.giro * delta


func olvidar() -> void:
	vehiculo = null
	agarrado = false
	arrastre = Vector3.ZERO
	_patina = Vector3.ZERO
	_en_viaje = false


## Lo que se corre por no estar agarrado.
func patina() -> Vector3:
	return _patina


## Que quedo debajo de las patas despues de moverse. Devuelve SUBIO, CAYO o que nada cambio.
func revisar(en_suelo: bool) -> int:
	if not en_suelo:
		_soltarse()
		return SIN_CAMBIO
	var antes := vehiculo
	vehiculo = _debajo()
	if _barrido > 0.0:
		# Todavia esta sobre el techo, pero ya no va con el.
		if vehiculo != null:
			vehiculo = null
			return SIN_CAMBIO
	arrastre = Vector3.ZERO
	if vehiculo == null:
		agarrado = false
		_patina = Vector3.ZERO
		var cayo := _en_viaje
		_en_viaje = false
		return Hecho.Tipo.CAYO if cayo else SIN_CAMBIO
	_lugar = vehiculo.cuerpo.to_local(_gato.global_position)
	if antes == null:
		_gato.velocity = (_gato.velocity - vehiculo.velocidad_en(_gato.global_position)) * AL_CAER
	var subio := not _en_viaje
	_en_viaje = true
	return Hecho.Tipo.SUBIO if subio else SIN_CAMBIO


func velocidad() -> Vector3:
	return vehiculo.velocidad_en(_gato.global_position) if vehiculo != null else arrastre


## Clavar las unas: no camina, pero tampoco lo mueve ninguna curva.
func clavar_unas(si: bool) -> bool:
	agarrado = si and vehiculo != null
	return agarrado


## Se despega, saltando o cayendo: se lleva la velocidad que traia.
func _soltarse() -> void:
	if vehiculo == null:
		return
	arrastre = vehiculo.velocidad_en(_gato.global_position)
	arrastre.y = 0.0
	_gato.velocity += arrastre + _patina
	vehiculo = null
	agarrado = false
	_patina = Vector3.ZERO


func _patinar(delta: float) -> void:
	var empujon := Vector3(vehiculo.empujon.x, 0.0, vehiculo.empujon.z)
	if agarrado or empujon.length() < AGUANTE:
		_patina = _patina.move_toward(Vector3.ZERO, DEJA_DE_PATINAR * delta)
		return
	_patina += empujon.limit_length(empujon.length() - AGUANTE) * delta
	_patina = _patina.limit_length(PATINA_MAXIMO)


## Un disco y no un punto: en el borde de la cabina el medio del gato queda en el aire. Parado
## sobre una cosa que viaja, sigue estando arriba.
func _debajo() -> Montable:
	_patas.transform.origin = _gato.global_position
	for toque in _gato.get_world_3d().direct_space_state.intersect_shape(_patas, 2):
		var hallado := Montable.de(toque["collider"])
		if hallado != null:
			return hallado
	return null
