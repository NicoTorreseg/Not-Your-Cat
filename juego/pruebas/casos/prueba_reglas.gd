extends Prueba
## Reglas del nucleo que no necesitan mundo.

const DELTA := 1.0 / 60.0


func prueba_gestos_segun_situacion() -> void:
	var suelo := Tipos.Movimiento.SUELO
	var trepar := Tipos.Movimiento.TREPAR
	var zarpazo := Tipos.Accion.ZARPAZO
	var lengua := Tipos.Accion.LENGUA
	verificar(ReglasAccion.puede(zarpazo, suelo, 3.0, true), "zarpazo corriendo con algo encima")
	verificar(not ReglasAccion.puede(zarpazo, trepar, 0.0, false), "zarpazo trepando")
	verificar(ReglasAccion.puede(lengua, suelo, 0.0, false), "lengua quieto")
	verificar(not ReglasAccion.puede(lengua, suelo, 0.0, true), "lengua con la boca ocupada")
	verificar(not ReglasAccion.puede(lengua, suelo, 1.0, false), "lengua caminando")
	verificar(not ReglasAccion.puede(Tipos.Accion.PEDIR, suelo, 1.0, false), "pedir caminando")
	var dos := Tipos.Boton.PEDIR | Tipos.Boton.ZARPAZO
	iguales(ReglasAccion.pedida(Intencion.crear(Vector3.ZERO, dos)), zarpazo, "gana el zarpazo")


func prueba_memoria_de_salto() -> void:
	var ajustes := Catalogo.movimientos["gato"]
	var memoria := MemoriaSalto.new(ajustes)
	memoria.anotar(false, true, DELTA)
	memoria.anotar(true, false, DELTA)
	verificar(memoria.debe_saltar(), "salta un instante despues del borde")
	memoria.gastar()
	verificar(not memoria.debe_saltar(), "no salta dos veces")
	memoria.anotar(true, false, DELTA)
	memoria.anotar(false, true, DELTA)
	verificar(memoria.debe_saltar(), "recuerda el toque antes de caer")
	for i in 30:
		memoria.anotar(false, true, DELTA)
	verificar(not memoria.debe_saltar(), "olvida un toque viejo")


func prueba_calidad_baja_y_no_vuelve() -> void:
	var regla := ReglaCalidad.new()
	var nivel := Tipos.Calidad.MEDIA
	nivel = regla.revisar(nivel, 20.0)
	iguales(nivel, Tipos.Calidad.MEDIA, "un bajon solo no cambia nada")
	nivel = regla.revisar(nivel, 20.0)
	iguales(nivel, Tipos.Calidad.BAJA, "dos bajones seguidos bajan")
	for i in 20:
		nivel = regla.revisar(nivel, 60.0)
	iguales(nivel, Tipos.Calidad.BAJA, "no vuelve al nivel que no aguanto")


func prueba_calidad_sube_si_sobra() -> void:
	var regla := ReglaCalidad.new()
	var nivel := Tipos.Calidad.MEDIA
	for i in ReglaCalidad.BUENAS_PARA_SUBIR:
		nivel = regla.revisar(nivel, 60.0)
	iguales(nivel, Tipos.Calidad.ALTA, "sube")


func prueba_direccion_segun_camara() -> void:
	var adelante := Vector2(0, -1)
	var derecho := CalculoMovimiento.segun_camara(adelante, 0.0)
	cerca(derecho.distance_to(Vector3(0, 0, -1)), 0.0, 0.001, "camara al norte")
	var girado := CalculoMovimiento.segun_camara(adelante, PI / 2.0)
	cerca(girado.distance_to(Vector3(-1, 0, 0)), 0.0, 0.001, "camara al oeste")


func prueba_cuadros_por_segundo() -> void:
	var cuadros := EstadisticaCuadros.new()
	for i in 90:
		cuadros.anotar(0.1 if i % 10 == 0 else 0.02)
	cerca(cuadros.promedio(), 90.0 / 2.52, 0.1, "promedio")
	cerca(cuadros.peor(), 10.0, 0.1, "peor")
