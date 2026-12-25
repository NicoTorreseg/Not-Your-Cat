extends Prueba
## La vista funciona con fotos sueltas, sin ningun Gato en la escena. Es la base del online.

const DELTA := 1.0 / 60.0

var _vista := VistaGato.new(Catalogo.acciones)
var _animador: AnimadorGato


func _ready() -> void:
	add_child(_vista)
	_vista.vestir(Catalogo.pelajes["luna"])
	_animador = _vista.find_children("*", "AnimationTree", true, false)[0]


func prueba_postura_segun_la_foto() -> void:
	var foto := FotoActor.new()
	iguales(await _postura(foto), "quieto", "sin moverse")
	foto.velocidad.z = 0.6
	iguales(await _postura(foto), "caminar", "despacio")
	foto.velocidad.z = 2.9
	iguales(await _postura(foto), "correr", "rapido")
	foto.movimiento = Tipos.Movimiento.AIRE
	foto.velocidad.y = 3.0
	iguales(await _postura(foto), "saltar", "subiendo")
	foto.velocidad = Vector3(0, -4, 0)
	iguales(await _postura(foto), "saltar", "bajando del mismo salto")
	foto.velocidad = Vector3(0, -7, 0)
	iguales(await _postura(foto), "caer", "de muy alto")
	foto.movimiento = Tipos.Movimiento.SUELO
	foto.velocidad = Vector3.ZERO
	iguales(await _postura(foto), "aterrizar", "al tocar el piso")
	foto.movimiento = Tipos.Movimiento.TREPAR
	iguales(await _postura(foto), "trepar", "trepando")


func prueba_un_escalon_no_es_un_salto() -> void:
	var foto := FotoActor.new()
	foto.velocidad = Vector3(0, -0.3, 2.9)
	foto.movimiento = Tipos.Movimiento.AIRE
	iguales(await _postura(foto), "correr", "recien deja el borde")
	await _mostrar(foto, 5)
	iguales(await _postura(foto), "saltar", "ya esta cayendo")


func prueba_se_sienta_solo_y_no_se_para_para_un_gesto() -> void:
	var foto := FotoActor.new()
	await _mostrar(foto, 2)
	_saltear(foto, PosturaGato.SEGUNDOS_PARA_SENTARSE)
	iguales(await _postura(foto), "sentarse", "primero baja")
	_saltear(foto, 1.0)
	iguales(await _postura(foto), "sentado", "y se queda")
	foto.accion = Tipos.Accion.MAULLIDO
	await _mostrar(foto, 30)
	iguales(_animador.postura(), "sentado", "maulla sentado")
	foto.accion = Tipos.Accion.NINGUNA
	foto.velocidad.z = 2.9
	iguales(await _postura(foto), "correr", "se va enseguida")


func prueba_sentado_apoya_los_talones() -> void:
	var foto := FotoActor.new()
	_saltear(foto, PosturaGato.SEGUNDOS_PARA_SENTARSE + 2.0)
	await _mostrar(foto, 20)
	for hueso: String in ["pie_D", "pie_I"]:
		var talon := _altura(hueso)
		verificar(talon < 0.025, "%s a %.3f del piso" % [hueso, talon])
	verificar(_altura("cola3") > 0.0, "la cola no atraviesa el piso")


func prueba_pedir_junta_las_manos_y_agranda_las_pupilas() -> void:
	var foto := FotoActor.new()
	foto.accion = Tipos.Accion.PEDIR
	await _mostrar(foto, 110)
	verificar(_altura("mano_D") > 0.18, "mano en alto: %.2f" % _altura("mano_D"))
	var juntas := _lugar("mano_D").distance_to(_lugar("mano_I"))
	verificar(juntas < 0.045, "manos juntas: %.3f" % juntas)
	cerca(_pupilas(), 1.0, 0.01, "pupilas grandes")
	foto.accion = Tipos.Accion.NINGUNA
	iguales(await _postura(foto), "sentado", "despues se queda sentado")
	await _mostrar(foto, 40)
	cerca(_pupilas(), 0.0, 0.01, "pupilas normales")


