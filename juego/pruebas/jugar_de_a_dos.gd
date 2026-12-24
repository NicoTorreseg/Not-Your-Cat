extends Node
## Un celular de una partida de a dos, manejado solo. Se abre dos veces a la vez: una como
## anfitrion y otra como invitado, que lo busca y se suma desde la portada.
## Uso: godot --path juego res://pruebas/jugar_de_a_dos.tscn -- anfitrion|invitado CARPETA

const ESPERA := 900

var _soy: String
var _carpeta: String
var _inicio := Inicio.new()


func _ready() -> void:
	_soy = OS.get_cmdline_user_args()[0]
	_carpeta = OS.get_cmdline_user_args()[1]
	CalidadGrafica.automatica = false
	CalidadGrafica.aplicar(Tipos.Calidad.BAJA)
	add_child(_inicio)
	await _pasos(10)
	if _soy == "anfitrion":
		await _jugar_de_anfitrion(_buscar_uno("Portada"))
	else:
		await _jugar_de_invitado(_buscar_uno("Portada"))
	await _captura("jugando")
	print(_soy, " ve gatos: ", _gatos_a_la_vista())
	for vista: VistaGato in find_children("*", "VistaGato", true, false):
		print("  ", vista.position.snapped(Vector3.ONE * 0.01))
	await _pasos(20)
	get_tree().quit()


func _jugar_de_anfitrion(portada: Portada) -> void:
	portada.eligio_crear.emit()
	await _hasta(func() -> bool: return _gatos_a_la_vista() == 2)
	await _pasos(60)
	await _apretar("adelante", 50)
	await _pasos(300)


func _jugar_de_invitado(portada: Portada) -> void:
	portada.eligio_buscar.emit()
	await _hasta(func() -> bool: return _botones(portada).size() > 1)
	await _captura("busqueda")
	(_botones(portada)[0] as Button).pressed.emit()
	await _hasta(func() -> bool: return _gatos_a_la_vista() == 2)
	await _pasos(40)
	await _apretar("adelante", 25)
	await _pasos(120)
	await _apretar("lengua", 70)


func _apretar(accion: String, cuantos: int) -> void:
	Input.action_press(accion)
	await _pasos(cuantos)
	Input.action_release(accion)


func _botones(portada: Portada) -> Array[Node]:
	return portada.find_children("*", "Button", true, false)


func _gatos_a_la_vista() -> int:
	return find_children("*", "VistaGato", true, false).size() if _buscar_uno("Partida") else 0


func _buscar_uno(tipo: String) -> Node:
	var todos := find_children("*", tipo, true, false)
	return todos[0] if todos.size() > 0 else null


func _hasta(condicion: Callable) -> void:
	for i in ESPERA:
		if condicion.call():
			return
		await get_tree().physics_frame
	push_error(_soy + ": se canso de esperar")


func _pasos(cuantos: int) -> void:
	for i in cuantos:
		await get_tree().physics_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var ruta := "%s/%s_%s.png" % [_carpeta, _soy, nombre]
	get_viewport().get_texture().get_image().save_png(ruta)
