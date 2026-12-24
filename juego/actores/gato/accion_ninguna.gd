class_name AccionNinguna
extends Estado
## Sin gesto: espera que se pida uno que se pueda hacer ahora, o usar algo cercano.

var _gato: Gato


func _init(gato: Gato) -> void:
	_gato = gato


func paso(intencion: Intencion, _delta: float) -> int:
	if intencion.pide(Tipos.Boton.USAR):
		return _usar()
	var pedida := ReglasAccion.pedida(intencion)
	return pedida if pedida != Tipos.Accion.NINGUNA and _gato.puede(pedida) else SEGUIR


func _usar() -> int:
	match _gato.uso_posible():
		Tipos.Uso.DORMIR:
			return Tipos.Accion.DORMIR
		Tipos.Uso.TOMAR:
			_gato.manos.tomar(_gato.numero)
		Tipos.Uso.SOLTAR:
			_gato.manos.soltar(_gato.velocity * 0.6)
	return SEGUIR
