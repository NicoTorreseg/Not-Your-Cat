class_name EstadoHistoria
extends RefCounted
## Por donde va la historia. Es lo unico que se guarda: el resto sale de las misiones.

var mision := 0
var paso := 0
## Lugares ya marcados en el paso de ahora.
var marcados: Array[String] = []
## Lo que se fue ganando: mapa, refugio, equilibrio.
var ganado: Array[String] = []


static func desde(datos: Dictionary) -> EstadoHistoria:
	var estado := EstadoHistoria.new()
	estado.mision = int(datos.get("mision", 0))
	estado.paso = int(datos.get("paso", 0))
	for lugar: String in datos.get("marcados", []):
		estado.marcados.append(lugar)
	for cosa: String in datos.get("ganado", []):
		estado.ganado.append(cosa)
	return estado


func a_datos() -> Dictionary:
	return {"mision": mision, "paso": paso, "marcados": marcados, "ganado": ganado}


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
	if paso < cuantos_pasos:
		return false
	paso = 0
	mision += 1
	return true
