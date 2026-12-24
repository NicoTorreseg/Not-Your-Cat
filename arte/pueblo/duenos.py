"""La duena y el dueno del gato: jovenes, casuales y mas de pelicula animada que los vecinos.
Uso: python arte/pueblo/duenos.py [duena] [dueno]"""
import math, os, sys
import bpy
import numpy as np
from mathutils import Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
import vecinos as V
from vecinos import abrir_frente, brazos, corte_mangas, faja, solapas, suela_de, tronco
from taller import limpiar
from humano import Persona, alisar, color, suave
from pelo import casco, centro, cola, direccion
from armado import cejas, esqueleto, ojos, piel, terminar
cos, sin, pi = math.cos, math.sin, math.pi; uni = lambda v: np.array(v, float) / (np.linalg.norm(v) + 1e-9)


def mecha(p, pts, ancho, tono, punta, grosor=.42, afuera=None, **k):
    """Un mechon grande: ancho en la raiz y con punta, como en los dibujos animados."""
    P = np.array(pts, float); t = np.linspace(0, 1, 9); P = np.array([[np.interp(q, np.linspace(0, 1, len(P)), P[:, e]) for e in range(3)] for q in t]); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4; P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4
    r = [ancho * (.55 + .45 * sin(pi * min(q * 1.6, .5) if q < .3125 else pi / 2)) * (1 - max(0, q - .35) / .65) ** .8 + .0008 for q in t]; a, b = color(tono), color(punta); L = np.linalg.norm(np.diff(P, axis=0), axis=1).sum(); o = P[0]
    p.tubo(P, [(q, q * grosor) for q in r], lambda v: a + (b - a) * (suave(.1, 1., np.linalg.norm(v - o, axis=1) / L))[:, None], 8, arriba=(0, 0, 1) if afuera is None else afuera, **{"fijo": "cabeza", **k})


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


CARA = {"head/head-age-decr": .5, "head/head-oval": .4, "mouth/mouth-angles-up": .55, "torso/measure-shoulder-dist-decr": .5, "*arms/upperarm-shoulder-muscle-decr": .7}


