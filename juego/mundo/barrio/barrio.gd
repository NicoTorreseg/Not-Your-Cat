@tool
class_name Barrio
extends Node3D
## Lo que se ve del barrio: un modelo por edificio, todos con los mismos cinco materiales. Lo que
## se choca esta aparte, en los Solido.

const PIEL: Dictionary[String, Material] = {
	"pintado": preload("res://mundo/barrio/materiales/pintado.tres"),
	"vidrio": preload("res://mundo/barrio/materiales/vidrio.tres"),
	"luz": preload("res://mundo/barrio/materiales/luz.tres"),
	"cartel": preload("res://mundo/barrio/materiales/cartel.tres"),
	"papel": preload("res://mundo/barrio/materiales/papel.tres"),
	"suelo": preload("res://mundo/barrio/materiales/suelo.tres"),
}
## Lo que no llega a tapar el sol: con sombra solo costaria mas.
const SIN_SOMBRA: Array[String] = ["suelo", "fondo_norte", "fondo_sur"]

@export var modelo: PackedScene


func _ready() -> void:
	var copia := modelo.instantiate()
	add_child(copia, false, INTERNAL_MODE_FRONT)
	for parte: MeshInstance3D in copia.find_children("*", "MeshInstance3D", true, false):
		if String(parte.name) in SIN_SOMBRA:
			parte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pintar(parte)


static func pintar(parte: MeshInstance3D) -> void:
	for i in parte.mesh.get_surface_count():
		var piel := parte.mesh.surface_get_material(i).resource_name
		parte.set_surface_override_material(i, PIEL[piel])
