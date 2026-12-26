extends Prueba
## El acto 1: que las misiones esten bien armadas, que se puedan terminar y que salir y volver
## en cualquier paso deje todo igual.

const PASO := 1.0 / 60.0
const VIDA := "tokio"
## Un renglon de 980 puntos con letra de 30 entra comodo hasta aca.
const LETRAS_POR_FRASE := 110
const CON_LUGARES: Array[String] = ["en", "va", "corre", "vuelve_a"]
const VERBOS: Array[String] = [
	"en",
	"va",
	"corre",
	"vuelve_a",
	"suelta",
	"tregua",
	"se_va",
	"vuelve",
	"arranca",
	"encierra",
	"recuerda",
	"al_lado",
	"toma",
	"hace",
	"deja",
	"acerca",
	"aparta",
	"ablanda",
	"rendida",
	"choca",
	"oye"
]

var _simulacion: Simulacion
var _gato: Gato
var _cuadro: Cuadro


func prueba_cada_paso_tiene_una_meta_y_sus_textos() -> void:
	_empezar(EstadoHistoria.new())
	var zona := _simulacion.zona
	for mision in Catalogo.misiones_de(VIDA):
		verificar(mision.nombre != tr(mision.nombre), "%s sin nombre" % mision.nombre)
		for paso in mision.pasos:
			if paso.tipo != DatosPaso.Tipo.HABLAR:
				verificar(paso.cartel != tr(paso.cartel), "%s sin texto" % paso.cartel)
				verificar(not paso.lugares.is_empty(), "%s sin lugares" % paso.cartel)
			for lugar in paso.lugares:
				verificar(zona.has_node("Lugares/" + lugar), "no esta %s" % lugar)
			if not paso.desde.is_empty():
				verificar(zona.has_node("Lugares/" + paso.desde), "no esta %s" % paso.desde)
			for objeto in paso.objetos:
				if objeto.begins_with("{"):
					continue
				verificar(zona.objeto(StringName(objeto)) != null, "no hay %s" % objeto)
			for orden in paso.ordenes + paso.si_falla:
				_revisar_orden(orden)
		for orden in mision.despues:
			_revisar_orden(orden)


func _revisar_orden(orden: PackedStringArray) -> void:
	if orden[0] == "si":
		orden = orden.slice(2)
	var escrita := " ".join(orden)
	var zona := _simulacion.zona
	match orden[0]:
		"cae":
			verificar(zona.objeto(StringName(orden[1].to_lower())) != null, escrita)
			verificar(zona.has_node("Lugares/" + orden[2]), escrita)
			return
		"abre", "cierra":
			verificar(zona.has_node("Moviles/" + orden[1]), escrita)
			return
		"cielo":
			verificar(Cielo.HORAS.has(orden[1]), escrita)
			return
		"guarda":
			verificar(zona.objeto(StringName(orden[1])) != null, escrita)
			return
		"foto":
			return
	var conocido := orden[0] in ["gato", "luna", "banda", "camioneta"]
	conocido = conocido or orden[0] in _simulacion.director.elenco
	conocido = conocido or Catalogo.perros.has(orden[0]) or Catalogo.vecinos.has(orden[0])
	verificar(conocido, "nadie se llama asi: " + escrita)
	verificar(orden[1] in VERBOS or Director.POSES.has(orden[1]), "no se entiende: " + escrita)
	if orden[1] in CON_LUGARES:
		for lugar in orden.slice(2):
			var es_otra_cosa: bool = Director.POSES.has(lugar) or lugar.is_valid_float()
			verificar(es_otra_cosa or zona.has_node("Lugares/" + lugar), escrita + ": " + lugar)


func prueba_las_frases_entran_en_dos_renglones() -> void:
	var antes := TranslationServer.get_locale()
	for idioma: String in ["en", "es"]:
		TranslationServer.set_locale(idioma)
		for dialogo: DatosDialogo in Catalogo.dialogos.values():
			for clave in dialogo.frases:
				verificar(tr(clave) != clave, "%s: falta %s" % [idioma, clave])
				verificar(tr(clave).length() <= LETRAS_POR_FRASE, "%s: %s" % [idioma, tr(clave)])
	TranslationServer.set_locale(antes)


func prueba_cada_acto_de_una_frase_se_entiende() -> void:
	_empezar(EstadoHistoria.new())
	for clave: String in Catalogo.dialogos:
		var dialogo := Catalogo.dialogos[clave]
		for i in dialogo.quienes.size():
			for orden in dialogo.ordenes(i):
				_revisar_orden(orden)
			var nombre := DatosDialogo.nombre_de(dialogo.quienes[i])
			verificar(tr(nombre) != nombre, "%s: no tiene nombre %s" % [clave, nombre])


