class_name VistaPerro
extends Node3D
## Lo que se ve de un perro. Si corre, corre; quieto, hace lo que dice su pose.

const CARPETA := "res://personajes/perros/%s.glb"
const QUIETO_EN: Dictionary[Tipos.Pose, String] = {
	Tipos.Pose.NADA: "quieto",
	Tipos.Pose.OLFATEA: "olfatear",
	Tipos.Pose.LADRA: "grunir",
	Tipos.Pose.GRUNE: "grunir",
	Tipos.Pose.PARED: "pared",
	Tipos.Pose.JADEA: "jadear",
	Tipos.Pose.FELIZ: "feliz",
	Tipos.Pose.SENTADO: "sentado",
	Tipos.Pose.ECHADO: "echado",
	Tipos.Pose.DORMIDO: "dormir",
	Tipos.Pose.RENDIDO: "rendirse",
	Tipos.Pose.SACUDE: "sacudir",
}
## Cuando va por alguien, se marca donde esta aunque lo tape una pared.
const PERSIGUIENDO := preload("res://vista/pueblo/iconos/persiguiendo.png")
const AMENAZA: Array[Tipos.Pose] = [Tipos.Pose.LADRA, Tipos.Pose.GRUNE, Tipos.Pose.PARED]
const BUCLES: Array[String] = [
	"quieto",
	"caminar",
	"correr",
	"olfatear",
	"grunir",
	"derrapar",
	"pared",
	"jadear",
	"feliz",
	"sentado",
	"echado",
	"dormir",
	"rendirse"
]
const RAPIDEZ_CAMINAR := 0.1
## Hasta tantas veces su paso normal sigue al trote; mas rapido, galopa.
const TROTE_MAXIMO := 2.6
## Va para un lado y mira para otro: se esta pasando de largo en la curva.
const RAPIDEZ_DERRAPE := 1.5
const ANGULO_DERRAPE := 0.75
const SOBRE_LA_CABEZA := 0.42

var _datos: DatosPerro
var _cuerpo: CuerpoVisible
var _icono: IconoAnimo
var _ladrando := 0.0


func _init(datos: DatosPerro) -> void:
	_datos = datos
	_cuerpo = CuerpoVisible.new(CARPETA % datos.modelo, BUCLES)
	add_child(_cuerpo.nodo)
	_icono = IconoAnimo.new(datos.alto + SOBRE_LA_CABEZA)
	add_child(_icono)


func mostrar(foto: FotoActor, delta: float) -> void:
	position = foto.posicion
	rotation.y = foto.rumbo
	var pose := foto.estado as Tipos.Pose
	_icono.cambiar(PERSIGUIENDO if pose in AMENAZA else null)
	_ladrando = maxf(_ladrando - delta, 0.0)
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	if _derrapa(foto, rapidez):
		_cuerpo.animar("derrapar")
	elif rapidez > _datos.paso_caminar * TROTE_MAXIMO:
		_cuerpo.animar("correr", clampf(rapidez / _datos.paso_correr, 0.6, 1.4))
	elif rapidez > RAPIDEZ_CAMINAR:
		_cuerpo.animar("caminar", clampf(rapidez / _datos.paso_caminar, 0.4, TROTE_MAXIMO))
	elif _ladrando > 0.0:
		_cuerpo.animar("ladrar")
	else:
		_cuerpo.animar(QUIETO_EN.get(pose, "quieto"))


## Un ladrido solo. Corriendo no se nota: ya va con la boca abierta.
func ladrar() -> void:
	_ladrando = _cuerpo.animaciones.get_animation("ladrar").length
	if _cuerpo.animaciones.current_animation == "ladrar":
		_cuerpo.animaciones.seek(0.0)


func _process(_delta: float) -> void:
	_icono.acompanar(self)


func _derrapa(foto: FotoActor, rapidez: float) -> bool:
	if rapidez < RAPIDEZ_DERRAPE:
		return false
	var hacia := atan2(foto.velocidad.x, foto.velocidad.z)
	return absf(angle_difference(foto.rumbo, hacia)) > ANGULO_DERRAPE
