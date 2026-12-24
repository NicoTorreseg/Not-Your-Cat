class_name DecoradoSueno
extends Node3D
## El lugar de cada sueno, armado con piezas simples que flotan en la noche.

const ESTRELLAS := 160
const CIELO_CERCA := 14.0
const CIELO_LEJOS := 26.0
const PIEDRA := Color("6d7396")
const MADERA := Color("8a6a5c")
const TEJA := Color("59628a")
const PARED := Color("8f94b5")
const LUZ := Color("ffd98a")
const AGUA := Color("2f4f7d")

var _azar := RandomNumberGenerator.new()


func _init(escenario: String) -> void:
	_azar.seed = hash(escenario)
	_estrellas()
	# Cada escenario es una funcion con su nombre.
	if has_method("_" + escenario):
		call("_" + escenario)
	else:
		push_error("No hay decorado para el sueno '%s'" % escenario)


func _camino() -> void:
	for i in 14:
		var costado := sin(i * 0.8) * 0.5
		var alto := 0.12 + _azar.randf() * 0.5
		var lugar := Vector3(costado, -alto * 0.5, -1.4 + i * 0.95)
		var piedra := _caja(lugar, Vector3(1.5, alto, 0.75), PIEDRA)
		piedra.rotation.y = _azar.randf_range(-0.15, 0.15)
	for i in 4:
		_poste(Vector3(1.4 if i % 2 == 0 else -1.4, 0, 1.2 + i * 2.6))


func _bote() -> void:
	_caja(Vector3(0, -0.5, 2), Vector3(26, 0.1, 26), AGUA)
	_caja(Vector3(0, -0.12, 0.5), Vector3(2.4, 0.24, 5), MADERA)
	_caja(Vector3(2.1, -0.32, 2.2), Vector3(1.1, 0.4, 2.6), Color("4f6c9c"))
	for i in 9:
		# Los nueve platos.
		_disco(Vector3(-0.85 + (i % 3) * 0.3, 0.02, 1.2 + (i / 3) * 0.3), 0.1, Color("f3efe4"))
	_poste(Vector3(-1.4, -0.1, 2.6))


func _farol() -> void:
	_caja(Vector3(0, -0.25, 1), Vector3(5, 0.5, 6), PIEDRA)
	_caja(Vector3(0.7, 0.24, 2.0), Vector3(1.7, 0.08, 0.5), MADERA)
	for x: float in [0.0, 1.4]:
		_caja(Vector3(x, 0.1, 2.0), Vector3(0.1, 0.22, 0.44), MADERA)
	_luz(Vector3(0.45, 0.4, 2.0), 0.09)
	for i in 5:
		_disco(Vector3(-0.9 + i * 0.12, 0.012, 0.6 + i * 0.42), 0.07, TEJA)


## Una pieza de noche, con la ventana abierta y la mesa donde alguien dibuja.
func _cuarto() -> void:
	_caja(Vector3(0, -0.1, 1.2), Vector3(4.4, 0.2, 5), MADERA)
	_caja(Vector3(-1.5, 1.1, 3.6), Vector3(1.4, 2.4, 0.12), PARED)
	_caja(Vector3(1.5, 1.1, 3.6), Vector3(1.4, 2.4, 0.12), PARED)
	_caja(Vector3(0, 0.25, 3.6), Vector3(1.7, 0.7, 0.12), PARED)
	_caja(Vector3(0, 2.1, 3.6), Vector3(1.7, 0.4, 0.12), PARED)
	_caja(Vector3(1.15, 0.62, 1.7), Vector3(1.0, 0.06, 0.7), PIEDRA)
	for x: float in [0.72, 1.58]:
		_caja(Vector3(x, 0.3, 1.7), Vector3(0.07, 0.6, 0.6), PIEDRA)
	_caja(Vector3(1.0, 0.66, 1.65), Vector3(0.34, 0.01, 0.26), Color("f3efe4"))
	_luz(Vector3(1.42, 0.78, 1.85), 0.09)


## Una pradera de noche: fardos, trigo y un molino.
func _campo() -> void:
	_caja(Vector3(0, -0.25, 6), Vector3(30, 0.5, 26), Color("4a6b55"))
	for i in 5:
		var fardo := Vector3(0.1 + i * 1.15, 0.32, 2.6 + absf(i - 2.0) * 0.7)
		var paja := _caja(fardo, Vector3(0.95, 0.64, 0.6), Color("b99a55"))
		paja.rotation.y = _azar.randf_range(-0.4, 0.4)
	for i in 70:
		var lugar := Vector3(_azar.randf_range(-6, 6), 0.22, _azar.randf_range(4.2, 9.0))
		var espiga := _caja(lugar, Vector3(0.05, 0.5, 0.05), Color("a8924f"))
		espiga.rotation.z = _azar.randf_range(-0.2, 0.2)
	_caja(Vector3(-1.7, 1.7, 11), Vector3(1.7, 3.6, 1.7), PARED)
	_caja(Vector3(-1.7, 3.8, 11), Vector3(1.4, 0.7, 1.4), TEJA)
	for i in 2:
		var aspa := _caja(Vector3(-1.7, 3.4, 9.95), Vector3(0.3, 4.6, 0.06), MADERA)
		aspa.rotation.z = 0.4 + i * PI / 2.0
	_caja(Vector3(-1.6, 1.5, 10.1), Vector3(0.34, 0.5, 0.05), LUZ, true)


