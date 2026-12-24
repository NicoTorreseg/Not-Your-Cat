class_name Tipos
extends RefCounted
## Nombres que comparten todas las capas. El orden de cada lista viaja en grabaciones y red:
## agregar siempre al final.

enum Movimiento { SUELO, AIRE, TREPAR }
enum Accion { NINGUNA, ZARPAZO, LENGUA }
enum Boton { SALTAR = 1, SALTO_SOSTENIDO = 2, ZARPAZO = 4, LENGUA = 8 }
enum Calidad { BAJA, MEDIA, ALTA }
## Capas de choque. CAMARA es lo que le tapa la vista: paredes y techos, no postes.
enum Capa { MUNDO = 1, ACTORES = 2, CAMARA = 4 }

const ACCIONES: Dictionary[String, Accion] = {
	"zarpazo": Accion.ZARPAZO,
	"lengua": Accion.LENGUA,
}
