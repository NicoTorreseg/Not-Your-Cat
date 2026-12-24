"""La gente de la campina: el panadero, la granjera y la pintora.
Uso: python arte/pueblo/campo.py [panadero] [granjera] [pintora]"""
import math, os, sys
import bpy
import numpy as np
from mathutils import Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from armado import cejas, ojos, piel, terminar
from duenos import CARA, bolsillo, caja_blanda, hacer, panuelo, punos, tira, vuelta, zapato
from humano import Persona, color, suave
from pelo import casco, centro, cola, direccion
from vecinos import abrir_frente, brazos, corte_mangas, faja, solapas, suela_de, tronco
cos, sin, pi = math.cos, math.sin, math.pi


def panel(p, z0, z1, ancho, tono, sale=.010, pesos=None, k=12, m=12):
    """Un pano que cae por delante, apoyado en la ropa: delantal o pechera. ancho(z): medio ancho."""
    s = p.superficie(); v = []; cae = [None] * (k + 1)      # donde no hay cuerpo atras, la tela cuelga derecha
    for z in np.linspace(z1, z0, m):
        fila = []
        for h in range(k + 1):
            x = (h / k - .5) * 2 * ancho(z); q = s.ray_cast(Vector((x, -.6, z)), Vector((0, 1, 0)), .62)[0]; y = cae[h] if q is None else q[1] - sale
            fila.append(y if cae[h] is None or pesos is None else min(y, cae[h] + .012))
        cae = [min(c for c in (*fila, 9.) if c is not None) if y is None else y for y in fila]
        v += [((h / k - .5) * 2 * ancho(z), cae[h] - .003 * abs(sin(h * 1.7)) * (z1 - z), z) for h in range(k + 1)]
    f = [[i * (k + 1) + h, (i + 1) * (k + 1) + h, (i + 1) * (k + 1) + h + 1, i * (k + 1) + h + 1] for i in range(m - 1) for h in range(k)]
    w = None if pesos is None else np.array([p.mezcla(pesos(np.array(q))) for q in v]); p.agregar(v, f, tono, w, tela=True, ao=.25); return v


def pantalon(p, tono, claro, cint, abajo, ancho=.012):
    kn = p.j["joint-l-knee"][1]; p.prenda(lambda v, w: ancho + .012 * suave(.70, .30, v[:, 2]), [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, abajo), (0, 0, -1), None)],
        lambda v: color(tono) + (color(claro) - color(tono)) * (.6 * np.exp(-((v[:, 1] - kn + .06) / .04) ** 2) * np.exp(-((v[:, 2] - .55) / .2) ** 2))[:, None], 9, .010, lambda v, w: .0035 * np.sin(v[:, 2] * 85 + v[:, 0] * 35) * suave(.36, .20, v[:, 2]))


def remera(p, tono, cint, cuello=(-.6, .008), manga=.55, infla=.011, baja=.04):
    T = tronco(p); n = p.j["joint-neck"]; B = brazos(p)
    p.prenda(lambda v, w: infla + .006 * suave(cint + .06, cint, v[:, 2]) + .003 * B(v), [((0, 0, cint - baja), (0, 0, -1), T), ((0, n[1], n[2] + cuello[1]), (0, cuello[0], 1), T)] + corte_mangas(p, manga), tono, 10, .008, pliegues=lambda v, w: .0032 * np.sin(v[:, 2] * 76 + np.abs(v[:, 0]) * 58) * B(v))


def bigote(p, tono, claro):
    a = p._piel; mz = p.boca_z
    for x in (1, -1):
        P = [p.frente(a, x * u, mz + w, .004)[0] for u, w in ((.001, .0125), (.012, .0135), (.024, .0095), (.034, .006))]; P.append(P[-1] + np.array([x * .008, .002, .007]))
        p.tubo(P, [(.0055, .0065), (.007, .0085), (.0065, .008), (.0045, .005), (.0012, .0012)], claro, 10, cara=True, ao=.4)


