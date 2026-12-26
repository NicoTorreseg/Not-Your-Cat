class_name Retrato
extends SubViewport
## Saca la foto que se busca en toda la historia: la mujer del farol, el gato con el pelaje que
## eligio el jugador y un cachorro que es Capitan de chico. Se arma con los modelos del juego.

const MEDIDA := Vector2i(620, 430)
## Lejos de todo, para que no se vea nada mas.
const LUGAR := Vector3(0, -600, 0)
const MUJER := "viajera"
const CACHORRO := 0.36
const PASOS_PARA_POSAR := 12

var _pelaje: Pelaje
var _acciones: Array[DatosAccion]
var _perro: DatosPerro


func _init(pelaje: Pelaje, acciones: Array[DatosAccion], perro: DatosPerro) -> void:
	_pelaje = pelaje
	_acciones = acciones
	_perro = perro
	size = MEDIDA
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _ready() -> void:
	_poner_luz()
	var mujer := VistaVecino.new(MUJER)
	mujer.con_icono = false
	add_child(mujer)
	mujer.mostrar(_foto(Vector3(-0.35, 0, -0.25), 0.25, Tipos.Animo.CURIOSO), 0.1)
	var gato := VistaGato.new(_acciones)
	gato.vestir(_pelaje)
	add_child(gato)
	gato.mostrar(_foto(Vector3(0.22, 0.42, 1.0), 0.35, 0), 0.1)
	var chico := VistaPerro.new(_perro)
	chico.scale = Vector3.ONE * CACHORRO
	add_child(chico)
	chico.mostrar(_foto(Vector3(0.66, 0.42, 0.98), -0.35, Tipos.Pose.ECHADO), 0.1)


## Cuando ya posaron, la imagen queda quieta.
func revelar() -> Texture2D:
	for i in PASOS_PARA_POSAR:
		await get_tree().process_frame
	var imagen := ImageTexture.create_from_image(get_texture().get_image())
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	return imagen


func _foto(lugar: Vector3, rumbo: float, estado: int) -> FotoActor:
	var foto := FotoActor.new()
	foto.posicion = lugar
	foto.rumbo = rumbo
	foto.estado = estado
	return foto


func _poner_luz() -> void:
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-34, 38, 0)
	sol.light_energy = 1.1
	sol.light_color = Color(1.0, 0.9, 0.76)
	add_child(sol)
	var mundo := WorldEnvironment.new()
	mundo.environment = Environment.new()
	mundo.environment.background_mode = Environment.BG_COLOR
	mundo.environment.background_color = Color("c9b08a")
	mundo.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	mundo.environment.ambient_light_color = Color("e8dcc8")
	mundo.environment.ambient_light_energy = 0.7
	add_child(mundo)
	_caja(Vector3(0.45, 0.21, 1.0), Vector3(1.0, 0.42, 0.6), Color("8a6442"))
	_caja(Vector3(0, -0.05, 0), Vector3(8, 0.1, 6), Color("a58a68"))
	_caja(Vector3(0, 1.4, -1.4), Vector3(8, 3.2, 0.1), Color("9c7a56"))
	_caja(Vector3(0.95, 1.55, -1.3), Vector3(1.1, 1.0, 0.06), Color("f3d9a0"))
	var camara := Camera3D.new()
	add_child(camara)
	camara.fov = 40.0
	camara.look_at_from_position(Vector3(0.36, 1.0, 2.75), Vector3(0.12, 0.86, 0))
	camara.make_current()


func _caja(lugar: Vector3, medida: Vector3, color: Color) -> void:
	var caja := BoxMesh.new()
	caja.size = medida
	var pintura := StandardMaterial3D.new()
	pintura.albedo_color = color
	pintura.roughness = 1.0
	caja.material = pintura
	var pieza := MeshInstance3D.new()
	pieza.mesh = caja
	pieza.position = lugar
	add_child(pieza)
