"""La duena y el dueno del gato: jovenes, casuales y mas de pelicula animada que los vecinos.
Uso: python arte/pueblo/duenos.py [duena] [dueno]"""
import math, os, sys
import bpy
import numpy as np
from mathutils import Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
import vecinos as V
from vecinos import abrir_frente, brazos, corte_mangas, faja, fuera_boca, pelo_corto, solapas, suela_de, tronco
from taller import limpiar
from humano import Persona, alisar, color, suave
from armado import cejas, esqueleto, ojos, piel, terminar
cos, sin, pi = math.cos, math.sin, math.pi; uni = lambda v: np.array(v, float) / (np.linalg.norm(v) + 1e-9)


def mecha(p, pts, ancho, tono, punta, grosor=.42, afuera=None, **k):
    """Un mechon grande: ancho en la raiz y con punta, como en los dibujos animados."""
    P = np.array(pts, float); t = np.linspace(0, 1, 9); P = np.array([[np.interp(q, np.linspace(0, 1, len(P)), P[:, e]) for e in range(3)] for q in t]); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4; P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4
    r = [ancho * (.55 + .45 * sin(pi * min(q * 1.6, .5) if q < .3125 else pi / 2)) * (1 - max(0, q - .35) / .65) ** .8 + .0008 for q in t]; a, b = color(tono), color(punta); L = np.linalg.norm(np.diff(P, axis=0), axis=1).sum(); o = P[0]
    p.tubo(P, [(q, q * grosor) for q in r], lambda v: a + (b - a) * (suave(.1, 1., np.linalg.norm(v - o, axis=1) / L))[:, None], 8, arriba=(0, 0, 1) if afuera is None else afuera, **{"fijo": "cabeza", **k})


def craneo(p, az, el, sale=.0):
    """Punto del craneo: az 0 al frente, positivo a su izquierda; el en grados desde la horizontal."""
    c = np.array([0, p.oreja()[1] - .012, p.ojo["D"][0][2] + .022]); a, e = math.radians(az), math.radians(el); d = np.array([sin(a) * cos(e), -cos(a) * cos(e), sin(e)]); h = p._piel.ray_cast(Vector(c + d * .4), Vector(-d))[0]; return np.array(h) + d * sale, d


def panuelo(p, tono, punta):
    z = p.j["joint-neck"][2] + .022; c = np.array([0, p.j["joint-neck"][1] + .006, z]); s = p.superficie(); pts = []
    for t in np.linspace(0, math.tau, 26, False): d = np.array([cos(t), sin(t), 0]); h = s.ray_cast(Vector(c + d * .2), Vector(-d))[0]; pts.append(np.array(h) + d * .006 + np.array([0, 0, .016 * sin(t)]))
    P = np.array(pts); P = (P + np.roll(P, 1, 0) + np.roll(P, -1, 0)) / 3; p.tubo(P, (.010, .017), tono, 10, True, tela=True); k = P[19] + np.array([0, -.010, -.004]); p.bola(k, (.014, .011, .013), punta, 10, 6, tela=True)
    for x in (1, -1): p.tubo([k, k + (x * .012, -.006, -.022), k + (x * .022, -.004, -.052)], [(.006, .005), (.013, .004), (.003, .002)], tono, 8, tela=True)


def apoyar(p, s, x, z, sale, atras):
    """Punto de la ropa visto de frente; si pasa por encima del hombro, baja hasta tocarla."""
    y = Vector((0, -1 if atras else 1, 0))
    while s.ray_cast(Vector((x, -y[1], z)), y)[0] is None: z -= .006
    return p.frente(s, x, z, sale, atras)[0]


def tira(p, de, a, tono, ancho=.017, atras=False, sale=.005, n=26):
    """Correa apoyada sobre la ropa, entre dos puntos (x, z) vistos de frente o de atras."""
    s = p.superficie(True); P = np.array([apoyar(p, s, de[0] + (a[0] - de[0]) * t, de[1] + (a[1] - de[1]) * t, sale, atras) for t in np.linspace(0, 1, n)]); g = -1 if atras else 1; y = np.pad(P[:, 1] * g, 2, "edge"); P[:, 1] = g * np.min([y[i:i + n] for i in range(5)], axis=0); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4; T = np.gradient(P, axis=0); n_ = np.tile([0, 1. if atras else -1., 0], (n, 1)); p.tubo(P, (.004, ancho), tono, 8, arriba=np.cross(T, n_), tela=True); return P


