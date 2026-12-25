class_name VistaVecino
extends Node3D
## Lo que se ve de un vecino: modelo, animacion y el icono de su animo.

const CARPETA := "res://personajes/vecinos/%s.glb"
const ICONOS: Dictionary[Tipos.Animo, Texture2D] = {
	Tipos.Animo.CURIOSO: preload("res://vista/pueblo/iconos/curioso.png"),
	Tipos.Animo.ENOJADO: preload("res://vista/pueblo/iconos/enojado.png"),
	Tipos.Animo.PERSIGUIENDO: preload("res://vista/pueblo/iconos/persiguiendo.png"),
	Tipos.Animo.CANSADO: preload("res://vista/pueblo/iconos/cansado.png"),
	Tipos.Animo.ENCARINADO: preload("res://vista/pueblo/iconos/encarinado.png"),
}
const QUIETO_EN: Dictionary[Tipos.Animo, String] = {
	Tipos.Animo.TRANQUILO: "trabajar",
	Tipos.Animo.CURIOSO: "quieto",
	Tipos.Animo.ENOJADO: "enojo",
	Tipos.Animo.PERSIGUIENDO: "enojo",
	Tipos.Animo.CANSADO: "cansado",
	Tipos.Animo.ENCARINADO: "carino",
}
const BUCLES: Array[String] = [
	"quieto", "caminar", "correr", "trabajar", "enojo", "cansado", "carino"
]
const ALTURA_ICONO := 1.9
const LADO_ICONO := 0.34
## Mas cerca de la camara que esto, el icono ya no crece en la pantalla.
const CERCA_ICONO := 3.6
const RAPIDEZ_CAMINAR := 0.12
const RAPIDEZ_CORRER := 1.6
## Metros por segundo que avanza cada animacion a ritmo normal: con otros, los pies patinan.
const PASO_CAMINAR := 1.0
const PASO_CORRER := 2.6
const MEZCLA := 0.18
## Lo mas arriba que puede quedar el icono, en partes de la pantalla.
const BORDE_ICONO := 0.2
const AL_COSTADO := 0.42
## Si queda pegado a la camara se desvanece, para no tapar al gato.
const DESVANECE := Vector2(0.7, 1.7)

## En los suenos no hace falta el icono.
var con_icono := true
var _animaciones: AnimationPlayer
var _icono := Sprite3D.new()
var _animo := Tipos.Animo.TRANQUILO


func _init(modelo: String) -> void:
	var cuerpo: Node3D = load(CARPETA % modelo).instantiate()
	add_child(cuerpo)
	_animaciones = cuerpo.find_child("AnimationPlayer", true, false)
	for nombre in BUCLES:
		_animaciones.get_animation(nombre).loop_mode = Animation.LOOP_LINEAR
	_preparar_materiales(cuerpo)
	_icono.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_icono.no_depth_test = true
	_icono.render_priority = 5
	_icono.top_level = true
	_icono.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_icono.pixel_size = LADO_ICONO / 128.0
	_icono.hide()
	add_child(_icono)


func mostrar(foto: FotoActor, _delta: float) -> void:
	position = foto.posicion
	rotation.y = foto.rumbo
	var nuevo := foto.estado as Tipos.Animo
	if nuevo != _animo:
		_cambiar_icono(nuevo)
	_animo = nuevo
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	if rapidez > RAPIDEZ_CORRER:
		_animar("correr", clampf(rapidez / PASO_CORRER, 0.8, 1.5))
	elif rapidez > RAPIDEZ_CAMINAR:
		_animar("caminar", clampf(rapidez / PASO_CAMINAR, 0.35, 1.8))
	else:
		_animar(QUIETO_EN[nuevo], 1.0)


func _preparar_materiales(cuerpo: Node3D) -> void:
	for malla: MeshInstance3D in cuerpo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var pintura: BaseMaterial3D = malla.mesh.surface_get_material(i).duplicate()
			pintura.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			pintura.distance_fade_min_distance = DESVANECE.x
			pintura.distance_fade_max_distance = DESVANECE.y
			malla.set_surface_override_material(i, pintura)


## Si la cabeza queda fuera de la pantalla, el icono baja para que se siga viendo.
func _process(_delta: float) -> void:
	var camara := get_viewport().get_camera_3d()
	if not _icono.visible or camara == null:
		return
	var lugar := get_global_transform_interpolated().origin + Vector3.UP * ALTURA_ICONO
	var lejos := -(camara.global_transform.affine_inverse() * lugar).z
	if lejos > camara.near:
		_icono.pixel_size = LADO_ICONO / 128.0 * minf(lejos / CERCA_ICONO, 1.0)
		var punto := camara.unproject_position(lugar)
		var alto := get_viewport().get_visible_rect().size.y
		if punto.y < alto * BORDE_ICONO:
			# Al bajar se corre al costado, para no taparle la cara.
			punto.y = alto * BORDE_ICONO
			punto.x += alto * AL_COSTADO / maxf(lejos, 1.0)
		lugar = camara.project_position(punto, lejos)
	_icono.global_position = lugar


func _animar(nombre: String, ritmo: float) -> void:
	_animaciones.speed_scale = ritmo
	if _animaciones.current_animation != nombre:
		_animaciones.play(nombre, MEZCLA)


func _cambiar_icono(nuevo: Tipos.Animo) -> void:
	_icono.visible = con_icono and ICONOS.has(nuevo)
	if not _icono.visible:
		return
	_icono.texture = ICONOS[nuevo]
	_icono.scale = Vector3.ONE * 0.3
	var salto := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	salto.tween_property(_icono, "scale", Vector3.ONE, 0.28)
