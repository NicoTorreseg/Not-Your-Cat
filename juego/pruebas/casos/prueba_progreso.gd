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
	verificar(DatosSueno.siguiente(Catalogo.suenos, progreso) == null, "sin fama no hay sueno")
	progreso.fama = 1000
	for sueno in Catalogo.suenos:
		iguales(DatosSueno.siguiente(Catalogo.suenos, progreso), sueno, sueno.titulo)
		progreso.suenos += 1
	verificar(DatosSueno.siguiente(Catalogo.suenos, progreso) == null, "no se repiten")


func prueba_la_fama_alcanza_para_ver_el_final() -> void:
	var progreso := Progreso.new()
	for travesura in Catalogo.travesuras_de(Catalogo.vidas["japon"]):
		progreso.cumplir(travesura)
	verificar(progreso.fama >= Catalogo.suenos[-1].fama, "fama total %d" % progreso.fama)


func prueba_comienzo_escapando() -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_vida(Catalogo.vidas["japon"])
	var gato := simulacion.agregar_gato(FuenteIntencion.new())
	simulacion.empezar_escapando(gato, "pescador", &"pescado")
	verificar(gato.manos.carga() != 0, "tiene el pescado")
	iguales(simulacion.vecino("pescador").animo(), Tipos.Animo.PERSIGUIENDO, "lo corren")
	var guion := FuenteGuion.new().tramo(200, Vector3(0, 0, 1))
	gato.fuente = guion
	var atrapado := false
	while not guion.termino():
		await get_tree().physics_frame
		for hecho in simulacion.paso(get_physics_process_delta_time()).hechos:
			atrapado = atrapado or hecho.tipo == Hecho.Tipo.ATRAPADO
	verificar(not atrapado, "si corre derecho hacia el pueblo, escapa")


func prueba_cada_sueno_se_puede_mostrar() -> void:
	for sueno in Catalogo.suenos:
		var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
		add_child(escena)
		await get_tree().process_frame
		verificar(escena.get_child_count() > 3, sueno.titulo)
		escena.queue_free()


func prueba_avisa_premios_y_sueno() -> void:
	var travesuras := Catalogo.travesuras_de(Catalogo.vidas["japon"])
	var cuaderno := Cuaderno.new("prueba_cuaderno", Progreso.new(), travesuras)
	cuaderno.premios(Catalogo.accesorios.values(), Catalogo.suenos)
	var titulos: Array[String] = []
	cuaderno.aviso.connect(func(titulo: String, _d: String) -> void: titulos.append(titulo))
	cuaderno.ruta = RUTA
	for clave: String in ["balde", "pescado"]:
		cuaderno.anotar(Hecho.crear(Hecho.Tipo.TRAVESURA, 1, StringName(clave), Vector3.ZERO), 1)
	DirAccess.remove_absolute(RUTA)
	verificar("Te dio sueño" in titulos, "avisa que hay sueno: %s" % [titulos])
	verificar("¡Cascabel!" in titulos, "avisa el premio: %s" % [titulos])
	verificar(cuaderno.tiene_sueno(), "marca la guarida")
