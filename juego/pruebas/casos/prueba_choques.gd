extends Prueba
## Nada se atraviesa ni atrapa: gatos contra personas, personas entre si, barriles y cuestas.

const LADOS := 12
## Entre los centros de un gato y una persona, y entre los de dos personas.
const TOCANDO_GATO := 0.26
const TOCANDO_VECINO := 0.36

var _simulacion := Simulacion.new()
var _gato: Gato


func prueba_el_gato_no_atraviesa_a_una_persona() -> void:
	_empezar("plaza", ["posadera"])
	var vecina := _simulacion.vecino("posadera")
	for hacia: Vector3 in [Vector3.RIGHT, Vector3.BACK, Vector3(1, 0, 1).normalized()]:
		vecina.global_position = Vector3(0, 0, -3)
		_poner(vecina.global_position - hacia * 1.5, hacia)
		_gato.fuente = FuenteGuion.new().tramo(5, Vector3.ZERO).tramo(60, hacia)
		var cerca_estuvo := INF
		for i in 65:
			await _paso()
			vecina.velocity = Vector3.ZERO
			cerca_estuvo = minf(cerca_estuvo, _entre(_gato, vecina))
		verificar(cerca_estuvo > TOCANDO_GATO, "se metio adentro: %.2f m" % cerca_estuvo)
		verificar(cerca_estuvo < 0.6, "ni se le acerco: %.2f m" % cerca_estuvo)


func prueba_nadie_se_queda_en_la_cabeza_de_otro() -> void:
	_empezar("plaza", ["posadera"])
	var vecina := _simulacion.vecino("posadera")
	_poner(vecina.global_position + Vector3.UP * 1.9, Vector3.BACK)
	await _pasos(120)
	verificar(_gato.global_position.y < 0.5, "sigue a %.2f m" % _gato.global_position.y)


func prueba_dos_vecinos_se_cruzan_sin_tocarse() -> void:
	_empezar("plaza", ["posadera", "pescador"])
	var ella := _simulacion.vecino("posadera")
	var el := _simulacion.vecino("pescador")
	var aca := Vector3(-3, 0, -3)
	var alla := Vector3(3, 0, -3)
	_de_aca_para_alla(ella, aca, alla)
	_de_aca_para_alla(el, alla, aca)
	var cerca_estuvieron := INF
	for i in 700:
		await _paso()
		cerca_estuvieron = minf(cerca_estuvieron, _entre(ella, el))
		if ella.global_position.distance_to(alla) < 0.5:
			break
	verificar(cerca_estuvieron > TOCANDO_VECINO, "se tocaron: %.2f m" % cerca_estuvieron)
	verificar(ella.global_position.distance_to(alla) < 0.5, "no llego")


func prueba_un_vecino_rodea_al_gato_echado() -> void:
	_empezar("plaza", ["posadera"])
	var ella := _simulacion.vecino("posadera")
	_de_aca_para_alla(ella, Vector3(-3, 0, -3), Vector3(3, 0, -3))
	_poner(Vector3(0, 0.05, -3), Vector3.BACK)
	await _pasos(20)
	var antes := _gato.global_position
	var cerca_estuvo := INF
	for i in 600:
		await _paso()
		cerca_estuvo = minf(cerca_estuvo, _entre(ella, _gato))
	verificar(cerca_estuvo > TOCANDO_GATO, "lo piso: %.2f m" % cerca_estuvo)
	verificar(_gato.global_position.distance_to(antes) < 0.1, "lo empujo")


## El gato se metia adentro del barril por el hueco de la tapa y no salia mas.
func prueba_no_se_mete_adentro_de_un_barril() -> void:
	_empezar("campina", [])
	for nombre: String in ["Barril1", "Barril3", "Fardo1", "Fogon"]:
		var cosa: Node3D = _simulacion.zona.get_node("Bloques/" + nombre)
		var centro := cosa.global_position
		var alto := Modelos.mallas(cosa.modelo)[0].get_aabb().end.y
		var entro := []
		for i in LADOS:
			var hacia := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / LADOS)
			_poner(centro - hacia * 1.1 + Vector3.UP * 0.1, hacia)
			_gato.fuente = FuenteGuion.new().tramo(60, hacia)
			for j in 60:
				await _paso()
				var lugar := _gato.global_position - centro
				if Vector2(lugar.x, lugar.z).length() < 0.2 and lugar.y < alto * 0.6:
					entro.append(i)
					break
		iguales(entro, [], "%s: lados por donde entro" % nombre)


func prueba_en_una_barranca_se_resbala() -> void:
	verificar(CalculoMovimiento.resbalon(Vector3.UP, 0.5).is_zero_approx(), "en lo plano no")
	var suave := Vector3(sin(0.4), cos(0.4), 0.0)
	verificar(CalculoMovimiento.resbalon(suave, 0.5).is_zero_approx(), "en una loma tampoco")
	var barranca := Vector3(sin(0.65), cos(0.65), 0.0)
	verificar(CalculoMovimiento.resbalon(barranca, 0.5).x > 0.5, "en una barranca si")
	verificar(CalculoMovimiento.resbalon(barranca, 1.0).is_zero_approx(), "un techo agarra")


func prueba_no_camina_de_costado_por_la_barranca_del_rio() -> void:
	_empezar("campina", [])
	var terreno: Terreno = _simulacion.zona.get_node("Bloques/Terreno")
	var lugar := Vector3(0.0, 0.0, 12.0)
	# Busca donde la orilla baja mas de 33 grados.
	while terreno.altura(lugar.x, 12.0) - terreno.altura(lugar.x + 0.3, 12.0) < 0.2:
		lugar.x += 0.1
	lugar.y = terreno.altura(lugar.x + 0.15, 12.0) + 0.05
	_poner(lugar + Vector3.RIGHT * 0.15, Vector3.BACK)
	_gato.fuente = FuenteGuion.new().tramo(80, Vector3.BACK * 0.5)
	var baja := lugar.y
	for i in 80:
		await _paso()
		baja = minf(baja, _gato.global_position.y)
	verificar(baja < lugar.y - 0.15, "se aguanto: bajo %.2f m" % (lugar.y - baja))


func _empezar(zona: String, vecinos: Array[String]) -> void:
	add_child(_simulacion)
	var vida := DatosVida.new()
	vida.zona = zona
	vida.vecinos = PackedStringArray(vecinos)
	_simulacion.cargar_vida(vida)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())


func _de_aca_para_alla(vecino: Vecino, aca: Vector3, alla: Vector3) -> void:
	vecino.global_position = aca
	vecino.rutina = [Transform3D(Basis(), alla), Transform3D(Basis(), aca)]


func _poner(lugar: Vector3, hacia: Vector3) -> void:
	var foto := FotoActor.new()
	foto.posicion = lugar
	foto.rumbo = atan2(hacia.x, hacia.z)
	_gato.restaurar(foto)


func _entre(uno: Node3D, otro: Node3D) -> float:
	var falta := uno.global_position - otro.global_position
	return Vector2(falta.x, falta.z).length()


func _pasos(cantidad: int) -> void:
	for i in cantidad:
		await _paso()


func _paso() -> void:
	await get_tree().physics_frame
	_simulacion.paso(get_physics_process_delta_time())
