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
}

## Lo actualiza la partida antes de cada paso.
var rumbo_camara := 0.0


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
	return Intencion.crear(CalculoMovimiento.segun_camara(palanca, rumbo_camara), botones)
