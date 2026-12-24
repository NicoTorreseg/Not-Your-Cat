class_name CartelPartida
extends RefCounted
## Responde a quien pregunta si aca hay una partida abierta.

var _enlace := PacketPeerUDP.new()
var _nombre: String


func _init(nombre: String, puerto := BuscadorPartidas.PUERTO) -> void:
	_nombre = nombre
	_enlace.bind(puerto)


func actualizar() -> void:
	while _enlace.get_available_packet_count() > 0:
		var pregunta := _enlace.get_packet().get_string_from_utf8()
		if pregunta == BuscadorPartidas.PREGUNTA:
			_enlace.set_dest_address(_enlace.get_packet_ip(), _enlace.get_packet_port())
			_enlace.put_packet((BuscadorPartidas.RESPUESTA + _nombre).to_utf8_buffer())


func cerrar() -> void:
	_enlace.close()
