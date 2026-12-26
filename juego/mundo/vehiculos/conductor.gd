class_name Conductor
extends Node
## Quien maneja la camioneta: da vueltas y, cada vez que le tiran algo al vidrio, se asusta,
## acelera y pega volantazos. A la tercera se rinde y para siempre en el mismo lugar.

signal sucedio(hecho: Hecho)

const ACIERTOS := 3
const ASUSTADO := 1.6
const APURO := 1.35
const VOLANTAZO := 5.0
const VAIVEN := 7.0
## Entre un acierto y otro, para que una lata que rebota no cuente dos veces.
const RESPIRO := 1.2

@export var vehiculo: Vehiculo
@export var crucero := 4.0
## Metros del trayecto donde termina, y a que rapidez se arrima.
@export var parada := 0.0
@export var arrimarse := 2.2
## En la practica arranca otra vez despues de este rato. 0: se queda.
@export var descanso := 0.0

var aciertos := 0
var _susto := 0.0
var _tiempo := 0.0
var _paro := false
var _parado := 0.0
## La historia la quiere quieta.
var _esperando := false


func _ready() -> void:
	vehiculo.parabrisas.acertado.connect(_al_acertar)


func paso(delta: float) -> void:
	if _esperando:
		vehiculo.quiere = 0.0
		return
	_tiempo += delta
	_susto = maxf(_susto - delta, 0.0)
	vehiculo.sacudon = Vector3.ZERO
	if _paro:
		vehiculo.quiere = 0.0
		_parado += delta
		if descanso > 0.0 and _parado > descanso:
			empezar_de_nuevo()
		return
	if aciertos >= ACIERTOS:
		_arrimarse()
		return
	vehiculo.quiere = crucero * (APURO if _susto > 0.0 else 1.0)
	if _susto > 0.0:
		var costado := vehiculo.global_basis.x
		vehiculo.sacudon = costado * sin(_tiempo * VAIVEN) * VOLANTAZO


## Ya le acertaron alguna y todavia no paro.
func en_apuros() -> bool:
	return aciertos > 0 and not _paro


func termino() -> bool:
	return _paro


func esperar() -> void:
	_esperando = true
	vehiculo.sacudon = Vector3.ZERO


## Queda parada en el punto del recorrido mas cercano a ese lugar.
func estacionar(donde: Vector3) -> void:
	irse(false)
	vehiculo.poner(vehiculo.trayecto.metros_de(donde))
	esperar()


## Se fue del barrio, o volvio.
func irse(si: bool) -> void:
	_esperando = si
	vehiculo.ausentarse(si)


func empezar_de_nuevo() -> void:
	irse(false)
	aciertos = 0
	_paro = false
	_parado = 0.0
	_susto = 0.0
	vehiculo.parabrisas.activo = true


## Llega despacio y frena justo ahi: por eso siempre queda en el mismo lugar.
func _arrimarse() -> void:
	var falta := vehiculo.trayecto.falta(vehiculo.metros, parada)
	if falta < 0.05 or falta > vehiculo.trayecto.largo() - 0.3:
		_paro = true
		vehiculo.quiere = 0.0
		vehiculo.rapidez = 0.0
		var lugar := vehiculo.global_position
		sucedio.emit(Hecho.crear(Hecho.Tipo.FRENO, vehiculo.numero, vehiculo.modelo, lugar))
		return
	vehiculo.quiere = clampf(sqrt(2.0 * Vehiculo.FRENA * 0.3 * falta), 0.25, crucero)
	if falta > arrimarse * 4.0:
		vehiculo.quiere = crucero


func _al_acertar(que: StringName, quien: int) -> void:
	if _susto > ASUSTADO - RESPIRO or aciertos >= ACIERTOS:
		return
	aciertos += 1
	_susto = ASUSTADO
	vehiculo.parabrisas.activo = aciertos < ACIERTOS
	var hecho := Hecho.crear(Hecho.Tipo.ACERTO, quien, que, vehiculo.parabrisas.global_position)
	sucedio.emit(hecho.con_valor(aciertos))
