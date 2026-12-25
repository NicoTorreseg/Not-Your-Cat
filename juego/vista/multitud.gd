class_name Multitud
extends Node3D
## Gente caminando en el lugar y triangulos de relleno, para saber cuanto aguanta un celular.
## Es una herramienta de prueba: no aparece en el juego.

const MODELOS := "res://personajes/%s.glb"
const POR_FILA := 5
const RELLENO := 50_000


## Pone `cuantas` personas iguales en filas, de frente a la camara.
func juntar(modelo: String, cuantas: int) -> void:
	var escena: PackedScene = load(MODELOS % modelo)
	for i in cuantas:
		var persona: Node3D = escena.instantiate()
		add_child(persona)
		var columna := i % POR_FILA - (POR_FILA - 1) * 0.5
		persona.position = Vector3(columna * 0.85, 0.0, floorf(i / float(POR_FILA)) * -1.6)
		var animador: AnimationPlayer = persona.find_child("AnimationPlayer", true, false)
		animador.play("caminar")
		animador.seek(i * 0.13, true)


## Agrega triangulos quietos, chicos en pantalla: asi se mide la geometria y no la pintura.
func rellenar(triangulos: int) -> void:
	var bola := SphereMesh.new()
	bola.radius = 0.35
	bola.height = 0.7
	bola.radial_segments = 160
	bola.rings = 156
	for i in roundi(triangulos / float(RELLENO)):
		var cosa := MeshInstance3D.new()
		cosa.mesh = bola
		cosa.position = Vector3(i * 0.8 - 2.4, 2.4, -4.0)
		add_child(cosa)


func vaciar() -> void:
	for cosa in get_children():
		cosa.queue_free()
