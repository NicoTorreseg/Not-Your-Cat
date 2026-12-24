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
	iguales(await _postura(foto), "caer", "bajando")
	foto.movimiento = Tipos.Movimiento.SUELO
	foto.velocidad = Vector3.ZERO
	iguales(await _postura(foto), "aterrizar", "al tocar el piso")
	foto.movimiento = Tipos.Movimiento.TREPAR
	iguales(await _postura(foto), "trepar", "trepando")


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


func _postura(foto: FotoActor) -> String:
	await _mostrar(foto, 1)
	return _animador.postura()


func _mostrar(foto: FotoActor, cuadros: int) -> void:
	for i in cuadros:
		_vista.mostrar(foto, DELTA)
		await get_tree().process_frame
