"""Todo lo que hay en el campo, menos la tierra. Mirando a -Y de Blender: en Godot, a +Z.
Uso: python arte/campo/modelos.py [nombres]"""
import math, os, random, sys
import bpy
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from piezas import MADERA, PIEDRA, PIEDRAS, TEJA, Z, copa, hojas, muro, palo, techo, tono, ventana, viga
from taller import Figura, exportar, limpiar
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "campo", "modelos"); cos, sin = math.cos, math.sin


# --- construcciones -------------------------------------------------------------------------
def panaderia(f):
    muro(f, (0, 0, 0), (7, 5.4, 2.7), 1); techo(f, (0, 0, 2.7), (7, 5.4, 2.0)); muro(f, (2.3, .9, 3.0), (.9, .8, 2.3), 2, 1.5); f.caja((2.3, .9, 5.36), (1.06, .96, .14), PIEDRAS[2])
    f.caja((-.9, -2.72, 1.05), (1.26, .12, 2.1), "efe4cc"); f.caja((-.9, -2.76, 1.02), (1.04, .10, 1.98), "4f7f96"); f.caja((-.9, -2.80, 1.42), (.62, .06, .62), "39485a"); f.bola((-.52, -2.84, 1.0), .04, "e2b84e", None, 7, 5); f.caja((-.9, -3.05, .06), (1.6, .7, .12), PIEDRAS[1])
    ventana(f, (1.6, -2.7, 1.5), 1.3, 1.0, flores=False); ventana(f, (-3.5, .3, 1.5), lado=(0, -1)); ventana(f, (3.5, -.9, 1.5), lado=(0, 1)); ventana(f, (0, 2.7, 1.5), lado=(-1, 0))
    for i in range(9): x = -.05 + i * .40; f.malla([(x - .2, -2.72, 2.55), (x + .2, -2.72, 2.55), (x + .2, -4.0, 2.10), (x - .2, -4.0, 2.10), (x + .2, -4.02, 1.92), (x - .2, -4.02, 1.92), (x - .2, -2.72, 2.51), (x + .2, -2.72, 2.51), (x + .2, -4.0, 2.06), (x - .2, -4.0, 2.06)], [(0, 1, 2, 3), (3, 2, 4, 5), (7, 6, 9, 8)], ("f6efe0", "c9574a")[i % 2])
    for x in (-.2, 3.3): palo(f, (x, -3.94, 0), (x, -3.94, 2.1), .04, MADERA)
    f.caja((-2.4, -2.80, 2.15), (1.3, .06, .5), MADERA); [f.tubo([((-2.4 + .30 * k - .16, -2.86, 2.08), .02, .02, {}), ((-2.4 + .30 * k, -2.88, 2.15), .06, .05, {}), ((-2.4 + .30 * k + .16, -2.86, 2.22), .02, .02, {})], "e0a862", 7) for k in (-1, 0, 1)]
def horno(f):
    muro(f, (0, 0, 0), (1.9, 1.7, .75), 5, 1.4); f.bola((0, .1, .72), (.92, .82, .86), "d9b892", None, 16, 7, (0, 1)); f.tubo([((0, .45, 1.3), .15, .15, {}, Z), ((0, .45, 2.15), .12, .12, {}, Z), ((0, .45, 2.15), .18, .18, {}, Z), ((0, .45, 2.26), .18, .18, {}, Z)], PIEDRAS[2], 9)
    f.tubo([((.34 * cos(t), -.74, .78 + .44 * sin(t)), .07, .07, {}) for t in np.linspace(0, math.pi, 9)], "b9663f", 6); f.tubo([((0, -.70, .78), .33, .02, {}, (0, 1, 0)), ((0, -.73, .78), .33, .42, {}, (0, 1, 0))], "2a1c17", 14); f.bola((0, -.70, .82), (.2, .08, .08), "f08a3a", None, 8, 4); f.caja((0, -.95, .73), (.9, .3, .07), PIEDRAS[1])
def granero(f):
    muro(f, (0, 0, 0), (8, 6.4, .9), 7); f.caja((0, 0, 2.0), (7.9, 6.3, 2.3), "9c5a3f")
    for i in range(27): x = -3.9 + .3 * i; [f.caja((x, s * 3.16, 2.0), (.035, .05, 2.3), "7f4630") for s in (1, -1)]
    for i in range(21): y = -3.0 + .3 * i; [f.caja((s * 3.96, y, 2.0), (.05, .035, 2.3), "7f4630") for s in (1, -1)]
    techo(f, (0, 0, 3.15), (7.9, 6.3, 2.5), .45, 7, ("8f8578", "7f7568", "9d9385")); f.caja((0, -3.24, 1.3), (2.7, .1, 2.6), "efe4cc"); f.caja((0, -3.30, 1.27), (2.46, .08, 2.46), "7a4630")
    for s in (1, -1): viga(f, (-1.18 * s, -3.36, .1), (0, -3.36, 2.45), .14, .05, "efe4cc", (0, 1, 0)); viga(f, (1.18 * s, -3.36, .1), (0, -3.36, 1.3), .02, .05, "efe4cc", (0, 1, 0))
    viga(f, (0, -3.36, .06), (0, -3.36, 2.5), .10, .05, "efe4cc", (0, 1, 0)); ventana(f, (-2.7, -3.15, 2.1), .7, .7, "efe4cc", False); ventana(f, (2.7, -3.15, 2.1), .7, .7, "efe4cc", False)
