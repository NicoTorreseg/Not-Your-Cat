class_name Paciencia
extends RefCounted
## Cuanto aguanta un vecino. Cada travesura que nota la gasta; el tiempo y el carino la
## devuelven. De 0 a 1.

const PARA_ENOJARSE := 0.5
const COSTOS: Dictionary[Hecho.Tipo, float] = {
	Hecho.Tipo.GOLPE: 0.18,
	Hecho.Tipo.TIRADO: 0.45,
	Hecho.Tipo.AL_AGUA: 0.7,
	Hecho.Tipo.TOMADO: 0.55,
	Hecho.Tipo.ROBADO: 0.7,
	Hecho.Tipo.RINCON: 0.6,
}
## Hasta donde le devuelve la paciencia cada ternura.
const TERNURAS: Dictionary[Hecho.Tipo, float] = {
	Hecho.Tipo.LENGUA: 0.8,
	Hecho.Tipo.PIDIO: 1.0,
}

var valor := 1.0
var _por_segundo: float


func _init(recuperacion: float) -> void:
	_por_segundo = recuperacion


func molestar(tipo: Hecho.Tipo) -> void:
	valor = maxf(valor - COSTOS.get(tipo, 0.0), 0.0)


func pasar_tiempo(delta: float) -> void:
	valor = minf(valor + _por_segundo * delta, 1.0)


func calmar(hasta: float) -> void:
	valor = maxf(valor, hasta)


func se_enojo() -> bool:
	return valor < PARA_ENOJARSE


static func enternece(tipo: Hecho.Tipo) -> bool:
	return TERNURAS.has(tipo)


static func molesta(tipo: Hecho.Tipo) -> bool:
	return COSTOS.has(tipo)
