class_name MallaSuperficie
extends RefCounted
## Dibuja cada superficie trepable con pocas piezas y colores en los vertices: una sola malla y
## un solo material para todas.

const TABLA := 0.15
const BARROTE := 0.024
const ENTRE_BARROTES := 0.13
const LAMA := 0.11
const HOJAS_POR_METRO := 85.0
const RADIO_TUBO := 0.05
const LADOS_TUBO := 6
const SEPARACION_TUBO := 0.11

var _ancho: float
var _alto: float
var _color: Color
var _malla := SurfaceTool.new()
var _azar := RandomNumberGenerator.new()


func _init(ancho: float, alto: float, color: Color) -> void:
	_ancho = ancho
	_alto = alto
	_color = color
	_azar.seed = hash([ancho, alto, color])
	_malla.begin(Mesh.PRIMITIVE_TRIANGLES)


func hacer(tipo: Superficie.Tipo) -> ArrayMesh:
	match tipo:
		Superficie.Tipo.MADERA:
			_tablas()
		Superficie.Tipo.ENREDADERA:
			_hojas()
		Superficie.Tipo.REJA:
			_barrotes()
		Superficie.Tipo.TUBO:
			_tubo()
		Superficie.Tipo.PERSIANA:
			_lamas()
	return _malla.commit()


func _tablas() -> void:
	var cuantas := maxi(roundi(_ancho / TABLA), 1)
	var cada := _ancho / cuantas
	for i in cuantas:
		var hondo := _azar.randf_range(0.032, 0.046)
		var x := (i + 0.5) * cada - _ancho * 0.5
		var baja := _azar.randf_range(0.0, 0.02)
		_caja(
			Vector3(x, _alto * 0.5 - baja, hondo * 0.5),
			Vector3(cada - 0.012, _alto - baja, hondo),
			_tono(0.14)
		)
	for y: float in [0.3, _alto - 0.35]:
		_caja(Vector3(0, y, 0.025), Vector3(_ancho, 0.09, 0.05), _color.darkened(0.3))


## Una capa oscura contra la pared y hojas sueltas encima, cada una con su inclinacion.
func _hojas() -> void:
	_caja(
		Vector3(0, _alto * 0.5, 0.01),
		Vector3(_ancho * 0.94, _alto * 0.99, 0.02),
		_color.darkened(0.12)
	)
	for i in int(_ancho * _alto * HOJAS_POR_METRO):
		var lugar := Vector3(
			_azar.randf_range(-0.5, 0.5) * _ancho,
			_azar.randf() * _alto,
			_azar.randf_range(0.025, 0.07)
		)
		var giro := Basis.from_euler(
			Vector3(
				_azar.randf_range(-0.7, 0.2),
				_azar.randf_range(-0.6, 0.6),
				_azar.randf_range(-0.9, 0.9)
			)
		)
		_hoja(lugar, giro * _azar.randf_range(0.05, 0.085), _tono(0.22))


func _hoja(lugar: Vector3, giro: Basis, tono: Color) -> void:
	var puntas: Array[Vector3] = [
		Vector3(0, 1.0, 0), Vector3(-0.72, 0.1, 0.12), Vector3(0, -1.0, 0), Vector3(0.72, 0.1, 0.12)
	]
	var normal := (giro.z.normalized() + Vector3.BACK).normalized()
	for i: int in [0, 1, 2, 0, 2, 3]:
		_punto(lugar + giro * puntas[i], normal, tono if i != 0 else tono.lightened(0.12))


func _barrotes() -> void:
	for i in maxi(roundi(_ancho / ENTRE_BARROTES), 1) + 1:
		var x := minf(i * ENTRE_BARROTES, _ancho) - _ancho * 0.5
		_caja(Vector3(x, _alto * 0.5, 0.035), Vector3(BARROTE, _alto, BARROTE), _tono(0.05))
	for i in maxi(roundi(_alto / ENTRE_BARROTES), 1) + 1:
		var y := minf(i * ENTRE_BARROTES, _alto)
		_caja(Vector3(0, y, 0.014), Vector3(_ancho, BARROTE, BARROTE), _tono(0.05))


## Dos canos juntos y sus grampas: uno solo es tan fino que casi nadie se agarra.
func _tubo() -> void:
	for lado: float in [-SEPARACION_TUBO, SEPARACION_TUBO]:
		_cano(Vector3(lado, 0, 0.07))
	var y := 0.4
	while y < _alto:
		_caja(Vector3(0, y, 0.06), Vector3(0.38, 0.05, 0.12), _color.darkened(0.35))
		y += 1.1


func _cano(eje: Vector3) -> void:
	for i in LADOS_TUBO:
		var a := Vector3(cos(TAU * i / LADOS_TUBO), 0, sin(TAU * i / LADOS_TUBO))
		var b := Vector3(cos(TAU * (i + 1) / LADOS_TUBO), 0, sin(TAU * (i + 1) / LADOS_TUBO))
		var arriba := Vector3.UP * _alto
		for punto: Array in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]:
			var lado: Vector3 = punto[0]
			_punto(eje + lado * RADIO_TUBO + arriba * float(punto[1]), lado, _color)


func _lamas() -> void:
	var cuantas := maxi(roundi(_alto / LAMA), 1)
	var cada := _alto / cuantas
	for i in cuantas:
		var y := (i + 0.5) * cada
		_caja(Vector3(0, y, 0.02), Vector3(_ancho, cada * 0.82, 0.04), _tono(0.03))
	_caja(Vector3(0, _alto * 0.5, 0.008), Vector3(_ancho, _alto, 0.016), _color.darkened(0.4))
	for lado: float in [-0.5, 0.5]:
		var x := lado * (_ancho + 0.06)
		_caja(Vector3(x, _alto * 0.5, 0.025), Vector3(0.06, _alto, 0.05), _color.darkened(0.25))


## Una caja sin la cara de atras, que da contra la pared.
func _caja(centro: Vector3, medida: Vector3, tono: Color) -> void:
	var mitad := medida * 0.5
	for normal: Vector3 in [Vector3.BACK, Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN]:
		var u := Vector3.UP if absf(normal.y) < 0.5 else Vector3.BACK
		var v := normal.cross(u)
		for lado: Vector2 in [
			Vector2(-1, -1),
			Vector2(-1, 1),
			Vector2(1, 1),
			Vector2(-1, -1),
			Vector2(1, 1),
			Vector2(1, -1)
		]:
			_punto(centro + (normal + u * lado.y + v * lado.x) * mitad, normal, tono)


func _punto(lugar: Vector3, normal: Vector3, tono: Color) -> void:
	_malla.set_color(tono)
	_malla.set_normal(normal)
	_malla.add_vertex(lugar)


func _tono(cuanto: float) -> Color:
	var cambio := _azar.randf_range(-cuanto, cuanto)
	return _color.lightened(cambio) if cambio > 0.0 else _color.darkened(-cambio)