def molino(f):
    f.tubo([((0, 0, 0), 2.35, 2.35, {}, Z), ((0, 0, .25), 2.3, 2.3, {}, Z), ((0, 0, .26), 2.2, 2.2, {}, Z), ((0, 0, 5.2), 1.6, 1.6, {}, Z)], PIEDRA, 18); r = random.Random(4)
    for _ in range(95): a, h = r.uniform(0, 6.3), r.uniform(.4, 5.0); d = 2.2 - .6 * h / 5.2 + .0; f.caja((d * cos(a), d * sin(a), h), (.07, r.uniform(.2, .42), r.uniform(.12, .2)), r.choice(PIEDRAS), giro=a)
    f.tubo([((0, 0, 5.1), 1.86, 1.86, {}, Z), ((0, 0, 5.25), 1.86, 1.86, {}, Z), ((0, 0, 6.2), 1.15, 1.15, {}, Z), ((0, 0, 7.1), .05, .05, {}, Z)], "8a5a3c", 18); palo(f, (0, -1.0, 5.55), (0, -2.25, 5.55), .13, "6a4630")
    f.caja((0, -2.20, 1.0), (1.2, .34, 2.0), "efe4cc"); f.caja((.16, -2.40, .96), (.96, .07, 1.86), "8a5f3c", giro=-.16); f.caja((-.30, -2.36, .96), (.3, .05, 1.8), "2a2320"); f.bola((.52, -2.50, .95), .04, "3a3a3a", None, 7, 5)
    ventana(f, (0, -1.86, 3.3), .6, .7, flores=False); ventana(f, (2.0, 0, 2.0), .5, .6, flores=False, lado=(0, 1))
def aspas(f):
    f.tubo([((0, .1, 0), .2, .2, {}, (0, 1, 0)), ((0, -.16, 0), .16, .16, {}, (0, 1, 0))], "5a3c2a", 10)
    for k in range(4):
        q = math.pi / 2 * k + .4; e, l = np.array([cos(q), 0, sin(q)]), np.array([-sin(q), 0, cos(q)]); viga(f, e * .1, e * 3.5, .10, .10, "7a5236", (0, 1, 0)); f.malla([e * .8 + l * .06, e * 3.45 + l * .06, e * 3.45 + l * .78, e * .8 + l * .62], [(0, 1, 2, 3), (3, 2, 1, 0)], "f1e8d4")
        for j in range(6): u = .8 + .53 * j; viga(f, e * u, e * u + l * (.62 + .03 * j), .05, .05, "8f6644", (0, 1, 0))
        viga(f, e * .8 + l * .62, e * 3.45 + l * .78, .05, .05, "8f6644", (0, 1, 0))
def puente(f):
    n = 22; xs = np.linspace(-6.3, 6.3, n + 1); xs = np.sort(np.append(xs, [-3.2, 3.2])); arriba = lambda x: .14 + 1.11 * (1 - (x / 6.3) ** 2); abajo = lambda x: -1.7 if abs(x) >= 3.2 else -1.7 + 2.25 * math.sqrt(1 - (x / 3.2) ** 2); r = random.Random(3)
    for a, b in zip(xs, xs[1:]):
        t = r.choice(PIEDRAS); f.malla([(a, -1.3, arriba(a)), (b, -1.3, arriba(b)), (b, 1.3, arriba(b)), (a, 1.3, arriba(a))], [(0, 1, 2, 3)], t); f.malla([(a, -1.3, abajo(a)), (b, -1.3, abajo(b)), (b, 1.3, abajo(b)), (a, 1.3, abajo(a))], [(3, 2, 1, 0)], "a08c6a")
        for s in (1, -1):
            f.malla([(a, s * 1.3, abajo(a)), (b, s * 1.3, abajo(b)), (b, s * 1.3, arriba(b)), (a, s * 1.3, arriba(a))], [(0, 1, 2, 3)[::-s]], r.choice((PIEDRA, PIEDRAS[0], PIEDRAS[3])))
            viga(f, (a, s * 1.30, arriba(a) + .2), (b + .01, s * 1.30, arriba(b) + .2), .28, .46, r.choice((PIEDRA, *PIEDRAS[:2])))
    for s in (1, -1): f.caja((s * 6.2, 0, -.80), (.2, 2.6, 1.86), PIEDRA)
    for k in range(13): q = math.pi * (k + .5) / 13; x, z = 3.32 * cos(q), -1.7 + 2.42 * sin(q); [f.caja((x, s * 1.33, z), (.34, .08, .30), PIEDRAS[1 if k % 2 else 2]) for s in (1, -1)]
