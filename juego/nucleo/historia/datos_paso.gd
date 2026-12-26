class_name DatosPaso
extends RefCounted
## Una cosa por hacer dentro de una mision. Sale de datos/misiones.json.

## LLEGAR a un lugar; HABLAR; MARCAR varios lugares con las unas, en cualquier orden; TRAER algo;
## DAR lo que se trajo, soltandolo delante de quien lo pidio.
enum Tipo { LLEGAR, HABLAR, MARCAR, TRAER, DAR }

const NOMBRES: Dictionary[String, Tipo] = {
	"llegar": Tipo.LLEGAR,
	"hablar": Tipo.HABLAR,
	"marcar": Tipo.MARCAR,
	"traer": Tipo.TRAER,
	"dar": Tipo.DAR,
}

## Clave del cartel que dice que hacer. Las conversaciones no tienen.
var cartel := ""
var tipo := Tipo.LLEGAR
var lugares: PackedStringArray
var radio := 0.0
var dialogo := ""
var objeto := &""
## Lo que hacen los demas al empezar: "banda corre", "hana va TechoKenji". Las cumple el Director.
var ordenes: Array[PackedStringArray] = []
## Donde se vuelve si lo atrapan o si se retoma la partida.
var desde := ""
var gana := ""
## Una flecha en ese lugar, para mostrar algo que se hace por primera vez.
var ayuda := ""


## La clave de lo que se le dice al jugador cuando gana algo.
static func aviso_de(cosa: String) -> String:
	return "historia.gano." + cosa


static func crear(mision: String, lector: LectorDatos) -> DatosPaso:
	var paso := DatosPaso.new()
	var tipo_escrito := lector.texto("tipo")
	if not NOMBRES.has(tipo_escrito):
		lector.errores.append("datos/misiones.json, '%s': tipo '%s'" % [mision, tipo_escrito])
		return paso
	paso.tipo = NOMBRES[tipo_escrito]
	paso.desde = lector.texto_opcional("desde", "")
	paso.gana = lector.texto_opcional("gana", "")
	paso.ayuda = lector.texto_opcional("ayuda", "")
	for orden in lector.textos("ordenes"):
		paso.ordenes.append(orden.split(" "))
	if paso.tipo == Tipo.HABLAR:
		paso.dialogo = lector.texto("dialogo")
		return paso
	paso.cartel = "mision.%s.%s" % [mision, lector.texto("clave")]
	paso.lugares = lector.textos("lugares")
	paso.radio = lector.numero("radio", 0.5, 10.0)
	paso.objeto = StringName(lector.texto_opcional("objeto", ""))
	return paso
