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


## Avisa los cambios propios con `contar` y se entera de los ajenos con `ropa_de`.
func anunciar_por(ropa_de: Signal, contar: Callable) -> void:
	ropa_de.connect(vestir_a_otro)
	anunciar = contar


func vestir_a_los_que_estan(ropa: Dictionary) -> void:
	for numero: int in ropa:
		vestir_a_otro(numero, ropa[numero][0], ropa[numero][1])


## Lo que el jugador tenia puesto la ultima vez.
func vestir_propio() -> void:
	elegir(_cuaderno.progreso.pelaje, _cuaderno.progreso.accesorio)


func elegir(pelaje: String, accesorio: String) -> void:
	_vestir(_propio, pelaje, accesorio)
	if anunciar.is_valid():
		anunciar.call(pelaje, accesorio)


## Lo que eligio en el vestidor: se lo pone y queda anotado.
func cambiar(pelaje: String, accesorio: String) -> void:
	_cuaderno.vestir(pelaje, accesorio)
	elegir(pelaje, accesorio)


## Lo que se encuentra se estrena en el momento.
func estrenar(prenda: String) -> void:
	cambiar(_cuaderno.progreso.pelaje, prenda)


## El propio no: ese ya se vistio en el momento.
func vestir_a_otro(numero: int, pelaje: String, accesorio: String) -> void:
	if numero != _propio:
		_vestir(numero, pelaje, accesorio)


func _vestir(numero: int, pelaje: String, accesorio: String) -> void:
	var de_la_vida := Catalogo.vidas[_cuaderno.clave_vida()].pelaje
	var datos: Pelaje = Catalogo.pelajes.get(pelaje, Catalogo.pelajes[de_la_vida])
	_escenario.vestir(numero, datos, Catalogo.accesorios.get(accesorio))
