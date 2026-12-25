extends Prueba
## El acto 1 de punta a punta, jugado por un bot habil y por uno torpe.

const PASO := 1.0 / 60.0
const VIDA := "tokio"
## Lo que tarda en leerse una frase: igual que CuadroDialogo.
const LETRAS_POR_SEGUNDO := 15.0
const PAUSA := 1.1
## Si un solo paso lleva mas que esto, esta trabado.
const PACIENCIA := 480.0
const POR_EL_CALLEJON: Array = [
	Vector3(12.8, 0.02, -13), Vector3(12.8, 0.02, -11.5), Vector3(13.8, 3.22, -11.5), Vector3(15, 6.22, -11.5)
]
const POR_EL_TABLON: Array = [Vector3(15.6, 6.22, -14.3), Vector3(9.4, 9.42, -14.3)]
const POR_LA_PARRA: Array = [Vector3(-32.4, 0.02, -2.6), Vector3(-32.4, 5.62, -3.4)]
const FRENTE_A_LA_PESCADERIA := Vector3(18.6, 0.02, -1.6)
const CAMINOS: Dictionary[String, Array] = {
	"mision.corre.despertar": [Vector3(-26, 0.02, 9), Vector3(-26, 0.02, 3.3)],
	"mision.corre.huir":
	[Vector3(-22, 0.02, 0.5), Vector3(9, 0.02, 0), Vector3(12.4, 0.02, -2.5), Vector3(12.4, 0.02, -6)],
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
		Vector3(-29.5, 10.0, -9.9),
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
		Vector3(19, 6.57, -4.58),
		Vector3(18.6, 0.02, -1.6),
		Vector3(23.5, 0.02, 3.7),
		Vector3(23.5, 6.42, 5.8),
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
}

var _simulacion: Simulacion
var _gato: Gato
var _bot: Protagonista
var _esperando := 0.0
var _atrapado := 0


func prueba_el_habil_termina_el_acto() -> void:
	var minutos := await _jugar(false, 15.0)
	verificar(minutos >= 6.0 and minutos <= 10.0, "tardo %.1f minutos" % minutos)


## Sin limite de abajo: llega aunque se caiga y lo atrapen varias veces.
func prueba_el_torpe_tambien_llega() -> void:
	var minutos := await _jugar(true, 25.0)
	verificar(minutos < 25.0, "tardo %.1f minutos" % minutos)


## Devuelve los minutos que tardo, o INF si se quedo en el camino.
func _jugar(torpe: bool, limite: float) -> float:
	_empezar()
	_bot = Protagonista.new(_gato, _simulacion.historia, CAMINOS, torpe)
	_bot.desde_la_calle = _desde_la_calle
	_simulacion.historia.converso.connect(_leer)
	_simulacion.historia.arrancar()
	var segundos := 0.0
	var paso_antes: DatosPaso = null
	var desde := 0.0
	while segundos < limite * 60.0:
		await get_tree().physics_frame
		var cuadro := _simulacion.paso(PASO)
		segundos += PASO
		_simulacion.historia.paso(cuadro.actor(_gato.numero))
		_bot.perros.clear()
		for foto in cuadro.actores:
			if foto.clase == Tipos.Clase.PERRO:
				_bot.perros.append(foto.posicion)
		for hecho in cuadro.hechos:
			if hecho.tipo == Hecho.Tipo.ATRAPADO:
				_bot.volver_a_empezar(_desde_el_refugio())
		if _esperando > 0.0:
			_esperando -= PASO
			if _esperando <= 0.0:
				_simulacion.historia.seguir()
		if _simulacion.historia.termino():
			return segundos / 60.0
		if _simulacion.historia.paso_actual() != paso_antes:
			paso_antes = _simulacion.historia.paso_actual()
			desde = segundos
			print("  %5.1f s  %s%s" % [segundos, paso_antes.cartel, paso_antes.dialogo])
		if segundos - desde > PACIENCIA:
			verificar(false, "trabado en %s" % _bot.donde())
			return INF
	verificar(false, "no llego a tiempo: %s" % _bot.donde())
	return INF


## Si lo atraparon en los techos, vuelve a subir; si buscaba el pescado, baja derecho a la calle.
func _desde_el_refugio() -> Array:
	var cartel := _simulacion.historia.paso_actual().cartel
	if cartel == "mision.techos.marcar":
		return CAMINOS["mision.techos.subir"] + CAMINOS[cartel]
	if cartel == "mision.techos.pescado":
		var por_arriba := CAMINOS["mision.techos.marcar"].filter(
			func(cosa: Variant) -> bool: return cosa is Vector3
		)
		var hasta := por_arriba.find(FRENTE_A_LA_PESCADERIA)
		var todo: Array = CAMINOS["mision.techos.subir"] + por_arriba.slice(0, hasta + 1)
		return todo + CAMINOS[cartel].slice(9)
	return []


## Por el callejon se sube al techo de la tienda y, por el tablon, a todos los demas.
func _desde_la_calle() -> Array:
	var cartel := _simulacion.historia.paso_actual().cartel
	var camino: Array = CAMINOS[cartel]
	match cartel:
		"mision.corre.techos":
			return POR_EL_CALLEJON + POR_EL_TABLON + camino
		"mision.techos.subir":
			return POR_LA_PARRA + camino
		"mision.techos.marcar":
			var vuelta: Array = [Vector3(7.5, 9.42, -14.0), "zarpazo", "zarpazo"]
			vuelta += [Vector3(1.5, 9.42, -9.4), Vector3(0.08, 9.77, -9.4), Vector3(-1.5, 8.42, -9.4)]
			vuelta += [Vector3(-8.5, 8.42, -12.7), "zarpazo", "zarpazo"]
			return POR_EL_CALLEJON + POR_EL_TABLON + vuelta + camino.slice(7)
		"mision.techos.pescado":
			if _gato.global_position.y > 9.0:
				# Desde el tanque se baja al techo de la tienda, y de ahi al frente.
				var borde: Array = [Vector3(24.08, 9.97, -10.5), Vector3(19, 6.57, -4.58)]
				return borde + camino.slice(8)
			if _gato.foto().carga == 0:
				return POR_EL_CALLEJON + [Vector3(19, 6.57, -4.58)] + camino.slice(8)
			return POR_EL_CALLEJON + camino.slice(camino.find("usar") + 6)
	return camino


func _leer(dialogo: String) -> void:
	for clave in Catalogo.dialogos[dialogo].frases:
		_esperando += PAUSA + tr(clave).length() / LETRAS_POR_SEGUNDO


func _exit_tree() -> void:
	if _simulacion != null:
		_simulacion.free()


func _empezar() -> void:
	if _simulacion != null:
		_simulacion.free()
	_simulacion = Simulacion.new()
	add_child(_simulacion)
	_simulacion.cargar_vida(Catalogo.vidas[VIDA])
	_gato = _simulacion.agregar_gato(FuenteIntencion.new())
	_simulacion.contar(EstadoHistoria.new(), Catalogo.misiones_de(VIDA), _gato)
