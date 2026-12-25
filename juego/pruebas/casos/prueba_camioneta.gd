extends Prueba
## La camioneta: quedarse arriba, caerse, subirse, tirarle cosas y que siempre se la pueda frenar.

const PASO := 1.0 / 60.0

var _simulacion: Simulacion
var _gato: Gato
var _hechos: Array[Hecho] = []


func prueba_en_el_techo_no_se_corre() -> void:
	_empezar()
	_transito().conductor().aciertos = 0
	_subir(Vector3(0, 0, -0.5))
	for i in 30:
		await _un_paso(Tipos.Boton.AGARRARSE)
	var movil := _transito().vehiculo()
	var antes := movil.to_local(_gato.global_position)
	var peor := 0.0
	for i in 60 * 60:
		_gato.unas.fuerza.descansar(1.0)
		await _un_paso(Tipos.Boton.AGARRARSE)
		peor = maxf(peor, movil.to_local(_gato.global_position).distance_to(antes))
	verificar(peor < 0.02, "en un minuto se corrio %.3f m" % peor)


func prueba_en_la_curva_hay_que_agarrarse() -> void:
	for agarrado: bool in [true, false]:
		_empezar()
		_subir(Vector3(0, 0, -0.5))
		var arriba := true
		for i in 60 * 9:
			await _un_paso(Tipos.Boton.AGARRARSE if agarrado and i % 480 < 420 else 0)
			arriba = arriba and not _paso_esto(Hecho.Tipo.CAYO)
		iguales(arriba, agarrado, "agarrado: %s, sigue arriba" % agarrado)


func prueba_debajo_del_cartel_hay_que_agazaparse() -> void:
	for agarrado: bool in [true, false]:
		_empezar()
		var movil := _transito().vehiculo()
		movil.poner(movil.trayecto.metros_de(Vector3(21.5, 0, 10)))
		_subir(Vector3(0, 0, -0.5))
		var arriba := true
		for i in 60 * 4:
			await _un_paso(Tipos.Boton.AGARRARSE if agarrado else 0)
			arriba = arriba and not _paso_esto(Hecho.Tipo.CAYO)
		iguales(arriba, agarrado, "agazapado: %s, sigue arriba" % agarrado)


func prueba_cada_vuelta_da_dos_oportunidades() -> void:
	_empezar()
	var movil := _transito().vehiculo()
	var buenas := 0
	for apoyo: Marker3D in _simulacion.zona.find_children("Apoyo*", "Marker3D", true, false):
		var cerca := movil.trayecto.lugar(movil.trayecto.metros_de(apoyo.global_position)).origin
		var falta := apoyo.global_position - cerca
		var al_techo := Vector2(falta.x, falta.z).length() - movil.medida.x * 0.5
		var alto := apoyo.global_position.y - cerca.y - movil.medida.y
		buenas += int(al_techo < 1.6 and alto > 0.0 and alto < 1.5)
	verificar(buenas >= 2, "%d lugares desde donde saltar" % buenas)


func prueba_al_que_se_cae_se_lo_devuelve_enseguida() -> void:
	_empezar()
	_transito().conductor().aciertos = 1
	_subir(Vector3(0, 0, -0.5))
	for i in 20:
		await _un_paso(Tipos.Boton.AGARRARSE)
	var segundos := -1.0
	for i in 60 * 6:
		_gato.fuente = FuenteGuion.new().tramo(2, _transito().vehiculo().global_basis.x)
		await _avanzar()
		var en_toldo := _gato.global_position.y > 2.5 and _gato.is_on_floor()
		if en_toldo and not _gato.montura.montado():
			segundos = i * PASO
			break
	verificar(segundos > 0.0 and segundos < 5.0, "volvio a un toldo a los %.1f s" % segundos)


func prueba_ocho_de_diez_tiros_pegan() -> void:
	_empezar()
	var movil := _transito().vehiculo()
	var cosa: Objeto = _simulacion.zona.find_child("Tirar1")
	var pegaron := 0
	for i in 10:
		_transito().conductor().empezar_de_nuevo()
		movil.poner(movil.trayecto.metros_de(Vector3(18.7, 0, -7 + i * 0.4)))
		movil.rapidez = 4.0
		_subir(Vector3(0.05 * (i - 5), 0, 0.5 + 0.07 * i))
		_gato.manos.recibir(Agarrable.de(cosa), _gato.numero)
		for paso in 6:
			await _un_paso(0)
		await _un_paso(Tipos.Boton.ZARPAZO)
		for paso in 80:
			await _un_paso(Tipos.Boton.AGARRARSE)
		pegaron += _transito().conductor().aciertos
	verificar(pegaron >= 8, "pegaron %d de 10" % pegaron)


