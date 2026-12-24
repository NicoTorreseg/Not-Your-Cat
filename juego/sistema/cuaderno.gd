class_name Cuaderno
extends RefCounted
## Anota lo que el jugador va logrando y lo guarda en el momento.

signal aviso(titulo: String, detalle: String)

var progreso: Progreso
## Las pruebas usan otro archivo, para no tocar la partida de nadie.
var ruta := Guardado.RUTA
var _clave_vida: String
var _travesuras: Array[DatosTravesura]
var _accesorios: Array[DatosAccesorio]
var _suenos: Array[DatosSueno]


func _init(clave_vida: String, llevado: Progreso, travesuras: Array[DatosTravesura]) -> void:
	_clave_vida = clave_vida
	progreso = llevado
	_travesuras = travesuras


## Lo que se consigue con fama, para avisar cuando se llega.
func premios(accesorios: Array[DatosAccesorio], suenos: Array[DatosSueno]) -> void:
	_accesorios = accesorios
	_suenos = suenos


## Las travesuras valen para todos los que estan jugando; que te atrapen, solo para vos.
func anotar(hecho: Hecho, numero_propio: int) -> void:
	if hecho.tipo == Hecho.Tipo.TRAVESURA:
		for travesura in _travesuras:
			if travesura.clave == String(hecho.que):
				_cumplir(travesura)
	elif hecho.tipo == Hecho.Tipo.ATRAPADO and hecho.quien == numero_propio:
		progreso.atrapado += 1
		aviso.emit("¡Te atraparon!", "Despertás en tu guarida")


func clave_vida() -> String:
	return _clave_vida


## Si ya hay fama para el proximo pedazo de la historia.
func tiene_sueno() -> bool:
	return DatosSueno.siguiente(_suenos, progreso) != null


func es_nuevo() -> bool:
	return progreso.fama == 0 and progreso.atrapado == 0


func vestir(pelaje: String, accesorio: String) -> void:
	progreso.pelaje = pelaje
	progreso.accesorio = accesorio
	guardar()


func sueno_visto() -> void:
	progreso.suenos += 1
	guardar()


func guardar() -> void:
	Guardado.guardar(_clave_vida, progreso, ruta)


func resumen() -> String:
	var valores := [progreso.fama, progreso.distintas(), _travesuras.size()]
	return "Fama %d   ·   %d de %d" % valores


func _cumplir(travesura: DatosTravesura) -> void:
	var antes := progreso.fama
	var tenia_sueno := tiene_sueno()
	var ganada := progreso.cumplir(travesura)
	aviso.emit(travesura.nombre, "+%d de fama" % ganada)
	for accesorio in _accesorios:
		if antes < accesorio.fama and progreso.fama >= accesorio.fama:
			aviso.emit("¡%s!" % accesorio.nombre, "Te espera en el vestidor")
	if tiene_sueno() and not tenia_sueno:
		aviso.emit("Te dio sueño", "Buscá la luna: ahí está tu guarida")
	guardar()