func prueba_salir_y_volver_en_cualquier_paso_deja_todo_igual() -> void:
	var misiones := Catalogo.misiones_de(VIDA)
	for i in misiones.size():
		for j in misiones[i].pasos.size():
			var estado := EstadoHistoria.new()
			_elegir_algo(estado)
			estado.mision = i
			estado.paso = j
			estado.ganado.append("mapa")
			var texto := JSON.stringify(estado.a_datos())
			var vuelto := EstadoHistoria.desde(JSON.parse_string(texto))
			iguales(JSON.stringify(vuelto.a_datos()), texto, "se guarda igual")
			_empezar(vuelto)
			_simulacion.historia.arrancar()
			for k in 30:
				await _un_paso()
			iguales(vuelto.paso, j, "sigue en el mismo paso")
			verificar(_gato.global_position.y > -1.0, "%d.%d: esta en el mundo" % [i, j])
			var desde := misiones[i].pasos[j].desde
			if not desde.is_empty():
				var lejos := _gato.global_position.distance_to(_lugar(desde))
				verificar(lejos < 0.6, "%d.%d: a %.1f de %s" % [i, j, lejos, desde])


func prueba_si_te_atrapan_se_vuelve_a_jugar_enseguida() -> void:
	var estado := EstadoHistoria.new()
	estado.paso = 2
	_empezar(estado)
	_simulacion.historia.arrancar()
	var segundos := 0.0
	while _gato.movimiento_actual() != Tipos.Movimiento.ATRAPADO and segundos < 20.0:
		await _un_paso()
		segundos += PASO
	verificar(segundos < 12.0, "quieto lo atrapan: %.1f s" % segundos)
	segundos = 0.0
	while _gato.movimiento_actual() != Tipos.Movimiento.SUELO and segundos < 9.0:
		await _un_paso()
		segundos += PASO
	verificar(segundos < 5.0, "vuelve a jugar a los %.1f s" % segundos)
	var falta := _gato.global_position.distance_to(_lugar("Carrera"))
	verificar(falta < 0.5, "vuelve al principio de la carrera: a %.1f" % falta)
	var capitan := _simulacion.vecindario.perro("capitan")
	verificar(capitan.distancia(_gato.global_position) > 5.0, "y le dan ventaja")


func prueba_el_jugador_mueve_al_gato_enseguida() -> void:
	_empezar(EstadoHistoria.new())
	_simulacion.historia.arrancar()
	var antes := _gato.global_position
	_gato.fuente = FuenteGuion.new().tramo(200, Vector3.FORWARD)
	var segundos := 0.0
	while _gato.global_position.distance_to(antes) < 0.5 and segundos < 5.0:
		await _un_paso()
		segundos += PASO
	verificar(segundos < 3.0, "se mueve a los %.1f s" % segundos)


## En cada conversacion, quien habla esta en cuadro y sin una pared adelante.
func prueba_la_camara_muestra_al_que_habla() -> void:
	var misiones := Catalogo.misiones_de(VIDA)
	var camara := CamaraEscena.new()
	add_child(camara)
	for i in misiones.size():
		for j in misiones[i].pasos.size():
			if misiones[i].pasos[j].tipo == DatosPaso.Tipo.HABLAR:
				var estado := EstadoHistoria.new()
				_elegir_algo(estado)
				estado.mision = i
				estado.paso = j
				_empezar(estado)
				_simulacion.historia.arrancar()
				for k in 40:
					await _un_paso()
				var dialogo: DatosDialogo = Catalogo.dialogos[estado.completar(
					misiones[i].pasos[j].dialogo
				)]
				_acomodar(dialogo)
				for k in 5:
					await _un_paso()
				_revisar_que_se_miren(dialogo)
				await _revisar_encuadre(camara, dialogo)
	camara.free()


func _elegir_algo(estado: EstadoHistoria) -> void:
	estado.elecciones = {"bombo": "amigo", "carrera": "gano", "regalo": "flor"}


func _revisar_encuadre(camara: CamaraEscena, dialogo: DatosDialogo) -> void:
	for i in dialogo.quienes.size():
		_simulacion.historia.mandar(dialogo.ordenes(i))
		await _un_paso()
		var ojos := _ojos_de(dialogo.quienes[i])
		var otro := _gato.global_position + Vector3.UP * 0.3
		camara.clear_current()
		var numero := _simulacion.director.numero_de(dialogo.quienes[i])
		camara.encuadrar(ojos, otro, Conversacion.AIRE[_cuadro.actor(numero).clase] * dialogo.aire)
		var punto := camara.unproject_position(ojos) / camara.get_viewport().get_visible_rect().size
		var donde := "%s: %s en %s" % [dialogo.frases[i], dialogo.quienes[i], punto]
		var en_cuadro := Rect2(0.2, 0.1, 0.6, 0.55).has_point(punto)
		verificar(en_cuadro and not camara.is_position_behind(ojos), donde)
		var rayo := PhysicsRayQueryParameters3D.create(
			camara.global_position, ojos, Tipos.Capa.MUNDO
		)
		var tapa := _gato.get_world_3d().direct_space_state.intersect_ray(rayo)
		verificar(tapa.is_empty(), "%s tapado" % donde)


