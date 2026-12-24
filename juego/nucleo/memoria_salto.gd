class_name MemoriaSalto
extends RefCounted
## Dos ayudas invisibles para que el salto responda siempre:
## saltar un instante despues del borde, y recordar un toque hecho justo antes de caer.

var _desde_suelo := INF
var _desde_pedido := INF
var _ajustes: AjustesMovimiento


func _init(ajustes: AjustesMovimiento) -> void:
	_ajustes = ajustes


func anotar(pidio: bool, en_suelo: bool, delta: float) -> void:
	_desde_suelo = 0.0 if en_suelo else _desde_suelo + delta
	_desde_pedido = 0.0 if pidio else _desde_pedido + delta


func debe_saltar() -> bool:
	return _desde_suelo <= _ajustes.perdon_borde and _desde_pedido <= _ajustes.salto_anticipado


func gastar() -> void:
	_desde_suelo = INF
	_desde_pedido = INF
