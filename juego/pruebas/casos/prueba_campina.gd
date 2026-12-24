extends Prueba
## La vida en el campo: cada travesura se puede hacer, los vecinos llegan a todos lados, el
## rio devuelve a la orilla y se puede subir a los techos.

const ZARPAZO := Tipos.Boton.ZARPAZO
const USAR := Tipos.Boton.USAR
const PASOS_MAXIMOS := 1500

var _simulacion := Simulacion.new()
var _gato: Gato
var _hechos: Array[Hecho] = []
var _molde: Zona


func prueba_robar_un_pan() -> void:
	_junto_a("Objetos/Pan2", Vector3(0.3, 0.0, 0.0))
	var guion := FuenteGuion.new().tramo(15, Vector3.ZERO).tramo(10, Vector3.ZERO, USAR)
	await _hacer(guion.tramo(170, Vector3(0.5, 0, -1).normalized()))
	verificar(_cumplio("pan"), "no cumplio: %s" % _gato.global_position)


func prueba_huellas_de_harina() -> void:
	_junto_a("Rincones/RinconHarina", Vector3(0, -0.2, 0))
	await _hacer(_ida_y_vuelta(Vector3(0, 0, 1), 6))
	verificar(_cumplio("harina"), "no cumplio")


func prueba_siesta_en_la_canasta() -> void:
	_junto_a("Rincones/CamaCanasta", Vector3(0, 0.1, 0))
	await _hacer(FuenteGuion.new().tramo(30, Vector3.ZERO).tramo(200, Vector3.ZERO, USAR))
	verificar(_cumplio("canasta"), "no cumplio")


func prueba_queso_al_agua() -> void:
	_junto_a("Objetos/Queso", Vector3(-0.42, 0.05, 0))
	await _hacer(FuenteGuion.new().tramo(15, Vector3.ZERO).tramo(260, Vector3.ZERO, ZARPAZO))
	verificar(_cumplio("queso"), "no cumplio: %s" % _de("Objetos/Queso"))


func prueba_tirar_las_tres_lecheras() -> void:
	await _tirar(["Lechera1", "Lechera2", "Lechera3"], Vector3(0, 0, -0.42))
	verificar(_cumplio("lecheras"), "no cumplio")


func prueba_tirar_los_tres_tarros() -> void:
	await _tirar(["Tarro1", "Tarro2", "Tarro3"], Vector3(0, 0, -0.32))
	verificar(_cumplio("tarros"), "no cumplio")


func prueba_espantapajaros_y_lienzo() -> void:
	_empezar(_sin_vecinos())
	for clave: String in ["Espantapajaros", "Lienzo"]:
		var cosa: Node3D = _simulacion.zona.get_node("Golpeables/" + clave)
		var frente := cosa.global_position + cosa.global_basis.z * 0.42
		_poner(Vector3(frente.x, _piso(frente) + 0.05, frente.z), cosa.global_position)
		var guion := FuenteGuion.new().tramo(15, Vector3.ZERO)
		for i in 4:
			guion.tramo(40, Vector3.ZERO, ZARPAZO)
		await _hacer(guion)
		verificar(_cumplio(clave.to_lower()), "no cumplio " + clave)


func prueba_robar_la_boina() -> void:
	_junto_a("Objetos/Boina", Vector3(-0.05, 0.02, 0.28))
	var guion := FuenteGuion.new().tramo(15, Vector3.ZERO).tramo(10, Vector3.ZERO, USAR)
	await _hacer(guion.tramo(130, Vector3(-0.2, 0, 1).normalized()))
	verificar(_cumplio("boina"), "no cumplio: %s" % _gato.global_position)


func prueba_pararse_en_el_mapa() -> void:
	_junto_a("Rincones/RinconMapa", Vector3(0, -0.2, 0))
	await _hacer(_ida_y_vuelta(Vector3(1, 0, 0), 5))
	verificar(_cumplio("mapa"), "no cumplio")


func prueba_nadie_se_traba_en_su_rutina() -> void:
	_empezar(Catalogo.vidas["francia"])
	for clave in Catalogo.vidas["francia"].vecinos:
		var vecino := _simulacion.vecino(clave)
		var faltan: Array = vecino.rutina.map(func(l: Transform3D) -> Vector3: return l.origin)
		for i in 9000:
			await _paso()
			var aca := vecino.global_position
			faltan = faltan.filter(func(l: Vector3) -> bool: return l.distance_to(aca) > 0.6)
			if faltan.is_empty():
				break
		iguales(faltan, [], "%s no llego a" % clave)


func prueba_ningun_vecino_corre_mas_que_el_gato() -> void:
	for vida: DatosVida in Catalogo.vidas.values():
		var gato := Catalogo.movimientos[vida.movimiento].velocidad_correr
		for vecino in Catalogo.vecinos_de(vida):
			verificar(vecino.velocidad_correr < gato, "%s corre mas que el gato" % vecino.nombre)


func prueba_del_rio_se_sale_por_la_orilla() -> void:
	_empezar(_sin_vecinos())
	var orilla := Vector3(6.0, 0.0, 12.0)
	_poner(Vector3(orilla.x, _piso(orilla) + 0.05, orilla.z), orilla + Vector3.RIGHT)
	await _hacer(FuenteGuion.new().tramo(200, Vector3(1, 0, 0)).tramo(60, Vector3.ZERO))
	verificar(_paso_algo(Hecho.Tipo.AL_AGUA), "se mojo")
	verificar(not _simulacion.zona.esta_en_el_agua(_gato.global_position), "salio")
	var lejos := _gato.global_position.distance_to(_simulacion.zona.punto_inicial().origin)
	verificar(lejos > 8.0 and _gato.global_position.x > 10.0, "sigue en la orilla")


