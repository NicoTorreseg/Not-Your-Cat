class_name Perro
extends CuerpoPerro
## Un perro de la banda. Ve, huele y corre; a quien y por donde lo arregla con los demas en
## la Banda. Los cuatro son este mismo codigo con otros datos.

signal sucedio(hecho: Hecho)

## Hasta donde llega con la boca por delante de su hocico.
const MORDIDA := 0.3
const DEBAJO := -0.5
## Lo que se queda oliendo donde hubo un ruido: alcanza para que llegue el otro.
const ESPERA_A_VER := 6.0
const ALTURA_OJOS := 0.85

var numero := 0
var banda: Banda
var sentidos: Sentidos
var caminata: Caminata
## Lugares por donde pasea. La flecha azul de cada marca dice para donde mira.
var ronda: Array[Transform3D] = []
var presa: Gato
var pose := Tipos.Pose.NADA
## Ya son amigos: no lo corre mas.
var tregua := false
var _actua: PerroActua
var _conducta := MaquinaEstados.new()


func _init(nuevos_datos: DatosPerro, nueva_banda: Banda) -> void:
	super(nuevos_datos)
	banda = nueva_banda
	sentidos = Sentidos.new(self, datos.vista, datos.oido)
	sentidos.ojos = datos.alto * ALTURA_OJOS
	caminata = Caminata.new(self, Esquive.new(self, banda.presentes))
	caminata.agarre = datos.agarre
	caminata.esquive.se_aparta = true
	_conducta.agregar(Tipos.Conducta.PATRULLA, PerroPatrulla.new(self))
	_conducta.agregar(Tipos.Conducta.RASTREA, PerroRastrea.new(self))
	_conducta.agregar(Tipos.Conducta.PERSIGUE, PerroPersigue.new(self))
	_conducta.agregar(Tipos.Conducta.ESPERA, PerroEspera.new(self))
	_conducta.agregar(Tipos.Conducta.CANSADO, PerroCansado.new(self))
	_actua = PerroActua.new(self)
	_conducta.agregar(Tipos.Conducta.ACTUA, _actua)


func _ready() -> void:
	super()
	_conducta.ir_a(Tipos.Conducta.PATRULLA)


func paso(delta: float) -> void:
	if not visible:
		return
	_conducta.paso(null, delta)


func foto() -> FotoActor:
	var nueva := FotoActor.new()
	nueva.actor = numero
	nueva.clase = Tipos.Clase.PERRO
	nueva.posicion = global_position
	nueva.velocidad = velocity
	nueva.rumbo = rotation.y
	nueva.estado = pose
	return nueva


func conducta() -> Tipos.Conducta:
	return _conducta.actual as Tipos.Conducta


func hacer(nueva: Tipos.Conducta) -> void:
	_conducta.ir_a(nueva)


## Lo pone a correr a alguien ya mismo.
func perseguir(gato: Gato) -> void:
	presa = gato
	hacer(Tipos.Conducta.PERSIGUE)


## Se queda quieto mirando a alguien: lo usa la historia.
func plantarse(gato: Gato, nueva_pose := Tipos.Pose.NADA) -> void:
	presa = gato
	_actua.preparar(nueva_pose)
	hacer(Tipos.Conducta.ACTUA)


## Va a ver que fue ese ruido. Si esta corriendo a alguien, ni lo oye.
func investigar(donde: Vector3) -> void:
	if conducta() != Tipos.Conducta.PERSIGUE:
		_actua.preparar(Tipos.Pose.OLFATEA, donde, ESPERA_A_VER)
		hacer(Tipos.Conducta.ACTUA)


## Se llevo un golpe: se sacude un rato y sigue con lo que venia haciendo.
func marearse(segundos: float) -> void:
	_actua.preparar(Tipos.Pose.SACUDE, Vector3.INF, segundos)
	hacer(Tipos.Conducta.ACTUA)


## Va corriendo hasta ahi y se queda.
func ir_a(donde: Vector3, y_ahi := Tipos.Pose.NADA) -> void:
	_actua.preparar(y_ahi, donde)
	hacer(Tipos.Conducta.ACTUA)


## Cuando no esta en la escena, tampoco se lo choca.
func mostrarse(si: bool) -> void:
	visible = si
	collision_layer = Tipos.Capa.VECINOS if si else 0


## Aparece ahi, quieto.
func ponerse(lugar: Transform3D) -> void:
	global_position = lugar.origin
	rotation.y = lugar.basis.get_euler().y
	velocity = Vector3.ZERO
	caminata.olvidar()


func olvidar(gato: Gato) -> void:
	if presa == gato:
		presa = null
		hacer(Tipos.Conducta.PATRULLA)


## Lo deja como estaba en una foto. El aguante y el camino no viajan: arrancan de nuevo.
func restaurar(anterior: FotoActor) -> void:
	global_position = anterior.posicion
	velocity = anterior.velocidad
	rotation.y = anterior.rumbo


func alcanza(gato: Gato) -> bool:
	if not llega_tan_alto(gato):
		return false
	var hocico := global_position + global_basis.z * datos.largo * 0.5
	var falta := gato.global_position - hocico
	return Vector2(falta.x, falta.z).length() < MORDIDA


## Si el gato no esta trepado a algo, ni metido donde un perro no entra.
func llega_tan_alto(gato: Gato) -> bool:
	if gato.a_salvo:
		return false
	var altura := gato.global_position.y - global_position.y
	return altura < datos.alcance_alto and altura > DEBAJO and not gato.entorno.escondido


func atrapar(gato: Gato) -> void:
	gato.atrapar()
	var hecho := Hecho.crear(Hecho.Tipo.ATRAPADO, gato.numero, _nombre(), gato.global_position)
	sucedio.emit(hecho)
	banda.festejar(gato)


func ladrar() -> void:
	sucedio.emit(Hecho.crear(Hecho.Tipo.LADRO, numero, StringName(datos.ladrido), global_position))


func grunir() -> void:
	sucedio.emit(Hecho.crear(Hecho.Tipo.LADRO, numero, &"grunido", global_position))


func distancia(lugar: Vector3) -> float:
	return Vector2(lugar.x - global_position.x, lugar.z - global_position.z).length()


func mirar(lugar: Vector3, delta: float) -> void:
	var falta := lugar - global_position
	caminata.mirar(Vector3(falta.x, 0.0, falta.z), delta)


func _nombre() -> StringName:
	return StringName(datos.modelo)
