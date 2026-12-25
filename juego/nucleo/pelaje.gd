class_name Pelaje
extends RefCounted
## Colores de un gato. Sale de datos/pelajes.json: un gato nuevo es un bloque nuevo ahi.

const COLORES: Array[String] = ["base", "rayas", "blanco", "piel", "mancha_a", "mancha_b"]
const FUERZAS: Array[String] = ["fuerza_rayas", "fuerza_blanco", "umbral_a", "umbral_b"]
const MASCARAS_COMUNES := "gato_mascaras.png"

var nombre: String
## Valores para el sombreador, con el mismo nombre que tienen ahi.
var parametros: Dictionary[String, Variant] = {}
var ojos: Color
## Dibujo de manchas propio, si lo tiene.
var mascaras: String


static func desde(clave_pelaje: String, lector: LectorDatos) -> Pelaje:
	var pelaje := Pelaje.new()
	pelaje.nombre = "pelaje." + clave_pelaje
	pelaje.ojos = lector.color("ojos")
	pelaje.mascaras = lector.texto_opcional("mascaras", MASCARAS_COMUNES)
	for clave in COLORES:
		pelaje.parametros[clave] = lector.color(clave)
	for clave in FUERZAS:
		pelaje.parametros[clave] = lector.numero(clave, 0.0, 2.0)
	pelaje.parametros["nariz"] = Color(lector.texto_opcional("nariz", lector.texto("piel")))
	return pelaje
