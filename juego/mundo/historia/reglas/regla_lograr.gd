class_name ReglaLograr
extends ReglaPaso
## Que pase algo en el mundo: subirse, acertarle al vidrio, que frene.

const EN_LA_CALLE := 1.0
const PERDIDO := 6.0

var _abajo := 0.0


func cumplio(momento: Momento) -> bool:
	_volver_a_intentar(momento)
	var buscado: int = Hecho.Tipo[paso.hecho]
	for hecho in momento.cuadro.hechos:
		if hecho.tipo == buscado:
			estado.marcar(paso.hecho)
	return estado.marcados.size() >= paso.veces


func metas(gato: FotoActor) -> Array[Vector3]:
	# Se puede mover: la meta es donde esta ahora.
	if not paso.quienes.is_empty() and zona.transito.vehiculo() != null:
		return [zona.transito.vehiculo().global_position + Vector3.UP]
	return super(gato)


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.veces) if paso.veces > 1 else Vector2i.ZERO


## Si hay un lugar desde donde intentarlo y hace rato que quedo en la calle, empieza otra vez.
func _volver_a_intentar(momento: Momento) -> void:
	var en_la_calle := momento.gato.posicion.y < EN_LA_CALLE
	_abajo = _abajo + Momento.PASO if en_la_calle and not paso.desde.is_empty() else 0.0
	if _abajo > PERDIDO:
		_abajo = 0.0
		pedir("%s en %s" % ["gato", paso.desde])
		pedidos.append_array(paso.ordenes)
