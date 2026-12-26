class_name Relator
extends Node
## Lleva la historia a la pantalla: que hay que hacer, donde, las conversaciones y los premios.
## Tambien los suenos, que son la historia de las vidas que no tienen misiones.

signal desperto
## Era el ultimo sueno de esta vida.
signal desperto_en_otra(clave_vida: String)

const TITULO := "juego.titulo"
## Cada poste suena un poco mas agudo que el anterior.
const SUBE_EL_TONO := 0.06
const CON_ARO: Array[DatosPaso.Tipo] = [DatosPaso.Tipo.LLEGAR, DatosPaso.Tipo.TRAER]

var _cuaderno: Cuaderno
var _pantalla: PantallaJuego
var _historia: Historia
var _zona: Zona
var _suenos: Suenos
var _conversacion: Conversacion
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
	_conversacion = Conversacion.new(director, gato, _pantalla, _encima)
	add_child(_conversacion)
	var estado := _cuaderno.progreso.historia
	_encima.conocer(zona.plano)
	_encima.dar_mapa(estado.tiene("mapa"))
	_conversacion.termino.connect(desperto.emit)
	_conversacion.termino.connect(historia.seguir)
	historia.empezo.connect(_al_empezar_paso)
	historia.converso.connect(_conversacion.empezar)
	historia.gano.connect(_al_ganar)
	historia.avanzo.connect(_al_avanzar)
	historia.termino_mision.connect(_al_terminar_mision)
	if not estado.empezada():
		_encima.abrir_los_ojos()
	historia.arrancar.call_deferred()


## Se llama en cada paso. Devuelve adonde hay que ir, lo mas cerca primero.
func paso(cuadro: Cuadro, propia: FotoActor) -> Array[Vector3]:
	if _historia == null:
		return []
	_foto = propia
	_conversacion.cuadro = cuadro
	_historia.paso(propia)
	var metas := _historia.metas(propia)
	_encima.actualizar(propia, cuadro, metas)
	_marcar(metas)
	return metas


## Mientras suena, el mundo se frena.
func sonando() -> bool:
	return _suenos.sonando


func dormir(donde: StringName) -> void:
	_suenos.dormir(donde)


## Con el pescado en la boca y Hana adelante, soltar es darselo.
func uso(comun: Tipos.Uso) -> Tipos.Uso:
	if _historia != null and comun == Tipos.Uso.SOLTAR:
		return Tipos.Uso.DAR if _historia.puede_dar(_foto) else comun
	return comun


func _marcar(metas: Array[Vector3]) -> void:
	var ahora := _historia.paso_actual()
	if metas.is_empty() or ahora == null or not ahora.tipo in CON_ARO:
		_pistas.sin_marca()
	else:
		_pistas.marcar(metas[0])


func _al_empezar_paso(paso_nuevo: DatosPaso) -> void:
	if paso_nuevo.ayuda.is_empty():
		_pistas.sin_subida()
	else:
		_pistas.mostrar_subida(_zona.lugar(paso_nuevo.ayuda))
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
	var ahora := _historia.paso_actual()
	if ahora == null:
		_encima.pedir("")
	elif ahora.tipo == DatosPaso.Tipo.MARCAR:
		_pedir(ahora)
		var hechos := _cuaderno.progreso.historia.marcados.size()
		if hechos > 0:
			_logro.pitch_scale = 1.0 + SUBE_EL_TONO * hechos
			_logro.play()


func _al_ganar(que: String) -> void:
	_encima.dar_mapa(_cuaderno.progreso.historia.tiene("mapa"))
	var clave := DatosPaso.aviso_de(que)
	_pantalla.avisar(clave, clave + ".detalle")


func _al_terminar_mision(_mision: DatosMision) -> void:
	if _cuaderno.progreso.historia.mision == 1:
		_encima.titular(TITULO, true)
