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
	var lugares := orden.slice(2) if orden[1] != "corre" else PackedStringArray()
	match orden[0]:
		"hana":
			verificar(orden[1] in ["en", "va", "al_lado", "se_va"], escrita)
		"cae":
			verificar(_simulacion.zona.objeto(StringName(orden[1].to_lower())) != null, escrita)
		"gato":
			verificar(orden[1] in ["en", "vuelve_a"], escrita)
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
