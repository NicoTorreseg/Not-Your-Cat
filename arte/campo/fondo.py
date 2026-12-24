"""Lo que rodea al valle: lomas, bosque lejano, montanas de piedra y el rio.
Uso: python arte/campo/fondo.py"""
import math, os, random, sys
import bpy
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from piezas import copa, tono
from taller import Figura, exportar, limpiar
from valle import AGUA, ANCHO, LARGO, altura, color, colores, rio, ruido, suave
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "campo", "modelos")
lineal = lambda c: np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


CENTRO = -10.                           # desde donde se miden las distancias en z


def lomas(x, z):
    """Lo que sube el terreno lejos del valle: al pie de la sierra, y colinas bajas al sur."""
    d = np.hypot(x, z - CENTRO); norte = suave(.1, .7, (CENTRO - z) / (d + 1e-6)); return suave(80, 150, d) * (norte * 16 + (1 - norte) * (10 + 8 * ruido(x / 60, z / 60, 24)))


def lejos(x, z): return altura(x, z) + lomas(x, z)


def pintar(x, z):
    mezcla = lambda a, b, t: a * (1 - t[..., None]) + b * t[..., None]; bosque = mezcla(np.broadcast_to(color("5d7a42"), (*x.shape, 3)), color("94a254"), suave(-.6, .6, ruido(x / 13, z / 13, 25))); return mezcla(colores(x, z), bosque, suave(1, 8, lomas(x, z)))


def eje(medio): p = np.linspace(-medio, medio, int(medio * 2 / 6) + 1); s = medio + np.cumsum(4.5 * 1.13 ** np.arange(17)); return np.concatenate([-s[::-1], p, s])
XS, ZS = eje(ANCHO / 2 - 1.5), eje(LARGO / 2 - 1.5); X, Z_ = np.meshgrid(XS, ZS); ALTOS = lejos(X, Z_)


def apoyo(x, z):
    """Altura de la grilla dibujada, que es mas gruesa que la cuenta: ahi se apoyan los arboles."""
    i, j = min(np.searchsorted(XS, x) - 1, len(XS) - 2), min(np.searchsorted(ZS, z) - 1, len(ZS) - 2); u, v = (x - XS[i]) / (XS[i + 1] - XS[i]), (z - ZS[j]) / (ZS[j + 1] - ZS[j]); H = ALTOS; return float((H[j, i] * (1 - u) + H[j, i + 1] * u) * (1 - v) + (H[j + 1, i] * (1 - u) + H[j + 1, i + 1] * u) * v)


