class_name DatosPaso
extends RefCounted
## Una cosa por hacer dentro de una mision. Sale de datos/misiones.json. Que significa cumplirla lo
## sabe la ReglaPaso de ese tipo, en mundo/historia/reglas.

enum Tipo {
	## Ir a un lugar.
	LLEGAR,
	HABLAR,
	## Darle un zarpazo a varios lugares, en cualquier orden.
	MARCAR,
	## Llevar un objeto en la boca. Si hay varios, vale cualquiera.
	TRAER,
	## Soltar lo que se trajo delante de quien lo pidio.
	DAR,
	## Pasar por varios lugares en orden.
	RECORRER,
	## Tirar cosas para que alguien corra hacia el ruido.
	DISTRAER,
	## Destrabar pestillos con la una, en el momento justo.
	ABRIR,
	## Llegar sin despertar a quien duerme.
	SIGILO,
	## Hacer ojitos cuando te miran.
	PEDIR,
	## Que pase algo en el mundo, tantas veces.
	LOGRAR,
	## Elegir haciendo: quedarse o irse.
	DECIDIR,
	## Activar trampas cuando el rival esta justo abajo.
	DUELO,
}

const NOMBRES: Dictionary[String, Tipo] = {
	"llegar": Tipo.LLEGAR,
	"hablar": Tipo.HABLAR,
	"marcar": Tipo.MARCAR,
	"traer": Tipo.TRAER,
	"dar": Tipo.DAR,
	"recorrer": Tipo.RECORRER,
	"distraer": Tipo.DISTRAER,
	"abrir": Tipo.ABRIR,
	"sigilo": Tipo.SIGILO,
	"pedir": Tipo.PEDIR,
	"lograr": Tipo.LOGRAR,
	"decidir": Tipo.DECIDIR,
	"duelo": Tipo.DUELO,
}

## Clave del cartel que dice que hacer. Las conversaciones no tienen.
var cartel := ""
var tipo := Tipo.LLEGAR
var lugares: PackedStringArray
var radio := 0.0
var dialogo := ""
var objetos: PackedStringArray
## Lo que hacen los demas al empezar: "banda corre", "hana va TechoKenji". Las cumple el Director.
var ordenes: Array[PackedStringArray] = []
## Lo que hacen si sale mal: "bombo corre".
var si_falla: Array[PackedStringArray] = []
## A quienes se distrae, no hay que despertar, o hay que ganarles.
var quienes: PackedStringArray
var veces := 1
## Que tiene que pasar en el mundo, por su nombre en Hecho.Tipo.
var hecho := ""
## Con que nombre se guarda lo que eligio el jugador.
var elige := ""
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
	paso.ordenes = _separar(lector.textos("ordenes"))
	if paso.tipo == Tipo.HABLAR:
		paso.dialogo = lector.texto("dialogo")
		return paso
	paso.cartel = "mision.%s.%s" % [mision, lector.texto("clave")]
	paso.lugares = lector.textos("lugares")
	paso.radio = lector.numero("radio", 0.5, 10.0)
	paso.leer_lo_propio(lector)
	return paso


## Lo que usan solo algunos tipos.
func leer_lo_propio(lector: LectorDatos) -> void:
	objetos = lector.textos_opcional("objetos")
	quienes = lector.textos_opcional("quienes")
	si_falla = _separar(lector.textos_opcional("si_falla"))
	veces = roundi(lector.numero_opcional("veces", 1, 20, 1))
	hecho = lector.texto_opcional("hecho", "")
	elige = lector.texto_opcional("elige", "")


static func _separar(escritas: PackedStringArray) -> Array[PackedStringArray]:
	var lista: Array[PackedStringArray] = []
	for escrita in escritas:
		lista.append(escrita.split(" "))
	return lista
