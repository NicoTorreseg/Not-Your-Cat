extends Node3D
## Hoja de fotos de un modelo: cada animacion en varios momentos y desde varios angulos, para
## mirarla al lado de su referencia. La usa herramientas/hoja_de_fotos.sh.
## Uso: ... res://herramientas/fotos.tscn -- MODELO CARPETA [animacion,animacion...]

const MOMENTOS := 6
const ANGULOS: Array[float] = [90.0, 35.0, 0.0, 180.0]

var _camara := Camera3D.new()
var _modelo: Node3D
var _alto := 1.0


func _ready() -> void:
	var pedido := OS.get_cmdline_user_args()
	CalidadGrafica.automatica = false
	CalidadGrafica.aplicar(Tipos.Calidad.ALTA)
	_iluminar()
	_modelo = (load("res://personajes/%s.glb" % pedido[0]) as PackedScene).instantiate()
	add_child(_modelo)
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		_alto = maxf(malla.get_aabb().end.y, malla.get_aabb().size.z * 0.62)
	add_child(_camara)
	_camara.current = true
	_camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camara.size = _alto * 1.35
	var animador: AnimationPlayer = _modelo.find_child("AnimationPlayer", true, false)
	var cuales := pedido[2].split(",") if pedido.size() > 2 else animador.get_animation_list()
	await _girar(animador, pedido[1])
	for nombre in cuales:
		await _recorrer(animador, nombre, pedido[1])
	get_tree().quit()


## El modelo quieto desde los cuatro lados.
func _girar(animador: AnimationPlayer, carpeta: String) -> void:
	animador.play("quieto")
	animador.seek(0.0, true)
	for angulo in ANGULOS:
		await _foto(angulo, "%s/0_angulo_%03d.png" % [carpeta, int(angulo)])


## Una animacion entera, de costado.
func _recorrer(animador: AnimationPlayer, nombre: String, carpeta: String) -> void:
	animador.play(nombre)
	for i in MOMENTOS:
		animador.seek(animador.get_animation(nombre).length * i / MOMENTOS, true)
		await _foto(ANGULOS[0], "%s/%s_%d.png" % [carpeta, nombre, i])


func _foto(angulo: float, ruta: String) -> void:
	_modelo.rotation_degrees.y = angulo
	_camara.position = Vector3(0, _alto * 0.52, 5.0)
	for i in 2:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ruta)


func _iluminar() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, 28, 0)
	sol.shadow_enabled = true
	add_child(sol)
	var mundo := WorldEnvironment.new()
	mundo.environment = Environment.new()
	mundo.environment.background_mode = Environment.BG_COLOR
	mundo.environment.background_color = Color("dfe6ea")
	mundo.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mundo.environment.ambient_light_color = Color.WHITE
	mundo.environment.ambient_light_energy = 0.55
	add_child(mundo)
	var piso := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(8, 8)
	piso.mesh = plano
	add_child(piso)