def grilla(f, x, z, h, c, se_ve=lambda q: True):
    n = x.shape[1]; base = len(f.v); f.v += [(a, -b, d) for a, b, d in zip(x.ravel(), z.ravel(), h.ravel())]; f.c += [[*k, 1.] for k in lineal(c).reshape(-1, 3)]; f.p += [{}] * x.size
    f.f += [tuple(base + k for k in q) for q in ((j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(len(x) - 1) for i in range(n - 1)) if se_ve(q)]


def tierra(f):
    """Grilla que se abre hacia afuera. Entra un poco abajo del terreno jugable para no dejar rendijas."""
    adentro = (np.abs(X) < ANCHO / 2 - .5) & (np.abs(Z_) < LARGO / 2 - .5); ad = adentro.ravel(); grilla(f, X, Z_, ALTOS - .55 * adentro, pintar(X, Z_), lambda q: not all(ad[k] for k in q))


def sierra(f):
    """Montanas de piedra en abanico, del oeste al este pasando por el norte."""
    A, D = np.meshgrid(np.radians(np.linspace(-98, 98, 92)), 98 + 165 * np.linspace(0, 1, 17) ** 1.15); x, z = D * np.sin(A), CENTRO - D * np.cos(A); filo = lambda k, s: 1 - np.abs(ruido(x / k, z / k, s)); lado = suave(97, 66, np.abs(np.degrees(A)))
    alto = (filo(52, 21) ** 2.2 * 62 + filo(21, 22) ** 2 * 17 + 4 * ruido(x / 8, z / 8, 23)) * suave(98, 170, D) * lado * (1 - .8 * suave(225, 263, D)); h = lejos(x, z) - 3 * suave(112, 98, D) + alto
    capas = .5 + .5 * np.sin(h * .62 + 2.2 * ruido(x / 25, z / 25, 26)); t = np.clip(.30 + .30 * capas + .35 * ruido(x / 11, z / 11, 28) + h / 170, 0, 1)[..., None]; piedra = color("77706a") * (1 - t) + color("d3c6b0") * t; v = (suave(27, 13, alto) * suave(-.5, .5, ruido(x / 10, z / 10, 27) + suave(22, 6, alto)))[..., None]; c = piedra * (1 - v) + color("6d8248") * v; n = (suave(62, 78, h) * .8)[..., None]
    grilla(f, x, z, h, c * (1 - n) + color("f3ede2") * n)


def bosque(f):
    """Arboles que no se pueden alcanzar: pocos triangulos y agrupados."""
    r = random.Random(11); puestos = 0
    while puestos < 150:
        a, d = r.uniform(0, math.tau), r.uniform(44, 125) ** 1.0; x, z = d * 1.12 * math.cos(a), d * math.sin(a)
        if max(abs(x) - ANCHO / 2, abs(z) - LARGO / 2) < 3 or abs(x - rio(z)) < 9 or ruido(x / 16, z / 16, 30) < -.15: continue
        h = apoyo(x, z) - .15; k = r.uniform(.8, 1.35); puestos += 1
        if r.random() < .30: copa(f, (x, -z, h + 4.2 * k), (.95 * k, .95 * k, 4.2 * k), ("56743a", "a3ae55"), puestos, 5, 3, .1)
        elif z < -30 and r.random() < .6: f.tubo([((x, -z, h), 1.7 * k, 1.7 * k, {}, (0, 0, 1)), ((x, -z, h + 5.4 * k), .05, .05, {}, (0, 0, 1))], r.choice(("4b6d40", "3f5f3a", "557547")), 6, False)
        else: copa(f, (x, -z, h + 2.3 * k), (2.3 * k, 2.3 * k, 2.1 * k), r.choice((("4f6e36", "b0ab50"), ("56743a", "a3ae55"), ("5a7038", "c0ab4e"))), puestos, 6, 3, .14)


def agua(f):
    """Una cinta que sigue el cauce. El rojo dice que tan cerca esta la orilla: ahi va la espuma."""
    zs = np.concatenate([np.linspace(-170, -42, 26), np.linspace(-40, 40, 54), np.linspace(42, 170, 26)]); us = (-1, -.72, -.5, 0, .5, .72, 1); base = len(f.v)
    for z in zs:
        for u in us: f.v.append((float(rio(z)) + 5.2 * u, -z, AGUA)); f.c.append([abs(u), .5, .5, 1.]); f.p.append({})
    n = len(us); f.f += [tuple(base + k for k in (j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1)) for j in range(len(zs) - 1) for i in range(n - 1)]


def normales(f):
    """Hacia donde mira cada punto. Se calculan antes de partir la malla, para que no se note el corte."""
    v = np.array(f.v, float); n = np.zeros_like(v)
    for c in f.f: p = v[list(c)]; k = np.cross(p[1] - p[0], p[2] - p[0]) + (np.cross(p[2] - p[0], p[3] - p[0]) if len(c) == 4 else 0); n[list(c)] += k
    return n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9)


def por_rumbo(f):
    """Una malla por rumbo, como los de una brujula: el celular dibuja solo lo que tiene adelante."""
    luz = normales(f); n = 8; partes = [Figura() for _ in range(n)]; luces = [[] for _ in range(n)]; nuevos = [{} for _ in range(n)]
    for c in f.f:
        x, y = np.mean([f.v[i][:2] for i in c], axis=0); k = int(math.atan2(y, x) % math.tau / math.tau * n) % n; g, m = partes[k], nuevos[k]
        for i in c:
            if i not in m: m[i] = len(g.v); g.v.append(f.v[i]); g.c.append(f.c[i]); g.p.append({}); luces[k].append(luz[i])
        g.f.append(tuple(m[i] for i in c))
    return [(g, l) for g, l in zip(partes, luces) if g.f]


if __name__ == "__main__":
    for nombre, partes in (("fondo", (tierra, sierra, bosque)), ("rio", (agua,))):
        limpiar(); f = Figura(); [p(f) for p in partes]; hechos = [g.objeto(f"{nombre}{i}", 180, False) for i, (g, luz) in enumerate(por_rumbo(f))]; [o.data.normals_split_custom_set_from_vertices(luz) for o, (_, luz) in zip(hechos, por_rumbo(f))]
        exportar(os.path.join(SALIDA, nombre + ".glb")); print(nombre, [sum(len(q.vertices) - 2 for q in o.data.polygons) for o in hechos], "triangulos")
