extends Prueba
## Guardado, suenos y comienzo de la historia.

const RUTA := "user://prueba_partida.json"


func prueba_guardar_y_cargar() -> void:
	var progreso := Progreso.new()
	progreso.cumplir(Catalogo.travesuras["balde"])
	progreso.accesorio = "cascabel"
	verificar(Guardado.guardar("japon", progreso, RUTA), "guarda")
	iguales(Guardado.cargar("japon", RUTA).a_datos(), progreso.a_datos(), "vuelve igual")
	iguales(Guardado.cargar("paris", RUTA).fama, 0, "otra vida empieza de cero")
	Guardado.guardar("paris", Progreso.new(), RUTA)
	iguales(Guardado.cargar("japon", RUTA).fama, progreso.fama, "y no pisa a la primera")
	DirAccess.remove_absolute(RUTA)


func prueba_un_guardado_roto_no_traba() -> void:
	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	archivo.store_string('{"version": 1, "vid')
	archivo.close()
	iguales(Guardado.cargar("japon", RUTA).fama, 0, "empieza de cero")
	verificar(FileAccess.file_exists(RUTA + ".rota"), "aparta el archivo roto")
	DirAccess.remove_absolute(RUTA + ".rota")


func prueba_los_suenos_llegan_en_orden() -> void:
	var progreso := Progreso.new()
	var suenos := Catalogo.suenos_de(Catalogo.vidas["japon"])
	verificar(DatosSueno.siguiente(suenos, progreso) == null, "sin fama no hay sueno")
	progreso.fama = 1000
	for sueno in suenos:
		iguales(DatosSueno.siguiente(suenos, progreso), sueno, sueno.titulo)
		progreso.suenos += 1
	verificar(DatosSueno.siguiente(suenos, progreso) == null, "no se repiten")


func prueba_la_fama_alcanza_para_ver_el_final() -> void:
	for vida: DatosVida in Catalogo.vidas.values():
		# Tokio avanza con la historia, no con la fama.
		if vida.suenos.is_empty():
			continue
		var progreso := Progreso.new()
		for travesura in Catalogo.travesuras_de(vida):
			progreso.cumplir(travesura)
		var final := Catalogo.suenos_de(vida)[-1].fama
		verificar(progreso.fama >= final, "%s: %d de %d" % [vida.nombre, progreso.fama, final])


func prueba_un_vecino_encarinado_cuenta_su_recuerdo_una_vez() -> void:
	var cuaderno := Cuaderno.de_vida("japon", Progreso.new())
	cuaderno.ruta = RUTA
	var avisos: Array[String] = []
	cuaderno.aviso.connect(func(_t: String, detalle: String) -> void: avisos.append(detalle))
	var carino := Hecho.crear(Hecho.Tipo.ANIMO, Cuadro.PRIMER_VECINO, &"pescador", Vector3.ZERO)
	carino.valor = Tipos.Animo.ENCARINADO
	cuaderno.anotar(carino, 1)
	cuaderno.anotar(carino, 1)
	DirAccess.remove_absolute(RUTA)
	var recuerdo := Catalogo.vecinos["pescador"].recuerdo
	iguales(avisos.count(recuerdo), 1, "lo cuenta una sola vez: %s" % [avisos])
	iguales(cuaderno.progreso.fama, Progreso.FAMA_RECUERDO, "y suma fama")


func prueba_el_final_de_una_vida_abre_la_siguiente() -> void:
	var progreso := Progreso.new()
	progreso.fama = 1000
	var cuaderno := Cuaderno.de_vida("japon", progreso)
	cuaderno.ruta = RUTA
	var ultimo := false
	for i in Catalogo.vidas["japon"].suenos.size():
		verificar(not ultimo and cuaderno.proximo_sueno() != null, "falta el sueno %d" % i)
		ultimo = cuaderno.sueno_visto()
	DirAccess.remove_absolute(RUTA)
	verificar(ultimo, "avisa que era el ultimo")
	verificar(Catalogo.vidas.has(Catalogo.vidas["japon"].despierta_en), "y hay otra vida")


func prueba_comienzo_escapando() -> void:
	for clave in Catalogo.vidas:
		# La de practica no empieza con una persecucion.
		if not Catalogo.vidas[clave].persigue.is_empty():
			await _escapar_derecho(Catalogo.vidas[clave])


func _escapar_derecho(vida: DatosVida) -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_vida(vida)
	var gato := simulacion.agregar_gato(FuenteIntencion.new())
	simulacion.empezar_escapando(gato, vida.persigue, vida.robado)
	iguales(gato.manos.nombre_carga(), vida.robado, "lo tiene en la boca")
	iguales(simulacion.vecino(vida.persigue).animo(), Tipos.Animo.PERSIGUIENDO, "lo corren")
	var guion := FuenteGuion.new().tramo(200, simulacion.zona.escape.global_basis.z)
	gato.fuente = guion
	var atrapado := false
	while not guion.termino():
		await get_tree().physics_frame
		for hecho in simulacion.paso(get_physics_process_delta_time()).hechos:
			atrapado = atrapado or hecho.tipo == Hecho.Tipo.ATRAPADO
	verificar(not atrapado, vida.nombre + ": si corre derecho, escapa")
	simulacion.queue_free()


func prueba_cada_sueno_se_puede_mostrar() -> void:
	for sueno: DatosSueno in Catalogo.suenos.values():
		var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
		add_child(escena)
		await get_tree().process_frame
		verificar(escena.get_child_count() > 3, sueno.titulo)
		escena.queue_free()


func prueba_avisa_premios_y_sueno() -> void:
	var travesuras := Catalogo.travesuras_de(Catalogo.vidas["japon"])
	var cuaderno := Cuaderno.new("prueba_cuaderno", Progreso.new(), travesuras)
	cuaderno.premios(Catalogo.accesorios.values(), Catalogo.suenos_de(Catalogo.vidas["japon"]))
	var titulos: Array[String] = []
	cuaderno.aviso.connect(func(titulo: String, _d: String) -> void: titulos.append(titulo))
	cuaderno.ruta = RUTA
	for clave: String in ["balde", "pescado"]:
		cuaderno.anotar(Hecho.crear(Hecho.Tipo.TRAVESURA, 1, StringName(clave), Vector3.ZERO), 1)
	DirAccess.remove_absolute(RUTA)
	verificar("aviso.sueno" in titulos, "avisa que hay sueno: %s" % [titulos])
	verificar(
		tr("aviso.premio") % tr("accesorio.cascabel") in titulos, "avisa el premio: %s" % [titulos]
	)
	verificar(cuaderno.tiene_sueno(), "marca la guarida")