def cuerpo_duena():
    p = Persona("female", 0., -.1, -.35, 1.62, 1.25, CARA | {"*eyes/eye-scale-incr": 1., "*eyes/eye-bag-decr": .6, "nose/nose-scale-horiz-decr": .55, "nose/nose-point-up": .35, "chin/chin-triangle": .3, "torso/measure-waist-circ-decr": .35, "mouth/mouth-lowerlip-volume-incr": .3}, ojos=.30, juntar=4., origen="caucasian", piernas=1.06, curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(12, .9); p.cerrar_boca(); return p


def cuerpo_dueno():
    p = Persona("male", 0., .0, -.25, 1.74, 1.21, CARA | {"*eyes/eye-scale-incr": 1., "*eyes/eye-height2-incr": .5, "*eyes/eye-bag-decr": .8, "nose/nose-scale-horiz-decr": .7, "nose/nose-scale-vert-decr": .5, "nose/nose-scale-depth-decr": .4, "chin/chin-prominent-incr": .2}, ojos=.30, juntar=3.5, origen="caucasian", piernas=1.04, curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(12, .9); p.cerrar_boca(); return p


def cabeza_duena(p):
    """Pelo castano rojizo tirante hacia una cola de caballo."""
    R, C = "8a4526", "b4633a"; ojos(p, "4f8a5e", "3b231a", False, 1.18, .42, 1.05); p.dientes(); cejas(p, "6b3820", 1.7, .30, .95, .04, True); nudo = (180, 24)
    casco(p, [(-180, -58), (-145, -54), (-122, -42), (-106, -18), (-92, 1), (-80, -7), (-70, -18), (-58, -4), (-42, 7), (-24, 16), (-4, 25), (12, 31), (22, 30), (38, 20), (54, 3), (70, -18), (80, -7), (92, 1), (106, -18), (122, -42), (145, -54)], lambda a, e: .007 + .009 * suave(10, 60, e) * suave(150, 60, np.abs(a)), R, C, nudo, 10, .0024)
    n = centro(p) + direccion(*nudo) * .108; cola(p, [n - (0, .012, 0), n + (0, .022, .010), n + (0, .050, -.010), n + (0, .058, -.065), n + (0, .046, -.130), n + (0, .040, -.190)], [.013, .017, .028, .031, .024, .003], R, C)
    p.tubo([n + (0, .010, .004) + np.array([cos(a) * .016, sin(a) * .004, sin(a) * .015]) for a in np.linspace(0, math.tau, 16, False)], (.005, .006), "d9a441", 6, True, fijo="cabeza")


def cabeza_dueno(p):
    """Corto a los costados y con volumen arriba, peinado hacia un lado."""
    R, C = "8a5c34", "cf9d62"; ojos(p, "5b86a8", "5a3d2a", False, 1.18, .22, 1.05); p.dientes(); cejas(p, "6e4a2e", 2.1, .24, .95, -.10, True)
    alto = lambda a, e: .005 + .027 * suave(12, 50, e + 8 * np.cos(np.radians(a - 20))) * (.75 + .45 * np.cos(np.radians(a - 15)))
    casco(p, [(0, 27), (20, 28), (36, 24), (50, 11), (60, 0), (70, -18), (79, -22), (85, -5), (96, 2), (108, -16), (124, -36), (145, -48), (180, -52)], alto, R, C, (128, 4), 9, .006)


def duena():
    p = cuerpo_duena(); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] + .010; zn = J["joint-neck"][2]
    zapato(p, "8a5532", "f0e6d2", "6f4226", .262, (.266, "e9dfca", .015))
    pant = lambda v, w: .010 + .014 * suave(.62, .40, v[:, 2]) - .003 * suave(cint - .05, cint, v[:, 2])
    p.prenda(pant, [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, .285), (0, 0, -1), None)], "3f6f73", 9, .010, lambda v, w: .0032 * np.sin(v[:, 2] * 90 + v[:, 0] * 40) * suave(.60, .42, v[:, 2]))
    vuelta(p, .292, "5d9094"); [bolsillo(p, J[f"joint-{l}-knee"][1] + .012, .60, (.040, .055, .011), "38646a", "4c8086", x, f"muslo_{s}") for l, x, s in (("l", 1, "D"), ("r", -1, "I"))]
    rem = lambda v: np.where((np.sin(v[:, 2] * 175) > .1)[:, None], color("f7f1e3"), color("e8d6c0")); p.prenda(lambda v, w: np.full(len(v), .007), [((0, 0, cint - .015), (0, 0, -1), T), ((0, J["joint-neck"][1], zn + .004), (0, -.55, 1), T)] + corte_mangas(p, .5), "f7f1e3", 9, .005)
    faja(p, cint - .016, cint + .016, "7a4a2c", .006); s = p.superficie(); q = p.frente(s, 0, cint, .003)[0]; p.tubo([q + np.array([x, 0, z]) for x, z in ((-.017, -.015), (.017, -.015), (.017, .015), (-.017, .015))], (.003, .004), "e2b84e", 6, True, tela=True)
    # campera corta, mostaza, abierta y arremangada
    z0, z1 = zn + .000, cint + .055; ab = lambda z: .046 + .030 * (z0 - z) / (z0 - z1); k = len(p.partes)
    p.prenda(lambda v, w: .013 + .006 * suave(z1 + .10, z1 + .02, v[:, 2]) + .003 * B(v), [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .20), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.25, 1), T)] + corte_mangas(p, 1.30), "e3a02f", 13, .009, minimo=.011, pliegues=lambda v, w: .0035 * np.sin(v[:, 2] * 78 + np.abs(v[:, 0]) * 60) * B(v)); abrir_frente(p, k, ab, J["joint-neck"][1], z1, z0); solapas(p, "b9761c", ab, z0, z1, .019); punos(p, 1.27, "b9761c", .012)
    panuelo(p, "c9403a", "a92f2c")
    # morral cruzado, con una huellita
    f = tira(p, (-.092, zn - .006), (.135, cint - .035), "6b3f27", .012, sale=.010); tira(p, (-.092, zn - .006), (.135, cint - .035), "6b3f27", .012, True, .010); c = np.array([.178, .010, cint - .115]); caja_blanda(p, c, (.034, .080, .062), "8f5a35", (1, 0, 0), "raiz"); caja_blanda(p, c + (.012, 0, .030), (.030, .084, .036), "a86c41", (1, 0, 0), "raiz"); huella(p, c + (.040, 0, -.028), (1, 0, 0), .016, "f6e7cc", fijo="raiz"); reloj(p, "I", "35313a", "f1e2b8")
    cabeza_duena(p); return terminar(p, "duena", piel(p, "f6c4a2", "cf6f66", "e58d74", cuenca=.08)), p


