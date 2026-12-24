class_name FuenteIntencion
extends RefCounted
## Contrato: de donde salen las intenciones de un actor. Una vez por paso se llama a `leer`.


func leer() -> Intencion:
	return Intencion.crear(Vector3.ZERO)
