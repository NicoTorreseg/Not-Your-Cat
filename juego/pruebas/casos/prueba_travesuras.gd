extends Prueba
## Juega cada travesura de verdad, en el pueblo, y comprueba que cuenta.

const ZARPAZO := Tipos.Boton.ZARPAZO
const USAR := Tipos.Boton.USAR
const FONDO := Vector3(0, 0, 1)

var _simulacion := Simulacion.new()
var _gato: Gato
var _hechos: Array[Hecho] = []


func prueba_balde_al_agua() -> void:
	_empezar(Vector3(0.45, -0.04, -15.1), PI / 2.0)
	await _hacer(FuenteGuion.new().tramo(10, Vector3.ZERO).tramo(140, Vector3.ZERO, ZARPAZO))
	verificar(_cumplio("balde"), "no cumplio")


func prueba_robar_un_pescado() -> void:
	_empezar(Vector3(3.95, 0.67, 0.12), 0.0)
	var guion := FuenteGuion.new().tramo(15, Vector3.ZERO).tramo(10, Vector3.ZERO, USAR)
	await _hacer(guion.tramo(140, Vector3(-0.4, 0, -1)))
	verificar(_paso(Hecho.Tipo.TOMADO), "no lo agarro")
	verificar(_gato.manos.carga() != 0, "no lo lleva")
	verificar(_cumplio("pescado"), "no cumplio")


func prueba_lo_que_esta_en_la_boca_no_se_ve_dos_veces() -> void:
	_empezar(Vector3(3.95, 0.67, 0.12), 0.0)
	var pescado := _simulacion.zona.objeto(&"pescado")
	var en_la_boca: Array = _simulacion.zona.para_la_boca(pescado.numero)
	add_child(en_la_boca[0])
	verificar(not pescado.visible, "el de verdad se esconde")
	en_la_boca[0].free()
	verificar(pescado.visible, "y vuelve a verse al soltarlo")
	iguales(_simulacion.zona.para_la_boca(9999), [], "un numero que no existe")


func prueba_redes() -> void:
	_empezar(Vector3(-2.7, -0.04, -20.2), 0.0)
	await _hacer(_ida_y_vuelta(Vector3(1, 0, 0), 4))
	verificar(_cumplio("redes"), "no cumplio")


func prueba_tazas_una_por_una() -> void:
	_empezar(Vector3(-1.1, 0.8, 7.42), PI)
	var guion := FuenteGuion.new().tramo(10, Vector3.ZERO)
	for i in 3:
		guion.tramo(35, Vector3.ZERO, ZARPAZO).tramo(9, Vector3(0.5, 0, 0)).tramo(
			6, Vector3(0, 0, -0.1)
		)
	await _hacer(guion.tramo(60, Vector3.ZERO, ZARPAZO).tramo(120, Vector3.ZERO))
	var tiradas := _hechos.filter(_es_taza_tirada).size()
	verificar(tiradas >= 2, "tiro %d tazas" % tiradas)


func prueba_sabanas() -> void:
	_empezar(Vector3(-1.2, 0.5, 4.7), 0.0)
	await _hacer(_ida_y_vuelta(Vector3(1, 0, 0), 4))
	verificar(_cumplio("sabanas"), "no cumplio")


func prueba_puerta_de_papel() -> void:
	_empezar(Vector3(0.75, 0.32, 7.25), 0.0)
	var guion := FuenteGuion.new().tramo(10, Vector3.ZERO)
	for i in 3:
		guion.tramo(40, Vector3.ZERO, ZARPAZO)
	await _hacer(guion)
	verificar(_cumplio("puerta"), "no cumplio")


func prueba_siesta_en_el_futon() -> void:
	_empezar(Vector3(1.8, 0.45, 7.1), 0.0)
	await _hacer(FuenteGuion.new().tramo(20, Vector3.ZERO).tramo(200, Vector3.ZERO, USAR))
	verificar(_cumplio("futon"), "no cumplio")


func prueba_campana() -> void:
	_empezar(Vector3(7.6, 1.3, -8.25), PI)
	await _hacer(FuenteGuion.new().tramo(10, Vector3.ZERO).tramo(40, Vector3.ZERO, ZARPAZO))
	verificar(_cumplio("campana"), "no cumplio")


func prueba_robar_una_sandalia() -> void:
	_empezar(Vector3(9.4, 1.3, -6.65), PI)
	var guion := FuenteGuion.new().tramo(15, Vector3.ZERO).tramo(10, Vector3.ZERO, USAR)
	await _hacer(guion.tramo(120, Vector3(0, 0, 1)))
	verificar(_cumplio("sandalia"), "no cumplio")


func prueba_jardin_de_arena() -> void:
	_empezar(Vector3(4.6, 0.1, -7.6), 0.0)
	await _hacer(_ida_y_vuelta(Vector3(1, 0, 0), 12))
	verificar(_cumplio("arena"), "no cumplio")


func prueba_repetirla_da_menos_fama() -> void:
	var progreso := Progreso.new()
	var travesura := Catalogo.travesuras["balde"]
	iguales(progreso.cumplir(travesura), travesura.fama, "primera vez")
	verificar(progreso.cumplir(travesura) < travesura.fama, "la segunda vale menos")
	var copia := Progreso.desde(JSON.parse_string(JSON.stringify(progreso.a_datos())))
	iguales(copia.a_datos(), progreso.a_datos(), "ida y vuelta del guardado")


func _empezar(lugar: Vector3, rumbo: float) -> void:
	add_child(_simulacion)
	# Sin vecinos: aca se prueba la travesura, no si te atrapan.
	var vida := DatosVida.new()
	vida.zona = "plaza"
	vida.travesuras = Catalogo.vidas["japon"].travesuras
	_simulacion.cargar_vida(vida)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	var foto := FotoActor.new()
	foto.posicion = lugar
	foto.rumbo = rumbo
	_gato.restaurar(foto)


func _hacer(guion: FuenteGuion) -> void:
	_gato.fuente = guion
	while not guion.termino():
		await get_tree().physics_frame
		_hechos.append_array(_simulacion.paso(get_physics_process_delta_time()).hechos)


func _ida_y_vuelta(hacia: Vector3, veces: int) -> FuenteGuion:
	var guion := FuenteGuion.new().tramo(10, Vector3.ZERO)
	for i in veces:
		guion.tramo(45, hacia * (0.5 if i % 2 == 0 else -0.5))
	return guion


func _cumplio(clave: String) -> bool:
	return _hechos.any(
		func(hecho: Hecho) -> bool:
			return hecho.tipo == Hecho.Tipo.TRAVESURA and hecho.que == StringName(clave)
	)


func _paso(tipo: Hecho.Tipo) -> bool:
	return _hechos.any(func(hecho: Hecho) -> bool: return hecho.tipo == tipo)


func _es_taza_tirada(hecho: Hecho) -> bool:
	return hecho.tipo == Hecho.Tipo.TIRADO and hecho.que == &"taza"