def sombrero_paja(p, tono, cinta):
    c = centro(p) + np.array([0, .004, .066]); inclina = lambda q: q + np.array([0, 0, -.10 * (q[1] - c[1])]); n = 30
    for zs, rs, t in (((0, .004, .008), (.172, .178, .100), tono), ((.004, .045, .074, .084), (.104, .096, .080, .030), tono), ((.008, .026), (.1055, .101), cinta)):
        v = [inclina(c + np.array([r * cos(math.tau * h / n) * .94, r * sin(math.tau * h / n) * 1.06, z + (.010 * sin(math.tau * h / n * 2) if r > .15 else 0)])) for z, r in zip(zs, rs) for h in range(n)]
        f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(len(zs) - 1) for h in range(n)] + [[(len(zs) - 1) * n + h for h in range(n)]]; f += [k[::-1] for k in f]
        base = color(t); p.agregar(v, f, lambda q, b=base: b * (.90 + .14 * np.sin(np.hypot(q[:, 0], q[:, 1] - c[1]) * 520)[:, None]), fijo="cabeza", ao=.5)


def panadero():
    """Panza, bigote, delantal largo y gorro blanco."""
    p = Persona("male", .30, .15, .62, 1.68, 1.2, CARA | {"head/head-round": .35, "*cheek/cheek-volume-incr": .5, "*eyes/eye-scale-incr": .8, "*eyes/eye-bag-decr": .7, "nose/nose-scale-horiz-incr": .35, "head/head-age-decr": .1}, ojos=.24, juntar=3.5, origen="caucasian", curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(9, .85); p.cerrar_boca()
    J = p.j; cint = J["joint-spine-4"][2] - .005; zc, zn = J["joint-pelvis"][2], J["joint-neck"][2]
    zapato(p, "5b4638", "cdbfa8", "4a382c", .105)
    p.prenda(lambda v, w: .013 + .012 * suave(.7, .3, v[:, 2]), [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, .10), (0, 0, -1), None)], "7d8d9c", 9, .010)
    remera(p, "f2ede2", cint, (-.5, .012), .95, .013); punos(p, .92, "e2dac9", .014)
    pol = p.pollera(zc + .02, J["joint-l-knee"][2]); v = panel(p, .40, cint + .015, lambda z: .135 + .02 * (cint - z) / cint, "fbf8f0", .012, pol); p.tubo(v[-13:], (.003, .005), "e6dfd0", 6, tela=True)
    panel(p, cint - .01, zn - .115, lambda z: .095 + .035 * (zn - .115 - z) / (zn - cint), "fbf8f0", .012); faja(p, cint - .012, cint + .014, "ece5d6", .016)
    panuelo(p, "3f6fa5", "34608f")
    ojos(p, "6b4a30", "4a3528", False, 1.18, .22, 1.05); p.dientes(); R, C = "5c4636", "8a705a"; cejas(p, "5c4636", 2.6, .24, .95, .0, True); bigote(p, R, C)
    casco(p, [(0, 38), (30, 34), (50, 14), (62, 0), (72, -20), (80, -22), (88, -4), (98, 2), (110, -16), (126, -36), (145, -46), (180, -50)], lambda a, e: .006 + .004 * suave(0, 40, e), R, C, (180, 10), 14, .002)
    # gorro de panadero: una banda y la copa caida
    c = centro(p) + np.array([0, .004, .052]); V = lambda rs, n=26: [c + np.array([r * cos(math.tau * h / n) * .93, r * sin(math.tau * h / n) * 1.08, z]) + d for z, r, d in rs for h in range(n)]; n = 26; cero = np.zeros(3)
    for rs in ([(-.004, .101, cero), (.038, .100, cero)], [(.036, .099, cero), (.052, .122, np.array([.006, .004, 0])), (.078, .124, np.array([.012, .008, 0])), (.098, .092, np.array([.014, .010, 0])), (.103, .03, np.array([.014, .010, 0]))]):
        f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(len(rs) - 1) for h in range(n)] + [[(len(rs) - 1) * n + h for h in range(n)]]; p.agregar(V(rs), f, "fbf8f0" if len(rs) > 2 else "efe8da", fijo="cabeza", ao=.5)
    return terminar(p, "panadero", piel(p, "f0b996", "c87a68", "dd7f66", cuenca=.10, edad=.2), detalle=.42), p


