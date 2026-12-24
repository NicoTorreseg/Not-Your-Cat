extends Node3D
## Saca una tira de fotos de costado mientras el gato corre, salta y trepa a un muro.
## Uso: godot --path juego res://pruebas/mirar_de_costado.tscn -- CARPETA

const FRENTE := Vector3(0, 0, 1)
const PRIMERA := 44
const CADA := 4
const FOTOS := 12

var _vista := VistaGato.new(Catalogo.acciones)


func _ready() -> void:
	var pista := Pista.new()
	pista.agregar_sobre_piso(Vector3(0, 0, 2.6), Vector3(1.2, 1.2, 1.6))
	var guion := FuenteGuion.new()
	guion.tramo(20, Vector3.ZERO).tramo(27, FRENTE)
	guion.tramo(60, FRENTE, Tipos.Boton.SALTAR, Tipos.Boton.SALTO_SOSTENIDO)
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.usar_zona(pista)
	simulacion.agregar_gato(guion)
	add_child(_vista)
	_vista.vestir(Catalogo.pelajes.values()[0])
	_poner_camara()
	for i in PRIMERA + CADA * FOTOS:
		await get_tree().physics_frame
		_vista.mostrar(simulacion.paso(1.0 / 60.0).actores[0], 1.0 / 60.0)
		if i >= PRIMERA and (i - PRIMERA) % CADA == 0:
			await RenderingServer.frame_post_draw
			var ruta := "%s/costado_%03d.png" % [OS.get_cmdline_user_args()[0], i]
			get_viewport().get_texture().get_image().save_png(ruta)
	get_tree().quit()


func _poner_camara() -> void:
	var camara := Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = 1.9
	camara.position = Vector3(-4, 0.85, 1.75)
	camara.rotation.y = -PI / 2.0
	add_child(camara)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-40, -60, 0)
	add_child(sol)
