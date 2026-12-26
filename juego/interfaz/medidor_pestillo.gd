class_name MedidorPestillo
extends Control
## Las trabas de una puerta: tres candados y una aguja que va y viene. Hay que pegar cuando pasa por
## la muesca.

const MEDIDA := Vector2(420, 96)
const BARRA := Rect2(10, 52, 400, 26)
const CANDADO := 15.0

var _pestillo: Pestillo
var _festejo := 0.0
var _abiertas := 0


func _init() -> void:
	custom_minimum_size = MEDIDA
	size = MEDIDA
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func mostrar(pestillo: Pestillo, delta: float) -> void:
	_pestillo = pestillo
	visible = pestillo != null
	if not visible:
		return
	if pestillo.abiertas != _abiertas:
		_abiertas = pestillo.abiertas
		_festejo = 1.0
	_festejo = maxf(_festejo - delta * 2.0, 0.0)
	queue_redraw()


func _draw() -> void:
	for i in Pestillo.TRABAS:
		var medio := Vector2(MEDIDA.x * 0.5 + (i - 1) * 56.0, 24.0)
		var abierta := i < _abiertas
		var crece := 1.0 + (0.5 * _festejo if i == _abiertas - 1 else 0.0)
		draw_circle(medio, CANDADO * crece + 3.0, Estilo.TINTA)
		draw_circle(medio, CANDADO * crece, Estilo.HECHO if abierta else Estilo.PAPEL)
	draw_style_box(Estilo.caja(Estilo.NOCHE, 0), BARRA)
	var ancho := _pestillo.muesca() * 2.0 * BARRA.size.x
	var desde := BARRA.position.x + _pestillo.centro() * BARRA.size.x - ancho * 0.5
	var muesca := Rect2(desde, BARRA.position.y + 3.0, ancho, BARRA.size.y - 6.0)
	draw_rect(muesca, Estilo.ACENTO if _pestillo.en_la_muesca() else Estilo.HECHO)
	var x := BARRA.position.x + _pestillo.aguja() * BARRA.size.x
	draw_line(Vector2(x, BARRA.position.y - 7), Vector2(x, BARRA.end.y + 7), Estilo.TINTA, 9.0)
	draw_line(Vector2(x, BARRA.position.y - 5), Vector2(x, BARRA.end.y + 5), Estilo.PAPEL, 5.0)
