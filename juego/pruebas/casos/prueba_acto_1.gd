extends Prueba
## El acto 1 de punta a punta, jugado por un bot habil y por uno torpe.

const PASO := 1.0 / 60.0
## Las misiones del acto 1.
const ACTO := 2
const VIDA := "tokio"
## Si pasa todo esto sin avanzar nada, ni un poste, esta trabado.
const PACIENCIA := 480.0
var _simulacion: Simulacion
var _gato: Gato
var _bot: Protagonista
var _esperando := 0.0


func prueba_el_habil_termina_el_acto() -> void:
	var minutos := await _jugar(false, 15.0)
	verificar(minutos >= 6.0 and minutos <= 10.0, "tardo %.1f minutos" % minutos)


## Sin limite de abajo: llega aunque se caiga y lo atrapen varias veces.
func prueba_el_torpe_tambien_llega() -> void:
	var minutos := await _jugar(true, 25.0)
	verificar(minutos < 25.0, "tardo %.1f minutos" % minutos)


## Devuelve los minutos que tardo, o INF si se quedo en el camino.
func _jugar(torpe: bool, limite: float) -> float:
	_empezar()
	var guia := GuiaActo1.new(_simulacion, _gato)
	_bot = guia.jugador(torpe)
	_simulacion.historia.converso.connect(_leer)
	_simulacion.historia.arrancar()
	var segundos := 0.0
	var paso_antes: DatosPaso = null
	var desde := 0.0
	var marcados := 0
	while segundos < limite * 60.0:
		await get_tree().physics_frame
		var cuadro := _simulacion.paso(PASO)
		segundos += PASO
		_simulacion.historia.paso(cuadro.actor(_gato.numero), cuadro)
		guia.contarle(_bot, cuadro)
		_pasar_dialogo()
		if ACTO <= _simulacion.historia.estado.hechas.size():
			return segundos / 60.0
		if _simulacion.historia.paso_actual() != paso_antes:
			paso_antes = _simulacion.historia.paso_actual()
			desde = segundos
			print("  %5.1f s  %s%s" % [segundos, paso_antes.cartel, paso_antes.dialogo])
		if _simulacion.historia.estado.marcados.size() != marcados:
			marcados = _simulacion.historia.estado.marcados.size()
			desde = segundos
		if segundos - desde > PACIENCIA:
			verificar(false, "trabado en %s" % _bot.donde())
			return INF
	verificar(false, "no llego a tiempo: %s" % _bot.donde())
	return INF


func _leer(dialogo: String) -> void:
	for clave in Catalogo.dialogos[dialogo].frases:
		_esperando += CuadroDialogo.segundos_de_lectura(tr(clave))


func _pasar_dialogo() -> void:
	if _esperando > 0.0:
		_esperando -= PASO
		if _esperando <= 0.0:
			_simulacion.historia.seguir()


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()


func _empezar() -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[VIDA])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_simulacion.contar(EstadoHistoria.new(), Catalogo.misiones_de(VIDA), _gato)