def granjera():
    """Overol, camisa a cuadros, botas y sombrero de paja."""
    p = Persona("female", .16, .25, -.05, 1.64, 1.2, CARA | {"*eyes/eye-scale-incr": .9, "*eyes/eye-bag-decr": .6, "nose/nose-scale-horiz-decr": .3, "chin/chin-triangle": .15, "torso/measure-waist-circ-decr": .2}, ojos=.28, juntar=4., origen="caucasian", piernas=1.03, curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(11, .9); p.cerrar_boca()
    J = p.j; T = tronco(p); cint = J["joint-spine-4"][2] + .005; zn = J["joint-neck"][2]
    zapato(p, "4f6b45", "2f3f2c", "46603e", .30, (.302, "3f5638", .010))
    p.prenda(lambda v, w: .014 + .012 * suave(.7, .34, v[:, 2]), [((0, 0, cint + .085), (0, 0, 1), None), ((0, 0, .27), (0, 0, -1), None)], lambda v: color("3f5f86") + (color("6484aa") - color("3f5f86")) * (.5 * np.exp(-((v[:, 2] - .55) / .16) ** 2) * (v[:, 1] < 0))[:, None], 10, .010, minimo=.012)
    remera(p, "c4584e", cint + .06, (-.75, .022), 1.0, .008, 0); punos(p, .97, "e8dcc8", .014)
    panel(p, cint + .05, zn - .150, lambda z: .088 + .03 * (zn - .15 - z) / (zn - cint), "3f5f86", .012); [tira(p, (x * .075, zn - .150), (x * .088, zn - .012), "35537a", .013, sale=.008) for x in (1, -1)]; [tira(p, (x * .090, zn - .010), (x * .050, cint + .07), "35537a", .013, True, .008) for x in (1, -1)]
    s = p.superficie(); [p.bola(p.frente(s, x * .075, zn - .160, .004)[0], (.008, .004, .008), "e2b84e", 10, 5, tela=True) for x in (1, -1)]
    q = p.frente(s, 0, (cint + zn) / 2 - .035, .006)[0]; caja_blanda(p, q, (.040, .006, .032), "35537a", (0, 1, 0), "torso")
    ojos(p, "4a6f8a", "3b261c", False, 1.18, .40, 1.05); p.dientes(); R, C = "c08a3e", "e6bd6e"; cejas(p, "9a6d34", 1.8, .28, .95, .02, True)
    casco(p, [(0, 32), (22, 28), (40, 20), (56, 4), (70, -18), (80, -8), (92, 0), (106, -18), (122, -42), (145, -54), (180, -58)], lambda a_, e: .009 + .004 * suave(0, 50, e), R, C, (150, -10), 11, .003)
    n = centro(p) + direccion(150, -38) * .10; cola(p, [n, n + (.012, .012, -.035), n + (.030, -.030, -.085), n + (.030, -.075, -.150), n + (.022, -.085, -.215)], [.020, .024, .023, .020, .006], R, C, chato=.9, cuantos=3)
    for t, z in ((.80, -.185),): p.tubo([n + (.024 + cos(u) * .013, -.080 + sin(u) * .011, z) for u in np.linspace(0, math.tau, 12, False)], (.004, .005), "c4504a", 6, True, fijo="cabeza")
    sombrero_paja(p, "e2c07a", "c4504a"); return terminar(p, "granjera", piel(p, "f0b78f", "c96a5c", "e07a60", cuenca=.08), detalle=.42), p


def pintora():
    """Pelo gris corto, anteojos redondos, guardapolvo manchado y panuelo amarillo."""
    p = Persona("female", .52, -.05, .05, 1.60, 1.2, CARA | {"head/head-age-decr": 0., "*eyes/eye-scale-incr": .9, "*eyes/eye-bag-decr": .8, "nose/nose-scale-horiz-decr": .2, "torso/measure-waist-circ-decr": .1}, ojos=.26, juntar=4., origen="caucasian", curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(10, .85); p.cerrar_boca()
    J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2]; zc, zn = J["joint-pelvis"][2], J["joint-neck"][2]
    zapato(p, "2f2f3a", "c9bda8", "2a2a34", .10); pantalon(p, "3a3a48", "4d4d5e", cint, .092, .009)
    g = np.random.default_rng(7); cs = [(np.array([g.uniform(-.16, .16), -.1, g.uniform(.55, 1.2)]), g.uniform(.007, .020), color(t)) for t in ("d9534a", "f0c33c", "4f9ac0", "f7f1e3", "7ab06a") * 6]; azul = color("5f86a8")
    def manchas(v):
        c = np.tile(azul, (len(v), 1))
        for q, r, t in cs: k = (np.hypot(v[:, 0] - q[0], v[:, 2] - q[2]) < r) & (v[:, 1] < .02); c[k] = t
        return c
    remera(p, manchas, cint, (-.42, .024), 1.05, .017, .0); punos(p, 1.02, "4f7596", .015)
    zs = np.linspace(.60, cint + .015, 10); arbol = p.superficie(); base = [p.contorno(z, 40, .014, arbol=arbol) for z in np.linspace(zc - .06, cint + .015, 6)]; cad = np.maximum.reduce(base[:4]); an = np.arange(40) * math.tau / 40; radios = []
    for z in zs: t = float(suave(zc - .02, .60, z)); ar = float(suave(zc, cint + .015, z)); c = p.contorno(max(z, zc - .06), 40, .014, arbol=arbol); radios.append((cad * (1 - ar) + c * ar) * (1 + .13 * t) + .005 * np.sin(an * 8) * t)
    p.anillos(list(zs), radios, manchas, p.pollera(zc + .02, J["joint-l-knee"][2]), ao=.35); s = p.superficie()
    for l in (1, -1): q = p.frente(s, l * .085, zc + .02, .006)[0]; caja_blanda(p, q, (.042, .006, .046), "557b9c", (0, 1, 0), "raiz")
    panuelo(p, "e8b93f", "c99a2c")
    ojos(p, "5c7a5a", "3f322c", False, 1.18, .30, 1.05); p.dientes(); R, C = "a9a6a6", "dedcda"; cejas(p, "8c8686", 1.7, .28, .95, .02, True)
    casco(p, [(-180, -52), (-150, -56), (-125, -54), (-104, -48), (-90, -44), (-76, -40), (-64, -18), (-48, 6), (-26, 18), (-4, 27), (14, 33), (26, 29), (42, 16), (58, -6), (72, -36), (90, -44), (106, -48), (125, -54), (150, -56)], lambda a, e: .012 + .012 * suave(30, -30, e) + .008 * suave(20, 60, e), R, C, (14, 60), 10, .003)
    e, r = p.ojo["D"]; s = p._piel      # anteojos
    for x in (1, -1):
        c = np.array([x * e[0], e[1] - r * 1.35, e[2] - r * .05]); p.tubo([c + (cos(t) * r * 1.32, 0, sin(t) * r * 1.25) for t in np.linspace(0, math.tau, 26, False)], (.0016, .0020), "c4504a", 6, True, fijo="cabeza", ao=0)
        o = p.oreja(); p.tubo([c + (x * r * 1.32, 0, .003), (x * (o[0] - .004), (c[1] + o[1]) / 2, c[2] + .004), (x * (o[0] - .002), o[1] - .004, o[2] + .014)], (.0015, .0018), "c4504a", 6, fijo="cabeza", ao=0)
    p.tubo([(-(e[0] - r * 1.32), e[1] - r * 1.35, e[2]), (0, e[1] - r * 1.5, e[2] + .003), (e[0] - r * 1.32, e[1] - r * 1.35, e[2])], (.0016, .0018), "c4504a", 6, fijo="cabeza", ao=0)
    return terminar(p, "pintora", piel(p, "efbf9f", "c46c66", "de8570", cuenca=.10, edad=.35), detalle=.42), p


if __name__ == "__main__": hacer((panadero, granjera, pintora))
