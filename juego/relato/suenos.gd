class_name Suenos
extends Node
## Dormir en la guarida: guarda la partida y, si hay fama suficiente, muestra el sueno que toca.

signal desperto
## Era el ultimo sueno de esta vida.
signal desperto_en_otra(clave_vida: String)

const CAMA_GUARIDA := &"guarida"

var sonando := false
var _cuaderno: Cuaderno
var _pantalla: PantallaJuego


func _init(cuaderno: Cuaderno, pantalla: PantallaJuego) -> void:
	_cuaderno = cuaderno
	_pantalla = pantalla


func dormir(donde: StringName) -> void:
	if donde != CAMA_GUARIDA or sonando:
		return
	_cuaderno.guardar()
	var sueno := _cuaderno.proximo_sueno()
	if sueno == null:
		_pantalla.avisar("aviso.dormiste", "aviso.dormiste.detalle")
		return
	sonando = true
	await _sonar(sueno)


func _sonar(sueno: DatosSueno) -> void:
	var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
	add_child(escena)
	await _pantalla.contar_sueno(sueno.titulo, sueno.lineas)
	var despierta_en := Catalogo.vidas[_cuaderno.clave_vida()].despierta_en
	if _cuaderno.sueno_visto() and Catalogo.vidas.has(despierta_en):
		desperto_en_otra.emit(despierta_en)
		return
	escena.queue_free()
	sonando = false
	desperto.emit()
