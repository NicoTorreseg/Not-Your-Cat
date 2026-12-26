class_name Historia
extends RefCounted
## Lleva la historia: mira donde esta el gato y que hace, y cuando se cumple un paso empieza el
## que sigue. No manda sobre nadie: avisa, y otros mueven a los perros o muestran el texto.

signal empezo(paso: DatosPaso)
signal ordeno(orden: PackedStringArray)
signal converso(dialogo: String)
signal gano(que: String)
signal termino_mision(mision: DatosMision)
signal avanzo

const ZARPAZO_VALE := Tipos.Accion.ZARPAZO

var estado: EstadoHistoria
var _misiones: Array[DatosMision] = []
var _zona: Zona
var _estaba_atrapado := false
var _esperando := false


func _init(misiones: Array[DatosMision], zona: Zona, guardado: EstadoHistoria) -> void:
	_misiones = misiones
	_zona = zona
	estado = guardado


func termino() -> bool:
	return estado.mision >= _misiones.size()


func paso_actual() -> DatosPaso:
	return null if termino() else _misiones[estado.mision].pasos[estado.paso]


## Al empezar o al retomar: pone a cada uno en su lugar y sigue desde el paso guardado.
func arrancar() -> void:
	if termino():
		return
	var pasos := _misiones[estado.mision].pasos
	for i in estado.paso:
		_ordenar(pasos[i])
	if not paso_actual().desde.is_empty():
		ordeno.emit(PackedStringArray(["gato", "en", paso_actual().desde]))
	_empezar()


func paso(gato: FotoActor) -> void:
	if termino() or _esperando:
		return
	var ahora := paso_actual()
	var atrapado := gato.movimiento == Tipos.Movimiento.ATRAPADO
	if _estaba_atrapado and not atrapado:
		_ordenar(ahora)
	_estaba_atrapado = atrapado
	if not atrapado and _cumplio(ahora, gato):
		_avanzar()


## La conversacion termino, o la salteo.
func seguir() -> void:
	if _esperando:
		_esperando = false
		_avanzar()


## Adonde hay que ir ahora, lo mas cerca primero. Si hay que traer algo, primero donde esta eso.
func metas(gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	if termino() or _esperando:
		return puntos
	var ahora := paso_actual()
	if not ahora.objeto.is_empty() and not _lo_lleva(ahora, gato):
		return [_zona.objeto_cerca(ahora.objeto, gato.posicion).global_position]
	for lugar in _faltan(ahora):
		puntos.append(_zona.lugar(lugar).origin)
	puntos.sort_custom(
		func(a: Vector3, b: Vector3) -> bool:
			return a.distance_to(gato.posicion) < b.distance_to(gato.posicion)
	)
	return puntos


func _empezar() -> void:
	var ahora := paso_actual()
	_ordenar(ahora)
	empezo.emit(ahora)
	if ahora.tipo == DatosPaso.Tipo.HABLAR:
		_esperando = true
		converso.emit(ahora.dialogo)


func _ordenar(cual: DatosPaso) -> void:
	if not cual.desde.is_empty():
		ordeno.emit(PackedStringArray(["gato", "vuelve_a", cual.desde]))
	for orden in cual.ordenes:
		ordeno.emit(orden)


func _faltan(ahora: DatosPaso) -> PackedStringArray:
	var faltan := PackedStringArray()
	for lugar in ahora.lugares:
		if not lugar in estado.marcados:
			faltan.append(lugar)
	return faltan


func _cumplio(ahora: DatosPaso, gato: FotoActor) -> bool:
	match ahora.tipo:
		DatosPaso.Tipo.LLEGAR:
			var pisa := gato.movimiento == Tipos.Movimiento.SUELO
			return pisa and _cerca(ahora.lugares[0], gato.posicion, ahora.radio)
		DatosPaso.Tipo.TRAER:
			return _lo_lleva(ahora, gato) and _cerca(ahora.lugares[0], gato.posicion, ahora.radio)
		DatosPaso.Tipo.DAR:
			return _lo_dejo(ahora, gato)
		DatosPaso.Tipo.MARCAR:
			return _marco_todo(ahora, gato)
	return false


func _lo_lleva(ahora: DatosPaso, gato: FotoActor) -> bool:
	var cosa := _zona.objeto_numero(gato.carga)
	return cosa != null and cosa.nombre == ahora.objeto


## Lo solto, y quedo cerca de quien lo esperaba.
func _lo_dejo(ahora: DatosPaso, gato: FotoActor) -> bool:
	if _lo_lleva(ahora, gato):
		return false
	var cosa := _zona.objeto_cerca(ahora.objeto, _zona.lugar(ahora.lugares[0]).origin)
	return _cerca(ahora.lugares[0], cosa.global_position, ahora.radio)


## Si lo que lleva es para darselo a alguien que tiene adelante.
func puede_dar(gato: FotoActor) -> bool:
	var ahora := paso_actual()
	if _esperando or ahora == null or ahora.tipo != DatosPaso.Tipo.DAR:
		return false
	return _lo_lleva(ahora, gato) and _cerca(ahora.lugares[0], gato.posicion, ahora.radio)


func _marco_todo(ahora: DatosPaso, gato: FotoActor) -> bool:
	if gato.accion == ZARPAZO_VALE:
		for lugar in _faltan(ahora):
			if _cerca(lugar, gato.posicion, ahora.radio):
				estado.marcar(lugar)
				avanzo.emit()
	return _faltan(ahora).is_empty()


func _cerca(lugar: String, punto: Vector3, radio: float) -> bool:
	return _zona.lugar(lugar).origin.distance_to(punto) < radio


func _avanzar() -> void:
	var terminado := paso_actual()
	var mision := _misiones[estado.mision]
	if not terminado.gana.is_empty() and not estado.tiene(terminado.gana):
		estado.ganado.append(terminado.gana)
		gano.emit(terminado.gana)
	if estado.avanzar(mision.pasos.size()):
		termino_mision.emit(mision)
	avanzo.emit()
	if not termino():
		_empezar()