def huella(p, c, n, r, tono, **k):
    """Una huellita de gato bordada."""
    n = uni(n); x = uni(np.cross((0, 0, 1), n)); y = np.cross(n, x); c = np.array(c)
    for u, w, q in ((0, -.35, .62), (-.95, .45, .30), (-.36, .95, .32), (.36, .95, .32), (.95, .45, .30)): m = c + (x * u + y * w) * r; p.tubo([m - n * .003, m, m + n * .003, m + n * .0045], [(q * r, q * r), (q * r, q * r), (q * r * .9, q * r * .9), (q * r * .5, q * r * .5)], tono, 10, arriba=y, ao=.3, **k)


def zapato(p, tela, suela, puntera, alto, cana=None):
    pinta = lambda v: color(tela) + (color(puntera) - color(tela)) * (suave(p.j["joint-l-foot-1"][1] - .012, p.j["joint-l-foot-1"][1] - .030, v[:, 1]))[:, None]
    p.prenda(lambda v, w: .017 + .007 * suave(alto - .04, alto, v[:, 2]), [((0, 0, alto), (0, 0, 1), None)], pinta, 6, .012)
    if cana: z, t, g = cana; [p.tubo([np.array([p.j[f"joint-{l}-ankle"][0] + .046 * cos(a), p.j[f"joint-{l}-ankle"][1] + .012 + .054 * sin(a), z]) for a in np.linspace(0, math.tau, 18, False)], (g * .8, g), t, 8, True, tela=True) for l in "lr"]
    for s, l in (("D", "l"), ("I", "r")):
        suela_de(p, l, s, suela, .024, 1.42); y0, x0 = p.j[f"joint-{l}-foot-1"][1], p.j[f"joint-{l}-foot-1"][0]; a = p.superficie()
        for i in range(4):      # cordones
            y = y0 + .012 + i * .020; h = a.ray_cast(Vector((x0, y, .3)), Vector((0, 0, -1)))[0]
            if h is not None and h[2] < alto + .02: p.tubo([(x0 - .017, y, h[2] - .002), (x0, y - .003, h[2] + .004), (x0 + .017, y, h[2] - .002)], (.0028, .0028), "f5efe2", 5, fijo=f"pie_{s}")


def bolsillo(p, x, z, medida, tono, tapa, lado, hueso):
    s = p.superficie(True); d = Vector((-lado, 0, 0)); h = np.array(s.ray_cast(Vector((lado * .6, x, z)), d)[0]); w, a, g = medida
    p.tubo([h + (0, 0, -a), h + (lado * .004, 0, -a * .9), h + (lado * .004, 0, a * .5), h + (0, 0, a * .6)], [(g * .5, w * .85), (g, w), (g, w), (g * .5, w)], tono, 10, arriba=(0, 1, 0), fijo=hueso); p.tubo([h + (lado * .003, 0, a * .25), h + (lado * .008, 0, a * .35), h + (lado * .006, 0, a * .75)], [(g * .8, w * 1.02), (g * 1.05, w * 1.08), (g * .6, w * 1.02)], tapa, 10, arriba=(0, 1, 0), fijo=hueso)


def pecas(p, tono):
    s = p.superficie(); e, r = p.ojo["D"]
    for x, z, q in ((.60, -1.35, 1.), (.95, -1.55, .8), (1.25, -1.30, .9), (.85, -1.15, .7), (1.45, -1.60, .7)):
        for l in (1, -1): p.bola(p.frente(s, l * (e[0] * .55 + r * x), e[2] + r * z, .0002)[0], .0013 * q, tono, 6, 4, cara=True, ao=0)


