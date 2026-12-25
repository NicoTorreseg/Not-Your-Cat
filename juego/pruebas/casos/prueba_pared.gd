extends Prueba
## Las unas: que se trepa, cuanto aguantan, cuanto tarda y que siempre se puede volver.

const PASO := 1.0 / 60.0
const CONTRA := Vector3(0, 0, 1)
const LEJOS := 0.205

var _simulacion: Simulacion
var _gato: Gato
var _hechos: Array[Hecho] = []


func prueba_que_se_trepa_y_que_no() -> void:
	for tipo: Superficie.Tipo in Superficie.Tipo.values():
		_empezar(tipo, 3.0)
		await _empujar(1.4)
		verificar(_gato.global_position.y > 0.8, "%s: subio %.2f" % [tipo, _gato.global_position.y])
		iguales(_gato.movimiento_actual(), Tipos.Movimiento.PARED, "tipo %d" % tipo)
	_empezar(-1, 3.0)
	await _empujar(1.4)
	verificar(_gato.global_position.y < 0.1, "el cemento no se trepa")


func prueba_las_unas_dan_para_seis_metros() -> void:
	_empezar(Superficie.Tipo.MADERA, 12.0)
	var maximo := 0.0
	for i in 60 * 9:
		await _un_paso(CONTRA)
		maximo = maxf(maximo, _gato.global_position.y)
	verificar(maximo > 5.7 and maximo < 7.0, "llego a %.2f m" % maximo)
	verificar(_gato.global_position.y < maximo - 1.0, "despues resbala")


func prueba_tiempos_de_agarrarse_subir_e_impulsarse() -> void:
	_empezar(Superficie.Tipo.MADERA, 12.0)
	while _gato.movimiento_actual() != Tipos.Movimiento.PARED:
		await _un_paso(CONTRA)
	var pasos := 0
	var antes := _gato.global_position.y
	while _gato.global_position.y - antes < 0.005:
		await _un_paso(CONTRA)
		pasos += 1
	cerca(pasos * PASO, 0.45, 0.45 * 0.05 + PASO, "segundos para agarrarse")
	antes = _gato.global_position.y
	for i in 60:
		await _un_paso(CONTRA)
	cerca(_gato.global_position.y - antes, 1.5, 1.5 * 0.05, "metros por segundo")
	antes = _gato.global_position.y
	await _un_paso(CONTRA, Tipos.Boton.SALTAR)
	pasos = 1
	while _gato.velocity.y > 1.8:
		await _un_paso(CONTRA)
		pasos += 1
	cerca(pasos * PASO, 0.45, 0.45 * 0.05 + PASO, "segundos del impulso")
	cerca(_gato.global_position.y - antes, 0.95, 0.08, "metros del impulso")


func prueba_queda_justo_a_la_distancia_de_las_manos() -> void:
	for tipo: Superficie.Tipo in Superficie.Tipo.values():
		_empezar(tipo, 6.0)
		await _empujar(0.9)
		for i in 60:
			await _un_paso(CONTRA)
			var falta := -_gato.global_position.z - Superficie.GROSOR[tipo]
			if absf(falta - LEJOS) > 0.02:
				verificar(false, "tipo %d: a %.3f m de la pared" % [tipo, falta])
				return
	verificar(true, "")


func prueba_sin_empujar_se_queda_colgado_y_baja_si_quiere() -> void:
	_empezar(Superficie.Tipo.REJA, 6.0)
	await _empujar(1.8)
	var arriba := _gato.global_position.y
	for i in 60:
		await _un_paso(Vector3.ZERO)
	cerca(_gato.global_position.y, arriba, 0.02, "colgado no se mueve")
	for i in 60 * 3:
		await _un_paso(-CONTRA)
	verificar(_gato.global_position.y < 0.05, "baja hasta el piso")
	iguales(_gato.movimiento_actual(), Tipos.Movimiento.SUELO, "y camina")


func prueba_salta_para_afuera_y_llega_al_techo_de_enfrente() -> void:
	_empezar(Superficie.Tipo.MADERA, 5.0)
	(_simulacion.zona as Pista).agregar_sobre_piso(Vector3(0, 0, -3.0), Vector3(3, 2.0, 2.4))
	await _empujar(2.4)
	verificar(_gato.global_position.y > 1.9, "esta alto: %.2f" % _gato.global_position.y)
	await _un_paso(-CONTRA, Tipos.Boton.SALTAR)
	for i in 80:
		await _un_paso(-CONTRA, Tipos.Boton.SALTO_SOSTENIDO)
		if _gato.is_on_floor():
			break
	cerca(_gato.global_position.y, 2.0, 0.05, "cayo en el techo de enfrente")


func prueba_descansa_en_el_piso() -> void:
	var fuerza := FuerzaUnas.new(6.0)
	fuerza.subir(6.0, 1.0)
	verificar(not fuerza.quedan(), "se gastan")
	fuerza.descansar(0.75)
	cerca(fuerza.parte(), 0.5, 0.01, "en la mitad del tiempo, la mitad")
	fuerza.descansar(2.0)
	iguales(fuerza.parte(), 1.0, "nunca pasa de lleno")


