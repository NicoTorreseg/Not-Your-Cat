"""La prueba de la prueba: se rompe un modelo sano de a una cosa por vez y el revisor tiene que notarlo."""
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import revisar_modelos as revisor
from glb import Modelo, matriz

PIDE = json.loads((Path(revisor.__file__).parent / "modelos.json").read_text(encoding="utf-8"))["personas"]
RUTA = revisor.PERSONAJES / "vecinos/pescador.glb"


class Roto(Modelo):
    """Un modelo al que se le puede torcer un hueso o mover entero en una animacion."""

    def __init__(self, tuerce=None, baja=None, corre=None):
        super().__init__(RUTA)
        self.tuerce, self.baja, self.corre = tuerce, baja or (lambda t: 0.0), corre

    def pose(self, animacion=None, momento=0.0):
        pose = super().pose(animacion, momento)
        if animacion is None:
            return pose
        if self.tuerce:
            hueso, grados = self.tuerce
            i, medio = self.nombre.index(hueso), np.radians(grados) / 2
            centro = pose[i][:3, 3].copy()
            giro = matriz([0, 0, 0], [np.sin(medio), 0, 0, np.cos(medio)], [1, 1, 1])
            for k in self._de(i):
                pose[k] = matriz(centro, [0, 0, 0, 1], [1, 1, 1]) @ giro @ matriz(-centro, [0, 0, 0, 1], [1, 1, 1]) @ pose[k]
        if self.corre:
            for k in self._de(self.nombre.index(self.corre)):
                pose[k] = matriz([0.6, 0, 0], [0, 0, 0, 1], [1, 1, 1]) @ pose[k]
        for m in pose:
            m[1, 3] += self.baja(momento / self.duracion(animacion))
        return pose

    def _de(self, i):
        return [i] + [k for h in self.nodos[i].get("children", []) for k in self._de(h)]


def malla_rota(cambio):
    modelo = Modelo(RUTA)
    cambio(modelo)
    return revisor.revisar_malla(modelo, PIDE)


def quieto(modelo, pide=PIDE, animacion="quieto"):
    return revisor.revisar_animacion(modelo, animacion, pide)


CASOS = {
    "pesa de mas": malla_rota(lambda m: setattr(m, "caras", np.concatenate([m.caras, m.caras]))),
    "puntos sueltos": malla_rota(lambda m: m.pesos.__imul__(0.5)),
    "falta una animacion": malla_rota(lambda m: m.animaciones.pop("enojo")),
    "mide el doble": malla_rota(lambda m: m.lugares.__imul__(2)),
    "se hunde": quieto(Roto(baja=lambda t: -0.05)),
    "no empalma": quieto(Roto(baja=lambda t: 0.02 * t)),
    "rodilla al reves": quieto(Roto(tuerce=("pierna_D", -50))),
    "codo al reves": quieto(Roto(tuerce=("antebrazo_D", 80))),
    "patina": quieto(Modelo(RUTA), PIDE | {"marchas": {"caminar": 1.4}}, "caminar"),
    "piel desgarrada": quieto(Roto(corre="mano_D")),
}
fallas = [f"no encontro: {nombre}" for nombre, visto in CASOS.items() if not visto]
sano = revisor.revisar_modelo(RUTA, PIDE)
fallas += [f"se queja del sano: {f}" for f in sano]
print("\n".join(fallas) or f"prueba del revisor de modelos: bien ({len(CASOS)} errores encontrados)")
sys.exit(1 if fallas else 0)
