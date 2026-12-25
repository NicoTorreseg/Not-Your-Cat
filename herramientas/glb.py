"""Lee un .glb sin Blender: malla, huesos, pesos y animaciones, y calcula como queda la piel en cada momento."""
import json
import struct
from pathlib import Path

import numpy as np

TIPOS = {5120: "i1", 5121: "u1", 5122: "i2", 5123: "u2", 5125: "u4", 5126: "f4"}
LARGOS = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def matriz(lugar, giro, escala):
    x, y, z, w = giro
    m = np.eye(4)
    m[:3, :3] = np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ]) * np.asarray(escala)
    m[:3, 3] = lugar
    return m


class Modelo:
    def __init__(self, ruta):
        crudo = Path(ruta).read_bytes()
        largo = struct.unpack("<I", crudo[12:16])[0]
        self.json, self._bin = json.loads(crudo[20:20 + largo]), crudo[28 + largo:]
        self.nodos = self.json["nodes"]
        self.padre = {h: i for i, n in enumerate(self.nodos) for h in n.get("children", [])}
        self.nombre = [n.get("name", "") for n in self.nodos]
        self._leer_malla()
        self.animaciones = {a["name"]: a for a in self.json.get("animations", [])}

    def datos(self, indice):
        a = self.json["accessors"][indice]
        vista = self.json["bufferViews"][a["bufferView"]]
        tipo, columnas = np.dtype("<" + TIPOS[a["componentType"]]), LARGOS[a["type"]]
        desde = vista.get("byteOffset", 0) + a.get("byteOffset", 0)
        paso = vista.get("byteStride", 0) or tipo.itemsize * columnas
        filas = np.ndarray((a["count"], columnas), tipo, self._bin, desde, (paso, tipo.itemsize)).astype(float)
        if a.get("normalized"):
            filas /= np.iinfo(tipo).max
        return filas

    def _leer_malla(self):
        lugares, caras, pesos, huesos, base = [], [], [], [], 0
        for malla in self.json["meshes"]:
            for parte in malla["primitives"]:
                atributos = parte["attributes"]
                lugares.append(self.datos(atributos["POSITION"]))
                caras.append(self.datos(parte["indices"]).astype(int).reshape(-1, 3) + base)
                base += len(lugares[-1])
                if "WEIGHTS_0" in atributos:
                    pesos.append(self.datos(atributos["WEIGHTS_0"]))
                    huesos.append(self.datos(atributos["JOINTS_0"]).astype(int))
        self.lugares, self.caras = np.concatenate(lugares), np.concatenate(caras)
        self.pesos = np.concatenate(pesos) if len(pesos) == len(lugares) else None
        self.huesos = np.concatenate(huesos) if len(huesos) == len(lugares) else None
        if self.json.get("skins"):
            piel = self.json["skins"][0]
            self.articulaciones = piel["joints"]
            self.inversas = self.datos(piel["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1)

    def duracion(self, animacion):
        return max(self.datos(s["input"])[-1, 0] for s in self.animaciones[animacion]["samplers"])

    def pose(self, animacion=None, momento=0.0):
        """La matriz de cada nodo en el mundo."""
        partes = [[n.get("translation", [0, 0, 0]), n.get("rotation", [0, 0, 0, 1]), n.get("scale", [1, 1, 1])] for n in self.nodos]
        if animacion:
            a = self.animaciones[animacion]
            for canal in a["channels"]:
                que = {"translation": 0, "rotation": 1, "scale": 2}.get(canal["target"]["path"])
                if que is not None:
                    partes[canal["target"]["node"]][que] = self._valor(a["samplers"][canal["sampler"]], momento, que == 1)
        listas = {}
        def mundo(i):
            if i not in listas:
                propia = matriz(*partes[i])
                listas[i] = mundo(self.padre[i]) @ propia if i in self.padre else propia
            return listas[i]
        return [mundo(i) for i in range(len(self.nodos))]

    def _valor(self, muestra, momento, es_giro):
        tiempos, valores = self.datos(muestra["input"])[:, 0], self.datos(muestra["output"])
        curva = muestra.get("interpolation") == "CUBICSPLINE"
        if curva:
            entra, valores, sale = valores[0::3], valores[1::3], valores[2::3]
        k = int(np.clip(np.searchsorted(tiempos, momento, "right") - 1, 0, len(tiempos) - 1))
        if k == len(tiempos) - 1 or muestra.get("interpolation") == "STEP":
            return valores[k]
        t = np.clip((momento - tiempos[k]) / (tiempos[k + 1] - tiempos[k]), 0, 1)
        a, b = valores[k], valores[k + 1]
        if curva:
            paso = tiempos[k + 1] - tiempos[k]
            mezcla = ((2 * t**3 - 3 * t**2 + 1) * a + (t**3 - 2 * t**2 + t) * paso * sale[k]
                      + (3 * t**2 - 2 * t**3) * b + (t**3 - t**2) * paso * entra[k + 1])
        else:
            mezcla = a + (b if not es_giro or a @ b >= 0 else -b) * t - a * t
        return mezcla / np.linalg.norm(mezcla) if es_giro else mezcla

    def hueso(self, nombre, pose):
        return pose[self.nombre.index(nombre)]

    def piel(self, pose):
        """Donde queda cada punto de la malla."""
        m = np.stack([pose[i] for i in self.articulaciones]) @ self.inversas
        puntos = np.c_[self.lugares, np.ones(len(self.lugares))]
        return np.einsum("nk,nkij,nj->ni", self.pesos, m[self.huesos], puntos)[:, :3]
