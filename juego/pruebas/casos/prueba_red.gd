extends Prueba
## Dos celulares: mensajes, movimiento parejo y una partida de a dos con mala conexion.

const FRENTE := Vector3(0, 0, 1)
const PUERTO_PRUEBA := 24899
const DELTA := 1.0 / 60.0

var _vida := "japon"
var _simulacion: Simulacion
var _anfitrion: Anfitrion
var _invitado: Invitado
var _gato_anfitrion: Gato
var _guion := FuenteGuion.new()
var _hechos_anfitrion: Array[Hecho] = []
var _hechos_invitado: Array[Hecho] = []
var _cuadro_invitado: Cuadro


func prueba_mensajes_ida_y_vuelta() -> void:
	var intenciones: Array[Intencion] = [
		Intencion.crear(FRENTE), Intencion.crear(FRENTE * 0.5, Tipos.Boton.SALTAR)
	]
	var controles := Mensaje.leer(Mensaje.con_controles(41, intenciones)).controles()
	iguales(controles.keys(), [40, 41], "pasos")
	verificar(controles[41].pide(Tipos.Boton.SALTAR), "toque")
	var cuadro := Cuadro.new()
	cuadro.paso = 9
	cuadro.actores.append(FotoActor.new())
	cuadro.objetos.append(FotoObjeto.crear(3, Transform3D(Basis(), Vector3(1, 2, 3))))
	var copia := Mensaje.leer(Mensaje.con_cuadro(7, cuadro))
	iguales(copia.control_usado(), 7, "control usado")
	iguales(copia.cuadro().objetos[0].posicion, Vector3(1, 2, 3), "objeto")
	var hechos: Array[Hecho] = [Hecho.crear(Hecho.Tipo.GOLPE, 2, &"taza", FRENTE).con_valor(5)]
	var vuelto := Mensaje.leer(Mensaje.con_hechos(hechos)).hechos()[0]
	iguales(vuelto.a_lista(), hechos[0].a_lista(), "hecho")


func prueba_un_mensaje_roto_no_rompe_nada() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 11
	for i in 400:
		var datos := PackedByteArray()
		for j in azar.randi_range(0, 90):
			datos.append(azar.randi_range(0, 255))
		if not datos.is_empty():
			datos[0] = i % Mensaje.Tipo.size()
		var mensaje := Mensaje.leer(datos)
		if mensaje == null:
			continue
		mensaje.controles()
		mensaje.cuadro()
	verificar(Mensaje.leer(PackedByteArray([250, 1, 2])) == null, "tipo desconocido")
	verificar(not Hecho.es_lista_valida([99, 1, "x", FRENTE, 0]), "hecho desconocido")


func prueba_controles_en_orden_y_sin_repetir() -> void:
	var fuente := FuenteRed.new()
	var salto := Intencion.crear(FRENTE, Tipos.Boton.SALTAR)
	fuente.recibir({2: salto, 1: Intencion.crear(FRENTE)})
	fuente.recibir({1: Intencion.crear(FRENTE), 2: salto})
	verificar(not fuente.leer().pide(Tipos.Boton.SALTAR), "primero el 1")
	verificar(fuente.leer().pide(Tipos.Boton.SALTAR), "despues el 2")
	var inventada := fuente.leer()
	verificar(not inventada.pide(Tipos.Boton.SALTAR), "si falta uno no repite el toque")
	verificar(inventada.direccion.z > 0.9, "pero sigue en la misma direccion")
	iguales(fuente.ultimo_usado, 2, "ultimo usado")


func prueba_movimiento_parejo_con_cuadros_perdidos() -> void:
	var cola := ColaCuadros.new()
	var azar := RandomNumberGenerator.new()
	azar.seed = 3
	var antes := -INF
	var salto_maximo := 0.0
	for paso in 400:
		if paso % 3 == 0 and azar.randf() > 0.15:
			var cuadro := Cuadro.new()
			cuadro.paso = paso
			var foto := FotoActor.new()
			foto.posicion.x = paso * 0.05
			cuadro.actores.append(foto)
			cola.agregar(cuadro)
		var medio := cola.avanzar(DELTA)
		if medio == null or paso < 60:
			continue
		var ahora := medio.actores[0].posicion.x
		if is_finite(antes):
			verificar(ahora >= antes - 0.001, "nunca va para atras")
			salto_maximo = maxf(salto_maximo, ahora - antes)
		antes = ahora
	verificar(salto_maximo < 0.12, "sin tirones: %.3f por paso" % salto_maximo)


