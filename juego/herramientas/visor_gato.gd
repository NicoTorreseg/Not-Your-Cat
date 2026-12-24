extends Node3D
## Visor para revisar el gato de cerca: arrastrar para girar, botones para color y postura.

const TOMAS: Dictionary[String, Dictionary] = {
	"Quieto": {},
	"Caminar": {"velocidad": Vector3(0, 0, 0.5)},
	"Correr": {"velocidad": Vector3(0, 0, 1.4)},
	"Saltar": {"movimiento": Tipos.Movimiento.AIRE, "velocidad": Vector3(0, 2.5, 0)},
	"Caer": {"movimiento": Tipos.Movimiento.AIRE, "velocidad": Vector3(0, -3, 0)},
	"Zarpazo": {"accion": Tipos.Accion.ZARPAZO},
	"Lengua": {"accion": Tipos.Accion.LENGUA},
	"Pedir": {"accion": Tipos.Accion.PEDIR},
}

var _vista := VistaGato.new(Catalogo.acciones)
var _foto := FotoActor.new()
var _eje := Node3D.new()


func _ready() -> void:
	add_child(_vista)
	_vista.vestir(Catalogo.pelajes.values()[0])
	add_child(_eje)
	_eje.position.y = 0.17
	_eje.rotation_degrees = Vector3(-12, 38, 0)
	var camara := Camera3D.new()
	camara.fov = 32
	camara.position.z = 1.35
	_eje.add_child(camara)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48, -35, 0)
	add_child(sol)
	_botones()


func _physics_process(delta: float) -> void:
	_vista.mostrar(_foto, delta)


func _unhandled_input(evento: InputEvent) -> void:
	var arrastre := evento as InputEventScreenDrag
	if arrastre != null:
		_eje.rotation_degrees.y -= arrastre.relative.x * 0.35
		var inclinacion := _eje.rotation_degrees.x - arrastre.relative.y * 0.25
		_eje.rotation_degrees.x = clampf(inclinacion, -60, 5)


func _botones() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var colores := HFlowContainer.new()
	var posturas := HFlowContainer.new()
	colores.position = Vector2(24, 24)
	posturas.position = Vector2(24, 640)
	for fila: HFlowContainer in [colores, posturas]:
		fila.size.x = 1200
		capa.add_child(fila)
	for pelaje: Pelaje in Catalogo.pelajes.values():
		colores.add_child(_boton(pelaje.nombre, _vista.vestir.bind(pelaje)))
	for nombre in TOMAS:
		posturas.add_child(_boton(nombre, _posar.bind(nombre)))


func _posar(nombre: String) -> void:
	_foto = FotoActor.new()
	for campo: String in TOMAS[nombre]:
		_foto.set(campo, TOMAS[nombre][campo])


func _boton(texto: String, accion: Callable) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(130, 56)
	boton.pressed.connect(accion)
	return boton
