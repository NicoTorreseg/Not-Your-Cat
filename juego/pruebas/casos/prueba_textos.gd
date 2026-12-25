extends Prueba
## Los textos en los dos idiomas: que se elija bien, que se pueda cambiar jugando y que entren.

const AJUSTES := "user://ajustes_prueba.cfg"
## Lo mas angosto que hay hoy y la pantalla del A32 y el A34, con 720 de alto.
const PANTALLAS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 720)]
const RENGLONES_SUENO := 3

var _antes := TranslationServer.get_locale()


func _exit_tree() -> void:
	TranslationServer.set_locale(_antes)
	DirAccess.remove_absolute(AJUSTES)


func prueba_el_celular_elige_el_idioma() -> void:
	iguales(Idioma.de_celular("es_AR"), "es", "un celular argentino")
	iguales(Idioma.de_celular("es"), "es", "espanol sin pais")
	iguales(Idioma.de_celular("en_GB"), "en", "uno ingles")
	iguales(Idioma.de_celular("pt_BR"), "en", "uno que no tenemos usa el comun")


func prueba_lo_elegido_queda_guardado() -> void:
	Idioma.elegir("es", AJUSTES)
	iguales(Idioma.elegido(AJUSTES), "es", "queda el espanol")
	Idioma.elegir("en", AJUSTES)
	iguales(Idioma.elegido(AJUSTES), "en", "y despues el ingles")


func prueba_cambia_sin_cerrar_nada() -> void:
	TranslationServer.set_locale("es")
	var portada := Portada.new(true)
	add_child(portada)
	var botones := _de_tipo(portada, "Button")
	verificar(botones.any(func(b: Button) -> bool: return b.atr(b.text) == "Seguir jugando"), "es")
	TranslationServer.set_locale("en")
	verificar(botones.any(func(b: Button) -> bool: return b.atr(b.text) == "Continue"), "en")
	portada.queue_free()


func prueba_la_letra_tiene_todos_los_signos() -> void:
	var letra := ThemeDB.fallback_font
	var faltan := {}
	for renglon in _renglones():
		for i in range(1, renglon.size()):
			for signo in renglon[i].c_unescape().replace("\n", ""):
				if not letra.has_char(signo.unicode_at(0)):
					faltan[signo] = renglon[0]
	iguales(faltan, {}, "signos que no se pueden escribir")


func prueba_todo_entra_en_la_pantalla() -> void:
	for idioma in Idioma.DISPONIBLES:
		TranslationServer.set_locale(idioma)
		for medida in PANTALLAS:
			var marco := SubViewport.new()
			marco.size = medida
			add_child(marco)
			for nombre: String in ["portada", "vidas", "jugando", "opciones", "album", "vestidor"]:
				var pantalla := _armar(nombre, marco)
				for i in 3:
					await get_tree().process_frame
				var afuera := _se_salen(pantalla, medida)
				iguales(afuera, [], "%s %s %s" % [idioma, medida, nombre])
				pantalla.free()
			marco.queue_free()


func prueba_los_suenos_entran_en_tres_renglones() -> void:
	for idioma in Idioma.DISPONIBLES:
		TranslationServer.set_locale(idioma)
		for clave in Catalogo.suenos:
			var sueno := Catalogo.suenos[clave]
			for linea in sueno.lineas:
				var alto := ThemeDB.fallback_font.get_multiline_string_size(
					tr(linea), HORIZONTAL_ALIGNMENT_CENTER, 980, 32
				)
				var uno := ThemeDB.fallback_font.get_height(32)
				verificar(alto.y <= uno * RENGLONES_SUENO, "%s %s es muy largo" % [idioma, linea])


func prueba_por_la_red_viaja_la_clave() -> void:
	verificar(tr("red.otra_version") != "red.otra_version", "el motivo del rechazo es una clave")
	verificar(tr("red.no_entro") != "red.no_entro", "y el de no poder entrar tambien")


func _armar(nombre: String, marco: SubViewport) -> Control:
	if nombre in ["portada", "vidas"]:
		var portada := Portada.new(true)
		marco.add_child(portada)
		portada.ofrecer_vidas({"japon": "vida.japon.nombre", "francia": "vida.francia.nombre"})
		if nombre == "vidas":
			portada.mostrar_error("red.no_se_entiende")
		return portada
	var pantalla := PantallaJuego.new()
	marco.add_child(pantalla)
	var vida := Catalogo.vidas["francia"]
	pantalla.llenar(Catalogo.travesuras_de(vida), Catalogo.pelajes, Catalogo.accesorios)
	pantalla.conocer(Progreso.new(), Catalogo.vecinos_de(vida))
	for opcion: String in ["menu.guarida", "menu.salir", "idioma.boton"]:
		pantalla.menu.agregar(opcion, Callable())
	pantalla.mostrar_fama(tr("juego.fama") % [100, 10, 10])
	if nombre == "jugando":
		pantalla.avisar("aviso.sueno", "vecino.panadero.recuerdo")
	else:
		var pide := {
			"opciones": "menu.opciones", "album": "menu.album", "vestidor": "menu.vestidor"
		}
		for boton: Button in _de_tipo(pantalla, "Button"):
			if boton.text == pide[nombre] and boton.is_visible_in_tree():
				boton.pressed.emit()
	return pantalla


## Lo que se ve y tiene texto, pero queda cortado o encima de otro boton.
func _se_salen(pantalla: Control, medida: Vector2i) -> Array[String]:
	var malos: Array[String] = []
	var marco := Rect2(Vector2.ZERO, medida).grow(1.0)
	for cosa: Control in _de_tipo(pantalla, "Label") + _de_tipo(pantalla, "Button"):
		if not cosa.is_visible_in_tree() or _dentro_de_un_rollo(cosa):
			continue
		if not marco.encloses(cosa.get_global_rect()):
			malos.append("%s se sale" % cosa.get("text"))
	for boton: BotonTactil in _de_tipo(pantalla, "BotonTactil"):
		var ancho := ThemeDB.fallback_font.get_string_size(
			tr(boton.texto()), HORIZONTAL_ALIGNMENT_LEFT, -1, int(boton.size.x * 0.19)
		)
		if ancho.x > boton.size.x * 0.88:
			malos.append("%s no entra en su boton" % boton.texto())
	return malos


func _dentro_de_un_rollo(cosa: Control) -> bool:
	for rollo: ScrollContainer in _de_tipo(self, "ScrollContainer"):
		if rollo.is_ancestor_of(cosa):
			return true
	return false


func _de_tipo(donde: Node, tipo: String) -> Array[Node]:
	return donde.find_children("*", tipo, true, false)


func _renglones() -> Array[PackedStringArray]:
	var todos: Array[PackedStringArray] = []
	var archivo := FileAccess.open(Idioma.TEXTOS, FileAccess.READ)
	while not archivo.eof_reached():
		todos.append(archivo.get_csv_line())
	return todos