def duena():
    p = Persona("female", 0., .1, -.12, 1.60, 1.24, {"head/head-age-decr": .9, "head/head-round": .45, "*eyes/eye-bag-decr": 1., "*eyes/eye-scale-incr": .8, "*eyes/eye-height2-incr": .35, "*eyes/eye-trans-down": .35, "mouth/mouth-trans-up": .35, "mouth/mouth-laugh-lines-out": .8, "nose/nose-hump-decr": .5, "*cheek/cheek-volume-incr": .4, "neck/neck-scale-horiz-decr": .4, "chin/chin-triangle": .4, "nose/nose-scale-vert-decr": .8, "nose/nose-scale-horiz-decr": .75, "nose/nose-scale-depth-decr": .5, "nose/nose-point-up": .5, "mouth/mouth-lowerlip-volume-incr": .45, "mouth/mouth-upperlip-volume-incr": .25, "*cheek/cheek-bones-incr": .3, "mouth/mouth-angles-up": .4}, ojos=.42, curva_dedos=(24, 26), juntar=4., origen="caucasian", piernas=1.09); p.alisar_ojeras(); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] + .010; zn = J["joint-neck"][2]
    zapato(p, "8a5532", "f0e6d2", "6f4226", .262, (.266, "e9dfca", .015))
    pant = lambda v, w: .010 + .014 * suave(.62, .40, v[:, 2]) - .003 * suave(cint - .05, cint, v[:, 2])
    p.prenda(pant, [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, .285), (0, 0, -1), None)], "3f6f73", 9, .010, lambda v, w: .0032 * np.sin(v[:, 2] * 90 + v[:, 0] * 40) * suave(.60, .42, v[:, 2]))
    vuelta(p, .292, "5d9094"); [bolsillo(p, J[f"joint-{l}-knee"][1] + .012, .60, (.040, .055, .011), "38646a", "4c8086", x, f"muslo_{s}") for l, x, s in (("l", 1, "D"), ("r", -1, "I"))]
    rem = lambda v: np.where((np.sin(v[:, 2] * 175) > .1)[:, None], color("f7f1e3"), color("e8d6c0")); p.prenda(lambda v, w: np.full(len(v), .007), [((0, 0, cint - .015), (0, 0, -1), T), ((0, J["joint-neck"][1], zn + .004), (0, -.55, 1), T)] + corte_mangas(p, .5), "f7f1e3", 9, .005)
    faja(p, cint - .016, cint + .016, "7a4a2c", .006); s = p.superficie(); q = p.frente(s, 0, cint, .003)[0]; p.tubo([q + np.array([x, 0, z]) for x, z in ((-.017, -.015), (.017, -.015), (.017, .015), (-.017, .015))], (.003, .004), "e2b84e", 6, True, tela=True)
    # campera corta, mostaza, abierta y arremangada
    z0, z1 = zn + .000, cint + .055; ab = lambda z: .046 + .030 * (z0 - z) / (z0 - z1); k = len(p.partes)
    p.prenda(lambda v, w: .017 + .010 * suave(z1 + .10, z1 + .02, v[:, 2]) + .006 * B(v), [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .20), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.25, 1), T)] + corte_mangas(p, 1.30), "e3a02f", 13, .011, minimo=.015, pliegues=lambda v, w: .0035 * np.sin(v[:, 2] * 78 + np.abs(v[:, 0]) * 60) * B(v)); abrir_frente(p, k, ab, J["joint-neck"][1], z1, z0); solapas(p, "b9761c", ab, z0, z1, .019); punos(p, 1.27, "b9761c", .012)
    panuelo(p, "c9403a", "a92f2c")
    # morral cruzado, con una huellita
    f = tira(p, (-.092, zn - .006), (.135, cint - .035), "6b3f27", .012, sale=.010); tira(p, (-.092, zn - .006), (.135, cint - .035), "6b3f27", .012, True, .010); c = np.array([.178, .010, cint - .115]); caja_blanda(p, c, (.034, .080, .062), "8f5a35", (1, 0, 0), "raiz"); caja_blanda(p, c + (.012, 0, .030), (.030, .084, .036), "a86c41", (1, 0, 0), "raiz"); huella(p, c + (.040, 0, -.028), (1, 0, 0), .016, "f6e7cc", fijo="raiz"); reloj(p, "I", "35313a", "f1e2b8")
    ojos(p, "3f8a5c", "3a2018", False); R, C, D = "a8431f", "e07a35", "7f2f17"; e, r = p.ojo["D"]; o = p.oreja()
    pelo_corto(p, R, 2.75, .017, .012, .0, C, lambda v: np.arctan2(v[:, 0], v[:, 2] - e[2] - .02) * 15); cejas(p, D, 1.75, .42, .95, .05)
    # cola alta, flequillo abierto y mechones sueltos
    n, d = craneo(p, 180, 52, .020); d = uni(d + (0, .5, .2)); [p.tubo([n + d * .010 + (cos(a) * .017 * np.array([1, 0, 0]) + sin(a) * .017 * uni(np.cross(d, (1, 0, 0)))) for a in np.linspace(0, math.tau, 14, False)], (.006, .008), "c9403a", 6, True, fijo="cabeza")]
    for i in range(9): a = (i - 4) / 4; w = .030 - .008 * abs(a); b = n + d * .012 + np.array([a * .012, 0, 0]); mecha(p, [b, b + d * .045 + (a * .030, .010, .020), b + d * .075 + (a * .050, .022, -.040), b + d * .070 + (a * .052, .026, -.115), b + d * .045 + (a * .030 + .012 * (-1) ** i, .030, -.185 - .02 * (i % 3))], w, (R, D, R)[i % 3], C, .55, (0, 1, .2))
    for x, lista in ((1, ((6, 74, .030, .02), (20, 64, .032, .0), (40, 52, .030, -.01))), (-1, ((8, 76, .028, .02), (26, 62, .030, .0), (44, 50, .028, -.01)))):
        for az, el, w, q in lista: a, dd = craneo(p, x * az, el, .012); m, _ = craneo(p, x * (az + 20), 40, .018); b, _ = craneo(p, x * (az + 34), 14, .015); mecha(p, [a, (a + m) / 2 + dd * .012, m, b, b + (x * .006, -.004, -.018 + q)], w, R, C, .34, dd)
    for x in (1, -1): a, dd = craneo(p, x * 72, 30, .012); mecha(p, [a, a + (x * .008, -.012, -.040), a + (x * .010, -.018, -.090), a + (x * .002, -.022, -.135)], .013, D, C, .5, dd)
    pecas(p, "c98258"); return terminar(p, "duena", piel(p, "f3c3a0", "c9535a", "e2705a", cuenca=.12)), p


