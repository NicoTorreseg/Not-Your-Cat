extends Prueba
## La banda de Capitan: atrapa al que corre derecho o se queda quieto, corta el paso, sigue el
## olor y no llega a lo alto.

const PASO := 1.0 / 60.0
const TODOS: Array[String] = ["capitan", "tic", "tac", "bombo"]

var _simulacion: Simulacion
var _gato: Gato


func prueba_los_mellizos_alcanzan_al_que_corre_derecho() -> void:
	for clave: String in ["tic", "tac"]:
		_empezar_en_pista([clave], Vector3(0, 0.1, -20))
		_poner(clave, Vector3(0, 0, -26))
		Bot.directo(_gato, Vector3(0, 0, 400))
		_perro(clave).perseguir(_gato)
		var segundos := await _hasta_que_lo_atrapen(20.0)
		verificar(segundos > 8.0 and segundos < 16.0, "%s tardo %.1f s" % [clave, segundos])


func prueba_al_que_se_queda_quieto_lo_atrapan_siempre() -> void:
	for clave in TODOS:
		for lado in 4:
			_empezar_en_pista([clave], Vector3(0, 0.1, 0))
			_poner(clave, Vector3(0, 0, -6).rotated(Vector3.UP, lado * TAU / 4.0))
			_perro(clave).perseguir(_gato)
			var segundos := await _hasta_que_lo_atrapen(8.0)
			verificar(segundos > 0.0, "%s desde el lado %d" % [clave, lado])


func prueba_ninguno_llega_a_un_metro_y_medio() -> void:
	for clave in TODOS:
		_empezar_en_pista([clave], Vector3(0, 1.6, 0), Vector3(0.7, 1.5, 0.7))
		_poner(clave, Vector3(0, 0, -5))
		_perro(clave).perseguir(_gato)
		var segundos := await _hasta_que_lo_atrapen(20.0)
		verificar(segundos < 0.0, "%s lo alcanzo arriba" % clave)
		iguales(_perro(clave).conducta(), Tipos.Conducta.PATRULLA, "%s se cansa de esperar" % clave)


func prueba_siguen_el_olor_y_lo_pierden_en_el_agua() -> void:
	for con_agua: bool in [false, true]:
		_empezar_en_pista(["capitan"], Vector3(6, 0.1, 0))
		# Una pared larga: del otro lado no lo ve, solo lo puede oler.
		var pista := _simulacion.zona as Pista
		pista.agregar_sobre_piso(Vector3(0, 0, -1), Vector3(9, 2, 0.3))
		if con_agua:
			_charco(pista, Vector3(2, 0, 1.2))
		_poner("capitan", Vector3(12, 0, -8), PI)
		await _recorrer([Vector3(3, 0, 1.2), Vector3(-3, 0, 1.2)] as Array[Vector3])
		_gato.fuente = FuenteIntencion.new()
		var perro := _perro("capitan")
		perro.presa = _gato
		_poner("capitan", Vector3(5.2, 0, 0.6), PI)
		perro.sentidos = Sentidos.new(perro, 0.6, 0.0)
		perro.hacer(Tipos.Conducta.RASTREA)
		var segundos := await _hasta_que_lo_atrapen(8.0)
		iguales(segundos > 0.0, not con_agua, "lo encuentra por el olor, con agua: %s" % con_agua)


func prueba_el_rastro_dura_seis_segundos() -> void:
	var rastro := Rastro.new()
	rastro.pisar(Vector3.ZERO)
	rastro.pisar(Vector3(1, 0, 0))
	verificar(rastro.oler(Vector3(1.2, 0, 0), 0.5) == Vector3(1, 0, 0), "huele la mas fresca")
	verificar(rastro.sigue(Vector3.ZERO) == Vector3(1, 0, 0), "sabe hacia donde fue")
	for i in 59:
		rastro.pasar_tiempo(0.1)
	verificar(rastro.hay(), "a los 5,9 s todavia huele")
	for i in 3:
		rastro.pasar_tiempo(0.1)
	verificar(not rastro.hay(), "a los 6,2 s ya no")


func prueba_trabajan_en_banda() -> void:
	var cortaron := 0
	for semilla in 10:
		_empezar_en_el_pueblo(semilla)
		await _un_paso()
		await _un_paso()
		var azar := RandomNumberGenerator.new()
		azar.seed = semilla
		var fuga := Fuga.new(_gato)
		var corto := false
		for i in 60 * 10:
			if fuga.llego():
				fuga.ir_a(Fuga.SALIDAS[azar.randi() % Fuga.SALIDAS.size()])
			await _un_paso()
			corto = corto or _alguno_le_sale_adelante()
			if _gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
				break
		cortaron += int(corto)
	verificar(cortaron >= 6, "le cortaron el paso en %d de 10" % cortaron)


func prueba_en_el_pueblo_el_habil_se_salva() -> void:
	var salvado := 0
	var veces := 50
	for semilla in veces:
		_empezar_en_el_pueblo(semilla)
		await _un_paso()
		await _un_paso()
		Fuga.new(_gato).elegir_subida(_perros_ahora())
		var libre := true
		for i in 60 * 14:
			await _un_paso()
			if _gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
				libre = false
				if OS.has_environment("VER"):
					print(semilla, " ", _gato.global_position, " en ", i / 60.0)
				break
		salvado += int(libre)
	verificar(salvado >= 45, "se salvo %d de %d" % [salvado, veces])


