class_name Zona
extends Node3D
## Un lugar del juego y lo que hay en el. Cada zona es una escena en mundo/zonas/.

## Mas abajo que esto se considera caido al agua.
@export var altura_agua := -0.5
@export var inicio: Marker3D
@export var sol: DirectionalLight3D


func esta_en_el_agua(lugar: Vector3) -> bool:
	return lugar.y < altura_agua


func punto_inicial() -> Transform3D:
	return inicio.global_transform if inicio != null else Transform3D.IDENTITY


func aplicar_calidad(datos: DatosCalidad) -> void:
	if sol == null:
		return
	sol.shadow_enabled = datos.sombras
	sol.directional_shadow_max_distance = datos.distancia_sombras