func _acomodar(dialogo: DatosDialogo) -> void:
	for quien in dialogo.quienes:
		if _simulacion.director.numero_de(quien) != _gato.numero:
			_simulacion.director.acomodar(quien)
			return


## Ninguno habla de espaldas, ni encimado, ni metido adentro de algo.
func _revisar_que_se_miren(dialogo: DatosDialogo) -> void:
	var numeros: Array = Array(dialogo.quienes).map(_simulacion.director.numero_de)
	numeros = numeros.filter(func(numero: int) -> bool: return numero != _gato.numero)
	if numeros.is_empty():
		return
	var otro := _cuadro.actor(numeros[0])
	if otro == null:
		# Todavia no aparecio: llega con un acto de la conversacion.
		return
	var hacia := otro.posicion - _gato.global_position
	var giro := absf(angle_difference(_gato.rumbo, atan2(hacia.x, hacia.z)))
	verificar(giro < deg_to_rad(15.0), "%s: el gato mira para otro lado" % dialogo.frases[0])
	if otro.clase != Tipos.Clase.GATO or absf(hacia.y) > Acomodador.MISMO_PISO:
		return
	giro = absf(angle_difference(otro.rumbo, atan2(-hacia.x, -hacia.z)))
	verificar(giro < deg_to_rad(15.0), "%s: el otro mira para otro lado" % dialogo.frases[0])
	var lejos := hacia.length()
	verificar(lejos > 0.75 and lejos < 2.0, "%s: a %.2f m" % [dialogo.frases[0], lejos])


func _ojos_de(quien: String) -> Vector3:
	var foto := _cuadro.actor(_simulacion.director.numero_de(quien))
	if foto == null:
		verificar(false, "%s habla y no esta" % quien)
		return _gato.global_position + Vector3.UP * 0.3
	var alto := Conversacion.OJOS[foto.clase]
	if foto.clase == Tipos.Clase.PERRO and foto.estado in Conversacion.TUMBADO:
		alto = Conversacion.OJOS_TUMBADO
	return foto.posicion + Vector3.UP * alto


## Donde la historia pone a alguien hay piso: ni flota ni queda enterrado.
func prueba_hay_piso_en_cada_lugar() -> void:
	_empezar(EstadoHistoria.new())
	await _un_paso()
	var espacio := _gato.get_world_3d().direct_space_state
	var vistos := {}
	for mision in Catalogo.misiones_de(VIDA):
		for paso in mision.pasos:
			vistos[paso.desde] = true
			for orden in paso.ordenes:
				if orden[1] == "en" and orden[0] != "camioneta":
					vistos[orden[2]] = true
	vistos.erase("")
	for nombre: String in vistos:
		var lugar := _lugar(nombre)
		var desde := lugar + Vector3.UP * 0.4
		var rayo := PhysicsRayQueryParameters3D.create(desde, desde + Vector3.DOWN * 3.0, 1)
		var choque := espacio.intersect_ray(rayo)
		var alto: float = choque["position"].y if not choque.is_empty() else -99.0
		verificar(
			absf(alto - lugar.y) < 0.15,
			"%s: esta a %.2f y el piso a %.2f" % [nombre, lugar.y, alto]
		)


func prueba_marcar_en_cualquier_orden() -> void:
	var estado := EstadoHistoria.new()
	estado.mision = 1
	estado.paso = 3
	_empezar(estado)
	_simulacion.historia.arrancar()
	var postes := _simulacion.historia.paso_actual().lugares
	for i: int in [3, 0, 4, 2, 1]:
		iguales(estado.paso, 3, "todavia falta")
		var foto := _gato.foto()
		foto.posicion = _lugar(postes[i])
		_gato.restaurar(foto)
		_gato.fuente = FuenteGuion.new().tramo(20, Vector3.ZERO, Tipos.Boton.ZARPAZO)
		for k in 40:
			await _un_paso()
	iguales(estado.paso, 4, "con los cinco, sigue")


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()


func _empezar(estado: EstadoHistoria) -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[VIDA])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_simulacion.contar(estado, Catalogo.misiones_de(VIDA), _gato)


func _lugar(nombre: String) -> Vector3:
	return _simulacion.zona.lugar(nombre).origin


func _un_paso() -> void:
	await get_tree().physics_frame
	_cuadro = _simulacion.paso(PASO)
	_simulacion.historia.paso(_cuadro.actor(_gato.numero), _cuadro)
