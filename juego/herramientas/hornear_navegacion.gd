extends Node
## Calcula por donde pueden caminar los vecinos en una zona y lo guarda junto a ella.
## Hay que correrlo cada vez que se mueven bloques; una prueba avisa si quedo viejo.
## Uso: godot --headless --path juego res://herramientas/hornear_navegacion.tscn -- plaza

const ALTO := 30.0
const LADO := 200.0
const ERROR_DE_ALTURA := 0.35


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
	# La altura exacta la pone un rayo al caminar. Aca alcanza con una aproximada: con menos
	# poligonos, preguntar por donde se camina cuesta mucho menos.
	malla.detail_sample_max_error = ERROR_DE_ALTURA / malla.cell_height
	# Debajo del agua no se camina.
	var esquina := Vector3(-LADO * 0.5, zona.altura_agua, -LADO * 0.5)
	malla.filter_baking_aabb = AABB(esquina, Vector3(LADO, ALTO, LADO))
	var fuente := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(malla, fuente, region)
	NavigationServer3D.bake_from_source_geometry_data(malla, fuente)
	_dejar_lo_alcanzable(malla, region.to_local(zona.punto_inicial().origin))
	print("poligonos: ", malla.get_polygon_count())
	print(error_string(ResourceSaver.save(malla, "res://mundo/zonas/%s_navegacion.res" % nombre)))
	get_tree().quit()


## Saca los techos, las mesas y todo lo que no se une caminando con el lugar de inicio: un
## vecino no tiene que creer que puede llegar ahi.
func _dejar_lo_alcanzable(malla: NavigationMesh, inicio: Vector3) -> void:
	var puntos := malla.get_vertices()
	var de_punto: Dictionary[int, PackedInt32Array] = {}
	var primero := 0
	var cerca := INF
	for i in malla.get_polygon_count():
		for punto in malla.get_polygon(i):
			de_punto.get_or_add(punto, PackedInt32Array())
			de_punto[punto].append(i)
			if puntos[punto].distance_to(inicio) < cerca:
				cerca = puntos[punto].distance_to(inicio)
				primero = i
	var unidos: Dictionary[int, bool] = {primero: true}
	var pendientes: Array[int] = [primero]
	while not pendientes.is_empty():
		for punto in malla.get_polygon(pendientes.pop_back()):
			for vecino in de_punto[punto]:
				if not unidos.has(vecino):
					unidos[vecino] = true
					pendientes.append(vecino)
	var quedan: Array[PackedInt32Array] = []
	for i: int in unidos:
		quedan.append(malla.get_polygon(i))
	malla.clear_polygons()
	for poligono in quedan:
		malla.add_polygon(poligono)