func prueba_nadie_empuja_paredes_ni_se_mete_en_otro() -> void:
	var largas := OS.has_environment("PARTIDAS_LARGAS")
	_empezar_en_el_pueblo(3)
	_gato.fuente = Bot.curioso(_gato, 11)
	var peor := 0.0
	var trabado: Dictionary[Perro, float] = {}
	var antes: Dictionary[Perro, Vector3] = {}
	for i in 60 * (600 if largas else 60):
		await _un_paso()
		for perro in _perros_ahora():
			peor = maxf(peor, _metido(perro))
			var corre := (
				perro.conducta() == Tipos.Conducta.PERSIGUE and perro.pose == Tipos.Pose.LADRA
			)
			var lejos: float = perro.global_position.distance_to(antes.get(perro, Vector3.INF))
			var quieto := corre and lejos < 0.005 and perro.distancia(_gato.global_position) > 2.0
			trabado[perro] = trabado.get(perro, 0.0) + PASO if quieto else 0.0
			antes[perro] = perro.global_position
			if trabado[perro] > 2.0:
				verificar(false, "%s se trabo en %s" % [perro.datos.modelo, perro.global_position])
				return
	verificar(peor < 0.12, "uno se metio %.2f m en otro" % peor)


func prueba_la_foto_de_un_perro_viaja_entera() -> void:
	_empezar_en_pista(TODOS, Vector3(0, 0.1, 0))
	for i in 30:
		await _un_paso()
	for perro in _perros_ahora():
		var foto := perro.foto()
		var vuelta := FotoActor.desde_bytes(foto.a_bytes())
		iguales(vuelta.clase, Tipos.Clase.PERRO, "clase")
		iguales(vuelta.estado, foto.estado, "pose")
		verificar(vuelta.posicion.is_equal_approx(foto.posicion), "lugar")
		iguales(vuelta.a_bytes(), foto.a_bytes(), "todo lo demas")


func _exit_tree() -> void:
	_terminar()


func _terminar() -> void:
	if _simulacion != null:
		_simulacion.free()
		_simulacion = null


func _empezar_en_pista(claves: Array[String], lugar: Vector3, bloque := Vector3.ZERO) -> void:
	_terminar()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	var pista := Pista.new()
	if bloque != Vector3.ZERO:
		pista.agregar_sobre_piso(Vector3.ZERO, bloque)
	_simulacion.usar_zona(pista)
	_navegar(pista)
	for clave in claves:
		_simulacion.vecindario.agregar_perro(Catalogo.perros[clave], [] as Array[Transform3D])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_gato.global_position = lugar


## Un mapa de navegacion de un solo cuadrado: en la pista no hay por donde perderse.
func _navegar(pista: Pista) -> void:
	var lado := 500.0
	var malla := NavigationMesh.new()
	malla.vertices = PackedVector3Array(
		[
			Vector3(-lado, 0, -lado),
			Vector3(lado, 0, -lado),
			Vector3(lado, 0, lado),
			Vector3(-lado, 0, lado)
		]
	)
	malla.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var region := NavigationRegion3D.new()
	region.navigation_mesh = malla
	pista.add_child(region)


func _empezar_en_el_pueblo(semilla: int) -> void:
	_terminar()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas["practica"])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var salida: Vector3 = Fuga.SALIDAS[semilla % Fuga.SALIDAS.size()]
	_gato.global_position = salida
	var rumbo := azar.randf() * TAU
	for i in TODOS.size():
		var atras := Vector3(0, 0, azar.randf_range(6.0, 8.0)).rotated(Vector3.UP, rumbo + i * 0.25)
		_poner(TODOS[i], salida + atras)
		_perro(TODOS[i]).perseguir(_gato)


func _poner(clave: String, lugar: Vector3, rumbo := 0.0) -> void:
	var perro := _perro(clave)
	perro.global_position = lugar
	perro.velocity = Vector3.ZERO
	perro.rotation.y = rumbo


func _perro(clave: String) -> Perro:
	return _simulacion.vecindario.perro(clave)


func _perros_ahora() -> Array[Perro]:
	var lista: Array[Perro] = []
	for clave in TODOS:
		if _perro(clave) != null:
			lista.append(_perro(clave))
	return lista


func _charco(pista: Pista, lugar: Vector3) -> void:
	var charco := Rincon.new()
	charco.tipo = Rincon.Tipo.CHARCO
	charco.medida = Vector3(1.0, 0.5, 2.0)
	charco.position = lugar
	pista.add_child(charco)


func _recorrer(camino: Array[Vector3]) -> void:
	var bot := Bot.habil(_gato, camino)
	for i in 60 * 6:
		if bot.llego():
			return
		await _un_paso()


func _hasta_que_lo_atrapen(limite: float) -> float:
	for i in int(limite * 60.0):
		await _un_paso()
		if _gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
			return i * PASO
	return -1.0


func _alguno_le_sale_adelante() -> bool:
	var hacia := Vector3(_gato.velocity.x, 0, _gato.velocity.z).normalized()
	for perro in _perros_ahora():
		var falta := perro.global_position - _gato.global_position
		if perro.presa == _gato and falta.length() < 4.0 and falta.normalized().dot(hacia) > 0.2:
			return true
	return false


## Cuanto se superpone un perro con cualquier otro que no sea su presa.
func _metido(perro: Perro) -> float:
	var presentes := _simulacion.vecindario.presentes
	var peor := 0.0
	for otro in presentes.cuerpos():
		if otro == perro or otro is Gato:
			continue
		var hueco := presentes.radio(perro) + presentes.radio(otro)
		var altura := absf(otro.global_position.y - perro.global_position.y)
		if altura < 0.6:
			peor = maxf(peor, hueco - perro.distancia(otro.global_position))
	return peor


func _un_paso() -> void:
	await get_tree().physics_frame
	_simulacion.paso(PASO)