func prueba_en_la_practica_se_llega_a_los_tres_techos() -> void:
	var subidas: Dictionary[String, Array] = {
		"madera": [Vector3(20.6, 0, 0), Vector3.RIGHT, 6.0],
		"enredadera": [Vector3(24, 0, -3.6), Vector3.BACK, 6.0],
		"reja": [Vector3(33, 0, 0), Vector3.LEFT, 5.2],
		"tubo": [Vector3(30.1, 0, -3.6), Vector3.BACK, 5.2],
		"persiana y madera": [Vector3(26.5, 0, 8.7), Vector3.FORWARD, 4.4],
	}
	for nombre in subidas:
		_empezar_en_la_practica(subidas[nombre][0])
		var techo: float = subidas[nombre][2]
		var hacia: Vector3 = subidas[nombre][1]
		var segundos := -1.0
		for i in 60 * 9:
			await _un_paso(hacia, Tipos.Boton.SALTAR if i % 45 == 40 else 0)
			if _gato.global_position.y > techo - 0.05 and _gato.is_on_floor():
				segundos = i * PASO
				break
		verificar(
			segundos > 0.0, "%s: quedo a %.2f de %.1f" % [nombre, _gato.global_position.y, techo]
		)


func prueba_de_un_techo_al_otro_veinte_de_veinte() -> void:
	var saltos: Array[Array] = [
		[Vector3(24.5, 6.0, 0), Vector3(29.5, 5.2, 0)], [Vector3(25, 6.0, 1), Vector3(25, 4.4, 5.5)]
	]
	for salto in saltos:
		var llego := 0
		for i in 20:
			_empezar_en_la_practica(salto[0] + Vector3.UP * 0.05)
			var hacia: Vector3 = (salto[1] - salto[0]) * Vector3(1, 0, 1)
			hacia = hacia.normalized().rotated(Vector3.UP, (i - 10) * 0.012)
			var salta := false
			for j in 130:
				var borde := not _hay_piso(_gato.global_position + hacia * 0.28)
				var botones := Tipos.Boton.SALTO_SOSTENIDO as int
				if borde and not salta and _gato.is_on_floor():
					botones |= Tipos.Boton.SALTAR
					salta = true
				await _un_paso(hacia, botones)
				if salta and _gato.is_on_floor():
					break
			llego += int(absf(_gato.global_position.y - (salto[1] as Vector3).y) < 0.1)
		iguales(llego, 20, "salto de %s a %s" % salto)


func prueba_la_camara_ve_al_gato_mientras_trepa() -> void:
	_empezar_en_la_practica(Vector3(20.6, 0.1, 0))
	var camara := CamaraSeguimiento.new()
	add_child(camara)
	camara.ubicar(_gato.global_position, PI * 0.5)
	var ve := 0
	var total := 60 * 7
	for i in total:
		await _un_paso(Vector3.RIGHT, Tipos.Boton.SALTAR if i % 60 == 59 else 0)
		camara.seguir(_gato.global_position, _gato.foto(), PASO)
		var ojo: Vector3 = (
			(camara.find_children("*", "Camera3D", true, false)[0] as Node3D).global_position
		)
		var rayo := PhysicsRayQueryParameters3D.create(
			ojo, _gato.global_position + Vector3.UP * 0.3, Tipos.Capa.MUNDO
		)
		ve += int(_gato.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty())
	verificar(ve > total * 0.95, "lo ve %d de %d pasos" % [ve, total])
	camara.free()


func prueba_el_curioso_no_queda_encerrado_en_la_practica() -> void:
	for semilla in 4:
		_empezar_en_la_practica(Vector3(20, 0.1, -6))
		_gato.fuente = Bot.curioso(_gato, semilla)
		var antes := _gato.global_position
		var quieto := 0.0
		for i in 60 * 40:
			await get_tree().physics_frame
			_simulacion.paso(PASO)
			if i % 360 == 359:
				quieto = quieto + 6.0 if _gato.global_position.distance_to(antes) < 0.05 else 0.0
				antes = _gato.global_position
				verificar(quieto < 18.0, "semilla %d: quieto en %s" % [semilla, antes])
		verificar(_gato.global_position.y > -1.0, "sigue en el mundo")


func _exit_tree() -> void:
	_terminar()


func _terminar() -> void:
	if _simulacion != null:
		_simulacion.free()
		_simulacion = null


## Una pared en z = 0 que mira hacia el gato. Con -1, sin nada donde agarrarse.
func _empezar(tipo: int, alto: float) -> void:
	_terminar()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	var pista := Pista.new()
	pista.agregar_sobre_piso(Vector3(0, 0, 0.5), Vector3(4, alto + 0.05, 1))
	if tipo >= 0:
		var pared := Superficie.new()
		pared.tipo = tipo as Superficie.Tipo
		pared.alto = alto
		pared.rotation.y = PI
		pista.add_child(pared)
	_simulacion.usar_zona(pista)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_gato.global_position = Vector3(0, 0.05, -0.8)


func _empezar_en_la_practica(lugar: Vector3) -> void:
	_terminar()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_zona("practica")
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_gato.global_position = lugar


func _empujar(segundos: float) -> void:
	for i in int(segundos * 60.0):
		await _un_paso(CONTRA)


func _hay_piso(lugar: Vector3) -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(
		lugar + Vector3.UP * 0.2, lugar + Vector3.DOWN * 0.4, Tipos.Capa.MUNDO
	)
	return not _gato.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


func _un_paso(hacia: Vector3, botones := 0) -> void:
	var guion := FuenteGuion.new().tramo(2, hacia, botones, botones & Tipos.Boton.SALTO_SOSTENIDO)
	_gato.fuente = guion
	await get_tree().physics_frame
	_hechos = _simulacion.paso(PASO).hechos
