extends Prueba
## Hana guia, espera, no se traba y no se atraviesa. Y las prendas escondidas se encuentran.

const PASO := 1.0 / 60.0
const VIDA := "tokio"
const MITAD_DE_LA_ESCALERA := Vector3(11.0, 5.64, -9.8)
## Del pasaje al techo de la casilla por la pared de madera.
const AL_GORRO: Array[Vector3] = [
	Vector3(-27.0, 0.02, 12.5), Vector3(-28.6, 3.3, 12.5), Vector3(-29.4, 3.0, 12.9)
]
const A_LOS_LENTES: Array[Vector3] = [
	Vector3(-29.4, 3.0, 10.7),
	Vector3(-29.4, 2.44, 8.5),
	Vector3(-29.6, 2.44, 8.5),
	Vector3(-31.0, 4.84, 8.5),
	Vector3(-31.8, 4.84, 8.5),
	Vector3(-33.5, 7.24, 8.5),
	Vector3(-38.4, 7.24, 8.5)
]

var _simulacion: Simulacion
var _gato: Gato
var _hana: Gato


func prueba_hana_sube_la_escalera_y_llega_al_balcon() -> void:
	_empezar(0, 4)
	verificar(await _llega("TechoEscalera", 12.0), "al techo: quedo en %s" % _hana.global_position)
	_empezar(0, 5)
	verificar(await _llega("HanaBalcon", 60.0), "al balcon: quedo en %s" % _hana.global_position)


func prueba_si_se_cae_igual_llega() -> void:
	_empezar(0, 4)
	await _un_paso()
	Acomodador.poner(_hana, MITAD_DE_LA_ESCALERA, Vector3.ZERO)
	verificar(await _llega("TechoEscalera", 12.0), "se trabo en %s" % _hana.global_position)


func prueba_hana_espera_al_que_se_queda_atras() -> void:
	_empezar(0, 5)
	_simulacion.director.elenco["hana"].guiar(_gato)
	for i in 60 * 14:
		await _un_paso()
	var lejos := _hana.global_position.distance_to(_gato.global_position)
	verificar(lejos < 14.0, "se fue a %.1f m" % lejos)


func prueba_no_se_atraviesan() -> void:
	_empezar(1, 6)
	var hacia := (_hana.global_position - _gato.global_position) * Vector3(1, 0, 1)
	_gato.fuente = FuenteGuion.new().tramo(120, hacia.normalized())
	var minima := INF
	for i in 120:
		await _un_paso()
		var aparte := (_hana.global_position - _gato.global_position) * Vector3(1, 0, 1)
		minima = minf(minima, aparte.length())
	verificar(minima > 0.2, "llegaron a estar a %.2f m" % minima)


func prueba_darle_el_pescado() -> void:
	_empezar(1, 7)
	for i in 5:
		await _un_paso()
	iguales(_gato.manos.nombre_carga(), &"pescado", "retoma con el pescado en la boca")
	verificar(_simulacion.historia.regla().puede_dar(_gato.foto()), "el boton dice Dar")
	_gato.fuente = FuenteGuion.new().tramo(1, Vector3.ZERO, Tipos.Boton.USAR)
	for i in 30:
		await _un_paso()
	iguales(_simulacion.historia.paso_actual().dialogo, "gracias", "Hana agradece")
	_simulacion.director.cumplir(PackedStringArray(["hana", "toma", "pescado"]))
	await _un_paso()
	iguales(_hana.manos.nombre_carga(), &"pescado", "y se lo queda ella")
	_simulacion.director.cumplir(PackedStringArray(["hana", "deja"]))
	for i in 90:
		await _un_paso()
	var pescado := _simulacion.zona.objeto_cerca(&"pescado", _hana.global_position)
	var alto := pescado.global_position.y - _hana.global_position.y
	verificar(absf(alto) < 0.12, "el pescado queda apoyado: a %.2f m del piso" % alto)


func prueba_trepar_la_pared_del_pasaje_lleva_al_gorro() -> void:
	_empezar(1, 3)
	await _caminar(AL_GORRO, 15.0)
	verificar(_gato.global_position.y > 2.8, "no se cayo al vacio: %s" % _gato.global_position)
	var gorro := _simulacion.zona.lugar_de_hallazgo(&"gorro")
	var camino: Array[Vector3] = [gorro]
	var hechos := await _caminar(camino, 8.0)
	verificar(&"gorro" in hechos, "encontro el gorro")
	hechos = await _caminar(A_LOS_LENTES, 30.0)
	verificar(&"lentes" in hechos, "y arriba los lentes: quedo en %s" % _gato.global_position)


func prueba_las_prendas_estan_a_la_vista() -> void:
	_empezar(1, 3)
	await _un_paso()
	var espacio := _gato.get_world_3d().direct_space_state
	for clave: String in Catalogo.accesorios:
		if not Catalogo.accesorios[clave].escondido:
			continue
		var lugar := _simulacion.zona.lugar_de_hallazgo(StringName(clave))
		var alto := Vector3.UP * 0.35
		var piso := PhysicsRayQueryParameters3D.create(lugar + alto, lugar - alto, Tipos.Capa.MUNDO)
		verificar(not espacio.intersect_ray(piso).is_empty(), "%s flota" % clave)
		var arriba := PhysicsRayQueryParameters3D.create(
			lugar + alto, lugar + alto * 5.0, Tipos.Capa.MUNDO
		)
		verificar(espacio.intersect_ray(arriba).is_empty(), "%s esta tapado" % clave)


func prueba_la_prenda_encontrada_queda_guardada() -> void:
	var progreso := Progreso.new()
	verificar(progreso.hallar("gorro"), "la primera vez avisa")
	verificar(not progreso.hallar("gorro"), "la segunda no")
	var vuelto := Progreso.desde(progreso.a_datos())
	verificar(vuelto.tiene_prenda("gorro", Catalogo.accesorios["gorro"]), "se puede usar")
	verificar(not vuelto.tiene_prenda("lentes", Catalogo.accesorios["lentes"]), "los lentes no")


## Devuelve las prendas que encontro en el camino.
func _caminar(camino: Array[Vector3], limite: float) -> Array[StringName]:
	var bot := Bot.habil(_gato, camino)
	_gato.fuente = bot
	var hallados: Array[StringName] = []
	for i in roundi(limite * 60.0):
		var cuadro := await _un_paso()
		for hecho in cuadro.hechos:
			if hecho.tipo == Hecho.Tipo.HALLO:
				hallados.append(hecho.que)
		if bot.llego():
			break
	return hallados


func _llega(lugar: String, limite: float) -> bool:
	var donde := _simulacion.zona.lugar(lugar).origin
	_simulacion.director.elenco["hana"].guiar(null)
	for i in roundi(limite * 60.0):
		await _un_paso()
		if _hana.global_position.distance_to(donde) < 0.5:
			return true
	return false


func _un_paso() -> Cuadro:
	await get_tree().physics_frame
	var cuadro := _simulacion.paso(PASO)
	_simulacion.historia.paso(cuadro.actor(_gato.numero), cuadro)
	return cuadro


func _empezar(mision: int, paso: int) -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[VIDA])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	var estado := EstadoHistoria.new()
	estado.mision = mision
	estado.paso = paso
	_simulacion.contar(estado, Catalogo.misiones_de(VIDA), _gato)
	_simulacion.historia.arrancar()
	_hana = _simulacion.director.elenco["hana"].gata


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()