func prueba_la_prediccion_corrige_sin_pasarse() -> void:
	var prediccion := Prediccion.new()
	var lugar := Vector3.ZERO
	var verdadero := Vector3(0.4, 0, 0)
	for paso in 60:
		prediccion.anotar(paso, lugar)
		if paso > 6:
			lugar += prediccion.correccion(paso - 6, verdadero)
	cerca(lugar.x, 0.4, 0.03, "llega al lugar del anfitrion")
	verificar(prediccion.esta_perdido(59, Vector3(9, 0, 0)), "si esta lejos avisa")


func prueba_dos_gatos_con_mala_conexion() -> void:
	var red := RedFalsa.new(6, 0.12)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(60, Vector3.ZERO).tramo(80, FRENTE).tramo(40, Vector3(1, 0, 0.3))
	_guion.tramo(5, Vector3.ZERO, Tipos.Boton.MAULLIDO).tramo(120, Vector3.ZERO)
	await _jugar()
	var en_anfitrion := _gato_de(_invitado.gato.numero)
	var diferencia := en_anfitrion.global_position.distance_to(_invitado.gato.global_position)
	cerca(diferencia, 0.0, 0.05, "los dos lo ven en el mismo lugar")
	verificar(_invitado.gato.global_position.z > 1.0, "se movio")
	verificar(_cuadro_invitado.actor(_gato_anfitrion.numero) != null, "ve al otro gato")
	verificar(_cuadro_invitado.actor(Cuadro.PRIMER_VECINO) != null, "ve a los vecinos")
	verificar(_hubo(_hechos_anfitrion, Hecho.Tipo.MAULLIDO), "el anfitrion lo oyo")
	verificar(_hubo(_hechos_invitado, Hecho.Tipo.MAULLIDO), "y el invitado tambien")


func prueba_al_invitado_tambien_lo_devuelve_el_rio() -> void:
	_vida = "francia"
	var red := RedFalsa.new(5, 0.1)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	_ubicar(Vector3(11.5, 0.6, 14.0))
	_guion.tramo(80, Vector3(1, 0, 0)).tramo(90, Vector3.ZERO)
	await _jugar()
	var suyo := _gato_de(_invitado.gato.numero)
	verificar(_hubo(_hechos_invitado, Hecho.Tipo.AL_AGUA), "se mojo")
	verificar(not _simulacion.zona.esta_en_el_agua(suyo.global_position), "salio del agua")
	var diferencia := suyo.global_position.distance_to(_invitado.gato.global_position)
	cerca(diferencia, 0.0, 0.05, "los dos lo ven en la misma orilla")


func prueba_el_invitado_se_lleva_un_pescado() -> void:
	var red := RedFalsa.new(5, 0.1)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	_ubicar(Vector3(3.95, 0.67, 0.12))
	_guion.tramo(40, Vector3.ZERO).tramo(20, Vector3.ZERO, Tipos.Boton.USAR)
	_guion.tramo(130, Vector3(-0.4, 0, -1)).tramo(40, Vector3.ZERO)
	await _jugar()
	var suyo := _gato_de(_invitado.gato.numero)
	verificar(suyo.manos.carga() != 0, "lo tiene en el celular del anfitrion")
	iguales(_invitado.gato.manos.carga(), suyo.manos.carga(), "y en el suyo")
	verificar(_hubo(_hechos_invitado, Hecho.Tipo.TRAVESURA), "la travesura vale para los dos")


func prueba_un_objeto_que_cae_se_ve_parejo() -> void:
	var red := RedFalsa.new(4, 0.1)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	var original := _simulacion.zona.objeto(&"balde")
	var reflejo := _invitado.zona.objeto(&"balde")
	original.apply_impulse(Vector3(1.2, 2.0, 0))
	var tiron := 0.0
	for i in 90:
		var antes := reflejo.global_position
		_guion.tramo(1, Vector3.ZERO)
		await _jugar()
		tiron = maxf(tiron, antes.distance_to(reflejo.global_position))
	verificar(tiron < 0.14, "mayor salto entre cuadros: %.3f" % tiron)
	var diferencia := original.global_position.distance_to(reflejo.global_position)
	cerca(diferencia, 0.0, 0.15, "termina en el mismo lugar")


func prueba_atrapan_al_invitado() -> void:
	var red := RedFalsa.new(5, 0.1)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	_gato_de(_invitado.gato.numero).atrapar()
	_guion.tramo(220, Vector3.ZERO)
	await _jugar()
	var guarida := _simulacion.zona.lugar_guarida().origin
	cerca(_invitado.gato.global_position.distance_to(guarida), 0.0, 0.5, "desperto en la guarida")


func prueba_el_invitado_se_va_en_plena_persecucion() -> void:
	var red := RedFalsa.new(3, 0.0)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	for clave: String in ["pescador", "posadera"]:
		_simulacion.vecino(clave).perseguir(_gato_de(_invitado.gato.numero))
	red.anfitrion.salio.emit(RedFalsa.NUMERO_INVITADO)
	for i in 40:
		await get_tree().physics_frame
		_simulacion.paso(DELTA)
	iguales(_simulacion.find_children("*", "Gato", true, false).size(), 1, "queda uno")
	iguales(_simulacion.vecino("pescador").animo(), Tipos.Animo.TRANQUILO, "se calma")