func prueba_cruzar_por_el_puente() -> void:
	await _recorrer([Vector3(8, 0, 4), Vector3(16, 1.25, 4), Vector3(24, 0, 4)])


func prueba_cruzar_por_las_piedras() -> void:
	var camino: Array[Vector3] = [Vector3(3.5, 0, -24)]
	for i in 6:
		camino.append(_de_escena("Bloques/Piedra%d" % (i + 1)))
	camino.append(Vector3(15, 0, -24))
	await _recorrer(camino)


func prueba_techo_de_la_panaderia() -> void:
	var casa := _de_escena("Bloques/Panaderia")
	var fardito := _de_escena("Bloques/FarditoPan")
	var fardo := _de_escena("Bloques/FardoPan")
	await _recorrer(
		[
			fardito + Vector3(1.0, 0, 0),
			fardito + Vector3.UP * 0.44,
			_de_escena("Bloques/Barril1") + Vector3.UP * 0.8,
			fardo + Vector3.UP * 1.66,
			Vector3(fardo.x, casa.y + 2.3, fardo.z + 1.2),
			Vector3(casa.x + 2.3, casa.y + 3.0, casa.z - 2.0),
			Vector3(casa.x + 1.2, casa.y + 3.9, casa.z)
		]
	)


func prueba_guarida_del_molino() -> void:
	var guarida := _de_escena("Lugares/Guarida")
	await _recorrer([Vector3(-22, 0, -11), Vector3(-26, 0, -18), Vector3(-26.6, 0, -22.2), guarida])


func _tirar(cuales: Array[String], desde: Vector3) -> void:
	_junto_a("Objetos/" + cuales[0], desde)
	for cual in cuales:
		var objeto := _de("Objetos/" + cual)
		_poner(objeto + desde + Vector3.UP * 0.05, objeto)
		var guion := FuenteGuion.new().tramo(10, Vector3.ZERO)
		await _hacer(guion.tramo(90, Vector3.ZERO, ZARPAZO).tramo(60, Vector3.ZERO))


## Arranca sin vecinos, parado al lado de algo y mirandolo.
func _junto_a(que: String, desde: Vector3) -> void:
	_empezar(_sin_vecinos())
	_poner(_de(que) + desde, _de(que))


func _sin_vecinos() -> DatosVida:
	var vida := DatosVida.new()
	vida.zona = "campina"
	vida.travesuras = Catalogo.vidas["francia"].travesuras
	return vida


func _empezar(vida: DatosVida) -> void:
	add_child(_simulacion)
	_simulacion.cargar_vida(vida)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())


func _poner(lugar: Vector3, mirando: Vector3) -> void:
	var foto := FotoActor.new()
	foto.posicion = lugar
	foto.rumbo = atan2(mirando.x - lugar.x, mirando.z - lugar.z)
	_gato.restaurar(foto)


func _de(que: String) -> Vector3:
	return (_simulacion.zona.get_node(que) as Node3D).global_position


## Donde esta algo, antes de tener la simulacion andando.
func _de_escena(que: String) -> Vector3:
	if _molde == null:
		_molde = load("res://mundo/zonas/campina.tscn").instantiate()
	return (_molde.get_node(que) as Node3D).position


func _exit_tree() -> void:
	if _molde != null:
		_molde.free()


func _piso(lugar: Vector3) -> float:
	var terreno: Terreno = _simulacion.zona.get_node("Bloques/Terreno")
	return terreno.altura(lugar.x, lugar.z)


func _recorrer(camino: Array[Vector3]) -> void:
	_empezar(_sin_vecinos())
	var completo: Array[Vector3] = []
	for lugar in camino:
		# Con altura cero va sobre el terreno.
		completo.append(lugar if lugar.y != 0.0 else Vector3(lugar.x, _piso(lugar), lugar.z))
	_poner(completo[0] + Vector3.UP * 0.05, completo[1])
	var piloto := FuentePiloto.new()
	piloto.conducir(_gato, completo)
	for i in PASOS_MAXIMOS:
		await _paso()
		if piloto.llego():
			break
	verificar(piloto.llego(), "quedo en %s yendo a %s" % [_gato.global_position, piloto.proximo()])


func _hacer(guion: FuenteGuion) -> void:
	_gato.fuente = guion
	while not guion.termino():
		await _paso()


func _paso() -> void:
	await get_tree().physics_frame
	_hechos.append_array(_simulacion.paso(get_physics_process_delta_time()).hechos)


func _ida_y_vuelta(hacia: Vector3, veces: int) -> FuenteGuion:
	var guion := FuenteGuion.new().tramo(20, Vector3.ZERO)
	for i in veces:
		guion.tramo(45, hacia * (0.5 if i % 2 == 0 else -0.5))
	return guion


func _cumplio(clave: String) -> bool:
	return _hechos.any(
		func(hecho: Hecho) -> bool:
			return hecho.tipo == Hecho.Tipo.TRAVESURA and hecho.que == StringName(clave)
	)


func _paso_algo(tipo: Hecho.Tipo) -> bool:
	return _hechos.any(func(hecho: Hecho) -> bool: return hecho.tipo == tipo)
