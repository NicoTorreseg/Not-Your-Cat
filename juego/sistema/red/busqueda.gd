class_name Busqueda
extends RefCounted
## Buscar partidas en el wifi y entrar a una. Avisa cuando la otra dijo que si, o por que no.

signal encontradas(partidas: Dictionary[String, String])
signal listo(bienvenida: Dictionary, transporte: Transporte)
signal fallo(motivo: String)

var _buscador: BuscadorPartidas
var _encuentro: Encuentro
var _transporte: Transporte
var _partidas: Dictionary[String, String] = {}


func actualizar(delta: float) -> void:
	if _buscador != null:
		_buscador.actualizar()
	if _encuentro != null:
		_encuentro.actualizar(delta)


func buscar() -> void:
	dejar()
	_partidas.clear()
	_buscador = BuscadorPartidas.new()
	_buscador.encontro.connect(_al_encontrar)
	_buscador.empezar()


func unirse(direccion: String, progreso: Progreso) -> void:
	dejar()
	_transporte = TransporteWifi.unirse(direccion)
	if _transporte == null:
		fallo.emit("No se pudo entrar a la partida")
		return
	_encuentro = Encuentro.new(_transporte, progreso.pelaje, progreso.accesorio)
	_encuentro.listo.connect(_al_entrar)
	_encuentro.fallo.connect(_al_fallar)


func dejar() -> void:
	if _buscador != null:
		_buscador.cerrar()
		_buscador = null
	if _transporte != null:
		_transporte.cerrar()
	_transporte = null
	_encuentro = null


func _al_encontrar(direccion: String, nombre: String) -> void:
	_partidas[direccion] = nombre
	encontradas.emit(_partidas)


func _al_entrar(bienvenida: Dictionary) -> void:
	_encuentro = null
	var vida := str(bienvenida.get("vida", ""))
	if not Catalogo.vidas.has(vida) or not bienvenida.get("numero") is int:
		_al_fallar("La otra partida mandó datos que no se entienden")
		return
	var conectado := _transporte
	# Desde aca lo cierra la partida que lo recibe.
	_transporte = null
	listo.emit(bienvenida, conectado)


func _al_fallar(motivo: String) -> void:
	dejar()
	fallo.emit(motivo)
