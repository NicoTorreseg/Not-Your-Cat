extends Node
## Calcula por donde pueden caminar los vecinos en una zona y lo guarda junto a ella.
## Hay que correrlo cada vez que se mueven bloques; una prueba avisa si quedo viejo.
## Uso: godot --headless --path juego res://herramientas/hornear_navegacion.tscn -- plaza

const ALTURA_MAXIMA := 2.0


func _ready() -> void:
	var nombre := OS.get_cmdline_user_args()[0]
	var zona: Zona = load("res://mundo/zonas/%s.tscn" % nombre).instantiate()
	add_child(zona)
	await get_tree().physics_frame
	var region: NavigationRegion3D = zona.find_children("*", "NavigationRegion3D")[0]
	var malla := NavigationMesh.new()
	malla.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	malla.geometry_collision_mask = Tipos.Capa.MUNDO
	malla.agent_radius = 0.3
	malla.agent_height = 1.5
	malla.agent_max_climb = 0.35
	malla.agent_max_slope = 40.0
	malla.cell_size = 0.1
	malla.cell_height = 0.05
	malla.filter_baking_aabb = AABB(Vector3(-40, -1, -40), Vector3(80, 1 + ALTURA_MAXIMA, 80))
	var fuente := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(malla, fuente, region)
	NavigationServer3D.bake_from_source_geometry_data(malla, fuente)
	print("poligonos: ", malla.get_polygon_count())
	print(error_string(ResourceSaver.save(malla, "res://mundo/zonas/%s_navegacion.res" % nombre)))
	get_tree().quit()
