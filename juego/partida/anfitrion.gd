class_name Anfitrion
extends RefCounted
## El celular que decide: suma un gato por invitado, usa sus controles y les manda lo que paso.

signal llego_invitado
signal ropa_de(numero: int, pelaje: String, accesorio: String)
signal se_fue_invitado(numero: int)

const PASOS_ENTRE_CUADROS := 3
## Cada tanto van todos los objetos, por si se perdio el ultimo movimiento de alguno.
const PASOS_ENTRE_REPASOS := 120

var _transporte: Transporte
var _simulacion: Simulacion
var _vida: String
var _gatos: Dictionary[int, Gato] = {}
var _ropa: Dictionary[int, Array] = {}
var _movidos: Dictionary[int, FotoObjeto] = {}


func _init(transporte: Transporte, simulacion: Simulacion, vida: String) -> void:
	_transporte = transporte
	_simulacion = simulacion
	_vida = vida
	_transporte.llego.connect(_al_llegar)
	_transporte.salio.connect(_al_salir)


func antes_del_paso() -> void:
	_transporte.actualizar()


func despues_del_paso(cuadro: Cuadro) -> void:
	for foto in cuadro.objetos:
		_movidos[foto.numero] = foto
	if _gatos.is_empty():
		return
	if not cuadro.hechos.is_empty():
		_transporte.enviar(Transporte.TODOS, Mensaje.con_hechos(cuadro.hechos), true)
	if cuadro.paso % PASOS_ENTRE_REPASOS == 0:
		for foto in _simulacion.zona.todos_los_objetos():
			_movidos[foto.numero] = foto
	if cuadro.paso % PASOS_ENTRE_CUADROS == 0:
		_mandar_cuadro(cuadro)


func anunciar_ropa(pelaje: String, accesorio: String, numero: int) -> void:
	_ropa[numero] = [pelaje, accesorio]
	var datos := {"numero": numero, "pelaje": pelaje, "accesorio": accesorio}
	_transporte.enviar(Transporte.TODOS, Mensaje.con_datos(Mensaje.Tipo.ROPA, datos), true)


func _mandar_cuadro(cuadro: Cuadro) -> void:
	var paquete := Cuadro.new()
	paquete.paso = cuadro.paso
	paquete.actores = cuadro.actores
	paquete.objetos.assign(_movidos.values())
	_movidos.clear()
	for quien in _gatos:
		var fuente := _gatos[quien].fuente as FuenteRed
		_transporte.enviar(quien, Mensaje.con_cuadro(fuente.ultimo_usado, paquete), false)


func _al_llegar(quien: int, datos: PackedByteArray) -> void:
	var mensaje := Mensaje.leer(datos)
	if mensaje == null:
		return
	if mensaje.tipo == Mensaje.Tipo.HOLA and not _gatos.has(quien):
		_recibir_invitado(quien, mensaje.datos_variados())
	elif not _gatos.has(quien):
		return
	elif mensaje.tipo == Mensaje.Tipo.CONTROLES:
		(_gatos[quien].fuente as FuenteRed).recibir(mensaje.controles())
	elif mensaje.tipo == Mensaje.Tipo.ROPA:
		_cambiar_ropa(_gatos[quien].numero, mensaje.datos_variados())


func _recibir_invitado(quien: int, saludo: Dictionary) -> void:
	if saludo.get("version") != Mensaje.VERSION:
		var motivo := {"motivo": "Los dos celulares necesitan la misma versión del juego"}
		_transporte.enviar(quien, Mensaje.con_datos(Mensaje.Tipo.RECHAZO, motivo), true)
		return
	var gato := _simulacion.agregar_gato(FuenteRed.new())
	_gatos[quien] = gato
	var bienvenida := {"vida": _vida, "numero": gato.numero, "ropa": _ropa.duplicate()}
	_transporte.enviar(quien, Mensaje.con_datos(Mensaje.Tipo.BIENVENIDA, bienvenida), true)
	for foto in _simulacion.zona.todos_los_objetos():
		_movidos[foto.numero] = foto
	_cambiar_ropa(gato.numero, saludo)
	llego_invitado.emit()


func _cambiar_ropa(numero: int, datos: Dictionary) -> void:
	var pelaje := str(datos.get("pelaje", ""))
	if not Catalogo.pelajes.has(pelaje):
		pelaje = Catalogo.vidas[_vida].pelaje
	var accesorio := str(datos.get("accesorio", ""))
	anunciar_ropa(pelaje, accesorio, numero)
	ropa_de.emit(numero, pelaje, accesorio)


func _al_salir(quien: int) -> void:
	if not _gatos.has(quien):
		return
	var numero := _gatos[quien].numero
	_simulacion.quitar_gato(_gatos[quien])
	_gatos.erase(quien)
	_ropa.erase(numero)
	se_fue_invitado.emit(numero)
