class_name Reglamento
extends RefCounted
## Que regla le toca a cada tipo de paso. Un tipo nuevo es una regla nueva y un renglon aca.

const REGLAS: Dictionary[DatosPaso.Tipo, GDScript] = {
	DatosPaso.Tipo.LLEGAR: preload("res://mundo/historia/reglas/regla_llegar.gd"),
	DatosPaso.Tipo.MARCAR: preload("res://mundo/historia/reglas/regla_marcar.gd"),
	DatosPaso.Tipo.TRAER: preload("res://mundo/historia/reglas/regla_traer.gd"),
	DatosPaso.Tipo.DAR: preload("res://mundo/historia/reglas/regla_dar.gd"),
	DatosPaso.Tipo.RECORRER: preload("res://mundo/historia/reglas/regla_recorrer.gd"),
	DatosPaso.Tipo.DISTRAER: preload("res://mundo/historia/reglas/regla_distraer.gd"),
	DatosPaso.Tipo.ABRIR: preload("res://mundo/historia/reglas/regla_abrir.gd"),
	DatosPaso.Tipo.SIGILO: preload("res://mundo/historia/reglas/regla_sigilo.gd"),
	DatosPaso.Tipo.PEDIR: preload("res://mundo/historia/reglas/regla_pedir.gd"),
	DatosPaso.Tipo.LOGRAR: preload("res://mundo/historia/reglas/regla_lograr.gd"),
	DatosPaso.Tipo.DECIDIR: preload("res://mundo/historia/reglas/regla_decidir.gd"),
	DatosPaso.Tipo.DUELO: preload("res://mundo/historia/reglas/regla_duelo.gd"),
}


static func para(paso: DatosPaso, zona: Zona, estado: EstadoHistoria) -> ReglaPaso:
	return REGLAS[paso.tipo].new(paso, zona, estado)
