class_name GuiaActo1
extends RefCounted
## Por donde ir en cada paso del acto 1. Lo usan la prueba y la escena que saca fotos jugando.

const POR_LA_PESCADERIA: Array = [Vector3(23.5, 0.02, 3.5), Vector3(23.5, 6.42, 5.8)]
const AL_MERCADO := Vector3(-2.7, 0.02, 9.5)
const EN_LA_TIENDA := Vector3(16.2, 6.22, -14.2)
## La entrada del callejon, para el que viene de lejos.
const ENTRADA := Vector3(12.4, 0.02, -2.4)
const POR_EL_CALLEJON: Array = [
	Vector3(12.8, 0.02, -13),
	Vector3(12.8, 0.02, -11.5),
	Vector3(13.8, 3.22, -11.5),
	Vector3(15, 6.22, -11.5)
]
const POR_EL_TABLON: Array = [Vector3(15.6, 6.22, -14.3), Vector3(9.4, 9.42, -14.3)]
const POR_LA_PARRA: Array = [Vector3(-32.4, 0.02, -2.6), Vector3(-32.4, 5.62, -3.4)]
## El borde de cada techo desde donde se baja o se sigue.
const DE_TIENDA := Vector3(19, 6.57, -4.58)
## Cruza la calle por el cable: abajo estan los perros.
const AL_CABLE := Vector3(22, 6.57, -4.62)
const DE_PESCADERIA := Vector3(17, 6.42, 9)
const DE_MERCADO := Vector3(-6, 6.02, 12)
const CAMINOS: Dictionary[String, Array] = {
	"mision.corre.despertar": [Vector3(-26, 0.02, 9), Vector3(-26, 0.02, 3.3)],
	"mision.corre.huir":
	[
		Vector3(-22, 0.02, 0.5),
		Vector3(9, 0.02, 0),
		Vector3(12.4, 0.02, -2.5),
		Vector3(12.4, 0.02, -6)
	],
	"mision.corre.trepar":
	[
		Vector3(11.38, 0.02, -5.6),
		Vector3(11.38, 2.8, -10.4),
		Vector3(10.47, 2.8, -10.4),
		Vector3(10.47, 5.6, -5.5),
		Vector3(11.38, 5.6, -5.5),
		Vector3(11.38, 8.4, -10.4),
		Vector3(10.4, 8.76, -10.7),
		Vector3(9.2, 9.42, -10.6),
		Vector3(7, 9.42, -9.5),
	],
	"mision.corre.techos":
	[
		Vector3(0.08, 9.77, -9.5),
		Vector3(-3, 8.42, -9.5),
		Vector3(-11.08, 9.27, -9.5),
		Vector3(-12.5, 8.92, -9.5),
		Vector3(-22.92, 9.27, -6.2),
		Vector3(-24, 8.9, -6.2),
		Vector3(-32.2, 8.48, -3.75),
		Vector3(-29.6, 5.64, -3.75),
	],
	"mision.techos.subir":
	[
		Vector3(-31.4, 5.64, -3.6),
		Vector3(-32.4, 5.64, -3.3),
		Vector3(-32.3, 8.6, -5.0),
		Vector3(-31.5, 9.1, -6.8),
		Vector3(-29.6, 10.1, -9.9),
	],
	"mision.techos.marcar":
	[
		Vector3(-24, 8.9, -6.2),
		Vector3(-21.5, 8.92, -6.2),
		Vector3(-11.08, 9.27, -9.5),
		Vector3(-9.5, 8.42, -9.5),
		Vector3(-8.5, 8.42, -12.7),
		"zarpazo",
		"zarpazo",
		Vector3(-1.5, 8.42, -9.4),
		Vector3(-0.75, 8.9, -9.4),
		Vector3(0.08, 9.77, -9.4),
		Vector3(1.5, 9.42, -9.4),
		Vector3(7.5, 9.42, -14.0),
		"zarpazo",
		"zarpazo",
		Vector3(9.6, 9.42, -14.3),
		Vector3(15.4, 6.22, -14.3),
		Vector3(16.2, 6.22, -14.2),
		"zarpazo",
		"zarpazo",
		Vector3(22, 6.57, -4.62),
		Vector3(22, 6.63, -2.0),
		Vector3(22, 6.63, 2.0),
		Vector3(22, 6.77, 4.62),
		Vector3(17, 6.42, 9),
		Vector3(12.5, 6.42, 15.7),
		"zarpazo",
		"zarpazo",
		Vector3(10.08, 6.77, 9),
		Vector3(8.6, 0.02, 9),
		Vector3(3.5, 0.02, 8.2),
		Vector3(-2.7, 0.02, 9.5),
		Vector3(-2.7, 0.02, 13.5),
		Vector3(-3.75, 3.02, 13.5),
		Vector3(-5.2, 6.02, 13.4),
		Vector3(-6, 6.02, 12),
		Vector3(-22.6, 6.02, 11.4),
		"zarpazo",
		"zarpazo",
	],
	"mision.techos.pescado":
	[
		Vector3(-6, 6.02, 12),
		Vector3(-4.08, 6.37, 12),
		Vector3(-2.6, 0.02, 11),
		Vector3(8.9, 0.02, 12.1),
		Vector3(9.75, 3.42, 12.1),
		Vector3(11.2, 6.42, 12.1),
		Vector3(19.2, 6.42, 7),
		Vector3(19.2, 6.77, 4.6),
		Vector3(19.2, 0.02, 2.4),
		Vector3(19.9, 0.02, 3.4),
		Vector3(19.9, 0.95, 4.4),
		"usar",
		Vector3(18.8, 0.02, 3),
		Vector3(13, 0.02, -2),
		Vector3(12.8, 0.02, -11.5),
		Vector3(13.8, 3.22, -11.5),
		Vector3(15, 6.22, -11.5),
		Vector3(23.3, 6.22, -10.5),
		Vector3(25, 9.62, -10.5),
		Vector3(29.5, 9.62, -9.1),
		Vector3(29.5, 13.02, -11),
	],
	"mision.techos.dar": ["soltar"],
}

