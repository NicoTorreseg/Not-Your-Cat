class_name Encuentro
extends RefCounted
## El saludo entre el que se suma y el anfitrion, hasta que se puede empezar a jugar.

signal listo(bienvenida: Dictionary)
signal fallo(motivo: String)

const ESPERA := 6.0

var _transporte: Transporte
var _saludo: Dictionary
var _saludado := false
var _terminado := false
var _tiempo := 0.0


func _init(transporte: Transporte, pelaje: String, accesorio: String) -> void:
	_transporte = transporte
	_saludo = {"version": Mensaje.VERSION, "pelaje": pelaje, "accesorio": accesorio}
	_transporte.entro.connect(_al_entrar)
	_transporte.llego.connect(_al_llegar)


func actualizar(delta: float) -> void:
	if _terminado:
		return
	_transporte.actualizar()
	_tiempo += delta
	if _tiempo > ESPERA:
		_terminar_mal("No se pudo entrar a la partida")


func _al_entrar(quien: int) -> void:
	if quien == Transporte.ANFITRION and not _saludado:
		_saludado = true
		_transporte.enviar(quien, Mensaje.con_datos(Mensaje.Tipo.HOLA, _saludo), true)


func _al_llegar(_quien: int, datos: PackedByteArray) -> void:
	var mensaje := Mensaje.leer(datos)
	if mensaje == null or _terminado:
		return
	if mensaje.tipo == Mensaje.Tipo.BIENVENIDA:
		_terminado = true
		listo.emit(mensaje.datos_variados())
	elif mensaje.tipo == Mensaje.Tipo.RECHAZO:
		_terminar_mal(str(mensaje.datos_variados().get("motivo", "No se pudo entrar")))


func _terminar_mal(motivo: String) -> void:
	_terminado = true
	fallo.emit(motivo)
