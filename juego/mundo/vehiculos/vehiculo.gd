class_name Vehiculo
extends AnimatableBody3D
## Algo que da vueltas por un trayecto y se puede llevar pasajeros en el techo. Frena solo antes
## de tocar a alguien. Que tan rapido quiere ir se lo dice su conductor.

const ACELERA := 2.2
const FRENA := 7.0
## El vidrio es ancho: alcanza con que pase cerca.
const RADIO_VIDRIO := 0.5
## Metros libres que deja delante de quien se cruza.
const AIRE := 0.9
## Un gato arriba de esta altura no esta en la calle.
const ALTO_DE_LA_CALLE := 1.0

@export var trayecto: Trayecto
@export var modelo := &"camioneta"
## Cuerpo entero, para chocar: ancho, alto y largo.
@export var medida := Vector3(1.5, 1.9, 3.4)
## Altura del medio del parabrisas.
@export var alto_vidrio := 1.48

var numero := 0
var metros := 0.0
var rapidez := 0.0
## A cuanto quiere ir, y un volantazo que se suma a lo que sienten arriba.
var quiere := 0.0
var sacudon := Vector3.ZERO
var montable := Montable.new()
var parabrisas := Blanco.new()
## Alguien se cruzo y esta frenando.
var frenado_por_alguien := false
var ausente := false
var cargada := false
var _consulta := PhysicsShapeQueryParameters3D.new()


func _init() -> void:
	sync_to_physics = false
	collision_layer = Tipos.Capa.VEHICULOS | Tipos.Capa.CAMARA
	collision_mask = 0
	montable.cuerpo = self
	add_child(montable)
	add_child(parabrisas)


func _ready() -> void:
	# El techo es parejo de punta a punta: con un escalon, el gato no puede volver atras.
	var forma := BoxShape3D.new()
	forma.size = Vector3(medida.x, medida.y - 0.25, medida.z)
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.position.y = 0.25 + forma.size.y * 0.5
	add_child(nodo)
	parabrisas.position = Vector3(0, alto_vidrio, medida.z * 0.5 + 0.28)
	parabrisas.radio = RADIO_VIDRIO
	var ancho := BoxShape3D.new()
	ancho.size = Vector3(medida.x + 0.1, 0.8, AIRE)
	_consulta.shape = ancho
	_consulta.collision_mask = Tipos.Capa.ACTORES | Tipos.Capa.VECINOS
	# Arranca donde esta puesto en la escena.
	if trayecto != null:
		poner(trayecto.metros_de(global_position))


func poner(donde: float) -> void:
	metros = donde
	rapidez = 0.0
	global_transform = trayecto.lugar(metros)


func paso(delta: float) -> void:
	frenado_por_alguien = _hay_alguien_adelante()
	var meta := 0.0 if frenado_por_alguien else quiere
	rapidez = move_toward(rapidez, meta, (ACELERA if meta > rapidez else FRENA) * delta)
	metros = fposmod(metros + rapidez * delta, trayecto.largo())
	var antes := global_transform
	var ahora := trayecto.lugar(metros)
	var velocidad := (ahora.origin - antes.origin) / delta
	montable.empujon = (montable.velocidad - velocidad) / delta + sacudon
	montable.velocidad = velocidad
	montable.giro = angle_difference(antes.basis.get_euler().y, ahora.basis.get_euler().y) / delta
	global_transform = ahora
	parabrisas.velocidad = velocidad
	parabrisas.revisar()


## Sin camioneta en la calle: ni se la ve ni se la choca.
func ausentarse(si: bool) -> void:
	ausente = si
	collision_layer = 0 if si else Tipos.Capa.VEHICULOS | Tipos.Capa.CAMARA


## Si lleva a alguien en la jaula de atras.
func encerrar(si: bool) -> void:
	cargada = si


func foto() -> FotoActor:
	var nueva := FotoActor.new()
	nueva.actor = numero
	nueva.clase = Tipos.Clase.VEHICULO
	nueva.posicion = global_position
	nueva.velocidad = montable.velocidad
	nueva.rumbo = global_rotation.y
	nueva.carga = 1 if cargada else 0
	return nueva


## Solo en el celular invitado: va donde dice el anfitrion.
func reflejar(nueva: FotoActor) -> void:
	montable.velocidad = nueva.velocidad
	global_transform = Transform3D(Basis(Vector3.UP, nueva.rumbo), nueva.posicion)


func _hay_alguien_adelante() -> bool:
	var frenando := rapidez * rapidez / (2.0 * FRENA)
	var espacio := get_world_3d().direct_space_state
	var mirado := 0.0
	while mirado <= frenando + AIRE:
		var lugar := trayecto.lugar(metros + medida.z * 0.5 + AIRE * 0.5 + 0.05 + mirado)
		_consulta.transform = lugar.translated(Vector3.UP * 0.45)
		for choque in espacio.intersect_shape(_consulta, 4):
			if (
				(choque["collider"] as Node3D).global_position.y
				< global_position.y + ALTO_DE_LA_CALLE
			):
				return true
		mirado += AIRE * 0.8
	return false
