class_name MedidorUnas
extends Control
## Cuatro unas que se van gastando. Solo se ven mientras el gato esta agarrado de una pared.

const UNAS := 4
const ANCHO := 26.0
const ALTO := 40.0
const POCAS := 0.25
const TITILA := 9.0

var _parte := 1.0
var _tiempo := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(UNAS * ANCHO, ALTO)
	size = custom_minimum_size
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func mostrar(foto: FotoActor) -> void:
	visible = foto.movimiento == Tipos.Movimiento.PARED or foto.estado == Tipos.Aspecto.AGAZAPADO
	if visible and not is_equal_approx(_parte, foto.avance_movimiento):
		_parte = foto.avance_movimiento
		queue_redraw()


func _process(delta: float) -> void:
	_tiempo += delta
	modulate.a = 0.6 + 0.4 * sin(_tiempo * TITILA) if _parte < POCAS else 1.0


func _draw() -> void:
	for i in UNAS:
		var llena := clampf(_parte * UNAS - i, 0.0, 1.0)
		var base := Vector2((i + 0.5) * ANCHO, 4.0)
		draw_colored_polygon(_una(base, 1.0, 3.0), Color(0.1, 0.08, 0.14, 0.75))
		if llena > 0.05:
			draw_colored_polygon(
				_una(base, llena, 0.0), Estilo.PAPEL if _parte > POCAS else Estilo.ACENTO
			)


## Una curva que termina en punta. `cuanto`: que parte del largo se ve.
func _una(base: Vector2, cuanto: float, borde: float) -> PackedVector2Array:
	var izquierda := PackedVector2Array()
	var derecha := PackedVector2Array()
	for i in 7:
		var t := i / 6.0 * cuanto
		var centro := base + Vector2(7.0 * t * t, (ALTO - 10.0) * t)
		var medio := 7.0 * (1.0 - t) + borde + 0.4
		izquierda.append(centro - Vector2(medio, borde if i == 0 else 0.0))
		derecha.append(centro + Vector2(medio, -borde if i == 0 else 0.0))
	derecha.reverse()
	izquierda.append_array(derecha)
	return izquierda
