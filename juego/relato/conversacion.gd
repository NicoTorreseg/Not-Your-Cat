class_name Conversacion
extends Node
## Una escena hablada: a oscuras pone a los gatos frente a frente, despues muestra a quien habla en
## cada frase y al final devuelve el control.

signal termino

## A que altura tiene los ojos cada uno, para la camara.
const OJOS: Dictionary[Tipos.Clase, float] = {
	Tipos.Clase.GATO: 0.3,
	Tipos.Clase.PERRO: 0.62,
	Tipos.Clase.VECINO: 1.5,
	Tipos.Clase.VEHICULO: 1.6,
}
## Cuanto se aleja la camara: a un perro grande hay que darle mas lugar.
const AIRE: Dictionary[Tipos.Clase, float] = {
	Tipos.Clase.GATO: 1.0,
	Tipos.Clase.PERRO: 2.1,
	Tipos.Clase.VECINO: 1.9,
	Tipos.Clase.VEHICULO: 3.6,
}
## Un perro acostado tiene los ojos mucho mas abajo.
const TUMBADO: Array[int] = [Tipos.Pose.ECHADO, Tipos.Pose.DORMIDO, Tipos.Pose.RENDIDO]
const OJOS_TUMBADO := 0.3
const PERRO_GRANDE := 0.62
## Pasos que tarda todo en quedar en su lugar.
const PASOS_PARA_ACOMODARSE := 3

## Lo ultimo que se calculo; lo pone el relator en cada paso.
var cuadro: Cuadro
var _historia: Historia
var _director: Director
var _gato: Gato
var _pantalla: PantallaJuego
var _encima: PantallaHistoria
var _camara := CamaraEscena.new()
var _fuente: FuenteIntencion
var _dialogo: DatosDialogo
## Con quien habla el gato en esta conversacion.
var _con := 0


func _init(historia: Historia, director: Director, gato: Gato) -> void:
	_historia = historia
	_director = director
	_gato = gato
	historia.hay_telon = true
	historia.converso.connect(empezar)
	termino.connect(historia.seguir)
	add_child(_camara)


func mostrar_en(pantalla: PantallaJuego, encima: PantallaHistoria) -> void:
	_pantalla = pantalla
	_encima = encima
	_encima.habla.connect(_mostrar_a)
	_encima.termino_dialogo.connect(_al_terminar)


func empezar(clave: String) -> void:
	_dialogo = Catalogo.dialogos[clave]
	_fuente = _gato.fuente
	_gato.fuente = FuenteIntencion.new()
	_gato.a_salvo = true
	_pantalla.ocupar(true)
	if _encima.titulando:
		await _encima.termino_titulo
	await _encima.oscurecer(true)
	_historia.preparar_escena()
	await get_tree().physics_frame
	_con = _gato.numero
	for quien in _dialogo.quienes:
		if _director.numero_de(quien) != _gato.numero:
			_con = _director.numero_de(quien)
			_director.acomodar(quien)
			break
	for i in PASOS_PARA_ACOMODARSE:
		await get_tree().physics_frame
	_encima.conversar(_dialogo)
	_encima.oscurecer(false)


func _mostrar_a(quien: String, cual: int) -> void:
	_historia.mandar(_dialogo.ordenes(cual))
	if _dialogo.es_de_los_dos(cual):
		_camara.encuadrar_a_los_dos(_ojos(_gato.numero), _ojos(_con))
		return
	var numero := _director.numero_de(quien)
	var otro := _con if numero == _gato.numero else _gato.numero
	var foto := cuadro.actor(numero) if cuadro != null else null
	_camara.encuadrar(_ojos(numero), _ojos(otro), _aire(foto, quien) * _dialogo.aire)


## A un perro grande hay que darle mas lugar que a uno chico.
func _aire(foto: FotoActor, quien: String) -> float:
	if foto == null:
		return AIRE[Tipos.Clase.GATO]
	if Catalogo.perros.has(quien):
		return AIRE[foto.clase] * clampf(Catalogo.perros[quien].alto / PERRO_GRANDE, 0.62, 1.1)
	return AIRE[foto.clase]


func _ojos(numero: int) -> Vector3:
	var foto := cuadro.actor(numero) if cuadro != null else null
	if foto == null:
		return _gato.global_position + Vector3.UP * OJOS[Tipos.Clase.GATO]
	var alto := OJOS[foto.clase]
	if foto.clase == Tipos.Clase.PERRO and foto.estado in TUMBADO:
		alto = OJOS_TUMBADO
	return foto.posicion + Vector3.UP * alto


func _al_terminar() -> void:
	_gato.fuente = _fuente
	_gato.a_salvo = false
	_pantalla.ocupar(false)
	termino.emit()
