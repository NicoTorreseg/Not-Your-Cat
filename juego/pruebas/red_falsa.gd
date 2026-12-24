class_name RedFalsa
extends RefCounted
## Une dos transportes en el mismo proceso, con demora y perdida a eleccion, para probar el
## juego como si el wifi anduviera mal.

const NUMERO_INVITADO := 77

var anfitrion := Punta.new(true)
var invitado := Punta.new(false)


func _init(demora: int, perdida: float) -> void:
	for punta: Punta in [anfitrion, invitado]:
		punta.demora = demora
		punta.perdida = perdida
	anfitrion.otra = weakref(invitado)
	invitado.otra = weakref(anfitrion)


func conectar() -> void:
	anfitrion.entro.emit(NUMERO_INVITADO)
	invitado.entro.emit(Transporte.ANFITRION)


class Punta:
	extends Transporte

	var otra: WeakRef
	var demora := 0
	var perdida := 0.0
	var _es_anfitrion: bool
	var _paso := 0
	var _en_viaje: Array[Array] = []
	var _azar := RandomNumberGenerator.new()

	func _init(de_anfitrion: bool) -> void:
		_es_anfitrion = de_anfitrion
		_azar.seed = 5

	func es_anfitrion() -> bool:
		return _es_anfitrion

	func enviar(_a_quien: int, datos: PackedByteArray, seguro: bool) -> void:
		if not seguro and _azar.randf() < perdida:
			return
		var tarda := demora if seguro else demora + _azar.randi_range(0, 3)
		var punta: Punta = otra.get_ref()
		punta.recibir(tarda, datos)

	func recibir(tarda: int, datos: PackedByteArray) -> void:
		_en_viaje.append([_paso + tarda, datos])

	func actualizar() -> void:
		_paso += 1
		var listos := _en_viaje.filter(func(envio: Array) -> bool: return envio[0] <= _paso)
		_en_viaje = _en_viaje.filter(func(envio: Array) -> bool: return envio[0] > _paso)
		var quien := NUMERO_INVITADO if _es_anfitrion else ANFITRION
		for envio: Array in listos:
			llego.emit(quien, envio[1])