func prueba_al_tercer_acierto_queda_siempre_en_el_mismo_lugar() -> void:
	var lugares: Array[Vector3] = []
	for desde: float in [2.0, 25.0, 47.0, 58.0]:
		_empezar()
		_transito().vehiculo().poner(desde)
		_transito().conductor().aciertos = 3
		for i in 60 * 40:
			await _un_paso(0)
			if _transito().conductor().termino():
				break
		lugares.append(_transito().vehiculo().global_position)
	for lugar in lugares:
		verificar(lugar.distance_to(lugares[0]) < 0.15, "quedo en %s y en %s" % [lugares[0], lugar])


func prueba_frena_antes_de_tocar_a_alguien() -> void:
	_empezar()
	var movil := _transito().vehiculo()
	movil.poner(movil.trayecto.metros_de(Vector3(18.7, 0, -6)))
	_gato.global_position = Vector3(18.7, 0.05, 4)
	var cerca := INF
	for i in 60 * 6:
		await _un_paso(0)
		var frente := movil.global_position + movil.global_basis.z * movil.medida.z * 0.5
		cerca = minf(cerca, _gato.global_position.z - frente.z)
	verificar(cerca > 0.15, "freno a %.2f m" % cerca)
	verificar(movil.rapidez < 0.05, "y espera")
	_gato.global_position = Vector3(22, 6.1, 0)
	for i in 60 * 3:
		await _un_paso(0)
	verificar(movil.rapidez > 3.0, "cuando se corre, sigue")


func prueba_siempre_se_la_puede_frenar() -> void:
	for torpe: bool in [false, true]:
		var frenadas := 0
		var mas_larga := 0
		for semilla in 25:
			_empezar()
			_transito().conductor().aciertos = 0
			_llevar_a_un_toldo()
			Polizon.new(_gato, _transito(), semilla, torpe)
			for i in 60 * 240:
				await _avanzar()
				# En la historia siempre cuenta caerse; en la practica, despues del primer acierto.
				if _paso_esto(Hecho.Tipo.CAYO) or _esta_en_la_calle():
					_llevar_a_un_toldo()
				if _transito().conductor().termino():
					frenadas += 1
					mas_larga = maxi(mas_larga, i / 60)
					break
		iguales(frenadas, 25, "torpe: %s, la mas larga %d s" % [torpe, mas_larga])


func _exit_tree() -> void:
	_terminar()


func _terminar() -> void:
	if _simulacion != null:
		_simulacion.free()
		_simulacion = null


func _empezar() -> void:
	_terminar()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_zona("practica")
	_transito().conductor().descanso = 0.0
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())


func _transito() -> Transito:
	return _simulacion.zona.transito


func _subir(donde: Vector3) -> void:
	var movil := _transito().vehiculo()
	var foto := FotoActor.new()
	foto.posicion = movil.to_global(donde + Vector3.UP * (movil.medida.y + 0.02))
	foto.velocidad = movil.global_basis.z * movil.rapidez
	foto.rumbo = movil.global_rotation.y
	_gato.restaurar(foto)


func _llevar_a_un_toldo() -> void:
	var lugar := _transito().proximo_apoyo()
	var foto := FotoActor.new()
	foto.posicion = lugar.origin
	foto.rumbo = lugar.basis.get_euler().y
	_gato.restaurar(foto)


func _esta_en_la_calle() -> bool:
	return _gato.is_on_floor() and _gato.global_position.y < 0.5


func _paso_esto(tipo: Hecho.Tipo) -> bool:
	return _hechos.any(func(hecho: Hecho) -> bool: return hecho.tipo == tipo)


func _un_paso(botones: int) -> void:
	var sostiene := botones & Tipos.Boton.AGARRARSE
	_gato.fuente = FuenteGuion.new().tramo(2, Vector3.ZERO, botones, sostiene)
	await _avanzar()


func _avanzar() -> void:
	await get_tree().physics_frame
	_hechos = _simulacion.paso(PASO).hechos