## La carpa junto al rio, con la vianda para dos.
func _campamento() -> void:
	_caja(Vector3(0, -0.25, 3), Vector3(16, 0.5, 12), Color("4a6b55"))
	_caja(Vector3(5.6, 0.02, 5), Vector3(4.0, 0.06, 16), AGUA)
	for x: float in [-1.0, 1.0]:
		var lona := _caja(
			Vector3(-1.35 + x * 0.46, 0.55, 3.6), Vector3(0.05, 1.5, 1.9), Color("b86b45")
		)
		lona.rotation.z = x * 0.68
	for i in 5:
		var tronco := _caja(Vector3(0.25, 0.07, 2.4), Vector3(0.5, 0.08, 0.08), MADERA)
		tronco.rotation.y = i * PI / 5.0
	_luz(Vector3(0.25, 0.24, 2.4), 0.11)
	for x: float in [0.72, 0.95]:
		_disco(Vector3(x, 0.02, 1.35), 0.09, Color("f3efe4"))


func _paris() -> void:
	_caja(Vector3(0, -0.3, 0.6), Vector3(4, 0.6, 3.4), TEJA)
	_caja(Vector3(1.5, 0.35, 0.1), Vector3(0.5, 1.0, 0.4), MADERA)
	for i in 9:
		var alto := _azar.randf_range(2.2, 4.2)
		var lugar := Vector3(-8 + i * 2.0, -2.6 + alto * 0.5, 6.5 + _azar.randf() * 2.5)
		_caja(lugar, Vector3(1.8, alto, 1.8), PARED)
		_caja(lugar + Vector3(0, alto * 0.5 + 0.25, 0), Vector3(1.6, 0.5, 1.6), TEJA)
		for j in 2:
			if _azar.randf() < 0.7:
				var ventana := lugar + Vector3(-0.4 + j * 0.8, alto * 0.2, -0.92)
				_caja(ventana, Vector3(0.3, 0.45, 0.05), LUZ, true)
	# Una torre de hierro, a lo lejos.
	for i in 11:
		var ancho := 2.6 * pow(1.0 - i / 11.5, 1.7) + 0.08
		_caja(Vector3(2.6, -2.5 + i * 0.85, 15), Vector3(ancho, 0.5, ancho), MADERA)
	_luz(Vector3(2.6, 6.9, 15), 0.16)


func _poste(lugar: Vector3) -> void:
	_caja(lugar + Vector3.UP * 0.55, Vector3(0.07, 1.1, 0.07), MADERA)
	_luz(lugar + Vector3.UP * 1.2, 0.11)


func _luz(lugar: Vector3, radio: float) -> void:
	var bola := SphereMesh.new()
	bola.radius = radio
	bola.height = radio * 2.0
	bola.radial_segments = 12
	bola.rings = 6
	_pieza(bola, lugar, LUZ, true)
	var brillo := OmniLight3D.new()
	brillo.position = lugar
	brillo.light_color = LUZ
	brillo.light_energy = 1.3
	brillo.omni_range = 3.4
	add_child(brillo)


func _caja(lugar: Vector3, medida: Vector3, color: Color, brilla := false) -> MeshInstance3D:
	var caja := BoxMesh.new()
	caja.size = medida
	return _pieza(caja, lugar, color, brilla)


func _disco(lugar: Vector3, radio: float, color: Color) -> void:
	var disco := CylinderMesh.new()
	disco.top_radius = radio
	disco.bottom_radius = radio * 0.75
	disco.height = 0.03
	disco.radial_segments = 16
	_pieza(disco, lugar, color)


func _pieza(malla: Mesh, lugar: Vector3, color: Color, brilla := false) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	pieza.mesh = malla
	pieza.position = lugar
	var pintura := StandardMaterial3D.new()
	pintura.albedo_color = color
	pintura.roughness = 0.95
	if brilla:
		pintura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pieza.material_override = pintura
	add_child(pieza)
	return pieza


func _estrellas() -> void:
	var bola := SphereMesh.new()
	bola.radius = 0.03
	bola.height = 0.06
	bola.radial_segments = 5
	bola.rings = 3
	var pintura := StandardMaterial3D.new()
	pintura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pintura.albedo_color = Color("dfe6ff")
	bola.material = pintura
	var muchas := MultiMesh.new()
	muchas.transform_format = MultiMesh.TRANSFORM_3D
	muchas.mesh = bola
	muchas.instance_count = ESTRELLAS
	for i in ESTRELLAS:
		var hacia := (
			Vector3(_azar.randfn(), absf(_azar.randfn()) - 0.25, _azar.randfn()).normalized()
		)
		var lugar := hacia * _azar.randf_range(CIELO_CERCA, CIELO_LEJOS)
		var tamano := Vector3.ONE * _azar.randf_range(0.5, 1.7)
		muchas.set_instance_transform(i, Transform3D(Basis.from_scale(tamano), lugar))
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = muchas
	add_child(nodo)
