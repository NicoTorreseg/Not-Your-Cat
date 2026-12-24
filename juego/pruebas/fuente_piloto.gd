class_name FuentePiloto
extends FuenteIntencion
## Lleva a un gato por una lista de lugares, saltando cuando el siguiente queda mas alto.
## Sirve para comprobar que se puede llegar a cada rincon de una zona.

const CERCA := 0.22
const DESNIVEL_PARA_SALTAR := 0.3
const DISTANCIA_PARA_SALTAR := 1.25
## En el aire y todavia lejos, no suelta el salto: si no, se queda corto.
const DISTANCIA_PARA_SOSTENER := 0.8

var _gato: Gato
var _camino: Array[Vector3] = []


func conducir(gato: Gato, camino: Array[Vector3]) -> void:
	_gato = gato
	_camino = camino.duplicate()
	gato.fuente = self


func llego() -> bool:
	return _camino.is_empty()


func proximo() -> Vector3:
	return Vector3.INF if llego() else _camino[0]


func leer() -> Intencion:
	if llego():
		return super()
	var falta := _camino[0] - _gato.global_position
	var plano := Vector3(falta.x, 0.0, falta.z)
	var en_suelo := _gato.movimiento_actual() == Tipos.Movimiento.SUELO
	if en_suelo and plano.length() < CERCA and absf(falta.y) < CERCA:
		_camino.pop_front()
		return super()
	var botones := 0
	if not en_suelo and plano.length() > DISTANCIA_PARA_SOSTENER:
		botones = Tipos.Boton.SALTO_SOSTENIDO
	if falta.y > DESNIVEL_PARA_SALTAR:
		botones = Tipos.Boton.SALTO_SOSTENIDO
		if en_suelo and plano.length() < DISTANCIA_PARA_SALTAR:
			botones |= Tipos.Boton.SALTAR
	var fuerza := 1.0 if plano.length() > 0.7 or not en_suelo else 0.5
	return Intencion.crear(plano.normalized() * fuerza, botones)
