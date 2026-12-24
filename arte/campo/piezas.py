"""Piezas para armar casas, muebles y plantas del campo: vigas, muros, techos, ventanas, copas."""
import math, os, random, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, "..", "pueblo"))
from taller import Figura, rgb
Z = (0, 0, 1); cos, sin = math.cos, math.sin
PIEDRA, PIEDRAS, MADERA, TEJA = "d6c5a3", ("c6b28c", "e0d2b4", "b9a37d", "cfbd98"), "8a6240", ("b8653e", "a85936", "c5774c")


def tono(texto, k=1., alfa=1.): c = rgb(texto); return [min(v * k, 1.) for v in c[:3]] + [alfa]


def viga(f, a, b, ancho, alto, color, arriba=Z):
    """Tabla o palo de seccion rectangular entre dos puntos."""
    a, b, u = (np.array(q, float) for q in (a, b, arriba)); e = b - a; e /= np.linalg.norm(e) + 1e-9
    if abs(e @ u) > .97: u = np.array([0., 1, 0])
    l = np.cross(u, e); l /= np.linalg.norm(l); u = np.cross(e, l)
    v = [q + l * s * ancho / 2 + u * t * alto / 2 for q in (a, b) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    f.malla(v, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], color)


def palo(f, a, b, r, color, n=7): f.tubo([(a, r, r, {}), (b, r * .85, r * .85, {})], color, n)


def muro(f, c, m, semilla=1, cuantas=.9, color=PIEDRA):
    """Caja de piedra: algunas piedras asoman para que no sea un cubo liso. c: centro del piso."""
    r = random.Random(semilla); x, y, z = m; f.caja((c[0], c[1], c[2] + z / 2), m, color); f.caja((c[0], c[1], c[2] + .11), (x + .10, y + .10, .22), PIEDRAS[2])
    for lado, largo in ((0, x), (1, x), (2, y), (3, y)):
        for _ in range(int(largo * z * cuantas)):
            a, h, p, q = r.uniform(-.46, .46) * largo, r.uniform(.3, max(.32, z - .2)), r.uniform(.22, .46), r.uniform(.12, .2); s = 1 if lado % 2 else -1; t = r.choice(PIEDRAS)
            f.caja((c[0] + a, c[1] + s * y / 2, c[2] + h) if lado < 2 else (c[0] + s * x / 2, c[1] + a, c[2] + h), (p, .05, q) if lado < 2 else (.05, p, q), t)


def techo(f, c, m, vuelo=.35, filas=6, colores=TEJA):
    """Dos aguas con el lomo a lo largo de X. c: centro a la altura de los muros; m: (largo, fondo, alto)."""
    x, y, z = m
    for s in (1, -1):
        A, B = np.array([0, s * (y / 2 + vuelo), -vuelo * z / (y / 2)]), np.array([0, 0, z]); n = np.array([0, s * z, y / 2]); n = n / np.linalg.norm(n)
        for i in range(filas):
            p, q = A + (B - A) * i / filas, A + (B - A) * (i + 1.25) / filas; d = n * (.05 + .035 * (1 if i < filas - 1 else .5)); k = colores[i % len(colores)]; w = x / 2 + vuelo
            v = [np.array(c) + (h * w, 0, 0) + g for g in (p + d * 1.4, q + d * .7, q - n * .04, p - n * .04) for h in (-1, 1)]
            f.malla(v, [(0, 1, 3, 2), (4, 5, 7, 6), (0, 1, 7, 6), (2, 3, 5, 4), (0, 2, 4, 6), (1, 3, 5, 7)], k)
    viga(f, (c[0] - x / 2 - vuelo, c[1], c[2] + z + .07), (c[0] + x / 2 + vuelo, c[1], c[2] + z + .07), .24, .14, colores[1])
    for s in (1, -1): f.malla([(c[0] + s * x / 2, c[1] - y / 2, c[2]), (c[0] + s * x / 2, c[1] + y / 2, c[2]), (c[0] + s * x / 2, c[1], c[2] + z)], [(0, 1, 2)], PIEDRA)


