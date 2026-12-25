class_name Vestuario
extends RefCounted
## Quien tiene puesto que. Viste a cada gato y avisa a los otros celulares cuando cambia el propio.

## Como se le cuenta a los demas lo que se puso el gato propio. Vacio si se juega solo.
var anunciar := Callable()
var _escenario: Escenario
var _cuaderno: Cuaderno
var _propio: int


func _init(escenario: Escenario, cuaderno: Cuaderno, propio: int) -> void:
	_escenario = escenario
	_cuaderno = cuaderno
	_propio = propio


## Lo que el jugador tenia puesto la ultima vez.
func vestir_propio() -> void:
	elegir(_cuaderno.progreso.pelaje, _cuaderno.progreso.accesorio)


func elegir(pelaje: String, accesorio: String) -> void:
	_vestir(_propio, pelaje, accesorio)
	if anunciar.is_valid():
		anunciar.call(pelaje, accesorio)


## El propio no: ese ya se vistio en el momento.
func vestir_a_otro(numero: int, pelaje: String, accesorio: String) -> void:
	if numero != _propio:
		_vestir(numero, pelaje, accesorio)


func _vestir(numero: int, pelaje: String, accesorio: String) -> void:
	var de_la_vida := Catalogo.vidas[_cuaderno.clave_vida()].pelaje
	var datos: Pelaje = Catalogo.pelajes.get(pelaje, Catalogo.pelajes[de_la_vida])
	_escenario.vestir(numero, datos, Catalogo.accesorios.get(accesorio))
