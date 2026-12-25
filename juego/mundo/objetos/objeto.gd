@tool
class_name Objeto
extends RigidBody3D
## Una cosa suelta: se empuja, se cae y, si se puede, se lleva en la boca. Al rato vuelve
## sola a su lugar, como si alguien la hubiera ordenado.

signal sucedio(hecho: Hecho)

const CAIDA := 0.35
const SEGUNDOS_PARA_VOLVER := 25.0
const QUIETO := 0.02
const REFLEJO_LEJOS := 1.5
const REFLEJO_POR_PASO := 0.3
const SEGUNDOS_ENTRE_GOLPES := 0.25

@export var nombre := &""
@export var medida := Vector3(0.2, 0.2, 0.2)
@export var modelo: PackedScene
@export var se_agarra := false
## Donde y como queda respecto de los dientes: el gato mira a +Z.
@export var agarre := Transform3D.IDENTITY
## Si se lo llevan mas lejos que esto de su lugar, cuenta como robado. 0: nunca.
@export var radio_robo := 0.0

var numero := 0
var _casa := Transform3D.IDENTITY
var _causante := 0
var _tirado := false
var _robado := false
var _fuera_de_lugar := 0.0
var _desde_golpe := INF
var _ultima := Transform3D.IDENTITY
var _agarrable: Agarrable
## Solo en el celular invitado: hacia donde va, segun el anfitrion.
var _destino: FotoObjeto


func _ready() -> void:
	if modelo != null:
		add_child(modelo.instantiate(), false, INTERNAL_MODE_FRONT)
	if Engine.is_editor_hint():
		return
	_casa = global_transform
	_ultima = _casa
	collision_layer = Tipos.Capa.OBJETOS
	collision_mask = Tipos.Capa.MUNDO | Tipos.Capa.OBJETOS
	var choque := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = medida
	choque.shape = caja
	add_child(choque)
	var golpeable := Golpeable.new()
	golpeable.golpeado.connect(_al_golpear)
	add_child(golpeable)
	if se_agarra:
		_preparar_agarre()


func identificar(cual: int) -> void:
	numero = cual
	if _agarrable != null:
		_agarrable.numero = cual


## Lo llama la zona en cada paso. En el celular invitado no se llama.
func paso(delta: float, altura_agua: float) -> void:
	_desde_golpe += delta
	if not _llevado() and _causante != 0 and not _tirado:
		if global_position.y < altura_agua:
			_marcar_tirado(Hecho.Tipo.AL_AGUA)
		elif global_position.y < _casa.origin.y - CAIDA and linear_velocity.length() < 1.5:
			_marcar_tirado(Hecho.Tipo.TIRADO)
	_flotar(delta, altura_agua)
	_vigilar_robo()
	_ordenar(delta)


func foto_si_cambio() -> FotoObjeto:
	if global_transform.is_equal_approx(_ultima):
		return null
	_ultima = global_transform
	return foto()


func foto() -> FotoObjeto:
	return FotoObjeto.crear(numero, global_transform)


## Para el celular invitado: el objeto no decide nada, solo va donde le dicen.
func reflejar(nueva: FotoObjeto) -> void:
	freeze = true
	_destino = nueva


## Llegan 20 lugares por segundo y se ven 60 cuadros: se acerca de a poco para no ir a saltos.
func acercarse_al_reflejo() -> void:
	if _destino == null or _llevado():
		return
	var lugar := _destino.lugar()
	if global_position.distance_to(lugar.origin) > REFLEJO_LEJOS:
		global_transform = lugar
		reset_physics_interpolation()
	else:
		global_transform = global_transform.interpolate_with(lugar, REFLEJO_POR_PASO)


## Algo igual a esto, para mostrarlo en la boca de un gato en lugar del original.
func copia() -> Node3D:
	var igual: Node3D = modelo.instantiate()
	igual.transform = global_transform
	hide()
	igual.tree_exited.connect(show)
	return igual


func volver_a_su_lugar() -> void:
	global_transform = _casa
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_causante = 0
	_tirado = false
	_robado = false
	_fuera_de_lugar = 0.0
	reset_physics_interpolation()


func _preparar_agarre() -> void:
	_agarrable = Agarrable.new()
	_agarrable.numero = numero
	_agarrable.nombre = nombre
	_agarrable.tomado.connect(_al_tomar)
	_agarrable.movido.connect(_ir_con_la_boca)
	_agarrable.soltado.connect(_al_soltar)
	add_child(_agarrable)


## Lo que cae al agua queda flotando en vez de hundirse para siempre.
func _flotar(delta: float, altura_agua: float) -> void:
	if _llevado() or global_position.y > altura_agua:
		return
	var subida := (altura_agua - global_position.y) * 8.0
	linear_velocity = linear_velocity.lerp(Vector3(0.0, subida, 0.0), minf(5.0 * delta, 1.0))
	angular_velocity *= 1.0 - minf(3.0 * delta, 1.0)


func _llevado() -> bool:
	return _agarrable != null and not _agarrable.libre()


func _al_golpear(empuje: Vector3, quien: int) -> void:
	_causante = quien
	apply_impulse(empuje * mass, Vector3.UP * medida.y * 0.3)
	if _desde_golpe > SEGUNDOS_ENTRE_GOLPES:
		sucedio.emit(Hecho.crear(Hecho.Tipo.GOLPE, quien, nombre, global_position))
	_desde_golpe = 0.0


func _al_tomar(quien: int) -> void:
	_causante = quien
	freeze = true
	collision_layer = 0
	sucedio.emit(Hecho.crear(Hecho.Tipo.TOMADO, quien, nombre, global_position))


func _ir_con_la_boca(lugar: Transform3D) -> void:
	global_transform = (lugar * agarre).orthonormalized()


func _al_soltar(envion: Vector3) -> void:
	freeze = false
	collision_layer = Tipos.Capa.OBJETOS
	linear_velocity = envion
	sucedio.emit(Hecho.crear(Hecho.Tipo.SOLTADO, _causante, nombre, global_position))


func _marcar_tirado(tipo: Hecho.Tipo) -> void:
	_tirado = true
	sucedio.emit(Hecho.crear(tipo, _causante, nombre, global_position))


func _vigilar_robo() -> void:
	if _robado or radio_robo <= 0.0 or not _llevado():
		return
	if global_position.distance_to(_casa.origin) > radio_robo:
		_robado = true
		sucedio.emit(Hecho.crear(Hecho.Tipo.ROBADO, _causante, nombre, global_position))


func _ordenar(delta: float) -> void:
	var en_su_lugar := global_position.distance_to(_casa.origin) < medida.x
	if _llevado() or en_su_lugar:
		_fuera_de_lugar = 0.0
		return
	_fuera_de_lugar += delta
	if _fuera_de_lugar > SEGUNDOS_PARA_VOLVER and linear_velocity.length() < QUIETO:
		volver_a_su_lugar()
	elif _fuera_de_lugar > SEGUNDOS_PARA_VOLVER * 2.0:
		volver_a_su_lugar()
