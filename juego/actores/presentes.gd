class_name Presentes
extends RefCounted
## Quienes estan en la zona y cuanto lugar ocupa cada uno. Lo comparten personas y perros para
## no llevarse puesto a nadie.

const RADIO_GATO := 0.16

var gatos: Array[Gato] = []
var _radios: Dictionary[CharacterBody3D, float] = {}


func entra(cuerpo: CharacterBody3D, radio: float) -> void:
	_radios[cuerpo] = radio


func entra_gato(gato: Gato) -> void:
	gatos.append(gato)
	entra(gato, RADIO_GATO)


func sale_gato(gato: Gato) -> void:
	gatos.erase(gato)
	_radios.erase(gato)


func cuerpos() -> Array[CharacterBody3D]:
	return _radios.keys()


func radio(cuerpo: CharacterBody3D) -> float:
	return _radios[cuerpo]


func gato_numero(cual: int) -> Gato:
	for gato in gatos:
		if gato.numero == cual:
			return gato
	return null
