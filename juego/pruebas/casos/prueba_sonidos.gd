extends Prueba
## Cada cosa que puede sonar tiene su archivo, y las pisadas suenan segun el piso.


func prueba_estan_todos_los_sonidos() -> void:
	var parlantes := Parlantes.new()
	for voz: String in SonidosPueblo.DE_ANIMO.values() + ["maullido"]:
		verificar(parlantes.versiones(voz) >= 3, "faltan versiones de " + voz)
	for suelo: StringName in PasosGato.SUELOS + [PasosGato.COMUN]:
		verificar(parlantes.versiones("paso_%s" % suelo) >= 4, "faltan pisadas de " + suelo)
	for sonido: String in SonidosPueblo.DE_HECHO.values() + SonidosPueblo.DE_COSA.values():
		verificar(ResourceLoader.exists(Parlantes.CARPETA % sonido), "falta " + sonido)
	parlantes.free()


func prueba_las_pisadas_saben_que_pisan() -> void:
	await _pisa("plaza", Vector3(0, 0, -15), &"madera", "el muelle")
	await _pisa("plaza", Vector3(0, 0.1, 0), &"piedra", "el camino")
	await _pisa("plaza", Vector3(-10, 0.1, 8), &"blando", "el pasto")
	await _pisa("campina", Vector3(16, 1.3, 4), &"madera", "el puente")
	await _pisa("campina", Vector3(-3, 0.3, 14), &"blando", "la tierra")


func prueba_al_galope_no_suena_como_ametralladora() -> void:
	var foto := FotoActor.new()
	verificar(_pisadas(foto, 0.7) in range(3, 6), "caminando %d" % _pisadas(foto, 0.7))
	verificar(_pisadas(foto, 2.9) in range(5, 9), "al galope %d" % _pisadas(foto, 2.9))


## Cuantas pisadas suenan en un segundo a esa rapidez.
func _pisadas(foto: FotoActor, rapidez: float) -> int:
	var parlantes := Parlantes.new()
	add_child(parlantes)
	var pasos := PasosGato.new(parlantes)
	var sonaron := 0
	for i in 60:
		var antes := foto
		foto = FotoActor.new()
		foto.velocidad = Vector3(0, 0, rapidez)
		foto.posicion = antes.posicion + foto.velocidad / 60.0
		sonaron += int(pasos.seguir(foto, antes))
	parlantes.free()
	return sonaron


func _pisa(zona: String, lugar: Vector3, esperado: StringName, donde: String) -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_zona(zona)
	var parlantes := Parlantes.new()
	add_child(parlantes)
	for i in 3:
		await get_tree().physics_frame
	var desde := lugar + Vector3.UP * 2.0
	var rayo := PhysicsRayQueryParameters3D.create(
		desde, lugar - Vector3.UP * 3.0, Tipos.Capa.MUNDO
	)
	var toque := simulacion.get_world_3d().direct_space_state.intersect_ray(rayo)
	verificar(not toque.is_empty(), "no hay piso en " + donde)
	if not toque.is_empty():
		iguales(PasosGato.new(parlantes).suelo(toque["position"]), esperado, donde)
	simulacion.free()
	parlantes.free()
