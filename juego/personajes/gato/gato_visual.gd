class_name GatoVisual
extends Node3D
## Solo lo que se ve del gato: modelo, color y animacion.
## No decide nada del juego; recibe ordenes. Asi el online no obliga a tocarlo.

const MODELO := preload("res://personajes/gato/gato.glb")
const SOMBREADOR_PELAJE := preload("res://personajes/gato/gato_pelaje.gdshader")
const SOMBREADOR_OJO := preload("res://personajes/gato/gato_ojo.gdshader")
const MASCARAS := preload("res://personajes/gato/gato_mascaras.png")
const DETALLE := preload("res://personajes/gato/gato_detalle.png")
const OJO := preload("res://personajes/gato/gato_ojo.png")
const RUTA_DATOS := "res://datos/gatos.json"
const CARPETA := "res://personajes/gato/"
const EN_BUCLE: Array[String] = ["quieto", "caminar", "correr"]

var animador: AnimationPlayer
var _pelaje := ShaderMaterial.new()
var _ojos := ShaderMaterial.new()


static func leer_gatos() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(RUTA_DATOS))


func _ready() -> void:
	var modelo := MODELO.instantiate()
	add_child(modelo)
	animador = modelo.find_child("AnimationPlayer", true, false)
	# Lo que una animacion no mueve vuelve a su lugar: si se corta el gesto, la lengua se guarda.
	animador.deterministic = true
	for nombre in EN_BUCLE:
		animador.get_animation(nombre).loop_mode = Animation.LOOP_LINEAR
	animador.animation_finished.connect(func(_n: StringName) -> void: animar("quieto"))
	_pelaje.shader = SOMBREADOR_PELAJE
	_pelaje.set_shader_parameter("mascaras", MASCARAS)
	_pelaje.set_shader_parameter("detalle", DETALLE)
	_ojos.shader = SOMBREADOR_OJO
	_ojos.set_shader_parameter("mapa", OJO)
	for malla: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			match malla.mesh.surface_get_material(i).resource_name:
				"pelaje": malla.set_surface_override_material(i, _pelaje)
				"ojos": malla.set_surface_override_material(i, _ojos)
	animar("quieto")


func vestir(datos: Dictionary) -> void:
	for clave: String in ["base", "rayas", "blanco", "piel", "mancha_a", "mancha_b"]:
		_pelaje.set_shader_parameter(clave, Color(datos[clave]))
	for clave: String in ["fuerza_rayas", "fuerza_blanco", "umbral_a", "umbral_b"]:
		_pelaje.set_shader_parameter(clave, datos[clave])
	_pelaje.set_shader_parameter("nariz", Color(datos.get("nariz", datos["piel"])))
	# Un gato puede traer su propio dibujo de manchas, como Luna.
	_pelaje.set_shader_parameter("mascaras", load(CARPETA + datos["mascaras"]) if datos.has("mascaras") else MASCARAS)
	_ojos.set_shader_parameter("iris", Color(datos["ojos"]))


func animar(nombre: String, mezcla := 0.15) -> void:
	animador.play(nombre, mezcla)
