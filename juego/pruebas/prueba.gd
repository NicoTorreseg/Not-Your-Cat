class_name Prueba
extends Node
## Base de los casos de prueba. Cada metodo que empieza con `prueba_` se corre solo.

var fallas := PackedStringArray()
var revisiones := 0


func verificar(condicion: bool, mensaje: String) -> void:
	revisiones += 1
	if not condicion:
		fallas.append(mensaje)


func iguales(obtenido: Variant, esperado: Variant, mensaje: String) -> void:
	verificar(obtenido == esperado, "%s: %s en vez de %s" % [mensaje, obtenido, esperado])


func cerca(obtenido: float, esperado: float, margen: float, mensaje: String) -> void:
	var bien := absf(obtenido - esperado) <= margen
	verificar(bien, "%s: %.3f en vez de %.3f" % [mensaje, obtenido, esperado])
