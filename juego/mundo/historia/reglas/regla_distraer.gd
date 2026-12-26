class_name ReglaDistraer
extends ReglaPaso
## Algo que tira el gato hace ruido al caer, y todos corren a ver que fue. Si llegan juntos, se
## chocan: cuenta una.

const JUNTOS := 1.15
const PACIENCIA := 14.0
## Despues de un choque, un respiro para que se levanten.
const MAREADOS := 3.0
const ABAJO := 1.0

var _ruido := Vector3.INF
var _esperando := 0.0


func cumplio(momento: Momento) -> bool:
	_esperando -= Momento.PASO
	if _ruido.is_finite():
		if _esperando < 0.0:
			_ruido = Vector3.INF
		elif _llegaron(momento):
			_chocar()
	# Otra lata los manda a otro lado; mareados, no oyen nada.
	if _ruido.is_finite() or _esperando <= 0.0:
		for sono in momento.hizo(Hecho.Tipo.SONO):
			_oir(sono.donde)
	return estado.marcados.size() >= paso.veces


func reiniciar() -> void:
	_ruido = Vector3.INF
	_esperando = 0.0


## Sin nada en la boca, lo mas cercano para tirar; despues, los que hay que hacer chocar.
func metas(gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	if gato.carga != 0:
		return super(gato)
	for nombre in paso.objetos:
		for cosa in zona.objetos_llamados(StringName(nombre)):
			puntos.append(cosa.global_position)
	# Si queda alguna aca arriba, no manda a buscar las que ya cayeron a la calle.
	var a_mano := puntos.filter(func(p: Vector3) -> bool: return p.y > gato.posicion.y - ABAJO)
	if not a_mano.is_empty():
		return a_mano
	return puntos


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.veces)


func _oir(donde: Vector3) -> void:
	_ruido = donde
	_esperando = PACIENCIA
	for quien in paso.quienes:
		pedir("%s oye %f %f %f" % [quien, donde.x, donde.y, donde.z])


func _llegaron(momento: Momento) -> bool:
	var primero := momento.foto_de(paso.quienes[0]).posicion
	for quien in paso.quienes:
		var suya := momento.foto_de(quien).posicion
		var falta := (suya - _ruido) * Vector3(1, 0, 1)
		if falta.length() > JUNTOS * 1.6 or suya.distance_to(primero) > JUNTOS:
			return false
	return true


func _chocar() -> void:
	_ruido = Vector3.INF
	_esperando = MAREADOS
	estado.marcar("choque")
	for quien in paso.quienes:
		pedir("%s choca" % quien)
