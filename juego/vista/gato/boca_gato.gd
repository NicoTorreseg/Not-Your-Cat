class_name BocaGato
extends BoneAttachment3D
## Lo que el gato lleva entre los dientes. Va pegado a la cabeza, asi que se mueve con ella.

## Donde muerde, con el gato parado y mirando a +Z.
const MORDIDA := Vector3(0.0, 0.234, 0.176)
## Lo que tarda en llegar del piso a la boca, mientras baja la cabeza.
const SEGUNDOS := 0.16

var _dientes := Node3D.new()
var _cosa: Node3D


func _init(esqueleto: Skeleton3D) -> void:
	bone_name = "cabeza"
	esqueleto.add_child(self)
	var reposo := esqueleto.get_bone_global_rest(esqueleto.find_bone("cabeza"))
	_dientes.transform = reposo.affine_inverse() * Transform3D(Basis(), MORDIDA)
	add_child(_dientes)


## La cosa llega en el lugar del mundo donde estaba, y su `agarre` dice como queda mordida.
func morder(cosa: Node3D, agarre: Transform3D) -> void:
	soltar()
	_cosa = cosa
	var estaba := cosa.transform
	_dientes.add_child(cosa)
	cosa.transform = _dientes.global_transform.affine_inverse() * estaba
	var viaje := cosa.create_tween().set_trans(Tween.TRANS_SINE)
	viaje.tween_property(cosa, "transform", agarre, SEGUNDOS)


func soltar() -> void:
	if _cosa != null:
		_cosa.queue_free()
		_cosa = null
