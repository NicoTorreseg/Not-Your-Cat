class_name PapelHana
extends RefCounted
## Lo que hace Hana en la historia: aparecer, guiar por los techos, arrimarse. No entra en
## Presentes: los perros no la persiguen.

## Separacion para que se toquen las narices.
const NARIZ_CON_NARIZ := 0.50
const AL_COSTADO := Vector3(1.1, 0.9, 0.0)

var gata: Gato
var _guia: GuiaAmiga
var _gato: Gato
var _lugar: Callable


## `gata` ya viene con una GuiaAmiga; `gato` es el que sigue la historia.
func _init(nueva: Gato, gato: Gato, lugar: Callable) -> void:
	gata = nueva
	_guia = nueva.fuente as GuiaAmiga
	_gato = gato
	_lugar = lugar
	guiar(gato)
	mostrar(false)


func paso(delta: float) -> void:
	if not _guia.saltar_largo(delta):
		gata.paso(delta)


## A quien espera cuando va adelante; null para que no espere.
func guiar(a_quien: Gato) -> void:
	_guia.guiar_a(a_quien)


## Cuando no esta, tampoco se la choca.
func mostrar(si: bool) -> void:
	gata.visible = si
	gata.collision_layer = Tipos.Capa.ACTORES | Tipos.Capa.VECINOS if si else 0


func quedarse() -> void:
	_guia.conducir(gata, [])


func ordenar(orden: PackedStringArray) -> void:
	mostrar(orden[1] != "se_va")
	match orden[1]:
		"en":
			var destino: Transform3D = _lugar.call(orden[2])
			Acomodador.poner(gata, destino.origin, destino.origin + destino.basis.z)
			quedarse()
		"al_lado":
			var aca := _gato.global_position
			var adelante := aca + _gato.global_basis.z
			var libre := Acomodador.lugar_de_charla(_gato, adelante, Acomodador.CHARLA)
			Acomodador.poner(gata, libre, aca)
			quedarse()
		"va":
			var camino: Array[Vector3] = []
			for nombre in orden.slice(2):
				camino.append((_lugar.call(nombre) as Transform3D).origin)
			_guia.conducir(gata, camino)
		"deja":
			gata.manos.soltar(gata.global_basis * AL_COSTADO)
		"acerca":
			_arrimar()


## El gato se arrima a Hana hasta casi tocarla.
func _arrimar() -> void:
	var hacia := (_gato.global_position - gata.global_position) * Vector3(1, 0, 1)
	var lugar := gata.global_position + hacia.normalized() * NARIZ_CON_NARIZ
	lugar.y = _gato.global_position.y
	Acomodador.poner(_gato, lugar, gata.global_position)
