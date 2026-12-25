class_name VistaVecino
extends Node3D
## Lo que se ve de un vecino: modelo, animacion y el icono de su animo.

const CARPETA := "res://personajes/vecinos/%s.glb"
const ICONOS: Dictionary[Tipos.Animo, Texture2D] = {
	Tipos.Animo.CURIOSO: preload("res://vista/pueblo/iconos/curioso.png"),
	Tipos.Animo.ENOJADO: preload("res://vista/pueblo/iconos/enojado.png"),
	Tipos.Animo.PERSIGUIENDO: preload("res://vista/pueblo/iconos/persiguiendo.png"),
	Tipos.Animo.CANSADO: preload("res://vista/pueblo/iconos/cansado.png"),
	Tipos.Animo.ENCARINADO: preload("res://vista/pueblo/iconos/encarinado.png"),
}
const QUIETO_EN: Dictionary[Tipos.Animo, String] = {
	Tipos.Animo.TRANQUILO: "trabajar",
	Tipos.Animo.CURIOSO: "quieto",
	Tipos.Animo.ENOJADO: "enojo",
	Tipos.Animo.PERSIGUIENDO: "enojo",
	Tipos.Animo.CANSADO: "cansado",
	Tipos.Animo.ENCARINADO: "carino",
}
const BUCLES: Array[String] = [
	"quieto", "caminar", "correr", "trabajar", "enojo", "cansado", "carino"
]
const ALTURA_ICONO := 1.9
const RAPIDEZ_CAMINAR := 0.12
const RAPIDEZ_CORRER := 1.6
## Metros por segundo que avanza cada animacion a ritmo normal: con otros, los pies patinan.
const PASO_CAMINAR := 1.0
const PASO_CORRER := 2.6

## En los suenos no hace falta el icono.
var con_icono := true
var _cuerpo: CuerpoVisible
var _icono := IconoAnimo.new(ALTURA_ICONO)


func _init(modelo: String) -> void:
	_cuerpo = CuerpoVisible.new(CARPETA % modelo, BUCLES)
	add_child(_cuerpo.nodo)
	add_child(_icono)


func mostrar(foto: FotoActor, _delta: float) -> void:
	position = foto.posicion
	rotation.y = foto.rumbo
	var animo := foto.estado as Tipos.Animo
	_icono.cambiar(ICONOS.get(animo) if con_icono else null)
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	if rapidez > RAPIDEZ_CORRER:
		_cuerpo.animar("correr", clampf(rapidez / PASO_CORRER, 0.8, 1.5))
	elif rapidez > RAPIDEZ_CAMINAR:
		_cuerpo.animar("caminar", clampf(rapidez / PASO_CAMINAR, 0.35, 1.8))
	else:
		_cuerpo.animar(QUIETO_EN[animo])


func _process(_delta: float) -> void:
	_icono.acompanar(self)
