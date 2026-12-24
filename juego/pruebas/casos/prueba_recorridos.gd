extends Prueba
## Cada travesura se puede hacer saliendo a pie desde el inicio, sin trucos.

const PASOS_MAXIMOS := 2600
const ZARPAZO := Tipos.Boton.ZARPAZO
const USAR := Tipos.Boton.USAR
const QUIETO := Vector3.ZERO

var _simulacion := Simulacion.new()
var _gato: Gato
var _cumplidas: Array[StringName] = []


func prueba_a_pie_hasta_el_balde() -> void:
	await _ir([Vector3(0, 0, -12), Vector3(0.3, -0.06, -15.1), Vector3(0.55, -0.06, -15.1)])
	await _repetir(Vector3(0.3, 0, 0), ZARPAZO, 6)
	_revisar("balde")


func prueba_a_pie_hasta_los_pescados() -> void:
	await _ir([Vector3(4.6, 0, -1.2), Vector3(4.6, 0.65, 0.1), Vector3(4.05, 0.65, 0.08)])
	await _hacer(FuenteGuion.new().tramo(12, Vector3(0, 0, 0.2)).tramo(10, QUIETO, USAR))
	await _ir([Vector3(4.3, 0, -1.3), Vector3(0, 0, -3)])
	_revisar("pescado")


func prueba_a_pie_hasta_las_redes() -> void:
	var redes := Vector3(-2.3, -0.06, -20.2)
	await _ir([Vector3(0, 0, -12), Vector3(0, -0.06, -19.4), redes])
	await _ir(
		[
			redes + Vector3(0.45, 0, 0),
			redes - Vector3(0.45, 0, 0),
			redes,
			redes + Vector3(0.45, 0, 0)
		]
	)
	_revisar("redes")


func prueba_a_pie_hasta_las_tazas() -> void:
	await _ir(
		[
			Vector3(0.7, 0, 4),
			Vector3(0.2, 0, 5.9),
			Vector3(-0.2, 0.3, 6.9),
			Vector3(-0.78, 0.78, 7.3)
		]
	)
	await _ir([Vector3(-0.35, 0.78, 7.34), Vector3(-1.1, 0.78, 7.34), Vector3(-0.35, 0.78, 7.34)])
	await _repetir(Vector3(-0.3, 0, -0.1), ZARPAZO, 5)
	await _repetir(Vector3(0.3, 0, -0.1), ZARPAZO, 5)
	var quedan := 0
	for i in range(1, 4):
		var taza: Objeto = _simulacion.zona.find_child("Taza%d" % i)
		quedan += int(taza.global_position.y > 0.7)
	verificar(quedan <= 1, "quedaron %d tazas arriba" % quedan)


func prueba_a_pie_hasta_las_sabanas() -> void:
	await _ir([Vector3(-0.7, 0, 3.6), Vector3(-0.7, 0.45, 4.6), Vector3(-0.2, 0.45, 4.8)])
	await _ir([Vector3(-1.2, 0.45, 4.6), Vector3(-0.2, 0.45, 4.8)])
	_revisar("sabanas")


func prueba_a_pie_hasta_la_puerta() -> void:
	await _ir([Vector3(0.7, 0, 5.9), Vector3(0.75, 0.3, 7.2)])
	await _repetir(Vector3(0, 0, 0.2), ZARPAZO, 5)
	_revisar("puerta")


func prueba_a_pie_hasta_el_futon() -> void:
	await _ir([Vector3(1.6, 0, 5.9), Vector3(1.8, 0.4, 7.0)])
	await _hacer(FuenteGuion.new().tramo(20, QUIETO).tramo(160, QUIETO, USAR))
	_revisar("futon")


func prueba_a_pie_hasta_la_campana() -> void:
	await _ir(
		[
			Vector3(4, 0, -1.5),
			Vector3(9.5, 0, -1.6),
			Vector3(9.5, 1.26, -5.8),
			Vector3(7.6, 1.26, -8.1)
		]
	)
	await _repetir(Vector3(0, 0, -0.2), ZARPAZO, 3)
	_revisar("campana")


func prueba_a_pie_hasta_las_sandalias() -> void:
	await _ir([Vector3(4, 0, -1.5), Vector3(9.5, 0, -1.6), Vector3(9.4, 1.26, -6.55)])
	await _hacer(FuenteGuion.new().tramo(12, Vector3(0, 0, -0.2)).tramo(10, QUIETO, USAR))
	await _ir([Vector3(9.5, 1.26, -5.8), Vector3(9.5, 0, -1.6)])
	_revisar("sandalia")


func prueba_a_pie_hasta_el_jardin_de_arena() -> void:
	await _ir(
		[
			Vector3(3, 0, -5),
			Vector3(4.2, 0.07, -7.2),
			Vector3(5.8, 0.07, -8.2),
			Vector3(4.2, 0.07, -7.2)
		]
	)
	await _ir([Vector3(5.8, 0.07, -8.2)])
	_revisar("arena")


func prueba_a_pie_hasta_la_guarida() -> void:
	await _ir(
		[Vector3(-5, 0, 0), Vector3(-6.4, 0, 0.4), Vector3(-7.0, 1.05, 2.4), Vector3(-9, 0.04, 2.4)]
	)
	await _ir([Vector3(-12.6, 0.04, 3.4), Vector3(-12.9, 0.05, 5.0)])
	iguales(_gato.uso_posible(), Tipos.Uso.DORMIR, "se puede dormir")


func _ready() -> void:
	add_child(_simulacion)
	var vida := DatosVida.new()
	vida.zona = "plaza"
	vida.travesuras = Catalogo.vidas["japon"].travesuras
	_simulacion.cargar_vida(vida)
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())


func _ir(camino: Array[Vector3]) -> void:
	var piloto := FuentePiloto.new()
	piloto.conducir(_gato, camino)
	for i in PASOS_MAXIMOS:
		await _paso()
		if piloto.llego():
			break
	var donde := _gato.global_position
	verificar(piloto.llego(), "quedo en %s yendo a %s" % [donde, piloto.proximo()])


func _repetir(hacia: Vector3, boton: int, veces: int) -> void:
	var guion := FuenteGuion.new()
	for i in veces:
		guion.tramo(34, hacia if i % 2 == 0 else QUIETO, boton)
	await _hacer(guion.tramo(80, QUIETO))


func _hacer(guion: FuenteGuion) -> void:
	_gato.fuente = guion
	while not guion.termino():
		await _paso()


func _paso() -> void:
	await get_tree().physics_frame
	for hecho in _simulacion.paso(get_physics_process_delta_time()).hechos:
		if hecho.tipo == Hecho.Tipo.TRAVESURA:
			_cumplidas.append(hecho.que)


func _revisar(clave: String) -> void:
	verificar(StringName(clave) in _cumplidas, "no cumplio")
