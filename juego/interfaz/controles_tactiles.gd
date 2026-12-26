class_name ControlesTactiles
extends Control
## Joystick a la izquierda, botones a la derecha y el resto de la pantalla gira la camara.
## No sabe que hay un gato: aprieta acciones de entrada y avisa el arrastre.

signal arrastre_camara(cuanto: Vector2)

const MARGEN := 40.0
const NOMBRES_USO: Dictionary[Tipos.Uso, String] = {
	Tipos.Uso.TOMAR: "control.agarrar",
	Tipos.Uso.SOLTAR: "control.soltar",
	Tipos.Uso.DORMIR: "control.dormir",
	Tipos.Uso.AGARRARSE: "control.aferrarse",
	Tipos.Uso.DAR: "control.dar",
}

var _camara := Control.new()
var _joystick := VirtualJoystick.new()
var _usar := BotonTactil.new(&"usar", "control.agarrar", 128.0)
## Cada boton con su distancia a la esquina de abajo a la derecha.
var _botones: Dictionary[BotonTactil, Vector2] = {
	BotonTactil.new(&"saltar", "control.saltar", 164.0): Vector2(164, 164),
	BotonTactil.new(&"zarpazo", "control.zarpazo", 124.0): Vector2(308, 124),
	BotonTactil.new(&"maullido", "control.maullido", 104.0): Vector2(266, 246),
	BotonTactil.new(&"lengua", "control.lengua", 96.0): Vector2(134, 280),
	BotonTactil.new(&"pedir", "control.pedir", 96.0): Vector2(244, 358),
	_usar: Vector2(456, 132),
}


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_camara.gui_input.connect(_al_tocar_camara)
	add_child(_camara)
	_joystick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
	_joystick.joystick_size = 200.0
	_joystick.tip_size = 88.0
	_joystick.deadzone_ratio = 0.12
	_joystick.action_left = &"izquierda"
	_joystick.action_right = &"derecha"
	_joystick.action_up = &"adelante"
	_joystick.action_down = &"atras"
	add_child(_joystick)
	for boton in _botones:
		add_child(boton)
	_usar.destacar()
	ofrecer_uso(Tipos.Uso.NADA)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	resized.connect(_acomodar)
	_acomodar()


## El boton de usar aparece solo cuando hay algo para hacer.
func ofrecer_uso(uso: Tipos.Uso) -> void:
	_usar.visible = uso != Tipos.Uso.NADA
	if _usar.visible:
		_usar.escribir(NOMBRES_USO[uso])


func _acomodar() -> void:
	_camara.size = size
	_joystick.position = Vector2(0, size.y * 0.3)
	_joystick.size = Vector2(size.x * 0.42, size.y * 0.7)
	for boton in _botones:
		boton.position = size - _botones[boton] - Vector2.ONE * MARGEN


func _al_tocar_camara(evento: InputEvent) -> void:
	var arrastre := evento as InputEventScreenDrag
	if arrastre != null:
		arrastre_camara.emit(arrastre.relative)
