class_name Historia
extends RefCounted
## Lleva la historia: mira donde esta el gato y que hace, y cuando se cumple un paso empieza el
## que sigue. No manda sobre nadie: avisa, y otros mueven a los perros o muestran el texto.

signal empezo(paso: DatosPaso)
signal ordeno(orden: PackedStringArray)
signal converso(dialogo: String)
signal gano(que: String)
signal termino_mision(mision: DatosMision)
## Hay varias historias para seguir.
signal hay_que_elegir(cuales: Array[DatosMision])
signal avanzo

## Donde despierta si todavia no eligio como seguir.
const REFUGIO := "Refugio"
const CERCA_DE_ELEGIR := 2.2

var estado: EstadoHistoria
## Convierte un nombre en numero de actor. La pone quien arma la partida.
var numero_de := Callable()
## Si alguien muestra las conversaciones, cada uno se acomoda recien con la pantalla a oscuras.
var hay_telon := false
var _misiones: Array[DatosMision] = []
var _zona: Zona
var _regla: ReglaPaso
var _estaba_atrapado := false
var _esperando := false


func _init(misiones: Array[DatosMision], zona: Zona, guardado: EstadoHistoria) -> void:
	_misiones = misiones
	_zona = zona
	estado = guardado


func termino() -> bool:
	return estado.mision >= _misiones.size()


## Null si ya termino o si todavia no eligio como seguir.
func paso_actual() -> DatosPaso:
	return null if termino() or estado.eligiendo else mision_actual().pasos[estado.paso]


func mision_actual() -> DatosMision:
	return null if termino() else _misiones[estado.mision]


## Como se cumple el paso de ahora; null si no hay nada que hacer.
func regla() -> ReglaPaso:
	return null if _esperando else _regla


## Al empezar o al retomar: pone a cada uno en su lugar y sigue desde el paso guardado.
func arrancar() -> void:
	for mision in _misiones:
		if mision.clave in estado.hechas:
			mandar(mision.despues)
	if termino():
		return
	if estado.eligiendo:
		ordeno.emit(PackedStringArray(["gato", "en", REFUGIO]))
		hay_que_elegir.emit(opciones())
		return
	for i in estado.paso:
		mandar(mision_actual().pasos[i].ordenes)
	if not paso_actual().desde.is_empty():
		ordeno.emit(PackedStringArray(["gato", "en", paso_actual().desde]))
	_empezar()


func paso(gato: FotoActor, cuadro: Cuadro) -> void:
	if estado.eligiendo:
		_mirar_que_elige(gato)
	if _regla == null or _esperando:
		return
	var atrapado := gato.movimiento == Tipos.Movimiento.ATRAPADO
	if _estaba_atrapado and not atrapado:
		_regla.reiniciar()
		preparar_escena()
	_estaba_atrapado = atrapado
	if atrapado:
		return
	var antes := estado.marcados.size()
	var cumplio := _regla.cumplio(Momento.crear(gato, cuadro, numero_de))
	mandar(_regla.pedidos)
	_regla.pedidos.clear()
	if estado.marcados.size() > antes:
		avanzo.emit()
	if cumplio:
		_avanzar()


## La conversacion termino, o la salteo.
func seguir() -> void:
	if _esperando:
		_esperando = false
		_avanzar()


## Da por hecho el paso de ahora, sin jugarlo. Lo usan las pruebas.
func saltear() -> void:
	_esperando = false
	_avanzar()
	_esperando = false


## Pone a cada uno donde lo pide el paso de ahora.
func preparar_escena() -> void:
	var cual := paso_actual()
	if not cual.desde.is_empty():
		ordeno.emit(PackedStringArray(["gato", "vuelve_a", cual.desde]))
	mandar(cual.ordenes)


func mandar(ordenes: Array[PackedStringArray]) -> void:
	for escrita in ordenes:
		var orden := estado.cumple(escrita)
		if not orden.is_empty():
			ordeno.emit(orden)


## Adonde hay que ir ahora, lo mas cerca primero.
func metas(gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	if estado.eligiendo:
		for mision in opciones():
			puntos.append(_zona.lugar(mision.comienza).origin)
	elif _regla != null and not _esperando:
		puntos = _regla.metas(gato)
	puntos.sort_custom(
		func(a: Vector3, b: Vector3) -> bool:
			return a.distance_to(gato.posicion) < b.distance_to(gato.posicion)
	)
	return puntos


## Las que faltan de las que pueden venir despues de la ultima que termino.
func opciones() -> Array[DatosMision]:
	return _misiones.filter(
		func(otra: DatosMision) -> bool:
			return otra.clave in mision_actual().sigue and not otra.clave in estado.hechas
	)


func _mirar_que_elige(gato: FotoActor) -> void:
	for mision in opciones():
		if _zona.lugar(mision.comienza).origin.distance_to(gato.posicion) < CERCA_DE_ELEGIR:
			estado.eligiendo = false
			estado.mision = _misiones.find(mision)
			avanzo.emit()
			_empezar()
			return


func _empezar() -> void:
	var ahora := paso_actual()
	_regla = null
	if ahora.tipo != DatosPaso.Tipo.HABLAR:
		_regla = Reglamento.para(ahora, _zona, estado)
	if _regla != null or not hay_telon:
		preparar_escena()
	empezo.emit(ahora)
	if ahora.tipo == DatosPaso.Tipo.HABLAR:
		_esperando = true
		converso.emit(estado.completar(ahora.dialogo))


func _avanzar() -> void:
	var terminado := paso_actual()
	if not terminado.gana.is_empty() and not estado.tiene(terminado.gana):
		estado.ganado.append(terminado.gana)
		gano.emit(terminado.gana)
	if estado.avanzar(mision_actual().pasos.size()):
		_terminar_mision()
	avanzo.emit()
	if not termino() and not estado.eligiendo:
		_empezar()


func _terminar_mision() -> void:
	var hecha := mision_actual()
	estado.terminar(hecha.clave)
	mandar(hecha.despues)
	_regla = null
	var faltan := opciones()
	if faltan.is_empty():
		estado.mision = _misiones.size()
	elif hecha.elige:
		estado.eligiendo = true
	else:
		estado.mision = _misiones.find(faltan[0])
	termino_mision.emit(hecha)
	if estado.eligiendo:
		hay_que_elegir.emit(faltan)
