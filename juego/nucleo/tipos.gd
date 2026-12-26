class_name Tipos
extends RefCounted
## Nombres que comparten todas las capas. El orden de cada lista viaja en grabaciones y red:
## agregar siempre al final.

enum Clase { GATO, VECINO, PERRO, VEHICULO }
## TREPAR es subirse a un borde; PARED, ir por una pared con las unas clavadas.
enum Movimiento { SUELO, AIRE, TREPAR, ATRAPADO, PARED }
enum Accion { NINGUNA, ZARPAZO, LENGUA, MAULLIDO, DORMIR, PEDIR, BESO }
enum Boton {
	SALTAR = 1,
	SALTO_SOSTENIDO = 2,
	ZARPAZO = 4,
	LENGUA = 8,
	USAR = 16,
	MAULLIDO = 32,
	GUARIDA = 64,
	PEDIR = 128,
	## Mientras se mantiene apretado.
	AGARRARSE = 256,
}
enum Animo { TRANQUILO, CURIOSO, ENOJADO, PERSIGUIENDO, CANSADO, ENCARINADO }
## Que esta haciendo un perro, y como se lo ve cuando no corre.
enum Conducta { PATRULLA, RASTREA, PERSIGUE, ESPERA, CANSADO, ACTUA }
enum Pose {
	NADA,
	OLFATEA,
	LADRA,
	GRUNE,
	PARED,
	JADEA,
	FELIZ,
	SENTADO,
	ECHADO,
	DORMIDO,
	RENDIDO,
	SACUDE,
}
## Que haria ahora el boton de usar.
enum Uso { NADA, TOMAR, SOLTAR, DORMIR, AGARRARSE, DAR }
## Lo que un gato muestra ademas de moverse.
enum Aspecto { NADA, ESCONDIDO, AGAZAPADO }
enum Calidad { BAJA, MEDIA, ALTA }
## Capas de choque. CAMARA es lo que le tapa la vista: paredes y techos, no postes.
enum Capa {
	MUNDO = 1,
	ACTORES = 2,
	CAMARA = 4,
	OBJETOS = 8,
	RINCONES = 16,
	VECINOS = 32,
	VEHICULOS = 64,
}

const ACCIONES: Dictionary[String, Accion] = {
	"zarpazo": Accion.ZARPAZO,
	"lengua": Accion.LENGUA,
	"maullido": Accion.MAULLIDO,
	"dormir": Accion.DORMIR,
	"pedir": Accion.PEDIR,
	"beso": Accion.BESO,
}
