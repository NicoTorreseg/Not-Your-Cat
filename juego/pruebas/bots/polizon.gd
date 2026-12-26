class_name Polizon
extends FuenteIntencion
## Un bot que frena la camioneta: espera en un toldo, se tira al techo, busca algo, va adelante y
## lo tira al parabrisas. El torpe hace lo mismo, pero todo a destiempo.

const LISTO_PARA_TIRAR := Vector2(0.55, 1.25)
const TIRONES := 2.2
## Se agarra antes de la curva o del cartel, si queda tan cerca.
const MIRA_ADELANTE := 1.0
const ENCIMA := 0.2
const PARADA := 0.1
const SALTA_DESDE := 4.2
const TARDA_EL_TORPE := 0.22

## No salta mientras se mueve: espera a que alguien la frene.
var paciente := false
var _gato: Gato
var _transito: Transito
var _azar := RandomNumberGenerator.new()
var _torpe := false
var _tarde: Array[Intencion] = []
var _salta := 0.0
var _pausa := 0.0
var _retrocede := 0.0
var _insiste := 0


func _init(gato: Gato, transito: Transito, semilla: int, torpe := false) -> void:
	_gato = gato
	_transito = transito
	_torpe = torpe
	_azar.seed = semilla
	_salta = _nuevo_error()
	gato.fuente = self


func leer() -> Intencion:
	var ahora := _pensar()
	if not _torpe:
		return ahora
	_tarde.append(ahora)
	return _tarde.pop_front() if _tarde.size() > TARDA_EL_TORPE * 60.0 else Intencion.new()


func _pensar() -> Intencion:
	_pausa = maxf(_pausa - 1.0 / 60.0, 0.0)
	if _gato.montura.montado():
		return _arriba()
	if _gato.movimiento_actual() != Tipos.Movimiento.SUELO:
		return Intencion.crear(_hacia_la_camioneta(), Tipos.Boton.SALTO_SOSTENIDO)
	return _esperar()


## Se tira cuando la mitad del techo va a pasar por delante justo al caer.
func _esperar() -> Intencion:
	var movil := _transito.vehiculo()
	if movil.rapidez < PARADA:
		# Se la frenaron: alcanza con saltar.
		var cerca := _gato.global_position.distance_to(movil.global_position) < SALTA_DESDE
		return (
			Intencion.crear(_hacia_la_camioneta(), Tipos.Boton.SALTAR | Tipos.Boton.SALTO_SOSTENIDO)
			if cerca
			else Intencion.new()
		)
	if paciente:
		return Intencion.new()
	var trayecto := movil.trayecto
	var falta := trayecto.falta(movil.metros, trayecto.metros_de(_gato.global_position))
	var justo := movil.rapidez * (0.62 + _salta)
	if falta > justo + 0.35 or falta < justo - 0.35:
		return Intencion.new()
	_salta = _nuevo_error()
	return Intencion.crear(_hacia_la_calle(), Tipos.Boton.SALTAR)


func _arriba() -> Intencion:
	var movil := _transito.vehiculo()
	if _conviene_agarrarse(movil):
		return Intencion.crear(Vector3.ZERO, Tipos.Boton.AGARRARSE)
	var aca := movil.to_local(_gato.global_position)
	if _gato.manos.carga() == 0:
		return _buscar(movil, aca)
	if aca.z < LISTO_PARA_TIRAR.x or absf(aca.x) > 0.5:
		return _ir(movil, Vector3(0, 0, 0.9) - aca)
	var de_frente := _gato.global_basis.z.dot(movil.global_basis.z) > 0.9
	if not de_frente:
		return Intencion.crear(movil.global_basis.z * 0.2)
	if _pausa > 0.0 or not movil.parabrisas.activo:
		return Intencion.new()
	_pausa = 1.5
	return Intencion.crear(Vector3.ZERO, Tipos.Boton.ZARPAZO)


func _buscar(movil: Vehiculo, aca: Vector3) -> Intencion:
	var mejor := Vector3.INF
	for cosa in _transito.cosas_arriba():
		var lugar := movil.to_local(cosa.global_position)
		var encima := absf(lugar.x) < 0.8 and absf(lugar.z) < 1.8 and lugar.y > 1.5
		if encima and lugar.distance_to(aca) < mejor.distance_to(aca):
			mejor = lugar
	if not mejor.is_finite():
		return Intencion.new()
	# Si aprieta y no la agarra, es que le falta un poco: camina un rato antes de insistir.
	_insiste -= 1
	if _gato.manos.hay_que_tomar() and _insiste <= 0:
		_insiste = 12
		return Intencion.crear(Vector3.ZERO, Tipos.Boton.USAR)
	# Parado encima no la ve: se corre un paso y vuelve.
	if Vector2(mejor.x - aca.x, mejor.z - aca.z).length() < ENCIMA:
		_retrocede = 0.45
	if _retrocede > 0.0:
		_retrocede -= 1.0 / 60.0
		return _ir(movil, Vector3(-aca.x, 0, -signf(aca.z)))
	return _ir(movil, mejor - aca)


func _ir(movil: Vehiculo, falta: Vector3) -> Intencion:
	var hacia := movil.global_basis * Vector3(falta.x, 0, falta.z)
	return Intencion.crear(hacia.normalized() * 0.5)


func _conviene_agarrarse(movil: Vehiculo) -> bool:
	if movil.montable.empujon.length() > TIRONES:
		return true
	var aca := movil.trayecto.lugar(movil.metros).basis.z
	var luego := movil.trayecto.lugar(movil.metros + movil.rapidez * MIRA_ADELANTE).basis.z
	return aca.angle_to(luego) > 0.1 or _hay_cartel(movil)


func _hay_cartel(movil: Vehiculo) -> bool:
	var ojo := _gato.global_position + Vector3.UP * 0.24
	var hasta := ojo + movil.global_basis.z * movil.rapidez * MIRA_ADELANTE
	var rayo := PhysicsRayQueryParameters3D.create(ojo, hasta, Tipos.Capa.MUNDO)
	return not _gato.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


func _hacia_la_calle() -> Vector3:
	return _gato.global_basis.z


func _hacia_la_camioneta() -> Vector3:
	var falta := _transito.vehiculo().global_position - _gato.global_position
	falta.y = 0.0
	return falta.normalized() if falta.length() > 0.5 else Vector3.ZERO


func _nuevo_error() -> float:
	return _azar.randf_range(-0.2, 0.2) if _torpe else _azar.randf_range(-0.05, 0.05)
