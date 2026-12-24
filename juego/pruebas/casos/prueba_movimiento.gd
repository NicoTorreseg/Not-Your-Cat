extends Prueba
## Juega de verdad: un gato, una pista y controles escritos.

const FRENTE := Vector3(0, 0, 1)
const SALTAR := Tipos.Boton.SALTAR
const SOSTENER := Tipos.Boton.SALTO_SOSTENIDO

var _pista := Pista.new()
var _simulacion := Simulacion.new()
var _guion := FuenteGuion.new()
var _fotos: Array[FotoActor] = []
var _hechos: Array[Hecho] = []


func prueba_corre_y_frena() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(60, FRENTE).tramo(30, Vector3.ZERO)
	await _jugar()
	var ajustes := Catalogo.movimientos["gato"]
	cerca(_fotos[75].velocidad.z, ajustes.velocidad_correr, 0.01, "velocidad al correr")
	iguales(_ultima().velocidad.length() < 0.01, true, "queda quieto")
	iguales(_ultima().movimiento, Tipos.Movimiento.SUELO, "movimiento final")
	cerca(_ultima().posicion.y, 0.0, 0.02, "altura")


func prueba_joystick_a_medias_camina() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(40, FRENTE * 0.5)
	await _jugar()
	var ajustes := Catalogo.movimientos["gato"]
	cerca(_ultima().velocidad.z, ajustes.velocidad_caminar, 0.02, "velocidad")


func prueba_salto_largo_y_corto() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(60, Vector3.ZERO, SALTAR, SOSTENER)
	_guion.tramo(60, Vector3.ZERO, SALTAR | SOSTENER)
	await _jugar()
	var ajustes := Catalogo.movimientos["gato"]
	var largo := _altura_maxima(20, 80)
	var corto := _altura_maxima(80, 140)
	cerca(largo, ajustes.altura_salto, 0.06, "salto sostenido")
	verificar(corto < largo * 0.6 and corto > 0.1, "toque corto: %.2f" % corto)
	iguales(_ultima().movimiento, Tipos.Movimiento.SUELO, "cae parado")


func prueba_no_salta_en_el_aire() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(25, Vector3.ZERO, SALTAR, SOSTENER)
	_guion.tramo(60, Vector3.ZERO, SALTAR, SOSTENER)
	await _jugar()
	cerca(_altura_maxima(20, 105), 0.95, 0.06, "altura")


func prueba_sube_escalones_sin_saltar() -> void:
	for i in 5:
		_pista.agregar_sobre_piso(Vector3(0, 0, 1.5 + i * 0.4), Vector3(2, 0.2 * (i + 1), 0.4))
	_pista.agregar_sobre_piso(Vector3(0, 0, 5.3), Vector3(2, 1.0, 4))
	_guion.tramo(20, Vector3.ZERO).tramo(140, FRENTE).tramo(10, Vector3.ZERO)
	await _jugar()
	cerca(_ultima().posicion.y, 1.0, 0.03, "altura al final de la escalera")


func prueba_trepa_un_muro_saltando() -> void:
	_pista.agregar_sobre_piso(Vector3(0, 0, 2.5), Vector3(3, 1.3, 2))
	_guion.tramo(20, Vector3.ZERO).tramo(22, FRENTE).tramo(60, FRENTE, SALTAR, SOSTENER)
	await _jugar(90)
	verificar(_paso_por(Tipos.Movimiento.TREPAR), "trepo")
	cerca(_ultima().posicion.y, 1.3, 0.03, "quedo arriba")


func prueba_no_trepa_lo_que_no_alcanza() -> void:
	_pista.agregar_sobre_piso(Vector3(0, 0, 2.5), Vector3(3, 2.2, 2))
	_guion.tramo(20, Vector3.ZERO).tramo(22, FRENTE).tramo(80, FRENTE, SALTAR, SOSTENER)
	await _jugar()
	verificar(not _paso_por(Tipos.Movimiento.TREPAR), "no trepo")
	cerca(_ultima().posicion.y, 0.0, 0.02, "sigue abajo")
	verificar(_ultima().posicion.z < 1.4, "no atraveso el muro: z=%.2f" % _ultima().posicion.z)


