extends Node3D
## Pesa una zona como la ve quien juega: desde atras del gato, en cada lugar marcado y mirando para
## los cuatro lados. Dice cuantos triangulos se dibujan y si el gato se distingue del fondo.
## La usa herramientas/pesar_zona.sh. Uso: ... res://herramientas/pesar_zona.tscn -- VIDA [CARPETA]

const LIMITES: Dictionary[Tipos.Calidad, int] = {
	Tipos.Calidad.BAJA: 80_000, Tipos.Calidad.MEDIA: 150_000
}
const LADOS := 4
const PASO := 1.0 / 60.0
const ATRAS := 2.6
const ALTO := 1.1
const CERCA := 1.5
## Cuanto cambia el color, de 0 a 1, donde esta parado el gato. Elegido mirando las fotos: con
## 0.09 se lo encuentra enseguida.
const SE_DISTINGUE := 0.09
const SE_NOTA := 0.05
## Con menos puntos que estos esta casi todo tapado por un poste o un arbol: no dice nada.
const PUNTOS_MINIMOS := 40
## El tiempo casi no pasa: si no, los perros lo atrapan en la mitad de las fotos.
const CONGELADO := 0.0001

var _camara := Camera3D.new()
var _simulacion := Simulacion.new()
var _escenario: Escenario
var _gato: Gato
var _cuadro: Cuadro
var _mal := 0


func _ready() -> void:
	var pedido := OS.get_cmdline_user_args()
	CalidadGrafica.automatica = false
	_armar(Catalogo.vidas[pedido[0]])
	for calidad in LIMITES:
		CalidadGrafica.aplicar(calidad)
		_simulacion.zona.aplicar_calidad(CalidadGrafica.actual())
		await _recorrer(calidad, pedido[1] if pedido.size() > 1 else "")
	print("PESAR: %s" % ("BIEN" if _mal == 0 else "%d MAL" % _mal))
	get_tree().quit(mini(_mal, 1))


func _armar(vida: DatosVida) -> void:
	add_child(_simulacion)
	_simulacion.cargar_vida(vida)
	_escenario = Escenario.new(Catalogo.reparto_de(vida), Catalogo.acciones, vida.ambiente)
	add_child(_escenario)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_escenario.vestir(_gato.numero, Catalogo.pelajes[vida.pelaje], null)
	add_child(_camara)
	_camara.fov = 62.0
	_camara.current = true


func _recorrer(calidad: Tipos.Calidad, carpeta: String) -> void:
	var peor := 0
	var cuantos := 0
	for lugar: Marker3D in _simulacion.zona.find_children("*", "Marker3D", true, false):
		for lado in LADOS:
			if not _ubicar(lugar.global_position, TAU * lado / LADOS):
				continue
			var nombre := "%s_%s_%d" % [CalidadGrafica.NOMBRES[calidad], lugar.name, lado]
			for i in 3:
				_cuadro = _simulacion.paso(CONGELADO)
				_escenario.mostrar(_cuadro, PASO)
				await get_tree().physics_frame
			var pesa := await _triangulos()
			peor = maxi(peor, pesa)
			cuantos += 1
			_avisar(pesa <= LIMITES[calidad], "%s: %d triangulos" % [nombre, pesa])
			if not _hay_alguien_encima():
				await _revisar_gato(nombre, carpeta)
	print("PESAR: %s, %d fotos, la peor %d" % [CalidadGrafica.NOMBRES[calidad], cuantos, peor])


## Falso si atras del gato hay una pared: ahi el juego acerca la camara y se dibuja menos.
func _ubicar(lugar: Vector3, giro: float) -> bool:
	var atras := Vector3.BACK.rotated(Vector3.UP, giro) * ATRAS + Vector3.UP * ALTO
	var pecho := lugar + Vector3.UP * 0.3
	var rayo := PhysicsRayQueryParameters3D.create(pecho, lugar + atras, Tipos.Capa.MUNDO)
	if not get_world_3d().direct_space_state.intersect_ray(rayo).is_empty():
		return false
	_gato.global_position = lugar
	_camara.look_at_from_position(lugar + atras, pecho)
	return true


## Los lugares son tambien de las rondas: a veces hay un perro parado justo ahi.
func _hay_alguien_encima() -> bool:
	for foto in _cuadro.actores:
		if foto.actor != _gato.numero and foto.posicion.distance_to(_gato.global_position) < CERCA:
			return true
	return false


func _triangulos() -> int:
	for i in 2:
		await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
	)


func _revisar_gato(nombre: String, carpeta: String) -> void:
	var con := get_viewport().get_texture().get_image()
	var vista: Node3D = _escenario.vista(_gato.numero)
	# Su sombra queda en las dos fotos: se compara solo al gato.
	_solo_sombra(vista, true)
	await _triangulos()
	var sin := get_viewport().get_texture().get_image()
	_solo_sombra(vista, false)
	var cambios := PackedFloat32Array()
	for y in range(0, con.get_height(), 2):
		for x in range(0, con.get_width(), 2):
			var cambio := _distancia(con.get_pixel(x, y), sin.get_pixel(x, y))
			if cambio > SE_NOTA:
				cambios.append(cambio)
	cambios.sort()
	# Un tercio del gato tiene que cambiar por lo menos esto: en uno blanco y negro siempre hay una
	# parte que se parece al fondo, y tambien cuenta la sombra del piso.
	var contraste := cambios[cambios.size() * 2 / 3] if cambios.size() > PUNTOS_MINIMOS else 1.0
	_avisar(contraste >= SE_DISTINGUE, "%s: el gato se distingue %.2f" % [nombre, contraste])
	if carpeta != "":
		con.save_jpg("%s/%s.jpg" % [carpeta, nombre], 0.9)


func _solo_sombra(vista: Node3D, si: bool) -> void:
	for malla: MeshInstance3D in vista.find_children("*", "MeshInstance3D", true, false):
		malla.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			if si
			else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		)


func _distancia(a: Color, b: Color) -> float:
	return (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0


func _avisar(bien: bool, mensaje: String) -> void:
	if bien:
		return
	_mal += 1
	print("PESAR: MAL %s" % mensaje)
