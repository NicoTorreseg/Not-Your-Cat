class_name Medicion
extends Node
## Mide cuanto aguanta el celular: el mismo lugar con mas y mas gente y triangulos. Dura menos de
## un minuto y termina en una tabla. Con esos numeros se ajustan los limites de PLAN.md.

signal salio

const ACOMODARSE := 1.4
const MEDIR := 3.2
const VIDA := "japon"
## Nombre, calidad, modelo, cuantas personas y triangulos de relleno.
const PASOS: Array[Array] = [
	["medir.vacio", Tipos.Calidad.BAJA, "", 0, 0],
	["medir.cinco_pesadas", Tipos.Calidad.BAJA, "medicion/pesada", 5, 0],
	["medir.cinco_actuales", Tipos.Calidad.BAJA, "vecinos/duena", 5, 0],
	["medir.cinco_livianas", Tipos.Calidad.BAJA, "medicion/liviana", 5, 0],
	["medir.diez_actuales", Tipos.Calidad.BAJA, "vecinos/duena", 10, 0],
	["medir.relleno_100", Tipos.Calidad.BAJA, "", 0, 100_000],
	["medir.relleno_300", Tipos.Calidad.BAJA, "", 0, 300_000],
	["medir.vacio_media", Tipos.Calidad.MEDIA, "", 0, 0],
	["medir.vacio_alta", Tipos.Calidad.ALTA, "", 0, 0],
]

var _multitud := Multitud.new()
var _panel := PanelMedicion.new()
var _era_automatica := true


func _ready() -> void:
	_era_automatica = CalidadGrafica.automatica
	CalidadGrafica.automatica = false
	Engine.max_fps = 0
	_armar_lugar()
	var capa := CanvasLayer.new()
	add_child(capa)
	capa.add_child(_panel)
	_panel.cerrado.connect(salio.emit)
	for i in PASOS.size():
		_panel.avanzar(i + 1, PASOS.size(), PASOS[i][0])
		await _medir(PASOS[i])
	_panel.terminar(OS.get_model_name())


func _exit_tree() -> void:
	Engine.max_fps = CalidadGrafica.CUADROS_MAXIMOS
	CalidadGrafica.automatica = _era_automatica


func _armar_lugar() -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_zona(Catalogo.vidas[VIDA].zona)
	CalidadGrafica.cambio.connect(simulacion.zona.aplicar_calidad)
	var inicio := simulacion.zona.punto_inicial()
	var frente := -inicio.basis.z
	var camara := Camera3D.new()
	add_child(camara)
	camara.look_at_from_position(inicio.origin + Vector3.UP * 1.3, inicio.origin + frente * 4.0)
	camara.current = true
	add_child(_multitud)
	_multitud.global_position = inicio.origin + frente * 3.6
	_multitud.look_at(_multitud.global_position + frente)


func _medir(paso: Array) -> void:
	CalidadGrafica.aplicar(paso[1])
	if paso[3] > 0:
		_multitud.juntar(paso[2], paso[3])
	_multitud.rellenar(paso[4])
	await get_tree().create_timer(ACOMODARSE).timeout
	CalidadGrafica.cuadros.vaciar()
	var sumas: Array[float] = [0.0, 0.0, 0.0]
	var cuadros := 0
	var hasta := Time.get_ticks_msec() + int(MEDIR * 1000)
	while Time.get_ticks_msec() < hasta:
		await get_tree().process_frame
		var ahora := CalidadGrafica.milisegundos()
		for i in sumas.size():
			sumas[i] += ahora[i]
		cuadros += 1
	var valores: Array[float] = [cuadros / MEDIR]
	for suma in sumas:
		valores.append(suma / maxi(cuadros, 1))
	_panel.anotar(paso[0], valores)
	_multitud.vaciar()
