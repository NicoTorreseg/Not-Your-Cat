"""Mide cada personaje y lo rechaza si algo se pasa del limite. Los limites y su por que estan en PRUEBAS.md.

Uso: python herramientas/revisar_modelos.py [nombre]
"""
import hashlib
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from glb import Modelo

RAIZ = Path(__file__).resolve().parent.parent
PERSONAJES = RAIZ / "juego" / "personajes"
MUESTRAS = 9
ESTIRAMIENTO = 3.5      # lo mas estirado, sin contar una de cada mil aristas; una pollera al correr llega a 3,4
DESGARRO = 8.0          # la peor arista de todas
HUNDIDO = 0.012         # metros por debajo del piso
CIERRE = 0.001          # metros entre el ultimo cuadro y el primero
EN_LA_PARED = 0.02      # metros que puede faltarle a una mano para tocar la pared
PATINAZO = 0.12         # parte de la rapidez
AL_REVES = 8             # grados que un codo o una rodilla puede pasarse de derecho
# El pelaje de Luna copia a un gato real: si cambia, tiene que ser a proposito.
LUNA = {"gato/gato_mascaras_luna.png": "72b629c84e104665518ac5c5172389c3f25557739b57859abcd6d6f7da08e410", "color": "1c55cfcec55ff9b8aa8e84c895bcbdf5512367f22eb69020d59032abfaa5bb5d"}


def aristas(caras):
    juntas = np.concatenate([caras[:, [0, 1]], caras[:, [1, 2]], caras[:, [2, 0]]])
    return np.unique(np.sort(juntas, 1), axis=0)


def largos(puntos, pares):
    return np.linalg.norm(puntos[pares[:, 0]] - puntos[pares[:, 1]], axis=1)


def revisar_malla(modelo, pide):
    fallas = []
    if len(modelo.caras) > pide["triangulos"]:
        fallas.append(f"{len(modelo.caras)} triangulos (maximo {pide['triangulos']})")
    alto = np.ptp(modelo.lugares[:, 1])
    if not pide["alto"][0] <= alto <= pide["alto"][1]:
        fallas.append(f"mide {alto:.2f} m (entre {pide['alto'][0]} y {pide['alto'][1]})")
    if modelo.pesos is None:
        return fallas + ["hay partes sin hueso"]
    sueltos = int((np.abs(modelo.pesos.sum(1) - 1) > 0.02).sum())
    if sueltos:
        fallas.append(f"{sueltos} puntos que no estan bien atados a los huesos")
    faltan = [a for a in pide["animaciones"] if a not in modelo.animaciones]
    if faltan:
        fallas.append("faltan animaciones: " + ", ".join(faltan))
    return fallas


def revisar_animacion(modelo, nombre, pide):
    fallas, pares = [], aristas(modelo.caras)
    reposo = largos(modelo.lugares, pares)
    sirven = reposo > 0.004
    dura, estirado, peor, bajo, adelante = modelo.duracion(nombre), 0.0, 0.0, 0.0, []
    for momento in np.linspace(0, dura, MUESTRAS):
        puntos = modelo.piel(modelo.pose(nombre, momento))
        cuanto = largos(puntos, pares)[sirven] / reposo[sirven]
        estirado, peor = max(estirado, float(np.quantile(cuanto, 0.999))), max(peor, float(cuanto.max()))
        bajo = min(bajo, float(puntos[:, 1].min()))
        adelante.append(float(puntos[:, 2].max()))
    if estirado > pide.get("estiramiento", ESTIRAMIENTO):
        fallas.append(f"{nombre}: la piel se estira {estirado:.1f} veces")
    elif peor > DESGARRO:
        fallas.append(f"{nombre}: hay un punto donde la piel se estira {peor:.0f} veces")
    if nombre in pide["en_el_piso"] and bajo < -HUNDIDO:
        fallas.append(f"{nombre}: se hunde {-bajo * 100:.1f} cm en el piso")
    pared = pide.get("pared", {})
    if nombre in pared.get("animaciones", []):
        if max(adelante) > pared["lejos"] + 0.002 or min(adelante) < pared["lejos"] - EN_LA_PARED:
            fallas.append(f"{nombre}: las manos quedan entre {min(adelante):.3f} y {max(adelante):.3f} m y la pared esta a {pared['lejos']}")
    if nombre in pide["ciclos"]:
        salto = np.abs(modelo.piel(modelo.pose(nombre, 0)) - modelo.piel(modelo.pose(nombre, dura))).max()
        if salto > CIERRE:
            fallas.append(f"{nombre}: el final no empalma con el principio ({salto * 100:.1f} cm)")
    for hueso, eje in pide["dobla"].items():
        al_reves = max(-bisagra(modelo, hueso, nombre, m, eje) for m in np.linspace(0, dura, MUESTRAS))
        if al_reves > AL_REVES:
            fallas.append(f"{nombre}: {hueso} dobla {al_reves:.0f} grados para el otro lado")
    if nombre in pide.get("marchas", {}):
        fallas += revisar_pisada(modelo, nombre, pide["marchas"][nombre], pide["pies"])
    return fallas


