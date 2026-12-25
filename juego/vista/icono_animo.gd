class_name IconoAnimo
extends Sprite3D
## El dibujo que flota sobre alguien y dice que le pasa. Si la cabeza queda fuera de la
## pantalla, baja para que se siga viendo.

const LADO := 0.34
## Mas cerca de la camara que esto, ya no crece en la pantalla.
const CERCA := 3.6
## Lo mas arriba que puede quedar, en partes de la pantalla.
const BORDE := 0.2
const AL_COSTADO := 0.42

var _altura: float


func _init(altura: float) -> void:
	_altura = altura
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	render_priority = 5
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	pixel_size = LADO / 128.0
	hide()


## Sin dibujo, se esconde.
func cambiar(dibujo: Texture2D) -> void:
	visible = dibujo != null
	if dibujo == texture:
		return
	texture = dibujo
	if dibujo == null:
		return
	scale = Vector3.ONE * 0.3
	var salto := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	salto.tween_property(self, "scale", Vector3.ONE, 0.28)


func acompanar(quien: Node3D) -> void:
	var camara := get_viewport().get_camera_3d()
	if not visible or camara == null:
		return
	var lugar := quien.get_global_transform_interpolated().origin + Vector3.UP * _altura
	var lejos := -(camara.global_transform.affine_inverse() * lugar).z
	if lejos > camara.near:
		pixel_size = LADO / 128.0 * minf(lejos / CERCA, 1.0)
		var punto := camara.unproject_position(lugar)
		var alto := get_viewport().get_visible_rect().size.y
		if punto.y < alto * BORDE:
			# Al bajar se corre al costado, para no taparle la cara.
			punto.y = alto * BORDE
			punto.x += alto * AL_COSTADO / maxf(lejos, 1.0)
		lugar = camara.project_position(punto, lejos)
	global_position = lugar
