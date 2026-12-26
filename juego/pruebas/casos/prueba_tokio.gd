extends Prueba
## El barrio de Tokio: que se pueda subir por todos lados, que lo que se ve sea lo que se choca y
## que nadie quede encerrado. El peso en pantalla lo mide herramientas/pesar_zona.sh.

const PASO := 1.0 / 60.0
## Los nueve edificios, vistos desde arriba: x, z, ancho y fondo. Salen de arte/tokio/plano.py.
const EDIFICIOS: Dictionary[String, Rect2] = {
	"casa": Rect2(-35, -16.5, 12, 12),
	"aiko": Rect2(-23, -16.5, 12, 12),
	"kenji": Rect2(-11, -16.5, 11, 12),
	"escalera": Rect2(0, -16.5, 10, 12),
	"tienda": Rect2(14, -16.5, 10, 12),
	"tanque": Rect2(24, -16.5, 11, 12),
	"mercado": Rect2(-24, 4.5, 20, 15),
	"pescaderia": Rect2(10, 4.5, 14, 15),
	"departamentos": Rect2(24, 4.5, 16, 15),
}
## Se sube sin trepar: por la maquina de bebidas de Kenji y por la escalera de hierro.
const A_LOS_SALTOS: Array[Vector3] = [Vector3(-9.25, 0, -3.8), Vector3(11, 0, -6)]
const CERCA_DE_LA_PARED := 1.3
const ALCANZA_DE_UN_SALTO := 1.2
const SUBIDA_CERCA := 10.0
const MARGEN_DE_CHOQUE := 0.05
## Se ve a traves: un vidrio, los huecos de una escalera y los rayos de una bicicleta.
const CALADOS: Array[String] = ["Vidrios", "Rampas", "Calados"]
const LARGO := 9.0
## Los ultimos centimetros los tapa la caja donde se enrolla.
const CAJA_DE_PERSIANA := 0.2

var _simulacion: Simulacion
var _gato: Gato


func prueba_siempre_hay_por_donde_subir() -> void:
	_empezar()
	var bases: Array[Vector3] = A_LOS_SALTOS.duplicate()
	for subida in _subidas():
		# Una persiana termina debajo de su toldo: sirve para afilarse las unas, no para subir.
		var lleva := subida.tipo != Superficie.Tipo.PERSIANA
		if lleva and subida.global_position.y < ALCANZA_DE_UN_SALTO:
			bases.append(subida.global_position)
	for x in range(-39, 40, 2):
		for z: float in [-3.5, 0.0, 3.5]:
			var lejos := INF
			for base in bases:
				lejos = minf(lejos, base.distance_to(Vector3(x, 0, z)))
			verificar(lejos < SUBIDA_CERCA, "en (%d, %d) la mas cercana a %.1f" % [x, z, lejos])
	for nombre in EDIFICIOS:
		var pared := EDIFICIOS[nombre].grow(CERCA_DE_LA_PARED)
		var cuantas := 0
		for base in bases:
			cuantas += int(pared.has_point(Vector2(base.x, base.z)))
		verificar(cuantas >= 2, "%s: %d subidas" % [nombre, cuantas])


func prueba_cada_pared_que_se_trepa_se_sube_entera() -> void:
	_empezar()
	for subida in _subidas():
		var afuera := subida.global_basis.z
		var arriba := subida.global_position.y + subida.alto
		if subida.tipo == Superficie.Tipo.PERSIANA:
			arriba -= CAJA_DE_PERSIANA
		await _descansar()
		_gato.global_position = subida.global_position + afuera * 0.32 + Vector3.UP * 0.1
		_gato.velocity = Vector3.ZERO
		var maximo := 0.0
		for i in 60 * 8:
			await _un_paso(-afuera, Tipos.Boton.SALTAR if i % 45 == 40 else 0)
			maximo = maxf(maximo, _gato.global_position.y)
			if maximo > arriba - 0.1:
				break
		verificar(
			maximo > arriba - 0.1,
			"%s en %s: %.1f de %.1f" % [subida.name, subida.global_position, maximo, arriba]
		)


