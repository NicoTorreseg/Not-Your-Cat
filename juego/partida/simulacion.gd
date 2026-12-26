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
var vecindario := Vecindario.new()
## Solo cuando se juega la historia; en el online no hay.
var historia: Historia
var director: Director
var paso_actual := 0
var _escenografia: Escenografia
var _vida := DatosVida.new()
var _registro := RegistroTravesuras.new([])
var _hechos: Array[Hecho] = []
var _relanzador := Relanzador.new()
## Ultimo lugar seco y firme donde piso cada gato.
var _orillas: Dictionary[int, Vector3] = {}


func cargar_vida(vida: DatosVida) -> void:
	_registro = RegistroTravesuras.new(Catalogo.travesuras_de(vida))
	_vida = vida
	cargar_zona(vida.zona)
	for clave in vida.vecinos:
		var datos := Catalogo.vecinos[clave]
		vecindario.agregar_vecino(datos, zona.lugares(datos.rutina))
	for clave in vida.rondas:
		vecindario.agregar_perro(Catalogo.perros[clave], zona.lugares(vida.rondas[clave]))


func cargar_zona(nombre: String) -> void:
	usar_zona(load(RUTA_ZONA % nombre).instantiate())


func usar_zona(nueva: Zona) -> void:
	zona = nueva
	add_child(zona)
	zona.bus.publicado.connect(_al_pasar)
	vecindario.sucedio.connect(zona.bus.publicar)
	add_child(vecindario)


func agregar_gato(fuente: FuenteIntencion) -> Gato:
	var gato := _nuevo_gato(_numero_libre(), fuente)
	vecindario.presentes.entra_gato(gato)
	llevar_al_inicio(gato)
	return gato


## Suma la historia: quien la lleva, quien la actua y Hana.
func contar(guardado: EstadoHistoria, misiones: Array[DatosMision], gato: Gato) -> void:
	historia = Historia.new(misiones, zona, guardado)
	director = Director.new(vecindario, gato, zona.lugar, zona.objeto_cerca)
	for nombre in _vida.elenco:
		var numero := Cuadro.PRIMER_AMIGO + director.elenco.size()
		director.sumar(nombre, _nuevo_gato(numero, GuiaAmiga.new()))
	_escenografia = Escenografia.new(zona)
	historia.numero_de = director.numero_de
	historia.ordeno.connect(director.cumplir)
	historia.ordeno.connect(_escenografia.cumplir)


func quitar_gato(gato: Gato) -> void:
	gato.manos.soltar()
	vecindario.olvidar(gato)
	_relanzador.olvidar(gato)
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
	vecindario.restaurar(mundo, gato)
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
	zona.transito.paso(delta)
	_relanzador.paso(delta, zona.transito.proximo_apoyo)
	for gato in vecindario.presentes.gatos:
		gato.paso(delta)
		_cuidar_del_agua(gato)
		zona.buscar(gato.numero, gato.global_position)
		cuadro.actores.append(gato.foto())
	cuadro.actores.append_array(vecindario.paso(delta))
	cuadro.actores.append_array(zona.transito.fotos())
	if director != null:
		cuadro.actores.append_array(director.paso(delta))
	zona.paso(delta)
	for foto in cuadro.actores:
		foto.paso = paso_actual
	cuadro.objetos = zona.objetos_movidos()
	cuadro.hechos = _hechos
	_hechos = []
	return cuadro


func _nuevo_gato(numero: int, fuente: FuenteIntencion) -> Gato:
	var gato := Gato.new(Catalogo.movimientos[_vida.movimiento], Catalogo.acciones)
	gato.numero = numero
	gato.fuente = fuente
	gato.guarida = zona.lugar_guarida()
	gato.sucedio.connect(zona.bus.publicar)
	add_child(gato)
	return gato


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
	return vecindario.vecino(clave)


func _al_pasar(hecho: Hecho) -> void:
	_hechos.append(hecho)
	vecindario.enterarse(hecho)
	if hecho.tipo == Hecho.Tipo.CAYO and zona.transito.hay_que_volver_a_subir():
		_relanzador.cayo(vecindario.presentes.gato_numero(hecho.quien))
	for travesura in _registro.anotar(hecho):
		var clave := StringName(travesura.clave)
		zona.bus.publicar(Hecho.crear(Hecho.Tipo.TRAVESURA, hecho.quien, clave, hecho.donde))


func _numero_libre() -> int:
	var numero := 1
	while vecindario.presentes.gato_numero(numero) != null:
		numero += 1
	return numero