func prueba_el_salto_cae_con_las_manos_primero() -> void:
	var foto := FotoActor.new()
	foto.movimiento = Tipos.Movimiento.AIRE
	foto.velocidad = Vector3(0, 5, 2.9)
	await _mostrar(foto, 20)
	verificar(_altura("pie_D") < _altura("mano_D"), "sale empujando con las de atras")
	foto.velocidad.y = -5.0
	await _mostrar(foto, 20)
	verificar(_altura("mano_D") < _altura("pie_D") - 0.05, "llega con las manos")
	foto.movimiento = Tipos.Movimiento.SUELO
	foto.velocidad.y = 0.0
	await _mostrar(foto, 1)
	var galope: float = _animador.get("parameters/correr/current_position")
	var largo: float = _animador.get("parameters/correr/current_length")
	cerca(galope / largo, AnimadorGato.GALOPE_AL_CAER, 0.08, "sigue el galope desde las manos")


func prueba_la_lengua_se_guarda_si_se_corta() -> void:
	var esqueleto: Skeleton3D = _vista.find_children("*", "Skeleton3D", true, false)[0]
	var hueso := esqueleto.find_bone("lengua")
	var reposo := esqueleto.get_bone_rest(hueso).origin
	var foto := FotoActor.new()
	foto.accion = Tipos.Accion.LENGUA
	await _mostrar(foto, 80)
	var afuera := esqueleto.get_bone_pose_position(hueso).distance_to(reposo)
	verificar(afuera > 0.01, "sale: %.4f" % afuera)
	foto.accion = Tipos.Accion.NINGUNA
	foto.velocidad.z = 2.9
	await _mostrar(foto, 20)
	var guardada := esqueleto.get_bone_pose_position(hueso).distance_to(reposo)
	verificar(guardada < 0.001, "vuelve: %.4f" % guardada)


func prueba_zarpazo_corriendo_mueve_la_mano_y_no_las_patas() -> void:
	var esqueleto: Skeleton3D = _vista.find_children("*", "Skeleton3D", true, false)[0]
	var foto := FotoActor.new()
	foto.velocidad.z = 2.9
	await _mostrar(foto, 20)
	foto.accion = Tipos.Accion.ZARPAZO
	var mano := esqueleto.find_bone("brazo_D")
	var pata := esqueleto.find_bone("muslo_I")
	var mano_antes := esqueleto.get_bone_pose_rotation(mano)
	# Recien con el gesto a pleno se nota si las patas quedaron clavadas.
	await _mostrar(foto, 6)
	var giro_mano := 0.0
	var giro_pata := 0.0
	var pata_antes := esqueleto.get_bone_pose_rotation(pata)
	for i in 14:
		await _mostrar(foto, 1)
		giro_mano = maxf(giro_mano, mano_antes.angle_to(esqueleto.get_bone_pose_rotation(mano)))
		giro_pata = maxf(giro_pata, pata_antes.angle_to(esqueleto.get_bone_pose_rotation(pata)))
	verificar(giro_mano > 0.4, "la mano pega: %.2f" % giro_mano)
	verificar(giro_pata > 0.4, "las patas siguen corriendo: %.2f" % giro_pata)


func prueba_si_suelta_el_joystick_al_caer_aterriza_una_sola_vez() -> void:
	var foto := FotoActor.new()
	foto.movimiento = Tipos.Movimiento.AIRE
	foto.velocidad = Vector3(0, -4.8, 2.5)
	await _mostrar(foto, 10)
	var posturas: Array[String] = []
	for i in 40:
		foto.velocidad.z = maxf(foto.velocidad.z - (0.12 if i < 3 else 0.3), 0.0)
		if i == 3:
			foto.movimiento = Tipos.Movimiento.SUELO
			foto.velocidad.y = 0.0
		var postura := await _postura(foto)
		if posturas.is_empty() or posturas[-1] != postura:
			posturas.append(postura)
	iguales(posturas, ["saltar", "aterrizar", "quieto"] as Array[String], "secuencia")


