class_name EstadoHistoria
extends RefCounted
## Por donde va la historia. Es lo unico que se guarda: el resto sale de las misiones.

## Lugar en la lista de misiones. Mientras elige, todavia es la que acaba de terminar.
var mision := 0
var paso := 0
## Hay varias historias para seguir y todavia no fue a ninguna.
var eligiendo := false
## Claves de las misiones terminadas.
var hechas: Array[String] = []
## Lo que ya hizo en el paso de ahora: lugares marcados, trucos usados.
var marcados: Array[String] = []
## Lo que se fue ganando: mapa, refugio, equilibrio.
var ganado: Array[String] = []
## Lo que eligio, para que vuelva a aparecer despues: "regalo" -> "flor".
var elecciones: Dictionary[String, String] = {}


static func desde(datos: Dictionary) -> EstadoHistoria:
	var estado := EstadoHistoria.new()
	estado.mision = int(datos.get("mision", 0))
	estado.paso = int(datos.get("paso", 0))
	estado.eligiendo = bool(datos.get("eligiendo", false))
	for clave: String in datos.get("hechas", []):
		estado.hechas.append(clave)
	for lugar: String in datos.get("marcados", []):
		estado.marcados.append(lugar)
	for cosa: String in datos.get("ganado", []):
		estado.ganado.append(cosa)
	var elegido: Dictionary = datos.get("elecciones", {})
	for clave: String in elegido:
		estado.elecciones[clave] = str(elegido[clave])
	return estado


func a_datos() -> Dictionary:
	return {
		"mision": mision,
		"paso": paso,
		"eligiendo": eligiendo,
		"hechas": hechas,
		"marcados": marcados,
		"ganado": ganado,
		"elecciones": elecciones,
	}


func empezada() -> bool:
	return mision > 0 or paso > 0


func tiene(cosa: String) -> bool:
	return cosa in ganado


func marcar(lugar: String) -> void:
	marcados.append(lugar)


## Pasa a lo que sigue. Devuelve si con eso termino la mision.
func avanzar(cuantos_pasos: int) -> bool:
	marcados.clear()
	paso += 1
	return paso >= cuantos_pasos


func terminar(clave: String) -> void:
	if not clave in hechas:
		hechas.append(clave)
	paso = 0
	marcados.clear()


## Cambia "regalo_{regalo}" por "regalo_flor".
func completar(texto: String) -> String:
	for clave in elecciones:
		texto = texto.replace("{%s}" % clave, elecciones[clave])
	return texto


## Una orden puede empezar con "si bombo=amigo" o "si hecha=mellizos": vale solo en ese caso.
## Devuelve la orden sin la condicion, o vacia si no corresponde.
func cumple(orden: PackedStringArray) -> PackedStringArray:
	if orden[0] != "si":
		return orden
	var clave := orden[1].get_slice("=", 0)
	var valor := orden[1].get_slice("=", 1)
	var elegido: String = elecciones.get(clave, "")
	var vale := valor in hechas if clave == "hecha" else elegido == valor
	return orden.slice(2) if vale else PackedStringArray()
