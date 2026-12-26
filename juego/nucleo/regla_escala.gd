class_name ReglaEscala
extends RefCounted
## Cuando ya esta en calidad baja y ni asi alcanza, achica un poco la imagen del mundo; los
## botones y los textos no cambian. Si sobra, la devuelve de a poco.

const FPS_BAJO := 38.0
const FPS_COMODO := 54.0
const MINIMA := 0.44
const BAJA_DE_A := 0.06
const SUBE_DE_A := 0.03

var _techo := 1.0


## La escala que conviene ahora. `plena` es la que le toca a ese nivel.
func revisar(escala: float, plena: float, fps: float) -> float:
	if fps < FPS_BAJO:
		# No vuelve a probar la que recien no aguanto.
		_techo = maxf(escala - SUBE_DE_A, MINIMA)
		return maxf(escala - BAJA_DE_A, MINIMA)
	if fps > FPS_COMODO:
		return maxf(escala, minf(escala + SUBE_DE_A, minf(plena, _techo)))
	return escala
