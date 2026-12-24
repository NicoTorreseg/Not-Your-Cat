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
const ALTURA_ICONO := 1.86
const LADO_ICONO := 0.34
const RAPIDEZ_CAMINAR := 0.12
const RAPIDEZ_CORRER := 1.6
const PASO_CAMINAR := 0.75
const PASO_CORRER := 2.6
const MEZCLA := 0.18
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
	_icono.position.y = ALTURA_ICONO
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
		_animar("caminar", clampf(rapidez / PASO_CAMINAR, 0.6, 1.8))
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