def lavadero(f):
    f.caja((0, 0, -.35), (3.4, 2.6, 1.0), PIEDRAS[3]); f.caja((0, 0, .17), (3.5, 2.7, .08), PIEDRAS[1])
    for x, y, a, b in ((0, 1.2, 3.4, .3), (-1.55, 0, .3, 2.1)): muro(f, (x, y, .2), (a, b, .42), 8, 2)
    for x, y in ((-1.5, 1.15), (1.5, 1.15), (-1.5, -1.15), (1.5, -1.15)): palo(f, (x, y, .2), (x, y, 2.3), .07, MADERA)
    techo(f, (0, 0, 2.3), (3.2, 2.5, .8), .25, 4); viga(f, (1.42, -.95, .50), (1.42, .95, .50), .36, .09, "a67a50"); [f.caja((1.42, y, .33), (.26, .12, .26), PIEDRAS[0]) for y in (-.8, .8)]; f.caja((-.6, .1, .33), (1.1, .8, .24), "8fb6bd"); f.caja((-.6, .1, .31), (1.3, 1.0, .22), PIEDRAS[2])
def cobertizo(f):
    for x, y, h in ((-1.3, -.9, 1.7), (1.3, -.9, 1.7), (-1.3, .9, 2.1), (1.3, .9, 2.1)): palo(f, (x, y, 0), (x, y, h), .06, MADERA)
    for i in range(7): y = -1.2 + .4 * i; f.malla([(-1.6, y - .21, 1.62 + .16 * i), (1.6, y - .21, 1.62 + .16 * i), (1.6, y + .24, 1.80 + .16 * i), (-1.6, y + .24, 1.80 + .16 * i), (-1.6, y - .21, 1.57 + .16 * i), (1.6, y - .21, 1.57 + .16 * i), (1.6, y + .24, 1.75 + .16 * i), (-1.6, y + .24, 1.75 + .16 * i)], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (0, 3, 7, 4), (1, 5, 6, 2)], TEJA[i % 3])
    f.bola((0, .25, 0), (1.15, .75, .42), "d9b65c", None, 14, 6, (0, 1)); f.bola((.1, .1, .34), (.52, .40, .12), "e8cc7c", None, 12, 4, (-.5, 1)); r = random.Random(6)
    for _ in range(46): a, d = r.uniform(0, 6.3), r.uniform(.3, 1.0); x, y = 1.15 * d * cos(a), .25 + .75 * d * sin(a); z = .42 * math.sqrt(max(0, 1 - d * d)); viga(f, (x, y, z - .02), (x + r.uniform(-.2, .2), y + r.uniform(-.2, .2), z + r.uniform(.02, .13)), .014, .014, r.choice(("f0d88c", "c9a24a")))
    palo(f, (-1.3, -.9, 1.45), (-1.3, -1.25, 1.5), .02, "4a3a2c"); farol(f, (-1.3, -1.22, 1.18))
def farol(f, c=(0, 0, .15)):
    x, y, z = c; f.tubo([((x, y, z - .15), .09, .09, {}, Z), ((x, y, z - .11), .09, .09, {}, Z)], "4a3a2c", 8); f.tubo([((x, y, z - .11), .065, .065, {}, Z), ((x, y, z + .10), .065, .065, {}, Z)], "ffd98a", 8); f.tubo([((x, y, z + .10), .10, .10, {}, Z), ((x, y, z + .19), .03, .03, {}, Z), ((x, y, z + .26), .02, .02, {}, Z)], "4a3a2c", 8)
    for k in range(4): q = math.pi / 2 * k + .78; palo(f, (x + .075 * cos(q), y + .075 * sin(q), z - .12), (x + .075 * cos(q), y + .075 * sin(q), z + .11), .008, "4a3a2c", 4)
def muelle_rio(f):
    for i in range(11): f.caja((0, -2.0 + .4 * i, 0), (1.5, .36, .07), ("a67a50", "98704a", "b28858")[i % 3])
    for y in (-1.95, 0, 1.9):
        for x in (-.72, .72): palo(f, (x, y, -1.6), (x, y, .32 if y != 0 else .04), .07, "7a5638")
