extends Prueba
## El acto 1: que las misiones esten bien armadas, que se puedan terminar y que salir y volver
## en cualquier paso deje todo igual.

const PASO := 1.0 / 60.0
const VIDA := "tokio"
## Un renglon de 980 puntos con letra de 30 entra comodo hasta aca.
const LETRAS_POR_FRASE := 110
const PRIMERAS_PALABRAS: Array[String] = ["en", "mira", "corre", "espera", "suelta"]

var _simulacion: Simulacion
var _gato: Gato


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
			if paso.objeto != &"":
				verificar(zona.objeto(paso.objeto) != null, "no hay %s" % paso.objeto)
			for orden in paso.ordenes:
				_revisar_orden(orden)


func _revisar_orden(orden: PackedStringArray) -> void:
	var escrita := " ".join(orden)
	var lugares := (
		orden.slice(2)
		if not orden[1] in ["corre", "toma", "hace", "deja", "acerca"]
		else PackedStringArray()
	)
	match orden[0]:
		"hana":
			verificar(
				orden[1] in ["en", "va", "al_lado", "se_va", "toma", "hace", "deja", "acerca"],
				escrita
			)
		"cae":
			verificar(_simulacion.zona.objeto(StringName(orden[1].to_lower())) != null, escrita)
		"gato":
			verificar(
				orden[1] in ["en", "vuelve_a", "recuerda", "toma", "hace", "deja", "acerca"],
				escrita
			)
		_:
			var hay := orden[0] == "banda" or Catalogo.perros.has(orden[0])
			verificar(hay and orden[1] in PRIMERAS_PALABRAS, escrita)
	for lugar in lugares:
		verificar(_simulacion.zona.has_node("Lugares/" + lugar), "%s: %s" % [escrita, lugar])


func prueba_las_frases_entran_en_dos_renglones() -> void:
	var antes := TranslationServer.get_locale()
	for idioma: String in ["en", "es"]:
		TranslationServer.set_locale(idioma)
		for dialogo: DatosDialogo in Catalogo.dialogos.values():
			for clave in dialogo.frases:
				verificar(tr(clave) != clave, "%s: falta %s" % [idioma, clave])
				verificar(tr(clave).length() <= LETRAS_POR_FRASE, "%s: %s" % [idioma, tr(clave)])
	TranslationServer.set_locale(antes)


func prueba_salir_y_volver_en_cualquier_paso_deja_todo_igual() -> void:
	var misiones := Catalogo.misiones_de(VIDA)
	for i in misiones.size():
		for j in misiones[i].pasos.size():
			var estado := EstadoHistoria.new()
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
				estado.mision = i
				estado.paso = j
				_empezar(estado)
				_simulacion.historia.arrancar()
				for k in 40:
					await _un_paso()
				var dialogo: DatosDialogo = Catalogo.dialogos[misiones[i].pasos[j].dialogo]
				_acomodar(dialogo)
				for k in 5:
					await _un_paso()
				_revisar_encuadre(camara, dialogo)
				_revisar_que_se_miren(dialogo)
	camara.free()


func _revisar_encuadre(camara: CamaraEscena, dialogo: DatosDialogo) -> void:
	for i in dialogo.quienes.size():
		var ojos := _ojos_de(dialogo.quienes[i])
		var otro := _gato.global_position + Vector3.UP * 0.3
		camara.clear_current()
		camara.encuadrar(ojos, otro, 1.5)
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
	for quien in dialogo.quienes:
		var numero := _simulacion.director.numero_de(quien)
		if numero == _gato.numero:
			continue
		var hacia := _ojos_de(quien) - _gato.global_position
		var giro := absf(angle_difference(_gato.rumbo, atan2(hacia.x, hacia.z)))
		verificar(giro < deg_to_rad(15.0), "%s: el gato mira para otro lado" % dialogo.frases[0])
		if numero != Cuadro.PRIMER_AMIGO:
			continue
		var hana := _simulacion.director.hana.gata
		var vuelta := _gato.global_position - hana.global_position
		if absf(vuelta.y) > Acomodador.MISMO_PISO:
			continue
		giro = absf(angle_difference(hana.rumbo, atan2(vuelta.x, vuelta.z)))
		verificar(giro < deg_to_rad(15.0), "%s: Hana mira para otro lado" % dialogo.frases[0])
		var lejos := vuelta.length()
		verificar(lejos > 0.75 and lejos < 2.0, "%s: a %.2f m" % [dialogo.frases[0], lejos])


func _ojos_de(quien: String) -> Vector3:
	var numero := _simulacion.director.numero_de(quien)
	if numero == Cuadro.PRIMER_AMIGO:
		return _simulacion.director.hana.gata.global_position + Vector3.UP * 0.3
	if numero == _gato.numero:
		return _gato.global_position + Vector3.UP * 0.3
	return _simulacion.vecindario.perro(quien).global_position + Vector3.UP * 0.62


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
	var cuadro := _simulacion.paso(PASO)
	_simulacion.historia.paso(cuadro.actor(_gato.numero))
