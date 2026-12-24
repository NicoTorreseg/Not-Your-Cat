class_name TransporteWifi
extends Transporte
## Mensajes entre celulares de la misma red, sin servidor ni cuentas.

const PUERTO := 24810
const INVITADOS := 3

var _enlace := ENetMultiplayerPeer.new()
var _anfitrion := false


static func crear_partida(puerto := PUERTO) -> TransporteWifi:
	var nuevo := TransporteWifi.new()
	nuevo._anfitrion = true
	if nuevo._enlace.create_server(puerto, INVITADOS) != OK:
		return null
	nuevo._escuchar()
	return nuevo


static func unirse(direccion: String, puerto := PUERTO) -> TransporteWifi:
	var nuevo := TransporteWifi.new()
	if nuevo._enlace.create_client(direccion, puerto) != OK:
		return null
	nuevo._escuchar()
	return nuevo


func es_anfitrion() -> bool:
	return _anfitrion


func actualizar() -> void:
	if _enlace.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		return
	_enlace.poll()
	while _enlace.get_available_packet_count() > 0:
		var quien := _enlace.get_packet_peer()
		llego.emit(quien, _enlace.get_packet())


func enviar(a_quien: int, datos: PackedByteArray, seguro: bool) -> void:
	if _enlace.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	_enlace.set_target_peer(a_quien)
	_enlace.transfer_mode = (
		MultiplayerPeer.TRANSFER_MODE_RELIABLE
		if seguro
		else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	)
	_enlace.put_packet(datos)


func cerrar() -> void:
	_enlace.close()


func _escuchar() -> void:
	_enlace.peer_connected.connect(entro.emit)
	_enlace.peer_disconnected.connect(salio.emit)