# --- cercas y muebles -----------------------------------------------------------------------
def cerca(f):
    for x in (-1, 1): palo(f, (x, 0, -.25), (x, 0, .95), .055, "8f6b48")
    for z, d in ((.42, .02), (.76, -.02)): viga(f, (-1.12, -.05, z + d), (1.12, -.05, z - d), .06, .10, "a8825a")
def pirca(f):
    r = random.Random(12); f.caja((0, 0, .2), (2.0, .34, .7), PIEDRAS[0])
    for _ in range(30): f.caja((r.uniform(-.92, .92), r.choice((-1, 1)) * .16, r.uniform(.05, .5)), (r.uniform(.2, .42), .10, r.uniform(.12, .2)), r.choice(PIEDRAS), giro=r.uniform(-.1, .1))
    for i in range(6): f.caja((-.84 + .335 * i, 0, .58), (.32, .40, .12), r.choice(PIEDRAS), giro=r.uniform(-.07, .07))
def fardo(f):
    f.tubo([((-.55, 0, .62), .56, .56, {}, (1, 0, 0)), ((-.52, 0, .62), .62, .62, {}, (1, 0, 0)), ((.52, 0, .62), .62, .62, {}, (1, 0, 0)), ((.55, 0, .62), .56, .56, {}, (1, 0, 0))], "dbb65e", 18)
    for s in (1, -1): [f.tubo([((s * (.553 + .009 * i), 0, .62), k, k, {}, (1, 0, 0)), ((s * (.561 + .009 * i), 0, .62), k - .03, k - .03, {}, (1, 0, 0))], ("c49c48", "e9cb7a", "b98f40")[i], 16) for i, k in enumerate((.46, .32, .17))]
    for x in (-.28, .28): f.tubo([((x - .015, 0, .62), .627, .627, {}, (1, 0, 0)), ((x + .015, 0, .62), .627, .627, {}, (1, 0, 0))], "b98f40", 18)
def fardito(f):
    f.caja((0, 0, .22), (.96, .5, .44), "d9b45c"); r = random.Random(2)
    for x in (-.24, .24): f.caja((x, 0, .22), (.03, .515, .455), "a8803a")
    for _ in range(26): x, s = r.uniform(-.45, .45), r.choice((1, -1)); z = r.uniform(.05, .4); viga(f, (x, s * .25, z), (x + r.uniform(-.1, .1), s * .28, z + r.uniform(-.08, .08)), .014, .014, r.choice(("f0d88c", "bf9743")))
def mesa(f):
    for i in range(4): f.caja((0, -.33 + .22 * i, .74), (2.2, .205, .07), ("b08457", "a67a50")[i % 2])
    for x in (-.95, .95):
        for y in (-.32, .32): viga(f, (x, y, 0), (x, y, .71), .09, .09, "8a6240")
        viga(f, (x, -.32, .25), (x, .32, .25), .06, .08, "8a6240")
def harina(f):      # lo que hay arriba de la mesa de amasar
    f.bola((0, 0, -.008), (.80, .36, .024), "fbf7ec", None, 20, 4, (0, 1)); f.bola((-.72, .1, .06), (.15, .14, .09), "f3e2be", None, 10, 5); f.tubo([((.55, -.18, .04), .04, .04, {}), ((.95, .10, .04), .04, .04, {})], "c08f5c", 9)
def banco(f):
    for y in (-.14, .04, .22): f.caja((0, y, .43), (1.6, .15, .05), "a67a50")
    for z in (.64, .82): f.caja((0, .34, z), (1.6, .05, .13), "a67a50")
    for x in (-.65, .65): viga(f, (x, -.16, 0), (x, -.16, .42), .07, .07, "5f5a52"); viga(f, (x, .26, 0), (x, .36, .9), .07, .07, "5f5a52"); viga(f, (x, -.2, .39), (x, .3, .39), .06, .05, "5f5a52")
def caballete(f):
    for x in (-.34, .34): viga(f, (x, -.16, 0), (x * .25, .05, 1.75), .045, .045, "a67a50")
    viga(f, (0, .55, 0), (0, .05, 1.7), .045, .045, "8a6240"); viga(f, (-.45, -.13, .66), (.45, -.13, .66), .10, .05, "8a6240")
def carpa(f):
    a, b = "d9823c", "c06d2e"; L, W, H = 1.35, 1.05, 1.35
    for s in (1, -1): f.malla([(-0 + 0, -L, H), (0, L, H), (s * W, L, 0), (s * W, -L, 0), (0, -L, H - .03), (0, L, H - .03), (s * (W - .03), L, 0), (s * (W - .03), -L, 0)], [(0, 1, 2, 3), (7, 6, 5, 4)], a if s > 0 else b); f.malla([(0, L, H), (s * W, L, 0), (0, L, 0)], [(0, 1, 2), (2, 1, 0)], b); f.malla([(0, -L, H), (s * W, -L, 0), (s * .52, -L - .22, 0)], [(0, 1, 2), (2, 1, 0)], "eda763"); palo(f, (s * W, -L, .02), (s * (W + .5), -L - .3, -.05), .008, "f1e8d4", 4); palo(f, (s * W, L, .02), (s * (W + .5), L + .3, -.05), .008, "f1e8d4", 4)
    f.caja((0, 0, .04), (1.9, 2.5, .08), "7f9a8c"); f.bola((-.35, .1, .14), (.32, .95, .12), "4f7fa8", None, 10, 5); f.bola((.38, .1, .14), (.32, .95, .12), "b8574c", None, 10, 5)
