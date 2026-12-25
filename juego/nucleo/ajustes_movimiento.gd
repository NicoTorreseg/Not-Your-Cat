class_name AjustesMovimiento
extends RefCounted
## Numeros que definen como se siente moverse. Salen de datos/movimiento.json.
## Metros, segundos y, para los giros, radianes por segundo.

var velocidad_caminar: float
var velocidad_correr: float
var aceleracion: float
var frenado: float
var aceleracion_aire: float
var giro: float
var giro_aire: float
var altura_salto: float
var gravedad: float
var gravedad_caida: float
var velocidad_caida_maxima: float
var corte_salto: float
var perdon_borde: float
var salto_anticipado: float
var altura_escalon: float
var alcance_trepar: float
var velocidad_trepar: float
var duracion_trepar_minima: float
## Por una pared: subida, costado y cuantos metros aguantan las unas.
var velocidad_pared: float
var velocidad_pared_costado: float
var metros_unas: float


static func desde(lector: LectorDatos) -> AjustesMovimiento:
	var a := AjustesMovimiento.new()
	a.velocidad_caminar = lector.numero("velocidad_caminar", 0.1, 3.0)
	a.velocidad_correr = lector.numero("velocidad_correr", 0.5, 10.0)
	a.aceleracion = lector.numero("aceleracion", 1.0, 100.0)
	a.frenado = lector.numero("frenado", 1.0, 100.0)
	a.aceleracion_aire = lector.numero("aceleracion_aire", 0.0, 100.0)
	a.giro = lector.numero("giro", 1.0, 40.0)
	a.giro_aire = lector.numero("giro_aire", 0.0, 40.0)
	a.altura_salto = lector.numero("altura_salto", 0.1, 5.0)
	a.gravedad = lector.numero("gravedad", 1.0, 60.0)
	a.gravedad_caida = lector.numero("gravedad_caida", 1.0, 60.0)
	a.velocidad_caida_maxima = lector.numero("velocidad_caida_maxima", 1.0, 40.0)
	a.corte_salto = lector.numero("corte_salto", 0.0, 1.0)
	a.perdon_borde = lector.numero("perdon_borde", 0.0, 0.5)
	a.salto_anticipado = lector.numero("salto_anticipado", 0.0, 0.5)
	a.altura_escalon = lector.numero("altura_escalon", 0.0, 1.0)
	a.alcance_trepar = lector.numero("alcance_trepar", 0.0, 2.0)
	a.velocidad_trepar = lector.numero("velocidad_trepar", 0.2, 10.0)
	a.duracion_trepar_minima = lector.numero("duracion_trepar_minima", 0.05, 1.0)
	a.velocidad_pared = lector.numero("velocidad_pared", 0.2, 5.0)
	a.velocidad_pared_costado = lector.numero("velocidad_pared_costado", 0.1, 5.0)
	a.metros_unas = lector.numero("metros_unas", 1.0, 30.0)
	return a
