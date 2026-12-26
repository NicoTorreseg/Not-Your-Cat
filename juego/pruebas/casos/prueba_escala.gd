extends Prueba
## La imagen se achica si el celular no llega, y no queda yendo y viniendo.


func prueba_baja_hasta_el_minimo_y_no_sigue() -> void:
	var regla := ReglaEscala.new()
	var escala := 0.6
	for i in 10:
		escala = regla.revisar(escala, 0.6, 25.0)
	verificar(is_equal_approx(escala, ReglaEscala.MINIMA), "quedo en %.2f" % escala)


func prueba_no_va_y_viene() -> void:
	var regla := ReglaEscala.new()
	var escala := regla.revisar(0.6, 0.6, 30.0)
	for i in 10:
		escala = regla.revisar(escala, 0.6, 60.0)
	verificar(escala < 0.6, "no vuelve a la que no aguanto: %.2f" % escala)


func prueba_si_anda_bien_no_toca_nada() -> void:
	iguales(ReglaEscala.new().revisar(0.6, 0.6, 60.0), 0.6, "sigue igual")
	iguales(ReglaEscala.new().revisar(0.6, 0.6, 45.0), 0.6, "y a 45 tambien")
