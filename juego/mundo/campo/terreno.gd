@tool
class_name Terreno
extends StaticBody3D
## Un campo con lomas: se ve, se choca y dice que altura y que color tiene cada lugar. Las
## alturas salen de una imagen con un punto por metro; el rojo y el verde forman un numero.

const SECTOR := 16
const SOMBREADOR := preload("res://mundo/campo/terreno.gdshader")

@export var alturas: Texture2D
@export var colores: Texture2D
@export var ruido: Texture2D
## Metros que valen el negro y el blanco de la imagen de alturas.
@export var rango := Vector2(-4.0, 12.0)

var _valores := PackedFloat32Array()
var _puntos := Vector2i.ZERO
var _imagen_colores: Image


func _ready() -> void:
	_leer()
	if _puntos == Vector2i.ZERO:
		return
	var material := ShaderMaterial.new()
	material.shader = SOMBREADOR
	material.set_shader_parameter("colores", colores)
	material.set_shader_parameter("ruido", ruido)
	var triangulos := PackedVector3Array()
	for z in range(0, _puntos.y - 1, SECTOR):
		for x in range(0, _puntos.x - 1, SECTOR):
			var esquina := Vector2i(x, z)
			var malla := _malla(
				esquina, (_puntos - Vector2i.ONE - esquina).min(Vector2i.ONE * SECTOR)
			)
			triangulos.append_array(malla.get_faces())
			var parte := MeshInstance3D.new()
			parte.mesh = malla
			parte.material_override = material
			parte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(parte, false, INTERNAL_MODE_FRONT)
	_hacer_choque(triangulos)


## Metros de lado a lado, centrados en el origen.
func medida() -> Vector2:
	_leer()
	return Vector2(_puntos - Vector2i.ONE)


func altura(x: float, z: float) -> float:
	_leer()
	var lugar := (Vector2(x, z) + medida() * 0.5).clamp(
		Vector2.ZERO, medida() - Vector2.ONE * 0.001
	)
	var celda := Vector2i(lugar)
	var resto := lugar - Vector2(celda)
	var arriba := lerpf(_valor(celda), _valor(celda + Vector2i.RIGHT), resto.x)
	var abajo := lerpf(_valor(celda + Vector2i.DOWN), _valor(celda + Vector2i.ONE), resto.x)
	return lerpf(arriba, abajo, resto.y)


## El color del suelo, para que lo que crece ahi combine.
func color(x: float, z: float) -> Color:
	_leer()
	var parte := (Vector2(x, z) / medida() + Vector2.ONE * 0.5).clampf(0.0, 0.999)
	return _imagen_colores.get_pixelv(Vector2i(parte * Vector2(_imagen_colores.get_size())))


func _leer() -> void:
	if not _valores.is_empty() or alturas == null or colores == null:
		return
	_imagen_colores = _abrir(colores)
	var imagen := _abrir(alturas)
	_puntos = imagen.get_size()
	var datos := imagen.get_data()
	_valores.resize(_puntos.x * _puntos.y)
	for i in _valores.size():
		_valores[i] = lerpf(rango.x, rango.y, (datos[i * 3] * 256 + datos[i * 3 + 1]) / 65535.0)


func _abrir(textura: Texture2D) -> Image:
	var imagen := textura.get_image()
	if imagen.is_compressed():
		imagen.decompress()
	imagen.convert(Image.FORMAT_RGB8)
	return imagen


func _valor(punto: Vector2i) -> float:
	return _valores[punto.y * _puntos.x + punto.x]


func _malla(esquina: Vector2i, lados: Vector2i) -> ArrayMesh:
	var hoja := SurfaceTool.new()
	hoja.begin(Mesh.PRIMITIVE_TRIANGLES)
	var medio := medida() * 0.5
	for z in lados.y + 1:
		for x in lados.x + 1:
			var punto := esquina + Vector2i(x, z)
			var lugar := Vector2(punto) - medio
			hoja.set_uv(Vector2(punto) / medida())
			hoja.set_normal(_normal(lugar))
			hoja.add_vertex(Vector3(lugar.x, _valor(punto), lugar.y))
	var fila := lados.x + 1
	for z in lados.y:
		for x in lados.x:
			var i := z * fila + x
			for vertice: int in [i, i + 1, i + fila, i + 1, i + fila + 1, i + fila]:
				hoja.add_index(vertice)
	return hoja.commit()


func _normal(lugar: Vector2) -> Vector3:
	var al_este := altura(lugar.x + 0.5, lugar.y) - altura(lugar.x - 0.5, lugar.y)
	var al_sur := altura(lugar.x, lugar.y + 0.5) - altura(lugar.x, lugar.y - 0.5)
	return Vector3(-al_este, 1.0, -al_sur).normalized()


func _hacer_choque(triangulos: PackedVector3Array) -> void:
	collision_layer = Tipos.Capa.MUNDO | Tipos.Capa.CAMARA
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(triangulos)
	var choque := CollisionShape3D.new()
	choque.shape = forma
	add_child(choque, false, INTERNAL_MODE_FRONT)
