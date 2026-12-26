class_name Progreso
extends RefCounted
## Lo que el jugador lleva hecho en una vida: travesuras, fama y lo que se fue ganando.

const FAMA_REPETIDA := 0.2
const FAMA_RECUERDO := 5

var fama := 0
## Cuantas veces cumplio cada travesura.
var travesuras: Dictionary[String, int] = {}
var pelaje := ""
var accesorio := ""
## Suenos ya vistos: la historia avanza de a uno.
var suenos := 0
## Vecinos que ya le contaron su recuerdo.
var recuerdos: Array[String] = []
## Prendas escondidas que ya encontro.
var hallazgos: Array[String] = []
var atrapado := 0
var historia := EstadoHistoria.new()


static func desde(datos: Dictionary) -> Progreso:
	var nuevo := Progreso.new()
	nuevo.fama = int(datos.get("fama", 0))
	nuevo.pelaje = str(datos.get("pelaje", ""))
	nuevo.accesorio = str(datos.get("accesorio", ""))
	nuevo.suenos = int(datos.get("suenos", 0))
	nuevo.atrapado = int(datos.get("atrapado", 0))
	nuevo.historia = EstadoHistoria.desde(datos.get("historia", {}))
	for clave: String in datos.get("recuerdos", []):
		nuevo.recuerdos.append(clave)
	for clave: String in datos.get("hallazgos", []):
		nuevo.hallazgos.append(clave)
	var hechas: Dictionary = datos.get("travesuras", {})
	for clave: String in hechas:
		nuevo.travesuras[clave] = int(hechas[clave])
	return nuevo


func a_datos() -> Dictionary:
	return {
		"fama": fama,
		"travesuras": travesuras,
		"pelaje": pelaje,
		"accesorio": accesorio,
		"suenos": suenos,
		"recuerdos": recuerdos,
		"hallazgos": hallazgos,
		"atrapado": atrapado,
		"historia": historia.a_datos(),
	}


## La primera vez vale entera; repetirla da un poco, para que siga siendo divertido.
## Devuelve la fama ganada.
func cumplir(travesura: DatosTravesura) -> int:
	var primera := not travesuras.has(travesura.clave)
	travesuras[travesura.clave] = travesuras.get(travesura.clave, 0) + 1
	var ganada := travesura.fama
	if not primera:
		ganada = maxi(roundi(travesura.fama * FAMA_REPETIDA), 1)
	fama += ganada
	return ganada


## Anota que alguien le conto algo. Devuelve si era la primera vez.
func recordar(vecino: String) -> bool:
	if vecino in recuerdos:
		return false
	recuerdos.append(vecino)
	fama += FAMA_RECUERDO
	return true


## Devuelve si era la primera vez.
func hallar(prenda: String) -> bool:
	if prenda in hallazgos:
		return false
	hallazgos.append(prenda)
	return true


## Si ya se gano esa prenda: con fama, o porque la encontro.
func tiene_prenda(clave: String, datos: DatosAccesorio) -> bool:
	return clave in hallazgos or (not datos.escondido and fama >= datos.fama)


func distintas() -> int:
	return travesuras.size()
