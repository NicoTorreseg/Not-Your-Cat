class_name BuscadorPartidas
extends RefCounted
## Encuentra partidas en el mismo wifi. Pregunta una por una a las direcciones de la red
## propia, porque muchos celulares ignoran los mensajes enviados a todos a la vez.

signal encontro(direccion: String, nombre: String)

const PUERTO := 24811
const PREGUNTA := "NotYourCat?1"
const RESPUESTA := "NotYourCat!1 "
const POR_VEZ := 32
const LARGO_NOMBRE := 24

var _enlace := PacketPeerUDP.new()
var _faltan: Array[String] = []
var _puerto: int


func _init(puerto := PUERTO) -> void:
	_puerto = puerto


func empezar() -> void:
	_enlace.bind(0)
	_faltan = _vecindario()


## Pregunta de a tandas para no ahogar al router, y junta las respuestas.
func actualizar() -> void:
	for i in mini(POR_VEZ, _faltan.size()):
		_enlace.set_dest_address(_faltan.pop_back(), _puerto)
		_enlace.put_packet(PREGUNTA.to_utf8_buffer())
	while _enlace.get_available_packet_count() > 0:
		var texto := _enlace.get_packet().get_string_from_utf8()
		if texto.begins_with(RESPUESTA):
			var nombre := texto.trim_prefix(RESPUESTA).left(LARGO_NOMBRE)
			encontro.emit(_enlace.get_packet_ip(), nombre)


func termino_de_preguntar() -> bool:
	return _faltan.is_empty()


func cerrar() -> void:
	_enlace.close()


static func _vecindario() -> Array[String]:
	var direcciones: Array[String] = ["127.0.0.1"]
	for propia in IP.get_local_addresses():
		if not _es_de_casa(propia):
			continue
		var red := propia.substr(0, propia.rfind(".") + 1)
		for i in range(1, 255):
			var candidata := red + str(i)
			if candidata != propia and candidata not in direcciones:
				direcciones.append(candidata)
	return direcciones


static func _es_de_casa(direccion: String) -> bool:
	if direccion.begins_with("192.168.") or direccion.begins_with("10."):
		return true
	var partes := direccion.split(".")
	return partes.size() == 4 and partes[0] == "172" and int(partes[1]) in range(16, 32)
