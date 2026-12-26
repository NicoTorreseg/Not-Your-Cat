class_name Banda
extends RefCounted
## Lo que los perros hacen juntos: avisarse, seguir los rastros y repartirse el trabajo. El
## que esta mas cerca corre al gato y los otros le cortan el paso por donde va a salir.

## Hasta donde se oye un ladrido de aviso entre ellos.
const LLAMADO := 14.0
## Despues de rendirse o de atraparlo, este rato no lo buscan.
const DESINTERES := 5.0
## Si lo atrapan varias veces seguidas, cada vez lo dejan tranquilo un poco mas.
const PIEDAD := 4.0
const PIEDAD_MAXIMA := 16.0
const SEGUIDAS := 75.0
const CADA_REPARTO := 0.25
## Cuanto se abren los que cortan el paso y desde que distancia van directo.
const ABRIRSE := 1.7
const DIRECTO := 1.8
const ANTICIPO := Vector2(0.3, 1.7)

## Con cuantas ganas corren: 1 es lo normal. La historia lo baja en la primera persecucion.
var brio := 1.0
var presentes: Presentes
var _perros: Array[Perro] = []
var _rastros: Dictionary[Gato, Rastro] = {}
## Ultimo lugar donde alguno de la banda vio a cada gato, y hace cuanto.
var _visto: Dictionary[Gato, Vector3] = {}
var _sin_ver: Dictionary[Gato, float] = {}
var _desinteres: Dictionary[Gato, float] = {}
var _piedad: Dictionary[Gato, float] = {}
## 0 corre derecho; 1 y -1 se abren a cada lado; 2 se adelanta.
var _papeles: Dictionary[Perro, int] = {}
var _para_repartir := 0.0


func _init(nuevos_presentes: Presentes) -> void:
	presentes = nuevos_presentes


func suma(perro: Perro) -> void:
	_perros.append(perro)
	_papeles[perro] = 0


func todos() -> Array[Perro]:
	return _perros


func paso(delta: float) -> void:
	for gato in presentes.gatos:
		_seguir_rastro(gato, delta)
		_desinteres[gato] = maxf(_desinteres.get(gato, 0.0) - delta, 0.0)
		_sin_ver[gato] = _sin_ver.get(gato, 0.0) + delta
		_piedad[gato] = maxf(_piedad.get(gato, 0.0) - delta * PIEDAD / SEGUIDAS, 0.0)
	_para_repartir -= delta
	if _para_repartir <= 0.0:
		_para_repartir = CADA_REPARTO
		for gato in presentes.gatos:
			_repartir(gato)


func rastro(gato: Gato) -> Rastro:
	return _rastros.get_or_add(gato, Rastro.new())


func le_interesa(gato: Gato) -> bool:
	return _desinteres.get(gato, 0.0) <= 0.0


## Uno lo vio: se enteran todos los que estan cerca.
func avisar(quien: Perro, gato: Gato) -> void:
	lo_veo(gato)
	for perro in _perros:
		var oye := perro.distancia(quien.global_position) < LLAMADO
		var libre := perro.conducta() in [Tipos.Conducta.PATRULLA, Tipos.Conducta.RASTREA]
		if perro != quien and oye and libre and not perro.tregua and perro.visible:
			perro.perseguir(gato)


func lo_veo(gato: Gato) -> void:
	_visto[gato] = gato.global_position
	_sin_ver[gato] = 0.0


func segundos_sin_ver(gato: Gato) -> float:
	return _sin_ver.get(gato, INF)


func visto(gato: Gato) -> Vector3:
	return _visto.get(gato, gato.global_position)


func dejar(gato: Gato) -> void:
	_desinteres[gato] = DESINTERES


func interesarse(gato: Gato) -> void:
	_desinteres[gato] = 0.0
	lo_veo(gato)


func festejar(gato: Gato) -> void:
	dejar(gato)
	_desinteres[gato] += _piedad.get(gato, 0.0)
	_piedad[gato] = minf(_piedad.get(gato, 0.0) + PIEDAD, PIEDAD_MAXIMA)
	rastro(gato).cortar()
	for perro in _perros:
		if perro.presa == gato:
			perro.hacer(Tipos.Conducta.CANSADO)


func olvidar(gato: Gato) -> void:
	for cada: Dictionary in [_rastros, _visto, _sin_ver, _desinteres, _piedad]:
		cada.erase(gato)
	for perro in _perros:
		perro.olvidar(gato)


## Adonde tiene que correr ese perro ahora.
func meta(perro: Perro, gato: Gato) -> Vector3:
	var lugar := visto(gato)
	var papel := _papeles[perro]
	var falta := perro.distancia(lugar)
	if papel == 0 or falta < DIRECTO or gato.rapidez() < ReglasAccion.RAPIDEZ_QUIETO:
		return lugar
	var hacia := Vector3(gato.velocity.x, 0.0, gato.velocity.z)
	var segundos := clampf(falta / perro.datos.velocidad_correr, ANTICIPO.x, ANTICIPO.y)
	var adelante := lugar + hacia * segundos
	if absi(papel) == 1:
		adelante += hacia.normalized().cross(Vector3.UP) * papel * ABRIRSE
	return adelante


func papel(perro: Perro) -> int:
	return _papeles[perro]


func _seguir_rastro(gato: Gato, delta: float) -> void:
	var suyo := rastro(gato)
	suyo.pasar_tiempo(delta)
	if gato.entorno.mojado:
		suyo.cortar()
	elif gato.is_on_floor() and gato.movimiento_actual() != Tipos.Movimiento.ATRAPADO:
		suyo.pisar(gato.global_position)


## El mas cercano va derecho; al segundo y al tercero les toca un costado y al cuarto, adelante.
func _repartir(gato: Gato) -> void:
	var corren := _perros.filter(
		func(perro: Perro) -> bool:
			return perro.presa == gato and perro.conducta() == Tipos.Conducta.PERSIGUE
	)
	var lugar := visto(gato)
	corren.sort_custom(
		func(a: Perro, b: Perro) -> bool: return a.distancia(lugar) < b.distancia(lugar)
	)
	var lados: Array[int] = [0, 1, -1, 2]
	if corren.size() > 1:
		var derecha := gato.velocity.cross(Vector3.UP)
		if derecha.dot(corren[1].global_position - gato.global_position) < 0.0:
			lados = [0, -1, 1, 2]
	for i in corren.size():
		_papeles[corren[i]] = lados[mini(i, 3)]