def bisagra(modelo, hueso, animacion, momento, eje):
    """Grados que se dobla una articulacion hacia su lado bueno. Negativo: esta al reves.

    eje: alrededor de que gira. Si no se dice, el que ya muestra el cuerpo en reposo, que nace apenas doblado."""
    i = modelo.nombre.index(hueso)
    padre, hijo = modelo.padre[i], modelo.nodos[i]["children"][0]
    quieto, ahora = modelo.pose(), modelo.pose(animacion, momento)
    def tramos(pose):
        a, b, c = (pose[k][:3, 3] for k in (padre, i, hijo))
        return (b - a) / np.linalg.norm(b - a), (c - b) / np.linalg.norm(c - b)
    if eje is None:
        eje = np.cross(*tramos(quieto))
        eje /= np.linalg.norm(eje)
    eje = ahora[padre][:3, :3] @ np.linalg.inv(quieto[padre][:3, :3]) @ np.asarray(eje, float)
    antes, despues = tramos(ahora)
    return float(np.degrees(np.arctan2(np.cross(antes, despues) @ eje, antes @ despues)))


def revisar_pisada(modelo, nombre, rapidez, pies):
    """Mientras el pie esta apoyado tiene que ir hacia atras justo a la rapidez del cuerpo."""
    fallas, dura = [], modelo.duracion(nombre)
    momentos = np.linspace(0, dura, 61)
    poses = [modelo.pose(nombre, m) for m in momentos]
    quieto = modelo.pose()
    for pie in pies:
        lugar = np.array([modelo.hueso(pie, p)[:3, 3] for p in poses])
        plano = np.array([(modelo.hueso(pie, p) @ np.linalg.inv(modelo.hueso(pie, quieto)))[1, 1] for p in poses])
        apoyado = (lugar[:, 1] < lugar[:, 1].min() + 0.01) & (plano > 0.99)
        tramo = np.where(apoyado[:-1] & apoyado[1:])[0]
        if len(tramo) < 2:
            fallas.append(f"{nombre}: {pie} nunca apoya entero")
            continue
        va = -np.median(np.diff(lugar[:, 2])[tramo] / np.diff(momentos)[tramo])
        if abs(va - rapidez) > rapidez * PATINAZO:
            fallas.append(f"{nombre}: {pie} patina, va a {va:.2f} m/s y el cuerpo a {rapidez}")
    return fallas


def huella_luna():
    mascara = hashlib.sha256((PERSONAJES / "gato/gato_mascaras_luna.png").read_bytes()).hexdigest()
    colores = json.loads((RAIZ / "juego/datos/pelajes.json").read_text(encoding="utf-8"))["luna"]
    return {"gato/gato_mascaras_luna.png": mascara, "color": hashlib.sha256(json.dumps(colores, sort_keys=True).encode()).hexdigest()}


def revisar_modelo(ruta, pide):
    modelo = Modelo(ruta)
    fallas = revisar_malla(modelo, pide)
    if modelo.pesos is not None:
        for nombre in modelo.animaciones:
            fallas += revisar_animacion(modelo, nombre, pide)
    return fallas


def main():
    fallas, cuantos = [], 0
    for pide in json.loads((Path(__file__).parent / "modelos.json").read_text(encoding="utf-8")).values():
        for ruta in sorted(PERSONAJES.glob(pide["archivo"])):
            if len(sys.argv) > 1 and sys.argv[1] != ruta.stem:
                continue
            cuantos += 1
            fallas += [f"{ruta.stem}: {f}" for f in revisar_modelo(ruta, pide)]
    fallas += [f"el pelaje de Luna cambio: {que}" for que, huella in huella_luna().items() if LUNA[que] != huella]
    print("\n".join(fallas) or f"modelos: bien ({cuantos})")
    return 1 if fallas else 0


if __name__ == "__main__":
    sys.exit(main())
