class_name Simulacion
extends Node3D
## El juego sin pantalla: una zona, sus gatos y el orden de cada paso. La usan igual la
## partida, las pruebas, el repetidor de informes y, mas adelante, el celular anfitrion.

const RUTA_ZONA := "res://mundo/zonas/%s.tscn"

var zona: Zona
var paso_actual := 0
var _gatos: Array[Gato] = []


func cargar_zona(nombre: String) -> void:
	usar_zona(load(RUTA_ZONA % nombre).instantiate())


func usar_zona(nueva: Zona) -> void:
	zona = nueva
	add_child(zona)


func agregar_gato(fuente: FuenteIntencion) -> Gato:
	var gato := Gato.new(Catalogo.movimientos["gato"], Catalogo.acciones)
	gato.numero = _gatos.size() + 1
	gato.fuente = fuente
	add_child(gato)
	_gatos.append(gato)
	llevar_al_inicio(gato)
	return gato


func llevar_al_inicio(gato: Gato) -> void:
	var inicio := zona.punto_inicial()
	var foto := FotoActor.new()
	foto.posicion = inicio.origin
	foto.rumbo = inicio.basis.get_euler().y
	gato.restaurar(foto)


func paso(delta: float) -> Array[FotoActor]:
	paso_actual += 1
	var fotos: Array[FotoActor] = []
	for gato in _gatos:
		gato.paso(delta)
		if zona.esta_en_el_agua(gato.global_position):
			llevar_al_inicio(gato)
		fotos.append(gato.foto(paso_actual))
	return fotos
