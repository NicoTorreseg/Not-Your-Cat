class_name VistaGato
extends Node3D
## Lo que se ve de un gato. Solo recibe fotos y colores: no sabe si el gato es propio, de
## otro celular o de una grabacion, y no decide nada del juego.

const MODELO := preload("res://personajes/gato/gato.glb")
const SOMBREADOR_PELAJE := preload("res://vista/gato/gato_pelaje.gdshader")
const SOMBREADOR_OJO := preload("res://vista/gato/gato_ojo.gdshader")
const DETALLE := preload("res://personajes/gato/gato_detalle.png")
const OJO := preload("res://personajes/gato/gato_ojo.png")
const CARPETA := "res://personajes/gato/"
const ACCESORIOS := "res://personajes/accesorios/%s.glb"
const INCLINARSE := 10.0
## Hasta donde acompana una pendiente, de frente y de costado. Un gato cruza una cuesta
## parado, no acostado contra ella.
const CABECEO_MAXIMO := deg_to_rad(32.0)
const ROLIDO_MAXIMO := deg_to_rad(9.0)
## Un salto de posicion mayor que esto es un traslado, no un movimiento.
const TRASLADO := 1.0
## Cuanto cambian las pupilas por segundo.
const PUPILAS := 2.5

var _pelaje := ShaderMaterial.new()
var _ojos := ShaderMaterial.new()
var _modelo: Node3D
var _animador: AnimadorGato
var _sombra := SombraGato.new()
var _arriba := Vector3.UP
var _puesto: Node3D
var _boca: BocaGato
var _carga := 0
var _pupilas := 0.0


func _init(acciones: Array[DatosAccion]) -> void:
	_modelo = MODELO.instantiate()
	add_child(_modelo)
	add_child(_sombra)
	var animaciones: AnimationPlayer = _modelo.find_child("AnimationPlayer", true, false)
	_animador = AnimadorGato.new(animaciones, acciones)
	_modelo.add_child(_animador)
	_boca = BocaGato.new(_esqueleto())
	_preparar_materiales()


func vestir(pelaje: Pelaje) -> void:
	for clave in pelaje.parametros:
		_pelaje.set_shader_parameter(clave, pelaje.parametros[clave])
	_pelaje.set_shader_parameter("mascaras", load(CARPETA + pelaje.mascaras))
	_ojos.set_shader_parameter("iris", pelaje.ojos)


## Le pone un accesorio de datos/accesorios.json; vacio se lo saca.
func poner(accesorio: DatosAccesorio) -> void:
	if _puesto != null:
		_puesto.queue_free()
		_puesto = null
	if accesorio == null:
		return
	var esqueleto := _esqueleto()
	var enganche := BoneAttachment3D.new()
	enganche.bone_name = accesorio.hueso
	esqueleto.add_child(enganche)
	var pieza: Node3D = load(ACCESORIOS % accesorio.modelo).instantiate()
	enganche.add_child(pieza)
	# El lugar se da con el gato parado; se pasa al hueso, que esta girado.
	var reposo := esqueleto.get_bone_global_rest(esqueleto.find_bone(accesorio.hueso))
	pieza.transform = reposo.affine_inverse() * accesorio.lugar()
	_puesto = enganche


## `buscar` recibe el numero de una cosa y devuelve [como se ve, como se muerde].
func llevar(carga: int, buscar: Callable) -> void:
	if carga == _carga:
		return
	_carga = carga
	var cosa: Array = buscar.call(carga) if carga != 0 and buscar.is_valid() else []
	if cosa.is_empty():
		_boca.soltar()
	else:
		_boca.morder(cosa[0], cosa[1])


func mostrar(foto: FotoActor, delta: float) -> void:
	var se_traslado := position.distance_to(foto.posicion) > TRASLADO
	position = foto.posicion
	_sombra.apoyar()
	_inclinar(foto, delta)
	_animador.mostrar(foto, delta)
	_mirar(delta)
	if se_traslado:
		reset_physics_interpolation()


## Acompana la pendiente del piso, para que las patas no queden en el aire en los techos.
func _inclinar(foto: FotoActor, delta: float) -> void:
	var en_suelo := foto.movimiento == Tipos.Movimiento.SUELO
	var frente := Vector3(sin(foto.rumbo), 0.0, cos(foto.rumbo))
	var arriba := _acompanar(_sombra.normal, frente) if en_suelo else Vector3.UP
	# El rumbo ya viene suavizado por el gato; aca solo se suaviza la inclinacion.
	# Nada de slerp: cuando ya casi llego se queja en cada cuadro, y escribir eso traba el celular.
	_arriba = _arriba.lerp(arriba, 1.0 - exp(-INCLINARSE * delta)).normalized()
	var costado := _arriba.cross(frente).normalized()
	_modelo.basis = Basis(costado, _arriba, costado.cross(_arriba))


func _acompanar(normal: Vector3, frente: Vector3) -> Vector3:
	var costado := Vector3.UP.cross(frente)
	var cabeceo := clampf(atan2(normal.dot(frente), normal.y), -CABECEO_MAXIMO, CABECEO_MAXIMO)
	var rolido := clampf(atan2(normal.dot(costado), normal.y), -ROLIDO_MAXIMO, ROLIDO_MAXIMO)
	return (Vector3.UP + frente * tan(cabeceo) + costado * tan(rolido)).normalized()


func _mirar(delta: float) -> void:
	if _pupilas != _animador.pupilas():
		_pupilas = move_toward(_pupilas, _animador.pupilas(), PUPILAS * delta)
		_ojos.set_shader_parameter("pupilas", _pupilas)


func _esqueleto() -> Skeleton3D:
	return _modelo.find_children("*", "Skeleton3D", true, false)[0]


func _preparar_materiales() -> void:
	_pelaje.shader = SOMBREADOR_PELAJE
	_pelaje.set_shader_parameter("detalle", DETALLE)
	_ojos.shader = SOMBREADOR_OJO
	_ojos.set_shader_parameter("mapa", OJO)
	for malla: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		for i in malla.mesh.get_surface_count():
			match malla.mesh.surface_get_material(i).resource_name:
				"pelaje":
					malla.set_surface_override_material(i, _pelaje)
				"ojos":
					malla.set_surface_override_material(i, _ojos)
