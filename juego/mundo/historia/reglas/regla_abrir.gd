class_name ReglaAbrir
extends ReglaPaso
## Tres trabas, una por una, con zarpazos en el momento justo. Las que ya se abrieron no se cierran.

var _pestillo := Pestillo.new()
var _estaba_pegando := false
var _al_lado := false


func cumplio(momento: Momento) -> bool:
	_pestillo.abiertas = maxi(_pestillo.abiertas, estado.marcados.size())
	_pestillo.paso(Momento.PASO)
	_al_lado = cerca(paso.lugares[0], momento.gato.posicion)
	var pega := momento.gato.accion == Tipos.Accion.ZARPAZO
	if pega and not _estaba_pegando and _al_lado and _pestillo.probar():
		estado.marcar("traba")
	_estaba_pegando = pega
	return _pestillo.abierto()


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), Pestillo.TRABAS)


func pestillo() -> Pestillo:
	return _pestillo if _al_lado else null
