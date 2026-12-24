class_name SonidosPueblo
extends Node3D
## Que se oye cuando pasa cada cosa. Escucha hechos y fotos; no decide nada.

const DE_HECHO: Dictionary[Hecho.Tipo, String] = {
	Hecho.Tipo.GOLPE: "golpe",
	Hecho.Tipo.TIRADO: "golpe",
	Hecho.Tipo.AL_AGUA: "chapuzon",
	Hecho.Tipo.TOMADO: "toma",
	Hecho.Tipo.SOLTADO: "toma",
	Hecho.Tipo.ATRAPADO: "atrapado",
	Hecho.Tipo.DURMIO: "ronroneo",
}
const DE_COSA: Dictionary[String, String] = {
	"taza": "rompe", "campana": "campana", "puerta": "rasguno"
}
const DE_ANIMO: Dictionary[Tipos.Animo, String] = {
	Tipos.Animo.CURIOSO: "queja_sorpresa",
	Tipos.Animo.ENOJADO: "queja_enojo",
	Tipos.Animo.CANSADO: "queja_cansado",
	Tipos.Animo.ENCARINADO: "queja_carino",
}
const VOLUMEN_AMBIENTE := -20.0
const VOLUMEN_PREMIO := -6.0
const METROS_POR_PASO := 0.34
const VOLUMEN_PASOS := -9.0

var _parlantes := Parlantes.new()
var _ambiente := AudioStreamPlayer.new()
var _premio := AudioStreamPlayer.new()
var _andado: Dictionary[int, float] = {}
var _antes: Dictionary[int, FotoActor] = {}


func _init() -> void:
	add_child(_parlantes)
	_ambiente.volume_db = VOLUMEN_AMBIENTE
	_ambiente.autoplay = true
	add_child(_ambiente)
	_premio.stream = load("res://sonidos/travesura.wav")
	_premio.volume_db = VOLUMEN_PREMIO
	add_child(_premio)


## Lo que suena siempre de fondo, sin corte: el mar, el campo.
func ambientar(nombre: String) -> void:
	var fondo: AudioStreamWAV = load("res://sonidos/%s.wav" % nombre)
	fondo.loop_mode = AudioStreamWAV.LOOP_FORWARD
	fondo.loop_end = roundi(fondo.get_length() * fondo.mix_rate)
	_ambiente.stream = fondo


func oir_hecho(hecho: Hecho, tono_voz: float) -> void:
	if hecho.tipo in [Hecho.Tipo.MAULLIDO, Hecho.Tipo.PIDIO]:
		_parlantes.sonar_variante("maullido", 3, hecho.donde)
	elif hecho.tipo == Hecho.Tipo.ANIMO:
		var animo := hecho.valor as Tipos.Animo
		if DE_ANIMO.has(animo):
			_parlantes.sonar(DE_ANIMO[animo], hecho.donde, tono_voz)
	elif hecho.tipo == Hecho.Tipo.TRAVESURA:
		_premio.play()
	elif DE_HECHO.has(hecho.tipo):
		var propio := hecho.tipo in [Hecho.Tipo.GOLPE, Hecho.Tipo.TIRADO]
		var comun := DE_HECHO[hecho.tipo]
		var nombre: String = DE_COSA.get(String(hecho.que), comun) if propio else comun
		_parlantes.sonar(nombre, hecho.donde)


func oir_gato(foto: FotoActor) -> void:
	var antes: FotoActor = _antes.get(foto.actor)
	_antes[foto.actor] = foto
	if antes == null:
		return
	if foto.accion != antes.accion and foto.accion == Tipos.Accion.ZARPAZO:
		_parlantes.sonar("zarpazo", foto.posicion, 1.0, -5.0)
	if antes.movimiento == Tipos.Movimiento.SUELO and foto.movimiento == Tipos.Movimiento.AIRE:
		if foto.velocidad.y > 1.0:
			_parlantes.sonar("salto", foto.posicion, 1.0, -8.0)
	elif antes.movimiento == Tipos.Movimiento.AIRE and foto.movimiento != antes.movimiento:
		if antes.velocidad.y < -2.0:
			_parlantes.sonar("aterriza", foto.posicion, 1.0, -6.0)
	_pisar(foto, antes)


func _pisar(foto: FotoActor, antes: FotoActor) -> void:
	if foto.movimiento != Tipos.Movimiento.SUELO:
		return
	var andado: float = _andado.get(foto.actor, 0.0)
	andado += foto.posicion.distance_to(antes.posicion)
	if andado > METROS_POR_PASO:
		andado = 0.0
		_parlantes.sonar_variante("paso", 3, foto.posicion, VOLUMEN_PASOS)
	_andado[foto.actor] = andado
