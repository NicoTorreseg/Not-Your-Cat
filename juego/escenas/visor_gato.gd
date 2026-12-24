extends Node3D
## Visor para revisar el gato: arrastrar para girar, botones para color y animacion.

var gato: GatoVisual
var _eje := Node3D.new()


func _ready() -> void:
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("aebfcc")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("b9c8d8")
	entorno.environment.ambient_light_energy = 0.42
	entorno.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(entorno)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, -35, 0)
	sol.light_color = Color("ffeed2")
	sol.light_energy = 0.72
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 6.0
	add_child(sol)
	var piso := MeshInstance3D.new()
	piso.mesh = CylinderMesh.new()
	piso.mesh.top_radius = 0.7
	piso.mesh.bottom_radius = 0.74
	piso.mesh.height = 0.04
	piso.position.y = -0.02
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("7d7468")
	piso.material_override = material
	add_child(piso)

	gato = GatoVisual.new()
	add_child(gato)
	add_child(_eje)
	_eje.position.y = 0.17
	_eje.rotation_degrees = Vector3(-12, 38, 0)
	var camara := Camera3D.new()
	camara.fov = 32
	camara.position.z = 1.35
	_eje.add_child(camara)
	_botones()


func _botones() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var gatos := GatoVisual.leer_gatos()
	gato.vestir(gatos.values()[0])
	var colores := HFlowContainer.new()
	colores.position = Vector2(24, 24)
	colores.size.x = 1200
	capa.add_child(colores)
	for datos: Dictionary in gatos.values():
		colores.add_child(_boton(datos["nombre"], gato.vestir.bind(datos)))
	var acciones := HFlowContainer.new()
	acciones.position = Vector2(24, 640)
	acciones.size.x = 1200
	capa.add_child(acciones)
	for nombre: String in ["quieto", "caminar", "correr", "saltar", "zarpazo", "lengua"]:
		acciones.add_child(_boton(nombre.capitalize(), gato.animar.bind(nombre)))


func _boton(texto: String, accion: Callable) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(130, 56)
	boton.pressed.connect(accion)
	return boton


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventScreenDrag or (evento is InputEventMouseMotion and evento.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_eje.rotation_degrees.y -= evento.relative.x * 0.35
		_eje.rotation_degrees.x = clampf(_eje.rotation_degrees.x - evento.relative.y * 0.25, -60, 5)