def fogon(f):
    r = random.Random(9)
    for k in range(9): q = math.tau * k / 9; copa(f, (.48 * cos(q), .48 * sin(q), .06), (.13, .12, .10), ("8d8576", "bdb5a4"), k, 6, 4)
    f.tubo([((0, 0, .0), .42, .42, {}, Z), ((0, 0, .02), .40, .40, {}, Z)], "3a332e", 12)
    for k in range(5): q = math.tau * k / 5; palo(f, (.34 * cos(q), .34 * sin(q), .05), (.05 * cos(q + 2), .05 * sin(q + 2), .32), .045, "6a4a32", 6)
    for k in range(6): q = math.tau * k / 6; f.tubo([((.10 * cos(q), .10 * sin(q), .08), .07, .07, {}, Z), ((.08 * cos(q + .5), .08 * sin(q + .5), .26), .06, .06, {}, Z), ((.03 * cos(q), .03 * sin(q), .40 + .12 * (k % 2)), .006, .006, {}, Z)], ("ffb03a", "ff8a2e", "ffd76a")[k % 3], 6)
def tronco(f): f.tubo([((-.75, 0, .2), .20, .20, {}), ((.75, 0, .2), .18, .18, {})], "7d5b3e", 10); [f.tubo([((s * .752, 0, .2), .165, .165, {}, (1, 0, 0)), ((s * .762, 0, .2), .15, .15, {}, (1, 0, 0))], "d3ae7a", 10) for s in (1, -1)]
def mochila(f): f.bola((0, 0, .30), (.20, .15, .30), "5f8a6b", None, 12, 8); f.bola((0, -.13, .22), (.14, .08, .13), "4c7258", None, 10, 6); f.tubo([((-.24, 0, .64), .075, .075, {}), ((.24, 0, .64), .075, .075, {})], "c98a45", 9); [f.tubo([((s * .1, .12, .48), .02, .014, {}), ((s * .12, .2, .3), .02, .014, {}), ((s * .1, .12, .12), .02, .014, {})], "3f3a35", 5) for s in (1, -1)]
def mapa(f):
    f.malla([(x * .55, y * .40, .012 + .012 * ((i + j) % 2)) for j, y in enumerate((-1, 0, 1)) for i, x in enumerate((-1, -.5, 0, .5, 1))], [(j * 5 + i, j * 5 + i + 1, j * 5 + i + 6, j * 5 + i + 5) for j in range(2) for i in range(4)], "f3e8cc")
    f.tubo([((-.4 + .1 * k, .16 * sin(k * 1.1), .026), .012, .004, {}) for k in range(9)], "6fa5bd", 4); [f.caja((x, y, .024), (.12, .09, .008), t, giro=.3) for x, y, t in ((-.3, -.2, "a9bf7c"), (.25, .2, "a9bf7c"), (.05, -.24, "d9b98a"))]; f.tubo([((-.35 + .12 * k, -.05 + .05 * k, .028), .006, .004, {}) for k in range(6)], "c4504a", 4)
def frazada(f): f.malla([(x * 1.0, y * .75, .010 + .012 * sin(x * 5 + y * 3)) for y in np.linspace(-1, 1, 7) for x in np.linspace(-1, 1, 9)], [(j * 9 + i, j * 9 + i + 1, j * 9 + i + 10, j * 9 + i + 9) for j in range(6) for i in range(8)], "c8685a"); [f.caja((0, y, .026), (1.98, .05, .006), "f1e4cc") for y in (-.5, 0, .5)]
def canasta(f):      # cama del gato, llena de panes
    f.tubo([((0, 0, 0), .34, .28, {}, Z), ((0, 0, .20), .44, .36, {}, Z), ((0, 0, .24), .46, .38, {}, Z), ((0, 0, .24), .41, .33, {}, Z), ((0, 0, .08), .36, .29, {}, Z)], "b98a52", 18); [f.tubo([((0, 0, z), .345 + .5 * z, .285 + .4 * z, {}, Z), ((0, 0, z + .025), .36 + .5 * z, .297 + .4 * z, {}, Z)], "a27541", 18) for z in (.05, .12)]
    f.bola((0, 0, .11), (.37, .30, .06), "f4ead6", None, 14, 4, (-.2, 1))