def ventana(f, c, ancho=.8, alto=.95, postigo="5d8ea6", flores=True, lado=(1, 0)):
    """Mira hacia (lado girado): lado es la direccion horizontal del marco."""
    l = np.array([*lado, 0.]); n = np.array([l[1], -l[0], 0.]); c = np.array(c, float); giro = math.atan2(l[1], l[0]); caja = lambda p, m, t: f.caja(c + l * p[0] + n * p[1] + (0, 0, p[2]), m, t, giro=giro)
    caja((0, .02, 0), (ancho + .16, .10, alto + .16), "efe4cc"); caja((0, .055, 0), (ancho, .06, alto), "39485a"); caja((0, .075, 0), (.05, .05, alto), "efe4cc"); caja((0, .075, 0), (ancho, .05, .05), "efe4cc")
    for s in (1, -1): caja((s * (ancho * .5 + ancho * .28), .06, 0), (ancho * .46, .06, alto + .06), postigo); [caja((s * ancho * .78, .095, h * alto), (ancho * .36, .02, .05), tono(postigo, .8)) for h in (-.3, 0, .3)]
    if not flores: return
    caja((0, .17, -alto / 2 - .10), (ancho + .1, .22, .16), "9a6a42"); r = random.Random(int(abs(c[0]) * 91 + c[2] * 17))
    for i in range(7): f.bola(c + l * (-.42 + .14 * i) * ancho + n * r.uniform(.12, .24) + (0, 0, -alto / 2 + r.uniform(.0, .1)), r.uniform(.05, .085), r.choice(("d8574c", "e88a7c", "6f9a4c", "6f9a4c", "f0d9c8")), None, 6, 4)


def copa(f, c, r, colores, semilla=1, n=10, m=7, bulto=.16):
    """Un bollo de hojas: abajo oscuro, arriba con sol."""
    g = random.Random(semilla); fase = [g.uniform(0, 6.3) for _ in range(4)]; r = (r, r, r) if np.isscalar(r) else r; a, b = np.array(rgb(colores[0])), np.array(rgb(colores[1])); v, cs = [], []
    for i in range(m + 1):
        t = -math.pi / 2 + math.pi * i / m
        for k in range(n):
            q = math.tau * (k + .5 * (i % 2)) / n; d = np.array([cos(t) * cos(q), cos(t) * sin(q), sin(t)]); e = 1 + bulto * (sin(3 * q + fase[0]) * cos(2 * t + fase[1]) + .6 * sin(5 * q + fase[2] + 3 * t)); v.append(np.array(c) + d * r * e); cs.append(list(a + (b - a) * min(1, max(0, .5 + .55 * d[2] + .12 * sin(4 * q + fase[3])))))
    base = len(f.v); f.v += [tuple(q) for q in v]; f.c += cs; f.p += [{}] * len(v)
    for i in range(m):
        for k in range(n):
            p, q = i * n + k, i * n + (k + 1) % n; s = [(p, q, q + n), (p, q + n, p + n)] if i % 2 == 0 else [(p, q, p + n), (q, q + n, p + n)]; f.f += [tuple(base + j for j in w) for w in s]


def hojas(f, cuantas, alto, ancho, abre, colores, semilla, radio=.16, alfa=1.):
    """Briznas de un triangulo doblado, que salen de un mismo manchon."""
    r = random.Random(semilla)
    for _ in range(cuantas):
        q, d, h, a = r.uniform(0, 6.3), radio * math.sqrt(r.random()), r.uniform(*alto), r.uniform(0, 6.3); x, y = d * cos(q), d * sin(q); c, s = cos(a) * ancho / 2, sin(a) * ancho / 2; e = r.uniform(*abre); w = r.uniform(0, 6.3); k = r.uniform(.88, 1.1)
        i = len(f.v); f.v += [(x - c, y - s, 0), (x + c, y + s, 0), (x + e * cos(w), y + e * sin(w), h)]; f.c += [tono(colores[0], k, alfa)] * 2 + [tono(colores[1], k, alfa)]; f.p += [{}] * 3; f.f.append((i, i + 1, i + 2))
