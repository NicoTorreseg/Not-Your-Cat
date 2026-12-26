class_name PantallaHistoria
extends Control
## Lo que la historia dibuja encima del juego: que hay que hacer, el mapa, las conversaciones y el
## nombre de cada parte.

signal habla(quien: String)
signal termino_dialogo
signal termino_titulo

const DURA_TITULO := 3.4
## Debajo de los avisos y arriba del gato.
const ALTO_MEDIDORES := 92.0
## Lo que tarda en oscurecerse, y en volver, antes de una conversacion.
const PARPADEO := 0.16
## Cuanto crece el contador al sumar uno.
const FESTEJO := 1.35

var titulando := false
var _dialogo := CuadroDialogo.new()
var _mapa := Minimapa.new()
var _cartel := Estilo.texto_sobre_juego(21)
var _distancia := Estilo.texto_sobre_juego(20)
var _titulo := Estilo.texto_sobre_juego(64)
var _columna := VBoxContainer.new()
var _telon := ColorRect.new()
var _por_titular: Array[Array] = []
var _con_mapa := false
var _pestillo := MedidorPestillo.new()
var _sueno := MedidorSueno.new()
var _parpados: Array[ColorRect] = []
var _hechos := 0
var _contador := Estilo.texto_sobre_juego(26)
var _marco := PanelContainer.new()


func _init() -> void:
	theme = Estilo.tema()
	mouse_filter = MOUSE_FILTER_IGNORE
	_columna.mouse_filter = MOUSE_FILTER_IGNORE
	_columna.add_theme_constant_override("separation", 8)
	_cartel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cartel.custom_minimum_size.x = 258
	_marco.add_child(_contador)
	_marco.mouse_filter = MOUSE_FILTER_IGNORE
	_marco.size_flags_horizontal = SIZE_SHRINK_BEGIN
	_marco.add_theme_stylebox_override("panel", _borde(Estilo.PAPEL, 2))
	for pieza: Control in [_cartel, _marco, _distancia]:
		_columna.add_child(pieza)
	add_child(_columna)
	add_child(_mapa)
	# A la derecha de los botones; el mapa, abajo de ellos.
	_columna.position = Vector2(324, 20)
	_mapa.position = Vector2(36, 176)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.modulate.a = 0.0
	_telon.color = Color(0.03, 0.02, 0.05, 0.0)
	_telon.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_pestillo)
	add_child(_sueno)
	add_child(_telon)
	add_child(_titulo)
	add_child(_dialogo)
	_dialogo.habla.connect(habla.emit)
	_dialogo.termino.connect(termino_dialogo.emit)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_telon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_titulo.set_anchors_and_offsets_preset(PRESET_CENTER)
	_titulo.grow_horizontal = GROW_DIRECTION_BOTH
	_titulo.grow_vertical = GROW_DIRECTION_BOTH
	for medidor: Control in [_pestillo, _sueno]:
		medidor.set_anchors_and_offsets_preset(PRESET_CENTER_TOP, PRESET_MODE_MINSIZE)
		medidor.position.y += ALTO_MEDIDORES


func conocer(plano: PackedFloat32Array) -> void:
	_mapa.conocer(plano)


func conversar(dialogo: DatosDialogo) -> void:
	_columna.hide()
	_mapa.hide()
	_dialogo.empezar(dialogo)


## Lo que hay que hacer ahora. Vacio si no hay nada.
func pedir(cartel: String, hechos := 0, total := 0) -> void:
	_columna.show()
	_cartel.text = tr(cartel)
	_marco.visible = total > 1
	_contador.text = tr("mision.cuenta") % [hechos, total]
	if hechos > _hechos and _marco.visible:
		_festejar()
	_hechos = hechos


## Uno mas: el contador salta y el borde se enciende.
func _festejar() -> void:
	_marco.pivot_offset = _marco.size * 0.5
	_marco.add_theme_stylebox_override("panel", _borde(Estilo.ACENTO, 6))
	_marco.scale = Vector2.ONE * FESTEJO
	var salto := create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	salto.tween_property(_marco, "scale", Vector2.ONE, 0.9)
	salto.tween_interval(0.8)
	salto.tween_callback(_marco.add_theme_stylebox_override.bind("panel", _borde(Estilo.PAPEL, 2)))


func _borde(color: Color, ancho: int) -> StyleBoxFlat:
	var caja := Estilo.caja(Estilo.NOCHE, 8)
	caja.border_color = color
	caja.set_border_width_all(ancho)
	return caja


## Un parpadeo a oscuras. Lo que se cambie mientras tanto no se ve.
func oscurecer(si: bool) -> void:
	var animacion := create_tween()
	animacion.tween_property(_telon, "color:a", 1.0 if si else 0.0, PARPADEO)
	await animacion.finished


## El nombre de una parte. A oscuras, tapa todo: pasa el tiempo.
func titular(texto: String, a_oscuras := false) -> void:
	_por_titular.append([texto, a_oscuras])
	if not titulando:
		_mostrar_titulo()


func _mostrar_titulo() -> void:
	titulando = not _por_titular.is_empty()
	if not titulando:
		termino_titulo.emit()
		return
	var proximo: Array = _por_titular.pop_front()
	_titulo.text = proximo[0]
	var animacion := create_tween()
	if proximo[1]:
		animacion.tween_property(_telon, "color:a", 1.0, 0.7)
	animacion.tween_property(_titulo, "modulate:a", 1.0, 0.6)
	animacion.tween_interval(DURA_TITULO)
	animacion.tween_property(_titulo, "modulate:a", 0.0, 0.8)
	if proximo[1]:
		animacion.tween_property(_telon, "color:a", 0.0, 0.9)
	animacion.tween_callback(_mostrar_titulo)


## Despierta: los parpados se abren, se cierran una vez y se abren del todo. Se puede jugar igual.
func abrir_los_ojos() -> void:
	for lado in 2:
		var parpado := ColorRect.new()
		parpado.color = Color(0.03, 0.02, 0.05)
		parpado.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(parpado)
		_parpados.append(parpado)
	var animacion := create_tween()
	animacion.tween_method(_abrir, 0.0, 0.0, 0.25)
	animacion.tween_method(_abrir, 0.0, 0.45, 0.7).set_trans(Tween.TRANS_SINE)
	animacion.tween_method(_abrir, 0.45, 0.05, 0.3).set_trans(Tween.TRANS_SINE)
	animacion.tween_method(_abrir, 0.05, 1.0, 0.9).set_trans(Tween.TRANS_SINE)


func _abrir(cuanto: float) -> void:
	var medio := size.y * 0.5
	var tapa := medio * (1.0 - cuanto)
	for lado in 2:
		_parpados[lado].size = Vector2(size.x, tapa)
		_parpados[lado].position = Vector2(0, 0.0 if lado == 0 else size.y - tapa)


## Lo que se mide mientras se hace: las trabas de una puerta, o cuanto falta para despertar a
## alguien.
func medir(pestillo: Pestillo, alerta: float) -> void:
	_pestillo.mostrar(pestillo, get_physics_process_delta_time())
	_sueno.mostrar(alerta)


func dar_mapa(si: bool) -> void:
	_con_mapa = si


func actualizar(propia: FotoActor, cuadro: Cuadro, metas: Array[Vector3]) -> void:
	_mapa.visible = _con_mapa and _columna.visible
	if _con_mapa:
		_mapa.mostrar(propia, cuadro, metas)
	_distancia.visible = not metas.is_empty()
	if not metas.is_empty():
		_distancia.text = tr("mision.lejos") % roundi(propia.posicion.distance_to(metas[0]))
