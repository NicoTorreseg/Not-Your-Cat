class_name Cuaderno
extends RefCounted
## Anota lo que el jugador va logrando y lo guarda en el momento.

signal aviso(titulo: String, detalle: String)

var progreso: Progreso
var _clave_vida: String
var _travesuras: Array[DatosTravesura]


func _init(clave_vida: String, llevado: Progreso, travesuras: Array[DatosTravesura]) -> void:
	_clave_vida = clave_vida
	progreso = llevado
	_travesuras = travesuras


## Las travesuras valen para todos los que estan jugando; que te atrapen, solo para vos.
func anotar(hecho: Hecho, numero_propio: int) -> void:
	if hecho.tipo == Hecho.Tipo.TRAVESURA:
		for travesura in _travesuras:
			if travesura.clave == String(hecho.que):
				var ganada := progreso.cumplir(travesura)
				aviso.emit(travesura.nombre, "+%d de fama" % ganada)
				guardar()
	elif hecho.tipo == Hecho.Tipo.ATRAPADO and hecho.quien == numero_propio:
		progreso.atrapado += 1
		aviso.emit("¡Te atraparon!", "Despertás en tu guarida")


func clave_vida() -> String:
	return _clave_vida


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
	Guardado.guardar(_clave_vida, progreso)


func resumen() -> String:
	var valores := [progreso.fama, progreso.distintas(), _travesuras.size()]
	return "Fama %d   ·   %d de %d" % valores
