@tool
class_name FijoGolpeable
extends Bloque
## Algo que no se mueve pero reacciona al zarpazo: la puerta de papel o la campana.

signal sucedio(hecho: Hecho)

const SEGUNDOS_ENTRE_GOLPES := 0.3

@export var nombre := &""
## Si tiene modelo se ve ese en vez de la caja.
@export var modelo: PackedScene

var _ultimo_golpe := -INF


func _ready() -> void:
	super()
	if modelo != null:
		add_child(modelo.instantiate(), false, INTERNAL_MODE_FRONT)
		ocultar_caja()
	collision_layer |= Tipos.Capa.OBJETOS
	var golpeable := Golpeable.new()
	golpeable.golpeado.connect(_al_golpear)
	add_child(golpeable)


func _al_golpear(_empuje: Vector3, quien: int) -> void:
	var ahora := Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)
	if ahora - _ultimo_golpe < SEGUNDOS_ENTRE_GOLPES:
		return
	_ultimo_golpe = ahora
	sucedio.emit(Hecho.crear(Hecho.Tipo.GOLPE, quien, nombre, global_position))