def barril(f): f.tubo([((0, 0, z), r, r, {}, Z) for z, r in ((0, .24), (.18, .29), (.40, .31), (.62, .29), (.80, .24), (.80, .20), (.74, .20))], "9a6e45", 16); [f.tubo([((0, 0, z - .02), r, r, {}, Z), ((0, 0, z + .02), r, r, {}, Z)], "5b5650", 16) for z, r in ((.14, .287), (.66, .287))]
# --- plantas y piedras ----------------------------------------------------------------------
def alamo(f): palo(f, (0, 0, -.2), (0, 0, 2.0), .13, "8d7a5f"); [copa(f, (0, 0, z), (r, r, h), ("56743a", "a3ae55"), i, 9, 6, .14) for i, (z, r, h) in enumerate(((2.4, .80, 1.5), (4.0, .86, 1.7), (5.7, .66, 1.6), (7.0, .38, 1.1)))]
def roble(f):
    palo(f, (0, 0, -.2), (0, 0, 1.9), .24, "7d654b", 8); [palo(f, (0, 0, 1.5), q, .10, "7d654b", 6) for q in ((.9, .2, 2.5), (-.8, .4, 2.5), (.1, -.8, 2.6))]
    for i, (x, y, z, r) in enumerate(((0, 0, 3.4, 1.55), (1.15, .3, 2.8, 1.05), (-1.1, .5, 2.9, 1.10), (.2, -1.05, 2.8, 1.05), (.1, .9, 3.2, 1.0))): copa(f, (x, y, z), (r, r, r * .82), ("4f6e36", "b0ab50"), i + 4, 10, 6)
def pino(f): palo(f, (0, 0, -.3), (0, 0, 1.4), .15, "6f5640"); [f.tubo([((0, 0, z), r, r, {}, Z), ((0, 0, z + .1), r * .92, r * .92, {}, Z), ((0, 0, z + h), .04, .04, {}, Z)], t, 9) for z, r, h, t in ((1.0, 1.35, 2.0, "3f5f3a"), (2.2, 1.08, 1.9, "4b6d40"), (3.4, .78, 1.7, "5b7c47"), (4.5, .48, 1.5, "6d8b4e"))]
def arbusto(f): [copa(f, (x, y, z), r, ("567a3c", "a8b356"), i, 8, 5, .2) for i, (x, y, z, r) in enumerate(((0, 0, .32, .46), (.42, .12, .24, .33), (-.4, .05, .25, .35)))]
def roca(f): copa(f, (0, 0, .12), (.62, .50, .42), ("8c8474", "cfc6b2"), 3, 9, 5, .22); copa(f, (.5, .22, .05), (.30, .26, .22), ("8c8474", "c4bba6"), 8, 7, 4, .2)
def piedra_rio(f): f.tubo([((0, 0, -1.4), .72, .62, {}, Z), ((0, 0, -.30), .62, .54, {}, Z), ((0, 0, -.05), .56, .48, {}, Z), ((0, 0, 0), .44, .37, {}, Z)], "a89f8c", 10)
def pasto(f): hojas(f, 14, (.07, .20), .017, (.02, .10), ("d2d2d2", "ffffff"), 5, .20)
def flor(f):
    r = random.Random(3)
    for i in range(3):
        x, y, h = r.uniform(-.14, .14), r.uniform(-.14, .14), r.uniform(.15, .27); f.malla([(x - .004, y, 0), (x + .004, y, 0), (x, y, h)], [(0, 1, 2)], tono("6f8a45", 1, 0)); c = len(f.v); f.v += [(x, y, h - .004)] + [(x + (.030 if k % 2 == 0 else .013) * cos(math.tau * k / 10), y + (.030 if k % 2 == 0 else .013) * sin(math.tau * k / 10), h + .010 * (k % 2 == 0)) for k in range(10)]; f.c += [tono("f0c33c", 1, 0)] + [[1., 1., 1., 1.]] * 10; f.p += [{}] * 11; f.f += [(c, c + 1 + k, c + 1 + (k + 1) % 10) for k in range(10)]
def trigo(f):
    hojas(f, 8, (.46, .66), .016, (.04, .16), ("a8803a", "f2d68a"), 8, .22, 0); r = random.Random(8)
    for i in range(6):
        x, y, h, d, g = r.uniform(-.2, .2), r.uniform(-.2, .2), r.uniform(.52, .72), r.uniform(-.07, .07), r.uniform(0, 3); c, s = .018 * cos(g), .018 * sin(g)
        f.malla([(x - .004, y, 0), (x + .004, y, 0), (x + d, y, h)], [(0, 1, 2)], tono("b98f42", 1, 0)); f.malla([(x + d, y, h - .06), (x + d + c, y + s, h), (x + d * 1.3, y, h + .09), (x + d - c, y - s, h)], [(0, 1, 2), (0, 2, 3)], tono("efcf7a", 1, 0))
