extends Prueba
## Los archivos de datos/ y lo que se guarda, graba o manda por la red.


func prueba_catalogo_sin_errores() -> void:
	iguales(Array(Catalogo.errores), [], "errores en datos/")
	verificar(Catalogo.pelajes.has("luna"), "falta el pelaje de Luna")
	iguales(Catalogo.acciones.size(), Tipos.ACCIONES.size(), "acciones con datos")


func prueba_zonas_y_texturas_existen() -> void:
	for vida: DatosVida in Catalogo.vidas.values():
		verificar(ResourceLoader.exists(Simulacion.RUTA_ZONA % vida.zona), "falta " + vida.zona)
	for pelaje: Pelaje in Catalogo.pelajes.values():
		var ruta := VistaGato.CARPETA + pelaje.mascaras
		verificar(ResourceLoader.exists(ruta), "falta " + ruta)


func prueba_dato_malo_se_informa() -> void:
	var lector := LectorDatos.new({"giro": "rapido"}, "prueba.json, 'gato'")
	lector.numero("giro", 0.0, 1.0)
	lector.numero("altura", 0.0, 1.0)
	iguales(lector.errores.size(), 2, "errores juntados")
	verificar("'giro'" in lector.errores[0], "el error nombra el campo")


func prueba_intencion_ida_y_vuelta() -> void:
	var botones := Tipos.Boton.SALTAR | Tipos.Boton.LENGUA
	var hacia := Vector3(-0.3, 0, 0.6)
	var original := Intencion.crear(hacia, botones)
	var copia := Intencion.desde_bytes(original.a_bytes())
	iguales(copia.a_bytes(), original.a_bytes(), "bytes")
	iguales(copia.direccion, original.direccion, "direccion exacta")
	cerca(original.direccion.distance_to(hacia), 0.0, 0.005, "redondeo")
	verificar(copia.pide(Tipos.Boton.LENGUA), "boton pedido")
	verificar(not copia.pide(Tipos.Boton.ZARPAZO), "boton sin pedir")


func prueba_foto_ida_y_vuelta() -> void:
	var foto := FotoActor.new()
	foto.actor = 3
	foto.paso = 123456
	foto.posicion = Vector3(1.25, -2.5, 30.125)
	foto.velocidad = Vector3(0.5, -9.0, 2.75)
	foto.rumbo = -2.5
	foto.movimiento = Tipos.Movimiento.TREPAR
	foto.accion = Tipos.Accion.ZARPAZO
	foto.avance_accion = 0.4
	foto.carga = 700
	var copia := FotoActor.desde_bytes(foto.a_bytes())
	iguales(foto.a_bytes().size(), FotoActor.BYTES, "tamano")
	iguales(copia.a_bytes(), foto.a_bytes(), "bytes")
	iguales(copia.posicion, foto.posicion, "posicion")
	iguales(copia.paso, foto.paso, "paso")
	iguales(copia.carga, foto.carga, "carga")


func prueba_mezcla_de_fotos_gira_por_el_lado_corto() -> void:
	var antes := FotoActor.new()
	var despues := FotoActor.new()
	antes.rumbo = 3.0
	despues.rumbo = -3.0
	despues.posicion = Vector3(2, 0, 0)
	var medio := antes.mezclar(despues, 0.5)
	cerca(medio.posicion.x, 1.0, 0.001, "posicion")
	cerca(absf(wrapf(medio.rumbo, -PI, PI)), PI, 0.01, "rumbo")


func prueba_cada_movimiento_y_accion_tiene_animacion() -> void:
	var modelo := VistaGato.MODELO.instantiate()
	var animaciones: AnimationPlayer = modelo.find_child("AnimationPlayer", true, false)
	for nombre in AnimadorGato.POSTURAS:
		verificar(animaciones.has_animation(nombre), "falta la animacion " + nombre)
	for datos in Catalogo.acciones:
		verificar(animaciones.has_animation(datos.animacion), "falta " + datos.animacion)
	modelo.free()
