extends Prueba
## Los vecinos notan, se enojan, corren, se cansan y se encarinan.

const USAR := Tipos.Boton.USAR

var _simulacion := Simulacion.new()
var _gato: Gato
var _animos: Array[int] = []
var _hechos: Array[Hecho] = []


func prueba_rutina_va_de_un_lugar_a_otro() -> void:
	var vecino := _empezar("pescador", Vector3(-12, 0.1, 10))
	var recorrido := 0.0
	var antes := vecino.global_position
	for i in 1500:
		await _paso()
		recorrido += vecino.global_position.distance_to(antes)
		antes = vecino.global_position
	verificar(recorrido > 6.0, "camino %.1f m" % recorrido)
	iguales(_animos, [Tipos.Animo.TRANQUILO], "sin motivos no se altera")


## El pescador quedaba trabado para siempre en el escalon del muelle, y el monje en la escalera.
func prueba_nadie_se_traba_en_su_rutina() -> void:
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas["japon"])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	for clave in Catalogo.vidas["japon"].vecinos:
		var vecino := _simulacion.vecino(clave)
		var faltan: Array = vecino.rutina.map(
			func(lugar: Transform3D) -> Vector3: return lugar.origin
		)
		for i in 7000:
			await _paso()
			var aca := vecino.global_position
			faltan = faltan.filter(func(l: Vector3) -> bool: return l.distance_to(aca) > 0.6)
			if faltan.is_empty():
				break
		iguales(faltan, [], "%s no llego a" % clave)


func prueba_persigue_del_muelle_a_la_plaza() -> void:
	var vecino := _empezar("pescador", Vector3(1.5, 0.1, -8))
	_poner(vecino, Vector3(0.3, -0.06, -14.5), 0.0)
	await _pasos(3)
	vecino.perseguir(_gato)
	await _pasos(260)
	verificar(_hubo(Hecho.Tipo.ATRAPADO), "sube el escalon y lo atrapa")


func prueba_corriendo_derecho_siempre_se_escapa() -> void:
	for clave in Catalogo.vidas["japon"].vecinos:
		var corre := Catalogo.vecinos[clave].velocidad_correr
		var gato := Catalogo.movimientos["gato"].velocidad_correr
		verificar(corre < gato, "%s corre a %.2f y el gato a %.2f" % [clave, corre, gato])


func prueba_ve_el_robo_y_atrapa_al_que_no_escapa() -> void:
	var vecino := _empezar("pescador", Vector3(0, 0.1, -6))
	_poner(vecino, Vector3(0, 0, -9), 0.0)
	_acusar(vecino, Hecho.Tipo.ROBADO, &"pescado")
	await _pasos(420)
	verificar(Tipos.Animo.ENOJADO in _animos, "se enojo")
	verificar(Tipos.Animo.PERSIGUIENDO in _animos, "lo corrio")
	verificar(_hubo(Hecho.Tipo.ATRAPADO), "lo atrapo")
	var a_la_guarida := _simulacion.zona.lugar_guarida().origin
	cerca(_gato.global_position.distance_to(a_la_guarida), 0.0, 0.5, "desperto en la guarida")


func prueba_al_atraparlo_con_algo_en_la_boca_queda_conforme() -> void:
	var vecino := _empezar("pescador", Vector3(0, 0.1, -6))
	_poner(vecino, Vector3(0, 0, -8), 0.0)
	await _paso()
	_gato.manos.recibir(Agarrable.de(_simulacion.zona.objeto(&"pescado")), _gato.numero)
	vecino.perseguir(_gato)
	await _pasos(180)
	verificar(_hubo(Hecho.Tipo.ATRAPADO), "lo atrapo")
	var despues := _animos.slice(_animos.find(Tipos.Animo.PERSIGUIENDO) + 1)
	verificar(Tipos.Animo.CURIOSO not in despues, "no se pone a buscar: %s" % [despues])