def dueno():
    p = Persona("male", 0., .22, -.10, 1.72, 1.21, {"head/head-age-decr": .8, "head/head-round": .2, "*eyes/eye-bag-decr": 1., "*eyes/eye-scale-incr": .75, "*eyes/eye-height2-incr": .95, "*eyes/eye-trans-down": .3, "mouth/mouth-trans-up": .3, "mouth/mouth-laugh-lines-out": .8, "nose/nose-hump-decr": .5, "nose/nose-scale-horiz-decr": .5, "nose/nose-scale-vert-decr": .6, "nose/nose-scale-depth-decr": .3, "chin/chin-width-incr": .35, "chin/chin-prominent-incr": .3, "head/head-square": .25, "mouth/mouth-angles-up": .4, "mouth/mouth-scale-horiz-incr": .3}, ojos=.46, curva_dedos=(24, 26), juntar=3.5, origen="caucasian", piernas=1.07); p.alisar_ojeras(); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] - .012; zn = J["joint-neck"][2]
    zapato(p, "c8443a", "f6f1e6", "f6f1e6", .125, (.128, "f0e8d8", .010))
    p.prenda(lambda v, w: .011 + .012 * suave(.70, .30, v[:, 2]), [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, .135), (0, 0, -1), None)], lambda v: color("3c5a86") + (color("6d8db8") - color("3c5a86")) * (.65 * np.exp(-((v[:, 1] - J["joint-l-knee"][1] + .06) / .04) ** 2) * np.exp(-((v[:, 2] - .55) / .20) ** 2))[:, None], 9, .010, lambda v, w: .0035 * np.sin(v[:, 2] * 85 + v[:, 0] * 35) * (suave(.36, .20, v[:, 2]) + .5 * suave(.70, .55, v[:, 2]) * suave(.44, .55, v[:, 2])))
    vuelta(p, .143, "7f9dc4")
    p.prenda(lambda v, w: .012 + .006 * suave(cint + .06, cint, v[:, 2]), [((0, 0, cint - .040), (0, 0, -1), T), ((0, J["joint-neck"][1], zn + .008), (0, -.6, 1), T)] + corte_mangas(p, .55), "f4ecdb", 9, .008)
    # camisa abierta, arremangada
    z0, z1 = zn - .002, cint - .105; ab = lambda z: .055 + .040 * (z0 - z) / (z0 - z1); k = len(p.partes)
    p.prenda(lambda v, w: .019 + .014 * suave(cint + .10, cint - .06, v[:, 2]) + .006 * B(v), [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .24), ((0, J["joint-neck"][1] + .02, zn + .036), (0, -.25, 1), T)] + corte_mangas(p, 1.05), "2f7d78", 13, .010, minimo=.017, pliegues=lambda v, w: .004 * np.sin(v[:, 2] * 74 + np.abs(v[:, 0]) * 55) * B(v) + .003 * np.sin(np.arctan2(v[:, 0], -v[:, 1]) * 8) * suave(cint + .08, cint - .08, v[:, 2])); abrir_frente(p, k, ab, J["joint-neck"][1], z1, z0); solapas(p, "3f9a92", ab, z0, z1, .017); punos(p, 1.02, "3f9a92", .016)
    # mochila con huellita
    c = np.array([0, p.frente(p.superficie(True), 0, (zn + cint) / 2, 0, True)[0][1] + .058, (zn + cint) / 2 + .012]); caja_blanda(p, c, (.125, .066, .165), "d98a34", (0, 1, 0), "torso"); caja_blanda(p, c + (0, .050, -.060), (.092, .036, .066), "c17326", (0, 1, 0), "torso"); caja_blanda(p, c + (0, .008, .120), (.120, .068, .050), "b8671f", (0, 1, 0), "torso"); huella(p, c + (0, .092, -.062), (0, 1, 0), .024, "fbeed6", fijo="torso"); p.tubo([c + (-.115, -.01, .178), c + (-.12, -.01, .185), c + (.12, -.01, .185), c + (.115, -.01, .178)], [(.02, .02), (.032, .032), (.032, .032), (.02, .02)], "5c7a4a", 12, fijo="torso")
    for x in (1, -1): tira(p, (x * .098, zn + .008), (x * .128, cint + .075), "8a4f1c", .015); s = p.superficie(True); P = []; [P.append(np.array(s.ray_cast(Vector((x * .098, y, zn + .2)), Vector((0, 0, -1)))[0]) + (0, 0, .004)) for y in np.linspace(J["joint-neck"][1] - .060, J["joint-neck"][1] + .075, 8)]; p.tubo(P, (.015, .004), "8a4f1c", 8, tela=True)
    reloj(p, "D", "6b3f27", "6b3f27"); reloj(p, "I", "35313a", "e9e2cf")
    ojos(p, "3b7fb0", "5a3422", False); R, C, D = "9a5a26", "e0a349", "6f3f1c"; e, r = p.ojo["D"]
    pelo_corto(p, R, 2.55, .013, .004, .010, C, lambda v: np.arctan2(v[:, 0], v[:, 2] - e[2] - .02) * 15); cejas(p, "6f3f1c", 2.0, .55, .98, .10)
    # corto a los costados, largo arriba y peinado hacia un lado
    for az, el, L, w, sube in [(-52, 40, .060, .024, .18), (-34, 47, .085, .030, .42), (-14, 52, .100, .034, .52), (8, 53, .100, .034, .50), (28, 50, .080, .030, .40)]:
        a, d = craneo(p, az, el, .008); f = uni((.72, -.34, sube * .62)); mecha(p, [a - d * .008, a + f * L * .35 + d * .014, a + f * L * .75 + d * .006, a + f * L - d * .010], w * 1.15, (R, D)[abs(az) % 4 // 2], C, .45, d)
    for q, (az, el) in enumerate([(-60, 62), (-20, 72), (30, 70), (70, 58), (110, 66), (180, 76), (250, 66), (140, 50), (180, 52), (220, 50), (100, 42), (260, 42), (160, 32), (200, 32)]):
        a, d = craneo(p, az, el, .006); f = np.array([.35, .85, -.05]); f = uni(f - d * f.dot(d)); L = .075; mecha(p, [a - d * .004, a + f * L * .35 + d * .010, a + f * L * .7 + d * .004, a + f * L - d * .010], .030, (R, D, R)[q % 3], (C, R)[q % 2], .36, d)
    return terminar(p, "dueno", piel(p, "eeb58e", "b9604f", "d8694e", cuenca=.14)), p


def vuelta(p, z, tono, alto=.017):
    """El dobladillo del pantalon arremangado."""
    s = p.superficie(True)
    for l in "lr":
        a, b = p.j[f"joint-{l}-knee"], p.j[f"joint-{l}-ankle"]; c = b + (a - b) * ((z - b[2]) / (a[2] - b[2])); c = np.array([c[0], c[1], z]); P = []
        for t in np.linspace(0, math.tau, 20, False): d = Vector((cos(t), sin(t), 0)); h = s.ray_cast(Vector(c) + d * .115, -d)[0]; P.append(np.array(h) + np.array(d) * .003 if h is not None and (np.array(h) - c) @ np.array(d) > 0 else c + np.array(d) * .06)
        P = np.array(P); P = (P + np.roll(P, 1, 0) + np.roll(P, -1, 0)) / 3; p.tubo(P, (.007, alto), tono, 8, True, tela=True)
def anillo_brazo(p, l, t, extra, arbol):
    h, c, m = (p.j[f"joint-{l}-{k}"] for k in ("shoulder", "elbow", "hand")); o, e = (h + (c - h) * t, uni(c - h)) if t < 1 else (c + (m - c) * (t - 1), uni(m - c)); u = uni(np.cross(e, (0, 1, 0))); w = np.cross(e, u); P = []
    for a in np.linspace(0, math.tau, 18, False): d = u * cos(a) + w * sin(a); q = arbol.ray_cast(Vector(o + d * .10), Vector(-d))[0]; P.append(np.array(q) + d * extra)
    P = np.array(P); return (P + np.roll(P, 1, 0) + np.roll(P, -1, 0)) / 3, e
def punos(p, t, tono, alto):
    s = p.superficie(True)
    for l in "lr": P, e = anillo_brazo(p, l, t, .003, s); p.tubo(P, (.006, alto), tono, 8, True, arriba=e, tela=True)
def reloj(p, s, correa, cara):
    l = "l" if s == "D" else "r"; P, e = anillo_brazo(p, l, 1.93, .002, p._piel); p.tubo(P, (.003, .010), correa, 8, True, arriba=e, fijo=f"antebrazo_{s}"); c = P.mean(0); q = P[np.argmax(P[:, 2])]; d = uni(q - c); p.tubo([q - d * .002, q + d * .003, q + d * .005], [(.013, .013), (.013, .013), (.011, .011)], cara, 12, arriba=e, fijo=f"antebrazo_{s}")
def caja_blanda(p, c, medida, tono, frente, hueso, n=20, m=9):
    """Una caja con las esquinas muy redondeadas (superelipse)."""
    v, f = [], []; c = np.array(c); mx, my, mz = medida; pw = lambda x, e: math.copysign(abs(x) ** e, x)
    for q in range(m + 1):
        b = pi * (q / m - .5)
        for h in range(n): a = math.tau * h / n; v.append(c + (mx * pw(cos(b), .45) * pw(cos(a), .45), my * pw(cos(b), .45) * pw(sin(a), .45), mz * pw(sin(b), .45)))
    f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(m) for h in range(n)]; p.agregar(v, f, tono, fijo=hueso)


if __name__ == "__main__":
    V.GESTOS = dict(V.GESTOS, quieto={"alegria": .38}, caminar={"alegria": .3}, trabajar={"alegria": .2})
    for fn in (duena, dueno):
        if len(sys.argv) > 1 and fn.__name__ not in sys.argv[1:]: continue
        limpiar(); o, p = fn(); V.animar(esqueleto(p, o), o, getattr(p, "piso", 0)); bpy.ops.wm.save_as_mainfile(filepath=f"/tmp/{fn.__name__}.blend"); V.exportar(os.path.join(V.SALIDA, fn.__name__ + ".glb")); print(fn.__name__, sum(len(q.vertices) - 2 for q in o.data.polygons), "triangulos")
