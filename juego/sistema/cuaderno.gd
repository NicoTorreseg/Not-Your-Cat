class_name Cuaderno
extends RefCounted
## Anota lo que el jugador va logrando y lo guarda en el momento.

signal aviso(titulo: String, detalle: String)
## Encontro una prenda escondida: conviene ponersela ya.
signal hallo(prenda: String)

var progreso: Progreso
## Las pruebas usan otro archivo, para no tocar la partida de nadie.
var ruta := Guardado.RUTA
var _clave_vida: String
var _travesuras: Array[DatosTravesura]
var _accesorios: Array[DatosAccesorio]
var _suenos: Array[DatosSueno]
var _vecinos: Array[DatosVecino]


func _init(clave_vida: String, llevado: Progreso, travesuras: Array[DatosTravesura]) -> void:
	_clave_vida = clave_vida
	progreso = llevado
	_travesuras = travesuras


## El cuaderno de una vida, con todo lo que ahi se puede hacer, ganar y escuchar.
static func de_vida(clave: String, llevado: Progreso) -> Cuaderno:
	var vida := Catalogo.vidas[clave]
	if llevado.pelaje.is_empty():
		llevado.pelaje = vida.pelaje
	var cuaderno := Cuaderno.new(clave, llevado, Catalogo.travesuras_de(vida))
	cuaderno.premios(Catalogo.accesorios.values(), Catalogo.suenos_de(vida))
	cuaderno.escuchar_a(Catalogo.vecinos_de(vida))
	return cuaderno


## Lo que se consigue con fama, para avisar cuando se llega.
func premios(accesorios: Array[DatosAccesorio], suenos: Array[DatosSueno]) -> void:
	_accesorios = accesorios
	_suenos = suenos


## Quienes tienen un recuerdo para contar.
func escuchar_a(vecinos: Array[DatosVecino]) -> void:
	_vecinos = vecinos


## Las travesuras valen para todos los que estan jugando; que te atrapen, solo para vos.
func anotar(hecho: Hecho, numero_propio: int) -> void:
	if hecho.tipo == Hecho.Tipo.TRAVESURA:
		for travesura in _travesuras:
			if travesura.clave == String(hecho.que):
				_cumplir(travesura)
	elif hecho.tipo == Hecho.Tipo.ANIMO and hecho.valor == Tipos.Animo.ENCARINADO:
		_escuchar(String(hecho.que))
	elif hecho.tipo == Hecho.Tipo.HALLO and hecho.quien == numero_propio:
		_hallar(String(hecho.que))
	elif hecho.tipo == Hecho.Tipo.ATRAPADO and hecho.quien == numero_propio:
		progreso.atrapado += 1
		aviso.emit("aviso.atrapado", _despues_de_atrapado())


## En el prologo no hay guarida todavia: se vuelve unos segundos atras. Despues, al techo.
func _despues_de_atrapado() -> String:
	var con_historia := not Catalogo.misiones_de(_clave_vida).is_empty()
	if con_historia:
		return "aviso.atrapado.otra" if progreso.historia.mision == 0 else "aviso.atrapado.techo"
	return "aviso.atrapado.detalle"


func clave_vida() -> String:
	return _clave_vida


## Si ya hay fama para el proximo pedazo de la historia.
func tiene_sueno() -> bool:
	return proximo_sueno() != null


func es_nuevo() -> bool:
	return progreso.fama == 0 and progreso.atrapado == 0


func vestir(pelaje: String, accesorio: String) -> void:
	progreso.pelaje = pelaje
	progreso.accesorio = accesorio
	guardar()


## El sueno que toca ahora, o null.
func proximo_sueno() -> DatosSueno:
	return DatosSueno.siguiente(_suenos, progreso)


## Devuelve si era el ultimo: ahi termina esta vida.
func sueno_visto() -> bool:
	progreso.suenos += 1
	guardar()
	return progreso.suenos >= _suenos.size()


func guardar() -> void:
	Guardado.guardar(_clave_vida, progreso, ruta)


func para_informe() -> Dictionary:
	return {"vida": _clave_vida, "progreso": progreso.a_datos()}


func resumen() -> String:
	# En una vida que avanza con la historia no hay nada para contar.
	if _travesuras.is_empty():
		return ""
	var valores := [progreso.fama, progreso.distintas(), _travesuras.size()]
	return tr("juego.fama") % valores


func _hallar(prenda: String) -> void:
	if not progreso.hallar(prenda):
		return
	for accesorio in _accesorios:
		if accesorio.modelo == prenda:
			aviso.emit(tr("aviso.premio") % tr(accesorio.nombre), "aviso.hallo.detalle")
	hallo.emit(prenda)
	guardar()


func _cumplir(travesura: DatosTravesura) -> void:
	var antes := progreso.fama
	var tenia_sueno := tiene_sueno()
	var ganada := progreso.cumplir(travesura)
	aviso.emit(travesura.nombre, tr("aviso.fama") % ganada)
	_premiar(antes, tenia_sueno)


func _escuchar(modelo: String) -> void:
	var antes := progreso.fama
	var tenia_sueno := tiene_sueno()
	for vecino in _vecinos:
		if vecino.modelo == modelo and progreso.recordar(modelo):
			aviso.emit(tr("aviso.recuerda") % tr(vecino.nombre), vecino.recuerdo)
			_premiar(antes, tenia_sueno)


func _premiar(antes: int, tenia_sueno: bool) -> void:
	for accesorio in _accesorios:
		if not accesorio.escondido and antes < accesorio.fama and progreso.fama >= accesorio.fama:
			aviso.emit(tr("aviso.premio") % tr(accesorio.nombre), "aviso.premio.detalle")
	if tiene_sueno() and not tenia_sueno:
		aviso.emit("aviso.sueno", "aviso.sueno.detalle")
	guardar()