def lavanda(f):
    copa(f, (0, 0, .10), (.24, .24, .16), ("5d6e48", "8d9c66"), 2, 6, 3); r = random.Random(4)
    for i in range(18): a, d, g = r.uniform(0, 6.3), r.uniform(.05, .22), r.uniform(0, 3); x, y, h, c, s = 1.4 * d * cos(a), 1.4 * d * sin(a), r.uniform(.30, .42), .024 * cos(g), .024 * sin(g); f.malla([(x * .9, y * .9, h - .14), (x + c, y + s, h - .05), (x * 1.1, y * 1.1, h + .04), (x - c, y - s, h - .05)], [(0, 1, 2), (0, 2, 3)], r.choice(("8a6fc0", "7a5fb2", "a08ad2")))
def repollo(f): copa(f, (0, 0, .10), (.17, .17, .13), ("5f8a4c", "b5cf86"), 2, 8, 5, .22); hojas(f, 8, (.10, .16), .14, (.10, .18), ("4f7a42", "9fc274"), 4, .10)


# --- lo que se tira, se roba o se araña -----------------------------------------------------
def pan(f):       # una rebanada; cuelga un poco, para que en la boca no tape los ojos
    borde = [(-.075, -.062), (.075, -.062), (.080, .020), (.092, .042), (.078, .078), (.030, .090), (-.030, .090), (-.078, .078), (-.092, .042), (-.080, .020)]
    for e, y0, y1, t in ((1., -.014, .014, "b9743a"), (.86, -.0165, .0165, "f3dcae")): n = len(borde); f.malla([(x * e * .84, y, z * e * .84 - .038) for y in (y0, y1) for x, z in borde], [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, k + n, (k + 1) % n + n, (k + 1) % n) for k in range(n)], t)
def baguettes(f):
    for i, (x, g) in enumerate(((-.12, .06), (0, -.05), (.12, .02))): f.tubo([((x + g * u, .30 * u, .04 + .004 * i), r, r * .8, {}) for u, r in ((-1, .008), (-.85, .032), (-.3, .043), (.3, .043), (.85, .032), (1, .008))], ("d59a52", "cf8f46", "dca45c")[i], 10); [viga(f, (x + g * u - .02, .30 * u - .02, .078 + .004 * i), (x + g * u + .02, .30 * u + .02, .078 + .004 * i), .012, .008, "f3dcae") for u in (-.6, -.2, .2, .6)]
def lechera(f): f.tubo([((0, 0, z - .26), r, r, {}, Z) for z, r in ((0, .125), (.30, .13), (.37, .085), (.43, .080), (.46, .10), (.48, .10), (.50, .092), (.52, .03))], "b9c0c2", 18); [f.tubo([((0, 0, z - .275), .134, .134, {}, Z), ((0, 0, z - .25), .134, .134, {}, Z)], "8f979a", 18) for z in (.04, .28)]; [f.tubo([((s * .085, 0, .14), .010, .010, {}), ((s * .15, 0, .12), .010, .010, {}), ((s * .125, 0, .02), .010, .010, {})], "8f979a", 5) for s in (1, -1)]
def queso(f):     # horma con un gajo menos
    n = 17; v = [(0, 0, -.07), (0, 0, .07)] + [(.19 * cos(a), .19 * sin(a), z) for a in np.linspace(.35, math.tau - .35, n) for z in (-.07, .07)]; c = [(0, 2 + 2 * k + 2, 2 + 2 * k) for k in range(n - 1)] + [(1, 3 + 2 * k, 5 + 2 * k) for k in range(n - 1)]; f.malla(v, c + [(2 + 2 * k, 4 + 2 * k, 5 + 2 * k, 3 + 2 * k) for k in range(n - 1)], "e8a93c"); f.malla([v[0], v[1], v[3], v[2]], [(0, 1, 2, 3)], "f7dc86"); f.malla([v[0], v[1], v[-1], v[-2]], [(3, 2, 1, 0)], "f7dc86")
