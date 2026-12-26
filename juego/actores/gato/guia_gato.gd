class_name GuiaGato
extends FuenteIntencion
## Lleva a un gato por una lista de lugares, saltando cuando el siguiente queda mas alto.
## Asi se mueven los gatos de la historia y los bots de las pruebas.

const CERCA := 0.22
const DESNIVEL_PARA_SALTAR := 0.3
const DISTANCIA_PARA_SALTAR := 1.25
## En el aire y todavia lejos, no suelta el salto: si no, se queda corto.
const PASOS_FRENADO := 24
const LENTO := 0.12
const DISTANCIA_PARA_SOSTENER := 0.8

## Parte de su rapidez con la que va.
var ganas := 1.0
var _gato: Gato
var _camino: Array[Vector3] = []
## Hace cuantos pasos que empuja contra algo bajo sin avanzar.
var _frenado := 0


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
	if _choca_con_algo(en_suelo):
		botones |= Tipos.Boton.SALTAR | Tipos.Boton.SALTO_SOSTENIDO
	var fuerza := 1.0 if plano.length() > 0.7 or not en_suelo else 0.5
	return Intencion.crear(plano.normalized() * fuerza * ganas, botones)


## Un borde o un cajon en el camino: se salta, como haria cualquiera.
func _choca_con_algo(en_suelo: bool) -> bool:
	var avanza := Vector2(_gato.velocity.x, _gato.velocity.z).length() > LENTO
	_frenado = 0 if avanza or not en_suelo else _frenado + 1
	if _frenado < PASOS_FRENADO:
		return false
	_frenado = 0
	return true
