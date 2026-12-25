class_name CalculoMovimiento
extends RefCounted
## Cuentas del movimiento. Mismos datos, mismo resultado: no guarda nada.

const FUERZA_PARA_CORRER := 0.75
const PARTE_SUBIDA := 0.62
## Cuan rapido se resbala por cada parte de la pendiente que las patas no aguantan.
const RESBALON := 6.0


## Con el joystick a medias camina; cerca del tope corre.
static func velocidad_pedida(direccion: Vector3, ajustes: AjustesMovimiento) -> Vector3:
	var fuerza := direccion.length()
	if is_zero_approx(fuerza):
		return Vector3.ZERO
	var rapidez := ajustes.velocidad_caminar * minf(fuerza / 0.5, 1.0)
	if fuerza >= FUERZA_PARA_CORRER:
		rapidez = ajustes.velocidad_correr
	return direccion / fuerza * rapidez


## Acerca la velocidad horizontal a la pedida sin tocar la vertical.
static func acercar(actual: Vector3, pedida: Vector3, cambio: float) -> Vector3:
	var horizontal := Vector3(actual.x, 0.0, actual.z).move_toward(pedida, cambio)
	return Vector3(horizontal.x, actual.y, horizontal.z)


## Hacia abajo de la pendiente, tanto mas rapido cuanto menos agarre tiene el suelo. Con
## `agarre` 1 se aguanta hasta 45 grados.
static func resbalon(normal: Vector3, agarre: float) -> Vector3:
	var cuesta := Vector3(normal.x, 0.0, normal.z)
	var exceso := cuesta.length() - agarre * normal.y
	return cuesta.normalized() * exceso * RESBALON if exceso > 0.0 else Vector3.ZERO


static func girar(rumbo: float, direccion: Vector3, giro_maximo: float) -> float:
	if direccion.is_zero_approx():
		return rumbo
	return rotate_toward(rumbo, atan2(direccion.x, direccion.z), giro_maximo)


static func impulso_salto(altura: float, gravedad: float) -> float:
	return sqrt(2.0 * altura * gravedad)


static func caer(velocidad_vertical: float, ajustes: AjustesMovimiento, delta: float) -> float:
	var gravedad := ajustes.gravedad if velocidad_vertical > 0.0 else ajustes.gravedad_caida
	return maxf(velocidad_vertical - gravedad * delta, -ajustes.velocidad_caida_maxima)


static func duracion_trepar(altura: float, ajustes: AjustesMovimiento) -> float:
	return maxf(altura / ajustes.velocidad_trepar, ajustes.duracion_trepar_minima)


## Camino al subirse a un borde: primero arriba, despues adelante.
static func camino_trepar(inicio: Vector3, fin: Vector3, avance: float) -> Vector3:
	var subida := smoothstep(0.0, PARTE_SUBIDA, avance)
	var paso := smoothstep(PARTE_SUBIDA * 0.7, 1.0, avance)
	return Vector3(
		lerpf(inicio.x, fin.x, paso), lerpf(inicio.y, fin.y, subida), lerpf(inicio.z, fin.z, paso)
	)


## Pasa lo que marca el joystick (x derecha, y abajo) a una direccion del mundo.
static func segun_camara(palanca: Vector2, rumbo_camara: float) -> Vector3:
	return Vector3(palanca.x, 0.0, palanca.y).rotated(Vector3.UP, rumbo_camara)
