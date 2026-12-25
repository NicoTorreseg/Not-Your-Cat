class_name PosturaGato
extends RefCounted
## Decide que postura corresponde a cada foto. Recuerda solo lo que una foto suelta no dice:
## si acaba de caer fuerte, hace cuanto que esta en el aire y hace cuanto que esta quieto.

const RAPIDEZ_QUIETO := 0.06
const RAPIDEZ_CORRER := 1.1
const CAIDA_FUERTE := -2.5
## El salto entero, hasta tocar el piso, es una sola animacion. Mas rapido que esto ya es caer.
const CAIDA_LARGA := -5.8
## Bajar un escalon corriendo no llega a ser un salto.
const SEGUNDOS_ESCALON := 0.07
## En una pared, segun cuanto sube o baja. Un brinco sube mucho mas rapido que las patas.
const BRINCO := 2.0
const SE_MUEVE_EN_PARED := 0.12
const RESBALA := -0.7
const SEGUNDOS_PARA_SENTARSE := 5.0
## Si ya camina, se levanta de la caida sin esperar al final.
const PARTE_ATERRIZAR_CAMINANDO := 0.5
## Metros por segundo que pierde en un segundo quien solto el joystick, aun en el aire.
const FRENADA := 5.0
## Radianes por foto. Mientras gira, va para un lado y mira para otro sin estar resbalando.
const GIRA := 0.02

## Metros por segundo que caminan las patas. Si resbala por una cuesta, es cero.
var rapidez := 0.0
var _segundos_aterrizar: float
var _sentado_del_todo: float
var _caida := 0.0
var _aterrizando := 0.0
var _en_el_aire := 0.0
var _quieto := 0.0
var _frena := false
var _rumbo := 0.0


func _init(segundos_aterrizar: float, segundos_sentarse: float) -> void:
	_segundos_aterrizar = segundos_aterrizar
	_sentado_del_todo = SEGUNDOS_PARA_SENTARSE + segundos_sentarse


func elegir(foto: FotoActor, delta: float) -> String:
	_anotar_aire(foto, delta)
	_anotar_quietud(foto, delta)
	_anotar_frenada(foto, delta)
	match foto.movimiento:
		Tipos.Movimiento.TREPAR:
			return "trepar"
		Tipos.Movimiento.ATRAPADO:
			return "atrapado"
		Tipos.Movimiento.PARED:
			return _en_pared(foto.velocidad)
	if foto.movimiento == Tipos.Movimiento.AIRE and _en_el_aire > SEGUNDOS_ESCALON:
		return "caer" if foto.velocidad.y < CAIDA_LARGA else "saltar"
	return "agazapado" if foto.estado == Tipos.Aspecto.AGAZAPADO else _en_suelo()


## Que parte de la caida ya paso, por si se empieza a mostrar tarde.
func avance_aterrizar() -> float:
	return 1.0 - _aterrizando / _segundos_aterrizar


func _en_pared(velocidad: Vector3) -> String:
	if velocidad.y > BRINCO:
		return "brinco"
	if velocidad.y < RESBALA:
		return "resbalar"
	return "escalar" if velocidad.length() > SE_MUEVE_EN_PARED else "colgado"


func _en_suelo() -> String:
	var se_clava := _aterrizando > 0.0 and _frena
	if rapidez > RAPIDEZ_CORRER and not se_clava:
		return "correr"
	var camina := rapidez > RAPIDEZ_QUIETO and not se_clava
	var falta := _segundos_aterrizar * PARTE_ATERRIZAR_CAMINANDO if camina else 0.0
	if _aterrizando > falta:
		return "aterrizar"
	if camina:
		return "caminar"
	if _quieto >= _sentado_del_todo:
		return "sentado"
	return "sentarse" if _quieto > SEGUNDOS_PARA_SENTARSE else "quieto"


func _anotar_aire(foto: FotoActor, delta: float) -> void:
	_aterrizando = maxf(_aterrizando - delta, 0.0)
	if foto.movimiento == Tipos.Movimiento.SUELO and _caida < CAIDA_FUERTE:
		_aterrizando = _segundos_aterrizar
	var en_el_aire := foto.movimiento == Tipos.Movimiento.AIRE
	_caida = foto.velocidad.y if en_el_aire else 0.0
	_en_el_aire = _en_el_aire + delta if en_el_aire else 0.0
	if en_el_aire and (foto.velocidad.y > 0.0 or foto.velocidad.y < CAIDA_FUERTE):
		_en_el_aire += SEGUNDOS_ESCALON


func _anotar_frenada(foto: FotoActor, delta: float) -> void:
	var antes := rapidez
	rapidez = Vector2(foto.velocidad.x, foto.velocidad.z).length()
	if absf(angle_difference(_rumbo, foto.rumbo)) < GIRA:
		var adelante := Vector3(sin(foto.rumbo), 0.0, cos(foto.rumbo))
		rapidez = maxf(foto.velocidad.dot(adelante), 0.0)
	_rumbo = foto.rumbo
	_frena = antes - rapidez > FRENADA * delta


## Si lo dejan tranquilo un rato y no lleva nada en la boca, se sienta. Es solo para mirar:
## el juego no se entera.
func _anotar_quietud(foto: FotoActor, delta: float) -> void:
	var ocupado := foto.movimiento != Tipos.Movimiento.SUELO or foto.carga != 0
	if ocupado or foto.velocidad.length() > RAPIDEZ_QUIETO:
		_quieto = 0.0
	elif foto.accion == Tipos.Accion.PEDIR:
		_quieto = _sentado_del_todo
	elif foto.accion != Tipos.Accion.NINGUNA:
		# Un gesto no lo levanta si ya estaba sentado, pero tampoco lo sienta.
		_quieto = _sentado_del_todo if _quieto > SEGUNDOS_PARA_SENTARSE else 0.0
	else:
		_quieto += delta