## Rayos desde el medio de cada calle hacia las paredes, a la altura del gato y mas arriba.
func prueba_lo_que_se_ve_es_lo_que_se_choca() -> void:
	_empezar()
	await get_tree().physics_frame
	var mallas := _mallas()
	var mal := PackedStringArray()
	var rayos := 0
	for alto: float in [0.25, 1.0, 3.2, 5.0]:
		for i in 156:
			for lado: float in [-1.0, 1.0]:
				# Corrido un poco, para no apuntar justo a la union de dos edificios.
				var desde := Vector3(-38.883 + i * 0.5, alto, 0.0)
				var hasta := desde + Vector3(0, 0, lado * LARGO)
				rayos += 1
				var diferencia := _comparar(mallas, desde, hasta)
				if diferencia != "":
					mal.append(diferencia)
	verificar(mal.is_empty(), "%d de %d: %s" % [mal.size(), rayos, mal])


func prueba_el_curioso_nunca_queda_encerrado() -> void:
	for semilla in 6:
		_empezar()
		var lugares := _simulacion.zona.find_children("*", "Marker3D", true, false)
		_gato.global_position = (lugares[semilla * 3] as Marker3D).global_position
		_gato.fuente = Bot.curioso(_gato, semilla)
		var antes := _gato.global_position
		var quieto := 0.0
		for i in 60 * 40:
			await get_tree().physics_frame
			_simulacion.paso(PASO)
			if i % 360 == 359:
				quieto = quieto + 6.0 if _gato.global_position.distance_to(antes) < 0.05 else 0.0
				antes = _gato.global_position
				verificar(quieto < 18.0, "semilla %d: quieto en %s" % [semilla, antes])
		verificar(_gato.global_position.y > -1.0, "semilla %d: sigue en el mundo" % semilla)


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()


func _empezar() -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_zona("tokio")
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())


func _subidas() -> Array[Superficie]:
	var todas: Array[Superficie] = []
	todas.assign(_simulacion.zona.find_children("*", "Superficie", true, false))
	return todas


func _mallas() -> Array[MeshInstance3D]:
	var todas: Array[MeshInstance3D] = []
	for malla: MeshInstance3D in _simulacion.zona.find_children("*", "MeshInstance3D", true, false):
		var suelta := _simulacion.zona.get_node("Objetos").is_ancestor_of(malla)
		if not suelta and not String(malla.name) in ["suelo", "blando", "toldo", "red"]:
			todas.append(malla)
	for subida in _subidas():
		todas.append(subida.get_child(0, true))
	return todas


## Vacio si lo que se ve y lo que se choca estan en el mismo lugar.
func _comparar(mallas: Array[MeshInstance3D], desde: Vector3, hasta: Vector3) -> String:
	var rayo := PhysicsRayQueryParameters3D.create(desde, hasta, Tipos.Capa.MUNDO)
	var golpe := _gato.get_world_3d().direct_space_state.intersect_ray(rayo)
	var choca := LARGO
	var con := "nada"
	if not golpe.is_empty():
		choca = desde.distance_to(golpe.position)
		con = String((golpe.collider as Node).name)
	var ve := _distancia_vista(mallas, desde, hasta)
	# Entre tabla y tabla, o entre hoja y hoja, se ve la pared de atras.
	var calado := (con in CALADOS or con.begins_with("Trepable")) and ve > choca
	if calado or absf(choca - ve) <= MARGEN_DE_CHOQUE:
		return ""
	return "%s->z%.0f ve %.2f choca %.2f %s\n" % [desde, hasta.z, ve, choca, con]


func _distancia_vista(mallas: Array[MeshInstance3D], desde: Vector3, hasta: Vector3) -> float:
	var menor := LARGO
	for malla in mallas:
		var al_reves := malla.global_transform.affine_inverse()
		var a := al_reves * desde
		var b := al_reves * hasta
		if not malla.get_aabb().grow(0.01).intersects_segment(a, b):
			continue
		var golpe := malla.mesh.generate_triangle_mesh().intersect_segment(a, b)
		if not golpe.is_empty():
			menor = minf(menor, desde.distance_to(malla.global_transform * golpe.position))
	return menor


## Las unas se recuperan pisando el suelo.
func _descansar() -> void:
	_gato.global_position = _simulacion.zona.inicio.global_position
	for i in 60 * 3:
		await _un_paso(Vector3.ZERO)


func _un_paso(hacia: Vector3, botones := 0) -> void:
	_gato.fuente = FuenteGuion.new().tramo(2, hacia, botones, 0)
	await get_tree().physics_frame
	_simulacion.paso(PASO)
