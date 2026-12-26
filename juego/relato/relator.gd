class_name Relator
extends Node
## Lleva la historia a la pantalla: que hay que hacer, donde, las conversaciones y los premios.
## Tambien los suenos, que son la historia de las vidas que no tienen misiones.

signal desperto
## Era el ultimo sueno de esta vida, o termino su historia.
signal desperto_en_otra(clave_vida: String)

const TITULO := "juego.titulo"
const ELEGIR := "mision.elegir"
const CON_ARO: Array[DatosPaso.Tipo] = [
	DatosPaso.Tipo.LLEGAR,
	DatosPaso.Tipo.TRAER,
	DatosPaso.Tipo.RECORRER,
	DatosPaso.Tipo.SIGILO,
	DatosPaso.Tipo.ABRIR,
	DatosPaso.Tipo.PEDIR,
	DatosPaso.Tipo.DECIDIR,
]
## Lo que no se entiende con ir hasta la huella se dice en grande al empezar.
const SE_EXPLICA: Array[DatosPaso.Tipo] = [
	DatosPaso.Tipo.DISTRAER,
	DatosPaso.Tipo.SIGILO,
	DatosPaso.Tipo.ABRIR,
	DatosPaso.Tipo.PEDIR,
	DatosPaso.Tipo.LOGRAR,
	DatosPaso.Tipo.DECIDIR,
	DatosPaso.Tipo.DUELO,
]
## Cada poste suena un poco mas agudo que el anterior.
const SUBE_EL_TONO := 0.06

var _cuaderno: Cuaderno
var _pantalla: PantallaJuego
var _historia: Historia
var _zona: Zona
var _suenos: Suenos
var _conversacion: Conversacion
var _album: AlbumFoto
var _encima := PantallaHistoria.new()
var _pistas := Pistas.new()
var _logro := AudioStreamPlayer.new()
var _foto := FotoActor.new()


func _init(cuaderno: Cuaderno, pantalla: PantallaJuego) -> void:
	_cuaderno = cuaderno
	_pantalla = pantalla
	_suenos = Suenos.new(cuaderno, pantalla)
	_suenos.desperto.connect(desperto.emit)
	_suenos.desperto_en_otra.connect(desperto_en_otra.emit)
	add_child(_suenos)
	_logro.stream = load("res://sonidos/logro.wav")
	add_child(_logro)


## Suma la historia de esta vida, si tiene. Sin esto, solo cuenta los suenos.
func contar(historia: Historia, director: Director, zona: Zona, gato: Gato) -> void:
	_historia = historia
	_zona = zona
	_pantalla.add_child(_encima)
	add_child(_pistas)
	_conversacion = Conversacion.new(historia, director, gato)
	_conversacion.mostrar_en(_pantalla, _encima)
	add_child(_conversacion)
	_album = AlbumFoto.new(_cuaderno.progreso, _encima)
	add_child(_album)
	historia.ordeno.connect(_album.cumplir)
	var estado := _cuaderno.progreso.historia
	_encima.conocer(zona.plano)
	_encima.dar_mapa(estado.tiene("mapa"))
	_conversacion.termino.connect(desperto.emit)
	historia.empezo.connect(_al_empezar_paso)
	historia.gano.connect(_al_ganar)
	historia.avanzo.connect(_al_avanzar)
	historia.termino_mision.connect(_al_terminar_mision)
	historia.hay_que_elegir.connect(_al_tener_que_elegir)
	if not estado.empezada():
		_encima.abrir_los_ojos()
	historia.arrancar.call_deferred()


## Se llama en cada paso.
func paso(cuadro: Cuadro, propia: FotoActor) -> void:
	if _historia == null:
		return
	_foto = propia
	_conversacion.cuadro = cuadro
	_historia.paso(propia, cuadro)
	var metas := _historia.metas(propia)
	_encima.actualizar(propia, cuadro, metas)
	var regla := _historia.regla()
	if regla != null:
		_encima.medir(regla.pestillo(), regla.alerta())
	else:
		_encima.medir(null, -1.0)
	_marcar(metas)


## Mientras suena, el mundo se frena.
func sonando() -> bool:
	return _suenos.sonando


func dormir(donde: StringName) -> void:
	_suenos.dormir(donde)


## Con el pescado en la boca y Hana adelante, soltar es darselo.
func uso(comun: Tipos.Uso) -> Tipos.Uso:
	if comun == Tipos.Uso.SOLTAR and _historia != null and _historia.regla() != null:
		return Tipos.Uso.DAR if _historia.regla().puede_dar(_foto) else comun
	return comun


func _marcar(metas: Array[Vector3]) -> void:
	_pistas.senalar(metas)
	var ahora := _historia.paso_actual()
	var con_aro := ahora == null or ahora.tipo in CON_ARO
	if metas.is_empty() or not con_aro:
		_pistas.sin_marca()
	else:
		_pistas.marcar(metas[0])


func _al_empezar_paso(paso_nuevo: DatosPaso) -> void:
	if paso_nuevo.ayuda.is_empty():
		_pistas.sin_subida()
	else:
		_pistas.mostrar_subida(_zona.lugar(paso_nuevo.ayuda))
	if paso_nuevo.tipo != DatosPaso.Tipo.HABLAR:
		_pedir()
	if paso_nuevo.tipo in SE_EXPLICA:
		_pantalla.avisar(paso_nuevo.cartel)
	var estado := _cuaderno.progreso.historia
	if estado.paso == 0 and estado.mision > 0:
		_encima.titular(_historia.mision_actual().nombre)


func _pedir() -> void:
	var cuenta := _historia.regla().cuenta()
	_encima.pedir(_historia.paso_actual().cartel, cuenta.x, cuenta.y)


func _al_avanzar() -> void:
	_cuaderno.guardar()
	if _historia.regla() == null:
		if _historia.termino():
			_encima.pedir("")
		return
	_pedir()
	var hechos := _historia.regla().cuenta().x
	if hechos > 0:
		_logro.pitch_scale = 1.0 + SUBE_EL_TONO * hechos
		_logro.play()


func _al_ganar(que: String) -> void:
	_encima.dar_mapa(_cuaderno.progreso.historia.tiene("mapa"))
	var clave := DatosPaso.aviso_de(que)
	_pantalla.avisar(clave, clave + ".detalle")


func _al_tener_que_elegir(_cuales: Array[DatosMision]) -> void:
	_pistas.sin_subida()
	_encima.pedir(ELEGIR)


func _al_terminar_mision(mision: DatosMision) -> void:
	if mision.clave == "corre":
		_encima.titular(TITULO, true)
	elif _historia.termino():
		_terminar_la_vida()


## Despierta en otro lado, y algo de esta vida queda en la que sigue.
func _terminar_la_vida() -> void:
	_cuaderno.guardar()
	var sigue := Catalogo.vidas[_cuaderno.clave_vida()].despierta_en
	if not sigue.is_empty():
		Herencia.dejar(_cuaderno.progreso, sigue)
		desperto_en_otra.emit(sigue)
