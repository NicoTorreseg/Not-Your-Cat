extends Prueba
## Los cuatro bots en los lugares que ya existen. Con PARTIDAS_LARGAS=1 el curioso juega diez
## minutos con cinco semillas en cada zona; asi se corre antes de cada APK.

const PASO := 1.0 / 60.0
## Empujando hacia algun lado todo este tiempo, tiene que haberse movido.
const SEGUNDOS_TRABADO := 6
const SE_MOVIO := 0.25
const SALIO := 0.6
## Mas abajo que cualquier piso.
const FONDO := -8.0

var _simulacion: Simulacion


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.queue_free()


func prueba_el_curioso_nunca_queda_encerrado() -> void:
	var largas := OS.has_environment("PARTIDAS_LARGAS")
	for vida: String in ["japon", "francia"]:
		for semilla in range(1, 6 if largas else 3):
			var gato := _empezar(vida)
			gato.fuente = Bot.curioso(gato, semilla)
			var donde := await _vigilar(gato, 600 if largas else 45)
			iguales(donde, "", "%s con semilla %d" % [vida, semilla])
			_simulacion.queue_free()
			await get_tree().process_frame


func prueba_el_torpe_tambien_llega_al_techo() -> void:
	var gato := _empezar("japon")
	var techo: Array[Vector3] = [
		Vector3(-2.6, 0, 4),
		Vector3(-2.6, 0.6, 6.4),
		Vector3(-2.55, 1.15, 7.15),
		Vector3(-2.6, 1.7, 8.2),
		Vector3(-3.6, 2.7, 8.2),
	]
	var tardo := await _recorrer(gato, Bot.habil(gato, techo), 30)
	verificar(tardo > 0, "el habil sube")
	_simulacion.llevar_al_inicio(gato)
	var mas := await _recorrer(gato, Bot.torpe(gato, techo, 3), 90)
	verificar(mas > 0, "el torpe tambien, aunque tarde mas")
	verificar(mas > tardo, "y de verdad tarda mas: %d contra %d" % [mas, tardo])


func prueba_la_misma_semilla_juega_igual() -> void:
	var finales: Array[Vector3] = []
	for vez in 2:
		var gato := _empezar("japon")
		gato.fuente = Bot.curioso(gato, 7)
		for i in 600:
			await _un_paso()
		finales.append(gato.global_position)
		_simulacion.queue_free()
		await get_tree().process_frame
	verificar(finales[0].is_equal_approx(finales[1]), "termina en el mismo lugar: %s" % [finales])


## Devuelve donde se trabo o se cayo, o nada si todo anduvo bien.
func _vigilar(gato: Gato, segundos: int) -> String:
	var antes := gato.global_position
	var empujo := 0
	for segundo in segundos:
		for i in 60:
			await _un_paso()
			empujo += int(gato.intencion.direccion.length() > 0.3)
			if gato.global_position.y < FONDO:
				return "se cayo del mundo en %s" % antes
		if segundo % SEGUNDOS_TRABADO != SEGUNDOS_TRABADO - 1:
			continue
		var libre := gato.movimiento_actual() != Tipos.Movimiento.ATRAPADO
		if libre and empujo > 240 and gato.global_position.distance_to(antes) < SE_MOVIO:
			if not await _puede_salir(gato):
				return "se trabo en %s" % gato.global_position
		antes = gato.global_position
		empujo = 0
	return ""


## Tal vez solo empujaba un rincon: se prueba para los ocho lados, corriendo y saltando.
func _puede_salir(gato: Gato) -> bool:
	var curioso := gato.fuente
	var foto := gato.foto()
	var salio := false
	for lado in 8:
		gato.restaurar(foto)
		gato.fuente = _saltando_hacia(Vector3.BACK.rotated(Vector3.UP, lado * TAU / 8.0))
		for i in 90:
			await _un_paso()
		salio = salio or gato.global_position.distance_to(foto.posicion) > SALIO
	gato.fuente = curioso
	return salio


func _saltando_hacia(rumbo: Vector3) -> FuenteGuion:
	return FuenteGuion.new().tramo(45, rumbo).tramo(
		45, rumbo, Tipos.Boton.SALTAR, Tipos.Boton.SALTO_SOSTENIDO
	)


func _recorrer(gato: Gato, bot: Bot, segundos: int) -> int:
	for i in segundos * 60:
		if bot.llego():
			return i
		await _un_paso()
	print("         quedo en ", gato.global_position, " yendo a ", bot.proximo())
	return -1


func _empezar(vida: String) -> Gato:
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[vida])
	return _simulacion.agregar_gato(FuenteIntencion.new())


func _un_paso() -> void:
	await get_tree().physics_frame
	_simulacion.paso(PASO)
