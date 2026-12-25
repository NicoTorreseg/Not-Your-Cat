class_name FuenteJugador
extends FuenteIntencion
## El jugador de este celular. El joystick, los botones, el teclado y un mando llegan como
## las mismas acciones de entrada, asi que alcanza con una fuente para todos.

const BOTONES: Dictionary[StringName, Tipos.Boton] = {
	&"saltar": Tipos.Boton.SALTAR,
	&"zarpazo": Tipos.Boton.ZARPAZO,
	&"lengua": Tipos.Boton.LENGUA,
	&"usar": Tipos.Boton.USAR,
	&"maullido": Tipos.Boton.MAULLIDO,
	&"pedir": Tipos.Boton.PEDIR,
}

## Lo actualiza la partida antes de cada paso.
var rumbo_camara := 0.0
var _a_la_guarida := false


## Para salir de donde se trabo. Va como un control mas, asi queda grabado y viaja por la red.
func pedir_guarida() -> void:
	_a_la_guarida = true


func leer() -> Intencion:
	var palanca := Input.get_vector(&"izquierda", &"derecha", &"adelante", &"atras")
	if Input.is_action_pressed(&"despacio"):
		palanca *= 0.5
	var botones := 0
	for nombre in BOTONES:
		if Input.is_action_just_pressed(nombre):
			botones |= BOTONES[nombre]
	if Input.is_action_pressed(&"saltar"):
		botones |= Tipos.Boton.SALTO_SOSTENIDO
	if Input.is_action_pressed(&"usar"):
		botones |= Tipos.Boton.AGARRARSE
	if _a_la_guarida:
		botones |= Tipos.Boton.GUARIDA
		_a_la_guarida = false
	return Intencion.crear(CalculoMovimiento.segun_camara(palanca, rumbo_camara), botones)
