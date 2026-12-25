class_name Simulacion
extends OrigenCuadros
## El juego sin pantalla: una zona, sus gatos, sus vecinos y el orden de cada paso. La usan
## igual la partida, las pruebas, el repetidor de informes y el celular anfitrion.

const RUTA_ZONA := "res://mundo/zonas/%s.tscn"

## Metros de ventaja al empezar escapando.
const VENTAJA := 2.6
const SEPARACION := 0.45
## Tan arriba del agua se considera orilla, y con este envion sale el gato que se cayo.
const ORILLA := 0.2
const SALTO_DEL_AGUA := 3.2

var zona: Zona
var paso_actual := 0
var _movimiento := "gato"
var _gatos: Array[Gato] = []
var _vecinos: Array[Vecino] = []
var _registro := RegistroTravesuras.new([])
var _hechos: Array[Hecho] = []
## Ultimo lugar seco y firme donde piso cada gato.
var _orillas: Dictionary[int, Vector3] = {}


func cargar_vida(vida: DatosVida) -> void:
	_registro = RegistroTravesuras.new(Catalogo.travesuras_de(vida))
	_movimiento = vida.movimiento
	cargar_zona(vida.zona)
	for clave in vida.vecinos:
		_agregar_vecino(Catalogo.vecinos[clave])


func cargar_zona(nombre: String) -> void:
	usar_zona(load(RUTA_ZONA % nombre).instantiate())


func usar_zona(nueva: Zona) -> void:
	zona = nueva
	add_child(zona)
	zona.bus.publicado.connect(_al_pasar)


func agregar_gato(fuente: FuenteIntencion) -> Gato:
	var gato := Gato.new(Catalogo.movimientos[_movimiento], Catalogo.acciones)
	gato.numero = _numero_libre()
	gato.fuente = fuente
	gato.guarida = zona.lugar_guarida()
	gato.sucedio.connect(zona.bus.publicar)
	add_child(gato)
	_gatos.append(gato)
	llevar_al_inicio(gato)
	return gato


func quitar_gato(gato: Gato) -> void:
	gato.manos.soltar()
	_gatos.erase(gato)
	for candidato in _vecinos:
		candidato.olvidar(gato)
	gato.queue_free()


func llevar_al_inicio(gato: Gato) -> void:
	var inicio := zona.punto_inicial()
	var foto := FotoActor.new()
	# Cada gato un poco al costado, para que no aparezcan uno adentro del otro.
	foto.posicion = inicio.origin + inicio.basis.x * SEPARACION * (gato.numero - 1)
	foto.rumbo = inicio.basis.get_euler().y
	gato.manos.soltar()
	gato.restaurar(foto)


## El comienzo de la historia: con algo robado en la boca y el dueno atras.
func empezar_escapando(gato: Gato, clave_vecino: String, robado: StringName) -> void:
	var salida := zona.escape.global_transform
	var foto := FotoActor.new()
	foto.posicion = salida.origin
	foto.rumbo = salida.basis.get_euler().y
	gato.restaurar(foto)
	gato.manos.recibir(Agarrable.de(zona.objeto(robado)), gato.numero)
	var perseguidor := vecino(clave_vecino)
	perseguidor.global_position = salida.origin - salida.basis.z * VENTAJA
	perseguidor.rotation.y = foto.rumbo
	perseguidor.perseguir(gato)


## Pone vecinos y objetos como estaban en una grabacion.
func restaurar_mundo(mundo: Cuadro, gato: Gato) -> void:
	for candidato in _vecinos:
		var foto := mundo.actor(candidato.numero)
		if foto != null:
			candidato.restaurar(foto, gato)
	for foto in mundo.objetos:
		zona.objeto_numero(foto.numero).global_transform = foto.lugar()
	var propia := mundo.actor(gato.numero)
	var objeto := zona.objeto_numero(propia.carga) if propia != null else null
	if objeto != null:
		gato.manos.recibir(Agarrable.de(objeto), gato.numero)


func paso(delta: float) -> Cuadro:
	paso_actual += 1
	var cuadro := Cuadro.new()
	cuadro.paso = paso_actual
	for gato in _gatos:
		gato.paso(delta)
		_cuidar_del_agua(gato)
		cuadro.actores.append(gato.foto())
	for vecino in _vecinos:
		vecino.paso(delta)
		cuadro.actores.append(vecino.foto())
	zona.paso(delta)
	for foto in cuadro.actores:
		foto.paso = paso_actual
	cuadro.objetos = zona.objetos_movidos()
	cuadro.hechos = _hechos
	_hechos = []
	return cuadro


func _cuidar_del_agua(gato: Gato) -> void:
	var lugar := gato.global_position
	if not zona.esta_en_el_agua(lugar):
		var firme := gato.is_on_floor() and gato.suelo.resbalon().is_zero_approx()
		if firme and lugar.y > zona.altura_agua + ORILLA:
			_orillas[gato.numero] = lugar
		return
	if not zona.vuelve_a_la_orilla or not _orillas.has(gato.numero):
		llevar_al_inicio(gato)
		return
	zona.bus.publicar(Hecho.crear(Hecho.Tipo.AL_AGUA, gato.numero, &"gato", lugar))
	var foto := gato.foto()
	foto.posicion = _orillas[gato.numero]
	foto.velocidad = Vector3.UP * SALTO_DEL_AGUA
	foto.movimiento = Tipos.Movimiento.AIRE
	gato.restaurar(foto)


func vecino(clave: String) -> Vecino:
	for candidato in _vecinos:
		if candidato.datos.modelo == clave:
			return candidato
	return null


func _agregar_vecino(datos: DatosVecino) -> void:
	var nuevo := Vecino.new(datos, _gatos, _vecinos)
	nuevo.numero = Cuadro.PRIMER_VECINO + _vecinos.size()
	nuevo.rutina = zona.lugares(datos.rutina)
	nuevo.sucedio.connect(zona.bus.publicar)
	add_child(nuevo)
	_vecinos.append(nuevo)
	if not nuevo.rutina.is_empty():
		nuevo.global_position = nuevo.rutina[0].origin


func _al_pasar(hecho: Hecho) -> void:
	_hechos.append(hecho)
	for candidato in _vecinos:
		candidato.enterarse(hecho)
	for travesura in _registro.anotar(hecho):
		var clave := StringName(travesura.clave)
		zona.bus.publicar(Hecho.crear(Hecho.Tipo.TRAVESURA, hecho.quien, clave, hecho.donde))


func _numero_libre() -> int:
	var numero := 1
	while _gatos.any(func(gato: Gato) -> bool: return gato.numero == numero):
		numero += 1
	return numero