func prueba_no_alcanza_a_un_gato_en_lo_alto() -> void:
	var vecino := _empezar("pescador", Vector3(-9.5, 4.6, -6.5))
	_poner(vecino, Vector3(-6.0, 0, -6.5), -PI / 2.0)
	_acusar(vecino, Hecho.Tipo.ROBADO, &"pescado")
	await _pasos(700)
	verificar(not _hubo(Hecho.Tipo.ATRAPADO), "no lo atrapo")
	verificar(_animos[-1] in [Tipos.Animo.TRANQUILO, Tipos.Animo.CANSADO], "se rindio")


func prueba_no_ve_a_un_gato_escondido() -> void:
	var vecino := _empezar("pescador", Vector3(-4.4, 0.05, -3.2))
	_poner(vecino, Vector3(-1.5, 0, -3.2), -PI / 2.0)
	await _pasos(5)
	verificar(_gato.entorno.escondido, "el pasto esconde")
	verificar(not vecino.sentidos.ve(_gato), "no lo ve")


func prueba_el_monje_nunca_corre() -> void:
	var vecino := _empezar("monje", Vector3(9.5, 0.1, 0.5))
	_poner(vecino, Vector3(9.5, 1.26, -6), 0.0)
	_acusar(vecino, Hecho.Tipo.ROBADO, &"sandalia")
	await _pasos(300)
	verificar(Tipos.Animo.ENOJADO in _animos, "se enojo")
	verificar(Tipos.Animo.PERSIGUIENDO not in _animos, "no corrio")


func prueba_un_gato_quieto_lo_encarina() -> void:
	var vecino := _empezar("posadera", Vector3(0.4, 0.05, 5.4))
	await _pasos(200)
	verificar(Tipos.Animo.ENCARINADO in _animos, "se encarino")
	iguales(vecino.paciencia.valor, 1.0, "paciencia entera")


func prueba_la_lengua_da_ternura() -> void:
	await _enternecer(Hecho.Tipo.LENGUA)


func prueba_pedir_da_ternura() -> void:
	var vecino := await _enternecer(Hecho.Tipo.PIDIO)
	iguales(vecino.paciencia.valor, 1.0, "le perdona todo")


func prueba_no_oye_lo_que_pasa_lejos() -> void:
	var vecino := _empezar("pescador", Vector3(9.5, 1.3, -6))
	_acusar(vecino, Hecho.Tipo.TIRADO, &"balde")
	await _pasos(5)
	iguales(_animos, [Tipos.Animo.TRANQUILO], "ni se entero")


func _enternecer(como: Hecho.Tipo) -> Vecino:
	var vecino := _empezar("posadera", Vector3(0, 0.1, -3))
	_poner(vecino, Vector3(0, 0, -6), 0.0)
	vecino.paciencia.molestar(Hecho.Tipo.GOLPE)
	_acusar(vecino, como, &"")
	await _pasos(5)
	verificar(Tipos.Animo.ENCARINADO in _animos, "se encarino")
	return vecino


func _empezar(clave: String, lugar_gato: Vector3) -> Vecino:
	add_child(_simulacion)
	var vida := DatosVida.new()
	vida.zona = "plaza"
	vida.vecinos = PackedStringArray([clave])
	_simulacion.cargar_vida(vida)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	var foto := FotoActor.new()
	foto.posicion = lugar_gato
	_gato.restaurar(foto)
	return _simulacion.vecino(clave)


func _poner(vecino: Vecino, lugar: Vector3, rumbo: float) -> void:
	vecino.global_position = lugar
	vecino.rotation.y = rumbo


func _acusar(vecino: Vecino, tipo: Hecho.Tipo, que: StringName) -> void:
	await _paso()
	vecino.enterarse(Hecho.crear(tipo, _gato.numero, que, _gato.global_position))


func _pasos(cantidad: int) -> void:
	for i in cantidad:
		await _paso()


func _paso() -> void:
	await get_tree().physics_frame
	var cuadro := _simulacion.paso(get_physics_process_delta_time())
	_hechos.append_array(cuadro.hechos)
	var animo := cuadro.actor(Cuadro.PRIMER_VECINO).estado
	if _animos.is_empty() or _animos[-1] != animo:
		_animos.append(animo)


func _hubo(tipo: Hecho.Tipo) -> bool:
	return _hechos.any(func(hecho: Hecho) -> bool: return hecho.tipo == tipo)