func prueba_se_corta_la_conexion_con_el_anfitrion() -> void:
	var red := RedFalsa.new(3, 0.0)
	_armar(red.anfitrion, red.invitado)
	red.conectar()
	_guion.tramo(30, Vector3.ZERO)
	await _jugar()
	var avisos: Array[int] = []
	_invitado.se_corto.connect(func() -> void: avisos.append(1))
	red.invitado.salio.emit(Transporte.ANFITRION)
	iguales(avisos.size(), 1, "avisa para volver a la portada")


func prueba_por_wifi_de_verdad() -> void:
	var servidor := TransporteWifi.crear_partida(PUERTO_PRUEBA)
	var cliente := TransporteWifi.unirse("127.0.0.1", PUERTO_PRUEBA)
	verificar(servidor != null and cliente != null, "abre la conexion")
	_armar(servidor, cliente)
	_guion.tramo(120, Vector3.ZERO).tramo(60, FRENTE).tramo(60, Vector3.ZERO)
	await _jugar(true)
	verificar(_invitado.gato != null, "recibio la bienvenida")
	if _invitado.gato != null:
		var suyo := _gato_de(_invitado.gato.numero)
		var diferencia := suyo.global_position.distance_to(_invitado.gato.global_position)
		cerca(diferencia, 0.0, 0.05, "coinciden")
	cliente.cerrar()
	for i in 30:
		await get_tree().process_frame
		servidor.actualizar()
	servidor.cerrar()


func prueba_encontrar_una_partida_cercana() -> void:
	var cartel := CartelPartida.new("Celular de prueba", PUERTO_PRUEBA + 1)
	var buscador := BuscadorPartidas.new(PUERTO_PRUEBA + 1)
	var encontradas: Array[String] = []
	buscador.encontro.connect(
		func(_direccion: String, nombre: String) -> void: encontradas.append(nombre)
	)
	buscador.empezar()
	for i in 90:
		await get_tree().process_frame
		buscador.actualizar()
		cartel.actualizar()
		OS.delay_msec(1)
	buscador.cerrar()
	cartel.cerrar()
	verificar("Celular de prueba" in encontradas, "la encontro: %s" % [encontradas])


## Cada celular en su propio mundo fisico, como en la realidad.
func _armar(servidor: Transporte, cliente: Transporte) -> void:
	_simulacion = Simulacion.new()
	_mundo().add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[_vida])
	_gato_anfitrion = _simulacion.agregar_gato(FuenteIntencion.new())
	_anfitrion = Anfitrion.new(servidor, _simulacion, _vida)
	_invitado = Invitado.new(cliente)
	_mundo().add_child(_invitado)
	var encuentro := Encuentro.new(cliente, "luna", "")
	encuentro.listo.connect(
		func(bienvenida: Dictionary) -> void:
			_invitado.cargar(Catalogo.vidas[bienvenida["vida"]], bienvenida["numero"], _guion)
	)
	set_meta("encuentro", encuentro)
	set_meta("cliente", cliente)


func _mundo() -> SubViewport:
	var mundo := SubViewport.new()
	mundo.own_world_3d = true
	mundo.size = Vector2i(8, 8)
	add_child(mundo)
	return mundo


func _jugar(tiempo_real := false) -> void:
	var limite := 1200
	while limite > 0 and (_invitado.gato == null or not _guion.termino()):
		limite -= 1
		await get_tree().physics_frame
		if tiempo_real:
			OS.delay_msec(2)
		_anfitrion.antes_del_paso()
		var cuadro := _simulacion.paso(DELTA)
		_anfitrion.despues_del_paso(cuadro)
		_hechos_anfitrion.append_array(cuadro.hechos)
		if _invitado.gato == null:
			(get_meta("cliente") as Transporte).actualizar()
			continue
		_cuadro_invitado = _invitado.paso(DELTA)
		_hechos_invitado.append_array(_cuadro_invitado.hechos)


func _ubicar(lugar: Vector3) -> void:
	for gato: Gato in [_gato_de(_invitado.gato.numero), _invitado.gato]:
		var foto := FotoActor.new()
		foto.posicion = lugar
		gato.restaurar(foto)


func _gato_de(numero: int) -> Gato:
	for gato: Gato in _simulacion.find_children("*", "Gato", true, false):
		if gato.numero == numero:
			return gato
	return null


func _hubo(hechos: Array[Hecho], tipo: Hecho.Tipo) -> bool:
	return hechos.any(func(hecho: Hecho) -> bool: return hecho.tipo == tipo)
