class_name Movil
extends AnimatableBody3D
## Algo de la escenografia que cambia de lugar una vez: una puerta que se corre, un toldo o una red
## que se cae, una barrera que baja. Lo que se ve y se choca cuelga de aca en la escena.

## De que archivo sale lo que se ve, y como se llama ahi.
@export var modelo: PackedScene
@export var parte := ""
## Lo que se choca, apoyado en el piso. Cero: se atraviesa.
@export var medida := Vector3.ZERO
@export var redondo := false
## Donde queda abierto, respecto de como empieza.
@export var movido := Vector3.ZERO
@export var girado := Vector3.ZERO
@export var segundos := 0.6
## Cae de golpe y rebota, en vez de moverse parejo.
@export var se_cae := false
## Si vuelve solo a su lugar despues de un rato. 0: se queda.
@export var vuelve := 0.0

var _casa := Transform3D.IDENTITY
var _animacion: Tween


func _init() -> void:
	sync_to_physics = false
	collision_layer = Tipos.Capa.MUNDO
	collision_mask = 0


func _ready() -> void:
	_casa = transform
	_vestir()
	if not medida.is_zero_approx():
		var choque := CollisionShape3D.new()
		choque.shape = _forma()
		choque.position.y = medida.y * 0.5
		add_child(choque)


func _forma() -> Shape3D:
	if redondo:
		var tambor := CylinderShape3D.new()
		tambor.radius = medida.x * 0.5
		tambor.height = medida.y
		return tambor
	var caja := BoxShape3D.new()
	caja.size = medida
	return caja


func _vestir() -> void:
	var todas := modelo.instantiate()
	var pieza := todas.find_child(parte, true, false) as MeshInstance3D
	pieza.owner = null
	todas.remove_child(pieza)
	todas.free()
	Barrio.pintar(pieza)
	add_child(pieza)


func abrir() -> void:
	_mover(1.0)
	if vuelve > 0.0:
		_animacion.tween_interval(vuelve)
		_animacion.tween_callback(cerrar)


func cerrar() -> void:
	_mover(0.0)


func _mover(parte: float) -> void:
	if _animacion != null:
		_animacion.kill()
	var giro := Basis.from_euler(girado * PI / 180.0 * parte)
	var destino := _casa * Transform3D(giro, movido * parte)
	_animacion = create_tween()
	var paso := _animacion.tween_property(self, "transform", destino, segundos)
	if se_cae and parte > 0.0:
		paso.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		paso.set_trans(Tween.TRANS_SINE)