func prueba_se_para_en_un_cerco_angosto() -> void:
	_pista.agregar_sobre_piso(Vector3(0, 0, 1.5), Vector3(3, 1.0, 0.12))
	_guion.tramo(20, Vector3.ZERO).tramo(18, FRENTE).tramo(20, FRENTE, SALTAR, SOSTENER)
	_guion.tramo(60, Vector3.ZERO)
	await _jugar()
	cerca(_ultima().posicion.y, 1.0, 0.03, "altura")


func prueba_zarpazo_mientras_corre() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(30, FRENTE).tramo(20, FRENTE, Tipos.Boton.ZARPAZO)
	await _jugar()
	iguales(_ultima().accion, Tipos.Accion.ZARPAZO, "gesto")
	iguales(_ultima().movimiento, Tipos.Movimiento.SUELO, "movimiento")
	verificar(_ultima().velocidad.z > 2.5, "no frena")


func prueba_lengua_se_corta_al_moverse() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(20, Vector3.ZERO, Tipos.Boton.LENGUA)
	_guion.tramo(10, FRENTE)
	await _jugar()
	iguales(_fotos[38].accion, Tipos.Accion.LENGUA, "saco la lengua")
	iguales(_ultima().accion, Tipos.Accion.NINGUNA, "la guardo al correr")


func prueba_pedir_avisa_una_vez_en_medio_del_gesto() -> void:
	_guion.tramo(20, Vector3.ZERO).tramo(180, Vector3.ZERO, Tipos.Boton.PEDIR)
	await _jugar()
	iguales(_ultima().accion, Tipos.Accion.PEDIR, "sigue pidiendo")
	iguales(_hechos.map(func(hecho: Hecho) -> int: return hecho.tipo), [Hecho.Tipo.PIDIO], "aviso")


func prueba_caer_al_agua_vuelve_al_inicio() -> void:
	_pista.altura_agua = -0.2
	_guion.tramo(20, Vector3.ZERO).tramo(760, FRENTE)
	await _jugar()
	var volvio := false
	for i in range(1, _fotos.size()):
		volvio = volvio or _fotos[i].posicion.z < _fotos[i - 1].posicion.z - 10.0
	verificar(volvio, "volvio al inicio")


func prueba_mismos_controles_mismo_resultado() -> void:
	_pista.agregar_sobre_piso(Vector3(0.4, 0, 2.0), Vector3(1, 0.8, 1))
	_guion.tramo(20, Vector3.ZERO).tramo(25, Vector3(0.2, 0, 1)).tramo(50, FRENTE, SALTAR, SOSTENER)
	await _jugar()
	var primera := _ultima().a_bytes()
	_simulacion.queue_free()
	_simulacion = Simulacion.new()
	_pista = Pista.new()
	_pista.agregar_sobre_piso(Vector3(0.4, 0, 2.0), Vector3(1, 0.8, 1))
	_guion = FuenteGuion.new()
	_guion.tramo(20, Vector3.ZERO).tramo(25, Vector3(0.2, 0, 1)).tramo(50, FRENTE, SALTAR, SOSTENER)
	await _jugar()
	iguales(_ultima().a_bytes(), primera, "foto final")


func _jugar(pasos := 0) -> void:
	add_child(_simulacion)
	_simulacion.usar_zona(_pista)
	_simulacion.agregar_gato(_guion)
	_fotos.clear()
	while not _guion.termino() or _fotos.size() < pasos:
		await get_tree().physics_frame
		var cuadro := _simulacion.paso(get_physics_process_delta_time())
		_fotos.append(cuadro.actores[0])
		_hechos.append_array(cuadro.hechos)


func _ultima() -> FotoActor:
	return _fotos[-1]


func _altura_maxima(desde: int, hasta: int) -> float:
	var maxima := -INF
	for foto: FotoActor in _fotos.slice(desde, hasta):
		maxima = maxf(maxima, foto.posicion.y)
	return maxima


func _paso_por(movimiento: Tipos.Movimiento) -> bool:
	return _fotos.any(func(foto: FotoActor) -> bool: return foto.movimiento == movimiento)
