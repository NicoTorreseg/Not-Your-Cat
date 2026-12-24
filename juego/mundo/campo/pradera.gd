@tool
class_name Pradera
extends Node3D
## Siembra miles de matas sobre un terreno, segun un mapa que dice donde crecen. Se reparten en
## sectores para dibujar solo las de cerca, y con menos calidad se muestran menos.

const SECTOR := 8.0
const SOMBREADOR := preload("res://mundo/campo/planta.gdshader")
const ALCANCE_MINIMO := 0.6
const SEMILLA := 7

@export var terreno: Terreno
@export var modelo: PackedScene
## Un punto por metro: cuanto crece ahi, de negro a pleno.
@export var mapa: Texture2D
@export_enum("Rojo", "Verde", "Azul") var canal := 0
@export var por_metro := 3.0
@export var alcance := 15.0
@export var tamano := Vector2(0.8, 1.3)
## Entre que colores se elige. Vacio: toma el del suelo.
@export var tintes := PackedColorArray()

var _azar := RandomNumberGenerator.new()
var _sectores: Array[MultiMeshInstance3D] = []
var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = SOMBREADOR
	_azar.seed = SEMILLA + canal
	var donde := mapa.get_image()
	if donde.is_compressed():
		donde.decompress()
	var malla := Modelos.mallas(modelo)[0]
	var medio := terreno.medida() * 0.5
	for x in range(roundi(-medio.x), roundi(medio.x), roundi(SECTOR)):
		for z in range(roundi(-medio.y), roundi(medio.y), roundi(SECTOR)):
			_sembrar(malla, _elegir_lugares(donde, Vector2(x, z), medio), Vector2(x, z))
	mostrar(1.0)


## De 0 a 1: que parte de las matas se dibuja, y hasta que distancia.
func mostrar(parte: float) -> void:
	var lejos := alcance * lerpf(ALCANCE_MINIMO, 1.0, parte)
	_material.set_shader_parameter("alcance", lejos)
	for sector in _sectores:
		sector.multimesh.visible_instance_count = roundi(sector.multimesh.instance_count * parte)
		sector.visibility_range_end = lejos + SECTOR
		sector.visible = parte > 0.0


func _elegir_lugares(donde: Image, esquina: Vector2, medio: Vector2) -> PackedVector2Array:
	var lugares := PackedVector2Array()
	for i in roundi(por_metro * SECTOR * SECTOR):
		var lugar := esquina + Vector2(_azar.randf(), _azar.randf()) * SECTOR
		var punto := Vector2i((lugar + medio).round()).clamp(
			Vector2i.ZERO, donde.get_size() - Vector2i.ONE
		)
		if _azar.randf() < donde.get_pixelv(punto)[canal]:
			lugares.append(lugar)
	return lugares


func _sembrar(malla: Mesh, lugares: PackedVector2Array, esquina: Vector2) -> void:
	if lugares.is_empty():
		return
	# El sector se ubica en su centro: desde ahi se mide si esta cerca.
	var centro := Vector3(esquina.x + SECTOR * 0.5, 0.0, esquina.y + SECTOR * 0.5)
	var matas := MultiMesh.new()
	matas.transform_format = MultiMesh.TRANSFORM_3D
	matas.use_custom_data = true
	matas.mesh = malla
	matas.instance_count = lugares.size()
	for i in lugares.size():
		var lugar := Vector3(lugares[i].x, terreno.altura(lugares[i].x, lugares[i].y), lugares[i].y)
		var giro := Basis(Vector3.UP, _azar.randf() * TAU)
		giro = giro.scaled(Vector3.ONE * _azar.randf_range(tamano.x, tamano.y))
		matas.set_instance_transform(i, Transform3D(giro, lugar - centro))
		matas.set_instance_custom_data(i, _tinte(lugares[i]).srgb_to_linear())
	var sector := MultiMeshInstance3D.new()
	sector.multimesh = matas
	sector.position = centro
	sector.material_override = _material
	sector.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sector, false, INTERNAL_MODE_FRONT)
	_sectores.append(sector)


func _tinte(lugar: Vector2) -> Color:
	if tintes.is_empty():
		return terreno.color(lugar.x, lugar.y)
	return tintes[_azar.randi() % tintes.size()]