var _simulacion: Simulacion
var _gato: Gato


func _init(simulacion: Simulacion, gato: Gato) -> void:
	_simulacion = simulacion
	_gato = gato


## Un jugador automatico que sabe todo esto.
func jugador(torpe := false) -> Protagonista:
	var nuevo := Protagonista.new(_gato, _simulacion.historia, CAMINOS, torpe)
	nuevo.desde_la_calle = desde_la_calle
	return nuevo


## Le cuenta al jugador lo que paso en este paso: donde estan los perros y si lo atraparon.
func contarle(quien: Protagonista, cuadro: Cuadro) -> void:
	quien.perros.clear()
	for foto in cuadro.actores:
		if foto.clase == Tipos.Clase.PERRO:
			quien.perros.append(foto.posicion)
	for hecho in cuadro.hechos:
		if hecho.tipo == Hecho.Tipo.ATRAPADO:
			quien.volver_a_empezar(desde_el_techo())


## Despierta en el ultimo techo que piso: el camino sigue desde ese techo.
func desde_el_techo() -> Array:
	var cartel := _simulacion.historia.paso_actual().cartel
	var camino: Array = CAMINOS.get(cartel, [])
	var lugar := _gato.guarida.origin
	var al_sur := lugar.z > 0.0
	if lugar.x < -26.0 and lugar.y < 6.5 and not al_sur:
		# En el refugio: primero por la enredadera al techo.
		return CAMINOS["mision.techos.subir"].slice(1, 4) + camino
	if cartel == "mision.techos.marcar":
		if al_sur:
			return camino.slice(camino.find(DE_PESCADERIA if lugar.x > 0.0 else DE_MERCADO))
		return camino.slice(camino.find(AL_CABLE)) if lugar.x > 14.0 else []
	if cartel == "mision.techos.pescado":
		if al_sur:
			return camino.slice(6) if lugar.x > 0.0 else camino
		return [DE_TIENDA] + camino.slice(8) if lugar.x > 14.0 else []
	return []


## Por el callejon se sube al techo de la tienda y, por el tablon, a todos los demas.
func desde_la_calle() -> Array:
	var aca := _gato.global_position
	if aca.y > 1.0 and aca.y < 5.0:
		# Quedo en un toldo o en una cornisa: primero baja a la calle.
		return [Vector3(aca.x, 0.02, 2.2 * signf(aca.z)), ENTRADA] + _subir_desde_la_calle()
	var adentro := aca.x > 10.0 and aca.x < 14.0 and aca.z < -3.0
	var camino := _subir_desde_la_calle()
	if not adentro and not camino.is_empty() and camino[0] == POR_EL_CALLEJON[0]:
		return [ENTRADA] + camino
	return camino


func _subir_desde_la_calle() -> Array:
	var cartel := _simulacion.historia.paso_actual().cartel
	var camino: Array = CAMINOS.get(cartel, [])
	match cartel:
		"mision.corre.techos":
			return POR_EL_CALLEJON + POR_EL_TABLON + camino
		"mision.techos.subir":
			return camino if _gato.global_position.y > 5.0 else POR_LA_PARRA + camino
		"mision.techos.marcar":
			return _lo_que_falta_marcar(camino)
		"mision.techos.pescado":
			return _con_o_sin_pescado(camino)
	return camino


func _con_o_sin_pescado(camino: Array) -> Array:
	if _gato.global_position.y > 9.0:
		# Desde el tanque se baja al techo de la tienda, y de ahi al frente.
		return [Vector3(24.08, 9.97, -10.5), Vector3(19, 6.57, -4.58)] + camino.slice(8)
	if _gato.foto().carga == 0:
		return POR_EL_CALLEJON + [Vector3(19, 6.57, -4.58)] + camino.slice(8)
	return POR_EL_CALLEJON + camino.slice(camino.find("usar") + 6)


## Desde la calle, segun que postes ya tienen su marca.
func _lo_que_falta_marcar(camino: Array) -> Array:
	var ya := _simulacion.historia.estado.marcados
	if "PostePescaderia" in ya:
		return camino.slice(camino.find(AL_MERCADO))
	if "PosteTienda" in ya:
		return POR_LA_PESCADERIA + camino.slice(camino.find(DE_PESCADERIA))
	if "PosteKenji" in ya and "PosteEscalera" in ya:
		return POR_EL_CALLEJON + camino.slice(camino.find(EN_LA_TIENDA))
	var vuelta: Array = [Vector3(7.5, 9.42, -14.0), "zarpazo", "zarpazo"]
	vuelta += [Vector3(1.5, 9.42, -9.4), Vector3(0.08, 9.77, -9.4), Vector3(-1.5, 8.42, -9.4)]
	vuelta += [Vector3(-8.5, 8.42, -12.7), "zarpazo", "zarpazo"]
	return POR_EL_CALLEJON + POR_EL_TABLON + vuelta + camino.slice(7)
