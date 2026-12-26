extends Prueba
## Los actos 2 y 3, mision por mision, jugados por un bot. Cada una se empieza desde su comienzo:
## una que se rompe no tapa a las demas.

const PASO := 1.0 / 60.0
const VIDA := "tokio"

var _simulacion: Simulacion
var _gato: Gato
var _bot: Comediante


func prueba_tic_y_tac() -> void:
	await _jugar("mellizos", 150.0)


func prueba_bombo() -> void:
	await _jugar("bombo", 120.0)
	iguales(_estado().elecciones.get("bombo"), "amigo", "se acosto al lado")


func prueba_la_senora_aiko() -> void:
	await _jugar("aiko", 150.0)


func prueba_la_carrera() -> void:
	await _jugar("noche_1", 120.0)
	verificar(_estado().elecciones.has("carrera"), "queda anotado quien gano")


func prueba_el_duelo() -> void:
	await _jugar("duelo", 150.0)


func prueba_la_camioneta() -> void:
	await _jugar("camioneta", 240.0)


func prueba_los_torpes_tambien_llegan() -> void:
	for cual: String in ["mellizos", "bombo", "duelo", "camioneta"]:
		await _jugar(cual, 480.0, true)


func prueba_cada_regalo_sirve() -> void:
	for regalo: String in ["flor", "sonajero", "pescado"]:
		_empezar("noche_2")
		_estado().paso = 2
		_simulacion.historia.arrancar()
		_simulacion.director.cumplir(PackedStringArray(["gato", "toma", regalo]))
		_simulacion.director.cumplir(PackedStringArray(["gato", "en", "Tanque"]))
		_bot = Comediante.new(_simulacion, _gato)
		for i in 60 * 5:
			await _un_paso()
		iguales(_estado().elecciones.get("regalo"), regalo, "eligio")
		verificar("noche_2" in _estado().hechas, "se lo dio: " + regalo)


## Las tres historias, en los seis ordenes posibles, llegan al duelo pasando por las tres noches.
func prueba_cualquier_orden_llega_al_duelo() -> void:
	var tres: Array[String] = ["mellizos", "bombo", "aiko"]
	for a: String in tres:
		for b: String in tres:
			if a == b:
				continue
			var c: String = tres.filter(func(x: String) -> bool: return x != a and x != b)[0]
			var orden: Array[String] = [a, "noche_1", b, "noche_2", c, "noche_3"]
			orden.append_array(["duelo", "camioneta", "ventana"])
			_empezar("techos")
			_terminar_mision()
			for sigue in orden:
				if _estado().eligiendo:
					var opciones := _simulacion.historia.opciones()
					verificar(
						opciones.any(func(m: DatosMision) -> bool: return m.clave == sigue), sigue
					)
					_simulacion.director.cumplir(
						PackedStringArray(["gato", "en", _mision(sigue).comienza])
					)
					await _un_paso()
				iguales(_simulacion.historia.mision_actual().clave, sigue, " ".join(orden))
				_terminar_mision()
			verificar(_simulacion.historia.termino(), "y termina")


## Lo que le regalo a Hana y las prendas que encontro siguen en la vida que viene.
func prueba_algo_queda_en_la_otra_vida() -> void:
	var ruta := "user://prueba_herencia.json"
	var vivida := Progreso.new()
	vivida.hallar("gorro")
	vivida.historia.elecciones["regalo"] = "sonajero"
	Herencia.dejar(vivida, "francia", ruta)
	var nueva := Guardado.cargar("francia", ruta)
	iguales(nueva.accesorio, "cascabel", "lo tiene puesto")
	verificar(nueva.tiene_prenda("gorro", Catalogo.accesorios["gorro"]), "y el gorro sigue")
	DirAccess.remove_absolute(ruta)


## Repetir un truco no sirve, y siempre quedan al menos dos por usar.
func prueba_cada_trampa_sirve_una_vez() -> void:
	_empezar("duelo")
	_estado().paso = 2
	_simulacion.historia.arrancar()
	await _un_paso()
	for vuelta in 2:
		_simulacion.director.cumplir(PackedStringArray(["gato", "en", "TrampaToldo"]))
		_simulacion.director.cumplir(PackedStringArray(["capitan", "en", "BajoTrampaToldo"]))
		_gato.gesticular(Tipos.Accion.ZARPAZO)
		for i in 10:
			await _un_paso()
		_gato.fuente = FuenteIntencion.new()
		for i in 60 * 5:
			_gato.guarida = _simulacion.zona.lugar("Refugio")
			await _un_paso()
	iguales(_estado().marcados.size(), 1, "la misma no cuenta dos veces")
	verificar(_simulacion.historia.metas(_gato.foto()).size() >= 2, "quedan por usar")


func _jugar(clave: String, limite: float, torpe := false) -> void:
	_empezar(clave)
	_bot = Comediante.new(_simulacion, _gato, torpe)
	var mision := _mision(clave)
	_simulacion.historia.arrancar()
	# El viaje hasta ahi ya lo prueban los recorridos.
	var desde := mision.comienza if not mision.comienza.is_empty() else mision.pasos[0].desde
	if mision.pasos[0].tipo == DatosPaso.Tipo.LLEGAR:
		desde = mision.pasos[0].lugares[0]
	_simulacion.director.cumplir(PackedStringArray(["gato", "en", desde]))
	var segundos := 0.0
	var antes: DatosPaso = null
	while segundos < limite and not clave in _estado().hechas:
		var cuadro := await _un_paso()
		segundos += PASO
		for hecho in cuadro.hechos:
			if hecho.tipo == Hecho.Tipo.ATRAPADO:
				print("     atrapado a los %.1f" % segundos)
				_bot.volver_a_empezar()
		if _simulacion.historia.paso_actual() != antes:
			antes = _simulacion.historia.paso_actual()
			if antes != null:
				print("  %5.1f s  %s%s" % [segundos, antes.cartel, antes.dialogo])
	verificar(clave in _estado().hechas, "%s: se quedo en %s" % [clave, _bot.donde()])


func _terminar_mision() -> void:
	var historia := _simulacion.historia
	var cual := historia.mision_actual()
	while not cual.clave in _estado().hechas:
		historia.saltear()


func _mision(clave: String) -> DatosMision:
	return Catalogo.misiones[clave]


func _estado() -> EstadoHistoria:
	return _simulacion.historia.estado


func _un_paso() -> Cuadro:
	await get_tree().physics_frame
	var cuadro := _simulacion.paso(PASO)
	_simulacion.historia.paso(cuadro.actor(_gato.numero), cuadro)
	return cuadro


func _empezar(clave: String) -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[VIDA])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	var estado := EstadoHistoria.new()
	var misiones := Catalogo.misiones_de(VIDA)
	estado.mision = misiones.find(_mision(clave))
	estado.elecciones = {"regalo": "flor"}
	_simulacion.contar(estado, misiones, _gato)
	_simulacion.historia.converso.connect(
		func(_dialogo: String) -> void: _simulacion.historia.seguir.call_deferred()
	)


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()
