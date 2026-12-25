@tool
class_name Superficie
extends StaticBody3D
## Un tramo de pared que se trepa: madera, enredadera, reja, tubo o persiana. Se ve y se choca.
## El origen es el medio de la base, contra la pared; el frente mira a Z.

enum Tipo { MADERA, ENREDADERA, REJA, TUBO, PERSIANA }

## Cuanto cansa cada una.
const COSTO: Dictionary[Tipo, float] = {
	Tipo.MADERA: 1.0,
	Tipo.ENREDADERA: 0.8,
	Tipo.REJA: 0.9,
	Tipo.TUBO: 1.0,
	Tipo.PERSIANA: 1.25,
}
const GROSOR: Dictionary[Tipo, float] = {
	Tipo.MADERA: 0.05,
	Tipo.ENREDADERA: 0.07,
	Tipo.REJA: 0.05,
	Tipo.TUBO: 0.13,
	Tipo.PERSIANA: 0.05,
}
const GRUPO: Dictionary[Tipo, StringName] = {
	Tipo.MADERA: &"madera", Tipo.ENREDADERA: &"blando", Tipo.REJA: &"madera"
}

const ANCHO_TUBO := 0.36

static var _pintura: StandardMaterial3D

@export var tipo := Tipo.MADERA:
	set(valor):
		tipo = valor
		_rehacer()
@export var ancho := 2.0:
	set(valor):
		ancho = valor
		_rehacer()
@export var alto := 3.0:
	set(valor):
		alto = valor
		_rehacer()
@export var color := Color("9c7449"):
	set(valor):
		color = valor
		_rehacer()

var _malla := MeshInstance3D.new()
var _choque := CollisionShape3D.new()
var _trepable := Trepable.new()


func _init() -> void:
	for hijo: Node in [_malla, _choque, _trepable]:
		add_child(hijo, false, INTERNAL_MODE_FRONT)
	collision_layer = Tipos.Capa.MUNDO


func _ready() -> void:
	_rehacer()


func _rehacer() -> void:
	if not is_node_ready():
		return
	var grosor := GROSOR[tipo]
	var caja := BoxShape3D.new()
	caja.size = Vector3(ANCHO_TUBO if tipo == Tipo.TUBO else ancho, alto, grosor)
	_choque.shape = caja
	_choque.position = Vector3(0.0, alto * 0.5, grosor * 0.5)
	_trepable.costo = COSTO[tipo]
	if GRUPO.has(tipo):
		add_to_group(GRUPO[tipo])
	_malla.mesh = MallaSuperficie.new(ancho, alto, color).hacer(tipo)
	_malla.material_override = _material()


static func _material() -> StandardMaterial3D:
	if _pintura == null:
		_pintura = StandardMaterial3D.new()
		_pintura.vertex_color_use_as_albedo = true
		_pintura.vertex_color_is_srgb = true
		_pintura.roughness = 0.9
		_pintura.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _pintura
