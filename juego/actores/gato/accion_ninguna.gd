class_name AccionNinguna
extends Estado
## Sin gesto: espera que se pida uno que se pueda hacer ahora.

var _gato: Gato


func _init(gato: Gato) -> void:
	_gato = gato


func paso(intencion: Intencion, _delta: float) -> int:
	var pedida := ReglasAccion.pedida(intencion)
	if pedida == Tipos.Accion.NINGUNA:
		return SEGUIR
	var movimiento := _gato.movimiento_actual()
	return pedida if ReglasAccion.puede(pedida, movimiento, _gato.rapidez(), false) else SEGUIR