## Antes flotaba delante de la cara: ahora va mordido y se mueve con la cabeza.
func prueba_lo_que_lleva_va_en_la_boca() -> void:
	var cosa := Node3D.new()
	var foto := FotoActor.new()
	await _mostrar(foto, 5)
	var cerrada := _abertura()
	_vista.llevar(1, func(_cual: int) -> Array: return [cosa, Transform3D.IDENTITY])
	foto.carga = 1
	foto.velocidad = Vector3(0, 0, 2.9)
	await _mostrar(foto, 40)
	verificar(_abertura() - cerrada > deg_to_rad(10.0), "abre la boca")
	var distancia := _lugar("cabeza").distance_to(cosa.global_position)
	verificar(distancia < 0.09, "lejos de los dientes: %.3f" % distancia)
	for i in 6:
		await _mostrar(foto, 3)
		var ahora := _lugar("cabeza").distance_to(cosa.global_position)
		cerca(ahora, distancia, 0.004, "se mueve con la cabeza")
	_vista.llevar(0, Callable())
	verificar(cosa.is_queued_for_deletion(), "al soltar ya no esta en la boca")


func _abertura() -> float:
	var esqueleto: Skeleton3D = _vista.find_children("*", "Skeleton3D", true, false)[0]
	var hueso := esqueleto.find_bone("mandibula")
	var reposo := esqueleto.get_bone_rest(hueso).basis.get_rotation_quaternion()
	return reposo.angle_to(esqueleto.get_bone_pose_rotation(hueso))


## Parecia que caminaban para atras: el pie apoyado iba para adelante junto con el cuerpo.
func prueba_el_pie_apoyado_de_los_vecinos_no_patina() -> void:
	for datos: DatosVecino in Catalogo.vecinos.values():
		var vecino := VistaVecino.new(datos.modelo)
		add_child(vecino)
		_medir_pisada(vecino, "caminar", Vector2(0.15, 0.31), VistaVecino.PASO_CAMINAR)
		_medir_pisada(vecino, "correr", Vector2(0.09, 0.18), VistaVecino.PASO_CORRER)
		vecino.free()


## `apoyado`: entre que partes del ciclo el pie derecho esta entero en el piso.
func _medir_pisada(quien: VistaVecino, como: String, apoyado: Vector2, paso: float) -> void:
	var cuerpo: AnimationPlayer = quien.find_child("AnimationPlayer", true, false)
	var esqueleto: Skeleton3D = quien.find_children("*", "Skeleton3D", true, false)[0]
	var largo := cuerpo.get_animation(como).length
	var lugares := []
	for parte: float in [apoyado.x, apoyado.y]:
		cuerpo.play(como)
		cuerpo.seek(largo * parte, true)
		lugares.append(esqueleto.get_bone_global_pose(esqueleto.find_bone("pie_D")).origin)
	var rapidez: float = (lugares[1].z - lugares[0].z) / (largo * (apoyado.y - apoyado.x))
	cerca(rapidez, -paso, paso * 0.12, como)


func _pupilas() -> float:
	for malla: MeshInstance3D in _vista.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			var material := malla.get_surface_override_material(i) as ShaderMaterial
			if material != null and material.shader == VistaGato.SOMBREADOR_OJO:
				return material.get_shader_parameter("pupilas")
	return -1.0


func _altura(hueso: String) -> float:
	return _lugar(hueso).y


func _lugar(hueso: String) -> Vector3:
	var esqueleto: Skeleton3D = _vista.find_children("*", "Skeleton3D", true, false)[0]
	var donde := esqueleto.get_bone_global_pose(esqueleto.find_bone(hueso)).origin
	return esqueleto.global_transform * donde


## Deja pasar tiempo sin esperar cuadro por cuadro.
func _saltear(foto: FotoActor, segundos: float) -> void:
	_vista.mostrar(foto, segundos)


func _postura(foto: FotoActor) -> String:
	await _mostrar(foto, 1)
	return _animador.postura()


func _mostrar(foto: FotoActor, cuadros: int) -> void:
	for i in cuadros:
		_vista.mostrar(foto, DELTA)
		await get_tree().process_frame
