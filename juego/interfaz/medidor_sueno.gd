class_name MedidorSueno
extends Control
## Cuanto falta para que se despierte el que duerme: un ojo que se va abriendo.

const MEDIDA := Vector2(120, 72)
const RADIO := 30.0
const CURVAS := 14

var _alerta := -1.0


func _init() -> void:
	custom_minimum_size = MEDIDA
	size = MEDIDA
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func mostrar(alerta: float) -> void:
	visible = alerta >= 0.0
	if visible and not is_equal_approx(alerta, _alerta):
		queue_redraw()
	_alerta = alerta


func _draw() -> void:
	var medio := MEDIDA * 0.5
	var abre := lerpf(2.0, RADIO * 0.8, _alerta)
	draw_colored_polygon(_ojo(medio, RADIO * 1.75, abre + 6.0), Estilo.TINTA)
	draw_colored_polygon(_ojo(medio, RADIO * 1.6, abre), Estilo.PAPEL)
	if _alerta > 0.06:
		var iris := minf(RADIO * 0.62, abre)
		draw_circle(medio, iris, Estilo.ACENTO.lerp(Color("d8432f"), _alerta))
		draw_circle(medio, iris * 0.45, Estilo.TINTA)


func _ojo(medio: Vector2, ancho: float, alto: float) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for lado: float in [-1.0, 1.0]:
		for i in CURVAS:
			var t := i / float(CURVAS)
			var x := lerpf(-ancho, ancho, t) * -lado
			puntos.append(medio + Vector2(x, lado * alto * sin(t * PI)))
	return puntos
