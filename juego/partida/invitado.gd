class_name Invitado
extends OrigenCuadros
## El celular que se suma: manda sus controles y muestra lo que decide el anfitrion. Su
## propio gato se mueve al instante y se corrige con lo que llega.

signal ropa_de(numero: int, pelaje: String, accesorio: String)
signal se_corto

## Tiempo de gracia para que el anfitrion se entere de lo que agarro o solto.
const PASOS_PARA_IGUALAR_CARGA := 40

var zona: Zona
var gato: Gato
var _transporte: Transporte
var _cola := ColaCuadros.new()
var _prediccion := Prediccion.new()
var _enviados: Array[Intencion] = []
var _hechos: Array[Hecho] = []
var _paso_propio := 0
var _carga_distinta := 0
var _cuerpos: Dictionary[int, CharacterBody3D] = {}
var _reparto: Reparto


func _init(transporte: Transporte) -> void:
	_transporte = transporte
	_transporte.llego.connect(_al_llegar)
	_transporte.salio.connect(func(_quien: int) -> void: se_corto.emit())


func cargar(vida: DatosVida, numero: int, fuente: FuenteIntencion) -> void:
	_reparto = Catalogo.reparto_de(vida)
	zona = load(Simulacion.RUTA_ZONA % vida.zona).instantiate()
	add_child(zona)
	gato = Gato.new(Catalogo.movimientos[vida.movimiento], Catalogo.acciones)
	gato.numero = numero
	gato.fuente = fuente
	gato.guarida = zona.lugar_guarida()
	add_child(gato)
	var foto := FotoActor.new()
	var inicio := zona.punto_inicial()
	foto.posicion = inicio.origin + inicio.basis.x * Simulacion.SEPARACION * (numero - 1)
	gato.restaurar(foto)


func paso(delta: float) -> Cuadro:
	_transporte.actualizar()
	_paso_propio += 1
	gato.paso(delta)
	zona.acercar_reflejos()
	_mandar_controles()
	_prediccion.anotar(_paso_propio, gato.global_position)
	var recibido := _cola.avanzar(delta)
	var cuadro := Cuadro.new()
	cuadro.paso = _paso_propio
	cuadro.actores.append(_foto_propia())
	if recibido != null:
		for foto in recibido.actores:
			if foto.actor != gato.numero:
				cuadro.actores.append(foto)
				_ocupar_lugar(foto)
	cuadro.hechos = _hechos
	_hechos = []
	return cuadro


func numero_propio() -> int:
	return gato.numero


func anunciar_ropa(pelaje: String, accesorio: String) -> void:
	var datos := {"pelaje": pelaje, "accesorio": accesorio}
	var mensaje := Mensaje.con_datos(Mensaje.Tipo.ROPA, datos)
	_transporte.enviar(Transporte.ANFITRION, mensaje, true)


## Los vecinos y los perros los mueve el anfitrion, pero tienen que chocar tambien aca.
func _ocupar_lugar(foto: FotoActor) -> void:
	if foto.clase == Tipos.Clase.VEHICULO:
		zona.transito.reflejar(foto)
	if foto.clase in [Tipos.Clase.GATO, Tipos.Clase.VEHICULO]:
		return
	if not _cuerpos.has(foto.actor):
		var es_perro := foto.clase == Tipos.Clase.PERRO
		_cuerpos[foto.actor] = (
			CuerpoPerro.new(_reparto.perro(foto.actor)) if es_perro else CuerpoVecino.new()
		)
		add_child(_cuerpos[foto.actor])
	_cuerpos[foto.actor].global_position = foto.posicion
	_cuerpos[foto.actor].rotation.y = foto.rumbo


func _foto_propia() -> FotoActor:
	var foto := gato.foto()
	foto.paso = _paso_propio
	return foto


func _mandar_controles() -> void:
	_enviados.append(gato.intencion)
	if _enviados.size() > Mensaje.CONTROLES_REPETIDOS:
		_enviados.pop_front()
	var mensaje := Mensaje.con_controles(_paso_propio, _enviados)
	_transporte.enviar(Transporte.ANFITRION, mensaje, false)


func _al_llegar(_quien: int, datos: PackedByteArray) -> void:
	var mensaje := Mensaje.leer(datos)
	if mensaje == null or gato == null:
		return
	match mensaje.tipo:
		Mensaje.Tipo.CUADRO:
			_recibir_cuadro(mensaje)
		Mensaje.Tipo.HECHOS:
			_hechos.append_array(mensaje.hechos())
		Mensaje.Tipo.ROPA:
			var ropa := mensaje.datos_variados()
			var numero := int(ropa.get("numero", 0))
			ropa_de.emit(numero, str(ropa.get("pelaje", "")), str(ropa.get("accesorio", "")))


func _recibir_cuadro(mensaje: Mensaje) -> void:
	var cuadro := mensaje.cuadro()
	if cuadro == null:
		return
	_cola.agregar(cuadro)
	zona.reflejar(cuadro.objetos)
	var foto := cuadro.actor(gato.numero)
	if foto != null:
		_igualar(foto, mensaje.control_usado())


## El anfitrion siempre tiene razon sobre donde esta el gato y que le paso.
func _igualar(foto: FotoActor, usado: int) -> void:
	if foto.movimiento == Tipos.Movimiento.ATRAPADO:
		gato.atrapar()
		_prediccion.olvidar()
		return
	if gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
		return
	if _prediccion.esta_perdido(usado, foto.posicion):
		gato.restaurar(foto)
		_prediccion.olvidar()
	else:
		gato.global_position += _prediccion.correccion(usado, foto.posicion)
	_igualar_carga(foto.carga)


func _igualar_carga(carga: int) -> void:
	if carga == gato.manos.carga():
		_carga_distinta = 0
		return
	_carga_distinta += Anfitrion.PASOS_ENTRE_CUADROS
	if _carga_distinta < PASOS_PARA_IGUALAR_CARGA:
		return
	_carga_distinta = 0
	gato.manos.soltar()
	var objeto := zona.objeto_numero(carga)
	if objeto != null:
		gato.manos.recibir(Agarrable.de(objeto), gato.numero)
