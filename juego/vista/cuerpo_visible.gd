class_name CuerpoVisible
extends RefCounted
## Carga el modelo de una persona o un perro y elige que animacion se ve.

## Si queda pegado a la camara se desvanece, para no tapar al gato.
const DESVANECE := Vector2(0.7, 1.7)
const MEZCLA := 0.18

var nodo: Node3D
var animaciones: AnimationPlayer


func _init(ruta: String, bucles: Array[String]) -> void:
	nodo = load(ruta).instantiate()
	animaciones = nodo.find_child("AnimationPlayer", true, false)
	for nombre in bucles:
		animaciones.get_animation(nombre).loop_mode = Animation.LOOP_LINEAR
	for malla: MeshInstance3D in nodo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var pintura: BaseMaterial3D = malla.mesh.surface_get_material(i).duplicate()
			pintura.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			pintura.distance_fade_min_distance = DESVANECE.x
			pintura.distance_fade_max_distance = DESVANECE.y
			malla.set_surface_override_material(i, pintura)


func animar(nombre: String, ritmo := 1.0) -> void:
	animaciones.speed_scale = ritmo
	if animaciones.current_animation != nombre:
		animaciones.play(nombre, MEZCLA)