def tarro(f): f.tubo([((0, 0, z - .06), r, r, {}, Z) for z, r in ((0, .045), (.10, .047), (.12, .040), (.12, .034), (.08, .034))], "dfe6e4", 12); f.tubo([((0, 0, .015), .0475, .0475, {}, Z), ((0, 0, .035), .0475, .0475, {}, Z)], "4f9ac0", 12); f.tubo([((0, 0, .02), .034, .034, {}, Z), ((0, 0, .045), .034, .034, {}, Z)], "d9534a", 12); [palo(f, (.012 * s, 0, .0), (.045 * s, .02 * s, .20), .006, "b08457", 5) for s in (1, -1)]
def boina(f): f.bola((0, 0, 0), (.135, .125, .036), "a8322d", None, 16, 6); f.tubo([((0, 0, -.032), .082, .080, {}, Z), ((0, 0, -.010), .09, .088, {}, Z)], "8a2824", 14); palo(f, (0, 0, .03), (.006, 0, .058), .007, "8a2824", 5)
def espantapajaros(f):      # origen en el piso
    palo(f, (0, 0, -.3), (0, 0, 1.55), .04, MADERA); palo(f, (-.72, 0, 1.18), (.72, 0, 1.18), .035, MADERA); f.tubo([((0, 0, .62), .26, .19, {}, Z), ((0, 0, .95), .20, .15, {}, Z), ((0, 0, 1.24), .22, .14, {}, Z), ((0, 0, 1.30), .07, .07, {}, Z)], "5f7fa8", 12)
    for s in (1, -1): f.tubo([((s * .16, 0, 1.18), .10, .10, {}), ((s * .60, 0, 1.17), .085, .085, {})], "5f7fa8", 9); [viga(f, (s * .58, 0, 1.17), (s * .78, .05 * sin(k * 2.1), 1.17 + .07 * cos(k * 1.3)), .018, .018, "e0bd62") for k in range(6)]
    f.bola((0, 0, 1.48), (.17, .16, .18), "e3c890", None, 12, 8); [f.bola((s * .06, -.145, 1.51), .022, "2a2320", None, 7, 5) for s in (1, -1)]; f.tubo([((-.07, -.135, 1.42), .007, .007, {}), ((0, -.155, 1.40), .007, .007, {}), ((.07, -.135, 1.42), .007, .007, {})], "7a3a2c", 5)
    f.tubo([((0, 0, 1.59), .33, .33, {}, Z), ((0, 0, 1.61), .17, .17, {}, Z), ((0, 0, 1.80), .13, .13, {}, Z), ((0, 0, 1.83), .02, .02, {}, Z)], "cfa050", 14); f.tubo([((0, 0, 1.62), .176, .176, {}, Z), ((0, 0, 1.67), .163, .163, {}, Z)], "a8322d", 14)
    for k in range(10): q = math.tau * k / 10; viga(f, (.2 * cos(q), .15 * sin(q), .64), (.24 * cos(q), .18 * sin(q), .48), .02, .02, "e0bd62")
def lienzo(f):      # el mismo paisaje, con un gato naranja en la orilla
    f.caja((0, 0, 0), (.95, .035, .70), "efe4cc"); y = -.020; p = lambda pts, t, d: f.malla([(a, y - d, b) for a, b in pts], [tuple(range(len(pts)))], t)
    p([(-.45, -.33), (.45, -.33), (.45, .33), (-.45, .33)], "a9cfe0", 0); p([(-.45, .02), (-.2, .24), (-.05, .10), (.12, .27), (.45, .04), (.45, -.1), (-.45, -.1)], "9d9a90", .002); p([(-.45, -.33), (.45, -.33), (.45, .02), (.1, .06), (-.45, .03)], "9aae55", .004); p([(.06, .05), (.12, .05), (.40, -.33), (.10, -.33), (.20, -.12)], "6fa5bd", .006); aro = lambda x, z, a, b: [(x + a * cos(t), z + b * sin(t)) for t in np.linspace(0, math.tau, 12, False)]
    p(aro(-.06, -.17, .045, .075), "e08a3a", .008); p(aro(-.06, -.075, .034, .030), "e08a3a", .009); [p([(-.06 + s * .010, -.055), (-.06 + s * .034, -.065), (-.06 + s * .028, -.022)][::s], "e08a3a", .010) for s in (1, -1)]; p([(-.09, -.235), (-.15, -.205), (-.165, -.15), (-.150, -.15), (-.138, -.195), (-.08, -.215)], "e08a3a", .007)


REDONDOS = ("alamo", "roble", "arbusto", "roca", "lavanda", "repollo")      # sin aristas marcadas
NO_SON = {"copa", "hojas", "muro", "palo", "techo", "tono", "ventana", "viga", "exportar", "limpiar"}
if __name__ == "__main__":
    os.makedirs(SALIDA, exist_ok=True)
    for nombre, fn in [(k, v) for k, v in list(globals().items()) if callable(v) and getattr(v, "__module__", "") == "__main__" and k not in NO_SON]:
        if len(sys.argv) > 1 and nombre not in sys.argv[1:]: continue
        limpiar(); f = Figura(); fn(f); o = f.objeto(nombre, 180 if nombre in REDONDOS else 40, nombre != "puente"); exportar(os.path.join(SALIDA, nombre + ".glb")); print(nombre, sum(len(q.vertices) - 2 for q in o.data.polygons))
