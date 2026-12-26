class_name Corazones
extends Node3D
## Unos corazones que suben, se hamacan y se borran solos.

const DIBUJO := preload("res://vista/pueblo/iconos/encarinado.png")
const CUANTOS := 4
const LADO := 0.12
const SUBE := 0.42
const APARTE := 0.13
const DURA := 1.5
const ENTRE := 0.22


static func soltar(donde: Node3D, lugar: Vector3) -> void:
	var nuevos := Corazones.new()
	donde.add_child(nuevos)
	nuevos.global_position = lugar


func _ready() -> void:
	for i in CUANTOS:
		_volar(i)
	get_tree().create_timer(DURA + ENTRE * CUANTOS).timeout.connect(queue_free)


func _volar(cual: int) -> void:
	var corazon := Sprite3D.new()
	corazon.texture = DIBUJO
	corazon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	corazon.pixel_size = LADO / DIBUJO.get_width() * (1.0 - 0.12 * (cual % 3))
	corazon.modulate.a = 0.0
	add_child(corazon)
	var lado := APARTE * (1.0 if cual % 2 == 0 else -1.0) * (0.4 + 0.2 * cual)
	var vuelo := create_tween()
	vuelo.tween_interval(ENTRE * cual)
	vuelo.tween_property(corazon, "modulate:a", 1.0, 0.15)
	vuelo.parallel().tween_property(corazon, "position", Vector3(lado, SUBE, 0), DURA)
	vuelo.parallel().tween_property(corazon, "modulate:a", 0.0, 0.4).set_delay(DURA - 0.4)
