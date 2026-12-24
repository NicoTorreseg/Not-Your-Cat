class_name Partida
extends Node
## Conecta las piezas: controles, simulacion, vista, camara y menu. No tiene reglas del juego.

const SEGUNDOS_ENTRE_MEDIDAS := 0.5

var _vida: DatosVida
var _fuente := FuenteJugador.new()
var _simulacion := Simulacion.new()
var _grabacion := Grabacion.new()
var _camara := CamaraSeguimiento.new()
var _menu := MenuPrueba.new()
var _gato: Gato
var _vista: VistaGato
var _foto := FotoActor.new()
var _pelaje: String
var _desde_medidas := 0.0


func _ready() -> void:
	_vida = Catalogo.vidas.values()[0]
	add_child(_simulacion)
	_simulacion.cargar_zona(_vida.zona)
	_gato = _simulacion.agregar_gato(_fuente)
	_vista = VistaGato.new(Catalogo.acciones)
	add_child(_vista)
	_vestir(_vida.pelaje)
	add_child(_camara)
	_foto = _gato.foto(0)
	_camara.ubicar(_foto.posicion, _foto.rumbo)
	_armar_interfaz()
	CalidadGrafica.cambio.connect(_simulacion.zona.aplicar_calidad)
	_simulacion.zona.aplicar_calidad(CalidadGrafica.actual())


func _physics_process(delta: float) -> void:
	_fuente.rumbo_camara = _camara.rumbo()
	_foto = _simulacion.paso(delta)[0]
	_grabacion.anotar(_gato.intencion, _foto)
	_vista.mostrar(_foto, delta)


func _process(delta: float) -> void:
	var lugar := _vista.get_global_transform_interpolated().origin
	_camara.seguir(lugar, _foto.velocidad, delta)
	_desde_medidas += delta
	if _desde_medidas > SEGUNDOS_ENTRE_MEDIDAS:
		_desde_medidas = 0.0
		_menu.mostrar_medidas(_texto_medidas())


func _armar_interfaz() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var controles := ControlesTactiles.new()
	controles.arrastre_camara.connect(_camara.girar)
	capa.add_child(controles)
	capa.add_child(_menu)
	_menu.algo_anda_mal.connect(_guardar_informe)
	_menu.otro_pelaje.connect(_otro_pelaje)
	_menu.otra_calidad.connect(CalidadGrafica.rotar)
	_menu.volver_al_inicio.connect(_volver_al_inicio)


func _volver_al_inicio() -> void:
	_simulacion.llevar_al_inicio(_gato)
	# La grabacion no sabe de traslados a mano: empieza de nuevo.
	_grabacion = Grabacion.new()


func _vestir(nombre: String) -> void:
	_pelaje = nombre
	_vista.vestir(Catalogo.pelajes[nombre])


func _otro_pelaje() -> void:
	var nombres := Catalogo.pelajes.keys()
	_vestir(nombres[(nombres.find(_pelaje) + 1) % nombres.size()])
	_menu.avisar(Catalogo.pelajes[_pelaje].nombre)


func _guardar_informe() -> void:
	var datos := {
		"zona": _vida.zona,
		"pelaje": _pelaje,
		"paso": _foto.paso,
		"calidad": CalidadGrafica.nombre(),
		"fps_promedio": CalidadGrafica.cuadros.promedio(),
		"fps_peor": CalidadGrafica.cuadros.peor(),
		"grabacion": _grabacion.exportar(),
	}
	var ruta := Informe.guardar(get_viewport().get_texture().get_image(), datos)
	var lugar := "%s\nen %s" % [ruta.get_file(), ruta.get_base_dir()]
	_menu.avisar("No se pudo guardar el informe" if ruta.is_empty() else "Guardado: " + lugar)


func _texto_medidas() -> String:
	var cuadros := CalidadGrafica.cuadros
	var version: String = ProjectSettings.get_setting("application/config/version")
	var valores := [version, cuadros.promedio(), cuadros.peor(), CalidadGrafica.nombre()]
	return "v%s\n%.0f fps (peor %.0f)\nCalidad %s" % valores
