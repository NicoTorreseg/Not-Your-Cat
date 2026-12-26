class_name Pestillo
extends RefCounted
## Una puerta con varias trabas. Una aguja va y viene, y hay que darle con la una justo cuando pasa
## por la muesca. Cada traba es mas rapida y mas angosta que la anterior.

const TRABAS := 3
## Idas y vueltas por segundo.
const RAPIDEZ: Array[float] = [0.38, 0.5, 0.62]
## Media muesca, en partes del recorrido.
const MUESCA: Array[float] = [0.15, 0.125, 0.10]
const CENTRO: Array[float] = [0.62, 0.35, 0.72]
## Despues de errar, un momento sin poder probar.
const RESPIRO := 0.45

var abiertas := 0
var _fase := 0.0
var _espera := 0.0


func paso(delta: float) -> void:
	_espera = maxf(_espera - delta, 0.0)
	if not abierto():
		_fase = fposmod(_fase + delta * RAPIDEZ[abiertas], 1.0)


func abierto() -> bool:
	return abiertas >= TRABAS


## Donde esta la aguja, de 0 a 1.
func aguja() -> float:
	return 1.0 - absf(_fase * 2.0 - 1.0)


func centro() -> float:
	return CENTRO[mini(abiertas, TRABAS - 1)]


func muesca() -> float:
	return MUESCA[mini(abiertas, TRABAS - 1)]


func en_la_muesca() -> bool:
	return absf(aguja() - centro()) <= muesca()


## Un zarpazo. Devuelve si abrio una traba.
func probar() -> bool:
	if abierto() or _espera > 0.0:
		return false
	_espera = RESPIRO
	if not en_la_muesca():
		return false
	abiertas += 1
	_fase = 0.0
	return true
