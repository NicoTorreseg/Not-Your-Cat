class_name Relator
extends Node
## Lo que interrumpe el juego para contar algo: los suenos de la guarida y las conversaciones de
## la historia.

signal desperto
## Era el ultimo sueno de esta vida.
signal desperto_en_otra(clave_vida: String)

const CAMA_GUARIDA := &"guarida"
const TITULO := "juego.titulo"
## A que altura tiene los ojos cada uno, para la camara.
const OJOS: Dictionary[Tipos.Clase, float] = {
	Tipos.Clase.GATO: 0.3, Tipos.Clase.PERRO: 0.62, Tipos.Clase.VECINO: 1.5
}

## Cuanto se aleja la camara: a un perro grande hay que darle mas lugar.
const AIRE: Dictionary[Tipos.Clase, float] = {
	Tipos.Clase.GATO: 1.0, Tipos.Clase.PERRO: 2.1, Tipos.Clase.VECINO: 1.9
}

var sonando := false
var hablando := false
var _cuaderno: Cuaderno
var _pantalla: PantallaJuego
var _simulacion: Simulacion
var _gato: Gato
var _fuente: FuenteIntencion
var _cuadro: Cuadro
var _encima := PantallaHistoria.new()
var _camara := CamaraEscena.new()
## Con quien habla el gato en esta conversacion.
var _con := 0


func _init(cuaderno: Cuaderno, pantalla: PantallaJuego) -> void:
	_cuaderno = cuaderno
	_pantalla = pantalla


## Suma la historia de esta vida, si tiene. Sin esto, solo cuenta los suenos.
func contar(simulacion: Simulacion, gato: Gato, misiones: Array[DatosMision]) -> void:
	_simulacion = simulacion
	_gato = gato
	var estado := _cuaderno.progreso.historia
	simulacion.contar(estado, misiones, gato)
	add_child(_camara)
	_pantalla.add_child(_encima)
	_encima.conocer(simulacion.zona.plano)
	_encima.dar_mapa(estado.tiene("mapa"))
	_encima.habla.connect(_mostrar_a)
	_encima.termino_dialogo.connect(_al_terminar_dialogo)
	var historia := simulacion.historia
	historia.empezo.connect(_al_empezar_paso)
	historia.converso.connect(_conversar)
	historia.gano.connect(_al_ganar)
	historia.avanzo.connect(_al_avanzar)
	historia.termino_mision.connect(_al_terminar_mision)
	if not estado.empezada():
		_encima.abrir_los_ojos()
	historia.arrancar.call_deferred()


## Se llama en cada paso. Devuelve adonde hay que ir, lo mas cerca primero.
func paso(cuadro: Cuadro, propia: FotoActor) -> Array[Vector3]:
	_cuadro = cuadro
	if _simulacion == null:
		return []
	_simulacion.historia.paso(propia)
	var metas := _simulacion.historia.metas(propia)
	_encima.actualizar(propia, cuadro, metas)
	return metas


func dormir(donde: StringName) -> void:
	if donde != CAMA_GUARIDA or sonando:
		return
	_cuaderno.guardar()
	var sueno := _cuaderno.proximo_sueno()
	if sueno == null:
		_pantalla.avisar("aviso.dormiste", "aviso.dormiste.detalle")
		return
	sonando = true
	await _sonar(sueno)


func _sonar(sueno: DatosSueno) -> void:
	var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
	add_child(escena)
	await _pantalla.contar_sueno(sueno.titulo, sueno.lineas)
	var despierta_en := Catalogo.vidas[_cuaderno.clave_vida()].despierta_en
	if _cuaderno.sueno_visto() and Catalogo.vidas.has(despierta_en):
		desperto_en_otra.emit(despierta_en)
		return
	escena.queue_free()
	sonando = false
	desperto.emit()


func _al_empezar_paso(paso_nuevo: DatosPaso) -> void:
	if paso_nuevo.tipo != DatosPaso.Tipo.HABLAR:
		_pedir(paso_nuevo)
	var estado := _cuaderno.progreso.historia
	if estado.paso == 0 and estado.mision > 0:
		_encima.titular(Catalogo.misiones_de(_cuaderno.clave_vida())[estado.mision].nombre)


func _pedir(cual: DatosPaso) -> void:
	var hechos := _cuaderno.progreso.historia.marcados.size()
	_encima.pedir(cual.cartel, hechos, cual.lugares.size())


func _al_avanzar() -> void:
	_cuaderno.guardar()
	var ahora := _simulacion.historia.paso_actual()
	if ahora == null:
		_encima.pedir("")
	elif ahora.tipo == DatosPaso.Tipo.MARCAR:
		_pedir(ahora)


func _al_ganar(que: String) -> void:
	_encima.dar_mapa(_cuaderno.progreso.historia.tiene("mapa"))
	var clave := DatosPaso.aviso_de(que)
	_pantalla.avisar(clave, clave + ".detalle")


func _al_terminar_mision(_mision: DatosMision) -> void:
	if _cuaderno.progreso.historia.mision == 1:
		_encima.titular(TITULO, true)


func _conversar(clave: String) -> void:
	var dialogo := Catalogo.dialogos[clave]
	_con = _gato.numero
	for quien in dialogo.quienes:
		if _simulacion.director.numero_de(quien) != _gato.numero:
			_con = _simulacion.director.numero_de(quien)
			break
	hablando = true
	# Un paso, para que esten todos en su lugar, y despues del titulo si hay uno.
	_fuente = _gato.fuente
	_gato.fuente = FuenteIntencion.new()
	_pantalla.ocupar(true)
	for i in 3:
		await get_tree().physics_frame
	if _encima.titulando:
		await _encima.termino_titulo
	_encima.conversar(dialogo)


func _mostrar_a(quien: String) -> void:
	var numero := _simulacion.director.numero_de(quien)
	var otro := _con if numero == _gato.numero else _gato.numero
	var foto := _cuadro.actor(numero) if _cuadro != null else null
	var clase := foto.clase if foto != null else Tipos.Clase.GATO
	_camara.encuadrar(_ojos(numero), _ojos(otro), AIRE[clase])


func _ojos(numero: int) -> Vector3:
	var foto := _cuadro.actor(numero) if _cuadro != null else null
	if foto == null:
		return _gato.global_position + Vector3.UP * OJOS[Tipos.Clase.GATO]
	return foto.posicion + Vector3.UP * OJOS[foto.clase]


func _al_terminar_dialogo() -> void:
	hablando = false
	_gato.fuente = _fuente
	_pantalla.ocupar(false)
	desperto.emit()
	_simulacion.historia.seguir()
