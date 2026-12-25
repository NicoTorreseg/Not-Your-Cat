class_name DatosTravesura
extends RefCounted
## Una travesura: que hecho la cumple, sobre que cosa y cuantas veces. Sale de
## datos/travesuras.json, asi que una nueva no necesita codigo.

const TIPOS: Dictionary[String, Hecho.Tipo] = {
	"golpe": Hecho.Tipo.GOLPE,
	"tirado": Hecho.Tipo.TIRADO,
	"al_agua": Hecho.Tipo.AL_AGUA,
	"robado": Hecho.Tipo.ROBADO,
	"rincon": Hecho.Tipo.RINCON,
	"durmio": Hecho.Tipo.DURMIO,
}

var clave: String
var nombre: String
var pista: String
var hecho: Hecho.Tipo
var sobre: StringName
var veces: int
var vecino: String
var fama: int


static func desde(nueva_clave: String, lector: LectorDatos) -> DatosTravesura:
	var datos := DatosTravesura.new()
	datos.clave = nueva_clave
	datos.nombre = "travesura.%s.nombre" % nueva_clave
	datos.pista = "travesura.%s.pista" % nueva_clave
	var tipo := lector.texto("hecho")
	if TIPOS.has(tipo):
		datos.hecho = TIPOS[tipo]
	else:
		lector.errores.append("travesura '%s': no existe el hecho '%s'" % [nueva_clave, tipo])
	datos.sobre = StringName(lector.texto("sobre"))
	datos.veces = roundi(lector.numero("veces", 1, 20))
	datos.vecino = lector.texto("vecino")
	datos.fama = roundi(lector.numero("fama", 1, 100))
	return datos
