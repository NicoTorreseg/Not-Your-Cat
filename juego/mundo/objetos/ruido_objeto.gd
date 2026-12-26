class_name RuidoObjeto
extends RefCounted
## Lo que se tiro con la boca hace ruido la primera vez que frena contra algo.

## Metros por segundo que pierde de golpe al pegar.
const FRENAZO := 0.9

var _rapidez := 0.0


## Se llama en cada paso. Devuelve si acaba de sonar.
func sono(cosa: Agarrable, rapidez: float) -> bool:
	if not cosa.en_vuelo or not cosa.libre():
		_rapidez = 0.0
		return false
	var pego := rapidez < _rapidez - FRENAZO
	_rapidez = rapidez
	if pego:
		cosa.en_vuelo = false
	return pego
