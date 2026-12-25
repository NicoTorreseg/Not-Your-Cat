extends Node
## Juega la partida completa con toques de pantalla y guarda capturas. Es la prueba mas
## parecida a un celular que se puede hacer sin uno.
## Uso: godot --path juego res://pruebas/jugar_con_dedos.tscn -- CARPETA

const DEDO_JOYSTICK := 0
const DEDO_BOTON := 1
const CENTRO := Vector2(230, 520)

var _carpeta: String
var _partida: Partida


func _ready() -> void:
	_carpeta = OS.get_cmdline_user_args()[0]
	var progreso := Progreso.new()
	progreso.fama = 1
	_partida = Partida.new("japon", progreso)
	add_child(_partida)
	CalidadGrafica.automatica = false
	CalidadGrafica.aplicar(Tipos.Calidad.ALTA)
	await _esperar(40)
	await _captura("1_inicio")
	await _hacer_gestos()
	await _mover(Vector2(-60, -80))
	await _esperar(45)
	await _captura("3_corriendo")
	await _tocar(_boton("control.zarpazo"), 12)
	await _captura("4_zarpazo_corriendo")
	await _tocar(_boton("control.saltar"), 14)
	await _captura("5_salto")
	await _esperar(60)
	_soltar_joystick()
	await _arrastrar_camara(Vector2(900, 300), Vector2(260, 90))
	await _esperar(20)
	await _captura("6_camara")
	await _tocar_menu("menu.opciones")
	await _tocar_menu("menu.calidad")
	await _tocar_menu("menu.informe")
	await _captura("7_menu_calidad_baja")
	get_tree().quit()


func _hacer_gestos() -> void:
	await _tocar(_boton("control.lengua"), 70)
	await _captura("2_lengua")
	await _esperar(130)
	await _tocar(_boton("control.pedir"), 120)
	await _captura("2_pedir")
	await _esperar(110)


func _boton(texto: String) -> Vector2:
	for boton: BotonTactil in find_children("*", "BotonTactil", true, false):
		if boton.texto() == texto:
			return boton.get_global_rect().get_center()
	push_error("No esta el boton " + texto)
	return Vector2.ZERO


func _tocar_menu(texto: String) -> void:
	for boton: Button in find_children("*", "Button", true, false):
		if boton.text == texto:
			await _tocar(boton.get_global_rect().get_center(), 4)
	await _esperar(6)


func _mover(palanca: Vector2) -> void:
	_dedo(DEDO_JOYSTICK, CENTRO, true)
	await _esperar(2)
	_deslizar(DEDO_JOYSTICK, CENTRO + palanca, palanca)


func _soltar_joystick() -> void:
	_dedo(DEDO_JOYSTICK, CENTRO, false)


func _tocar(lugar: Vector2, cuadros: int) -> void:
	_dedo(DEDO_BOTON, lugar, true)
	await _esperar(cuadros)
	_dedo(DEDO_BOTON, lugar, false)


func _arrastrar_camara(desde: Vector2, cuanto: Vector2) -> void:
	_dedo(DEDO_BOTON, desde, true)
	for i in 10:
		await _esperar(1)
		_deslizar(DEDO_BOTON, desde + cuanto * (i + 1) / 10.0, cuanto / 10.0)
	_dedo(DEDO_BOTON, desde + cuanto, false)


func _dedo(numero: int, lugar: Vector2, apoya: bool) -> void:
	var toque := InputEventScreenTouch.new()
	toque.index = numero
	toque.position = get_viewport().get_screen_transform() * lugar
	toque.pressed = apoya
	Input.parse_input_event(toque)


func _deslizar(numero: int, lugar: Vector2, cuanto: Vector2) -> void:
	var arrastre := InputEventScreenDrag.new()
	arrastre.index = numero
	arrastre.position = get_viewport().get_screen_transform() * lugar
	arrastre.relative = cuanto
	Input.parse_input_event(arrastre)


func _esperar(pasos: int) -> void:
	for i in pasos:
		await get_tree().physics_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_carpeta, nombre])