def dueno():
    p = cuerpo_dueno(); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] - .012; zn = J["joint-neck"][2]
    zapato(p, "c8443a", "f6f1e6", "f6f1e6", .125, (.128, "f0e8d8", .010))
    p.prenda(lambda v, w: .011 + .012 * suave(.70, .30, v[:, 2]), [((0, 0, cint + .012), (0, 0, 1), None), ((0, 0, .135), (0, 0, -1), None)], lambda v: color("3c5a86") + (color("6d8db8") - color("3c5a86")) * (.65 * np.exp(-((v[:, 1] - J["joint-l-knee"][1] + .06) / .04) ** 2) * np.exp(-((v[:, 2] - .55) / .20) ** 2))[:, None], 9, .010, lambda v, w: .0035 * np.sin(v[:, 2] * 85 + v[:, 0] * 35) * (suave(.36, .20, v[:, 2]) + .5 * suave(.70, .55, v[:, 2]) * suave(.44, .55, v[:, 2])))
    vuelta(p, .143, "7f9dc4")
    p.prenda(lambda v, w: .012 + .006 * suave(cint + .06, cint, v[:, 2]), [((0, 0, cint - .040), (0, 0, -1), T), ((0, J["joint-neck"][1], zn + .008), (0, -.6, 1), T)] + corte_mangas(p, .55), "f4ecdb", 9, .008)
    # camisa abierta, arremangada
    z0, z1 = zn - .002, cint - .105; ab = lambda z: .055 + .040 * (z0 - z) / (z0 - z1); k = len(p.partes)
    p.prenda(lambda v, w: .017 + .010 * suave(cint + .10, cint - .06, v[:, 2]) + .001 * B(v), [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .24), ((0, J["joint-neck"][1] + .02, zn + .036), (0, -.25, 1), T)] + corte_mangas(p, 1.05), "2f7d78", 13, .009, minimo=.015, pliegues=lambda v, w: .004 * np.sin(v[:, 2] * 74 + np.abs(v[:, 0]) * 55) * B(v) + .003 * np.sin(np.arctan2(v[:, 0], -v[:, 1]) * 8) * suave(cint + .08, cint - .08, v[:, 2])); abrir_frente(p, k, ab, J["joint-neck"][1], z1, z0); solapas(p, "3f9a92", ab, z0, z1, .017); punos(p, 1.02, "3f9a92", .016)
    # mochila con huellita
    c = np.array([0, p.frente(p.superficie(True), 0, (zn + cint) / 2, 0, True)[0][1] + .058, (zn + cint) / 2 + .012]); caja_blanda(p, c, (.125, .066, .165), "d98a34", (0, 1, 0), "torso"); caja_blanda(p, c + (0, .050, -.060), (.092, .036, .066), "c17326", (0, 1, 0), "torso"); caja_blanda(p, c + (0, .008, .120), (.120, .068, .050), "b8671f", (0, 1, 0), "torso"); huella(p, c + (0, .092, -.062), (0, 1, 0), .024, "fbeed6", fijo="torso"); p.tubo([c + (-.115, -.01, .178), c + (-.12, -.01, .185), c + (.12, -.01, .185), c + (.115, -.01, .178)], [(.02, .02), (.032, .032), (.032, .032), (.02, .02)], "5c7a4a", 12, fijo="torso")
    for x in (1, -1): tira(p, (x * .098, zn + .008), (x * .128, cint + .075), "8a4f1c", .015); s = p.superficie(True); P = []; [P.append(np.array(s.ray_cast(Vector((x * .098, y, zn + .2)), Vector((0, 0, -1)))[0]) + (0, 0, .004)) for y in np.linspace(J["joint-neck"][1] - .060, J["joint-neck"][1] + .075, 8)]; p.tubo(P, (.015, .004), "8a4f1c", 8, tela=True)
    reloj(p, "D", "6b3f27", "6b3f27"); reloj(p, "I", "35313a", "e9e2cf")
    cabeza_dueno(p); return terminar(p, "dueno", piel(p, "f0b991", "d08a72", "dc8c6c", cuenca=.08)), p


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


def hacer(personas):
    """Anima y exporta. Brazos caidos y una sonrisa apenas: es el modo de estar de esta gente."""
    V.BAJAR = 37.; suelto = {"antebrazo_D": (17, 0, 0), "antebrazo_I": (17, 0, 0)}; poses = {"quieto": lambda t: V.quieto(t) | suelto, "caminar": lambda t: V.caminar(t, codo=0)}; V.ACC = [(k, n, poses.get(k, f)) for k, n, f in V.ACC]
    V.GESTOS = dict(V.GESTOS, carino={"alegria": .7}, quieto={"alegria": .24}, caminar={"alegria": .3}, trabajar={"alegria": .2})
    for fn in personas:
        if len(sys.argv) > 1 and fn.__name__ not in sys.argv[1:]: continue
        limpiar(); o, p = fn(); V.animar(esqueleto(p, o), o, getattr(p, "piso", 0)); bpy.ops.wm.save_as_mainfile(filepath=f"/tmp/{fn.__name__}.blend"); V.exportar(os.path.join(V.SALIDA, fn.__name__ + ".glb")); print(fn.__name__, sum(len(q.vertices) - 2 for q in o.data.polygons), "triangulos")


if __name__ == "__main__": hacer((duena, dueno))
