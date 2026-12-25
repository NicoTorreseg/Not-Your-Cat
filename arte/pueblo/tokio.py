"""La gente del barrio de Tokio: Kenji, el de los fideos, y la senora Aiko, la del segundo piso.
Uso: python arte/pueblo/tokio.py [kenji] [aiko]"""
import math, os, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from armado import cejas, ojos, piel, terminar
from campo import panel, pantalon, remera
from duenos import CARA, bolsillo, hacer, punos, zapato
from humano import Persona, color, suave
from pelo import casco
from vecinos import abrir_frente, brazos, corte_mangas, faja, pelo_corto, rodete, solapas, tronco, vincha
cos, sin, pi = math.cos, math.sin, math.pi


def kenji():
    """Joven, chaqueta blanca de cocina, delantal azul a la cintura y la vincha torcida."""
    p = Persona("male", .22, .10, .10, 1.70, 1.2, CARA | {"*eyes/eye-scale-incr": .75, "*eyes/eye-bag-decr": .7, "head/head-age-decr": .2}, ojos=.25, juntar=3.6, curva_dedos=(20, 22), juntar_dedos=1.1); p.suavizar_cara(9, .85); p.cerrar_boca()
    J = p.j; T = tronco(p); cint = J["joint-spine-4"][2] - .005; zc, zn = J["joint-pelvis"][2], J["joint-neck"][2]
    zapato(p, "2b2d33", "d8d2c4", "23252a", .075); pantalon(p, "33363f", "4a4e59", cint, .075)
    remera(p, "f4f0e6", cint, (-.7, .016), 1.15, .013); punos(p, 1.12, "27406f", .012); solapas(p, "27406f", lambda z: .012 + .030 * suave(zn - .16, zn - .02, z), zn - .022, zn - .17, .015)
    pol = p.pollera(zc + .02, J["joint-l-knee"][2]); v = panel(p, .42, cint + .030, lambda z: .150 + .025 * (cint - z) / cint, "27406f", .013, pol); p.tubo(v[-13:], (.003, .005), "1d3156", 6, tela=True); faja(p, cint + .008, cint + .036, "1d3156", .017); panel(p, cint - .16, cint - .02, lambda z: .045, "f4f0e6", .019, pol, 6, 4)
    ojos(p, "3b2a20", "2b2020", False, 1.12, .20, 1.0); p.dientes(); R, C = "23201f", "4d4643"; cejas(p, R, 2.3, .26, .95, .0, True)
    casco(p, [(0, 40), (24, 38), (46, 24), (60, 2), (72, -16), (80, -18), (88, -4), (98, 2), (110, -14), (126, -36), (145, -46), (180, -50)], lambda a, e: .008 + .010 * suave(10, 70, e), R, C, (170, 20), 13, .003); vincha(p)
    return terminar(p, "kenji", piel(p, "e6b48c", "b8655a", "cc7058", cuenca=.10), detalle=.42), p


def aiko():
    """Unos setenta anos: saco de lana lila, pollera larga, rodete canoso. Camina despacio y sonrie con los ojos."""
    p = Persona("female", .74, -.05, .02, 1.50, 1.18, {"head/head-round": .45, "*cheek/cheek-volume-incr": .35, "*eyes/eye-scale-incr": .5}, ojos=.25, juntar=5.5, curva_dedos=(24, 18)); p.suavizar_cara(7, .8); p.cerrar_boca()
    J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] + .02; zc, zn = J["joint-pelvis"][2], J["joint-neck"][2]
    zapato(p, "6b4a4a", "3a2c2c", "5c3f3f", .07); a = p.superficie(); n = 40; an = np.arange(n) * math.tau / n; zs = np.linspace(.17, cint + .03, 14); cad = np.maximum.reduce([p.contorno(z, n, .014, arbol=a) for z in np.linspace(zc - .16, zc + .06, 5)]); radios = []
    for z in zs: t = suave(zc - .05, .17, z); s = suave(zc + .02, cint + .02, z); c = p.contorno(z, n, .014, arbol=a) if z > zc - .1 else cad; radios.append(np.maximum((cad * (1 - s) + c * s) * (1 - t) + .185 * t + .007 * np.sin(an * 10) * suave(zc + .06, .2, z), p.contorno(z, n, .012, arbol=a)))
    p.anillos(list(zs), radios, lambda v: color("4d5a63") + (color("6d7c84") - color("4d5a63")) * ((np.sin(np.arctan2(v[:, 0], v[:, 1]) * 20) > .55) | (np.sin(v[:, 2] * 95) > .7))[:, None] * .55, p.pollera(zc + .02, J["joint-l-knee"][2]))
    p.prenda(lambda v, w: np.full(len(v), .009), [((0, 0, cint - .02), (0, 0, -1), T), ((0, J["joint-neck"][1] + .01, zn + .024), (0, -.35, 1), T)] + corte_mangas(p, .6), "f3ead9", 12, .005)
    z0, z1 = zn - .016, zc - .03; ab = lambda z: .030 + .030 * (z0 - z) / (z0 - z1); v0 = len(p.partes)
    p.prenda(lambda v, w: .018 + .016 * suave(cint + .08, zc, v[:, 2]) + .003 * B(v), [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .26), ((0, J["joint-neck"][1] + .02, zn + .030), (0, -.25, 1), T)] + corte_mangas(p, 1.72), "8f7aa6", 16, .010, minimo=lambda v, w: .017 + .018 * np.exp(-((v[:, 2] - zc) / .10) ** 2) * T(v), pliegues=lambda v, w: .0022 * np.sin(np.arctan2(v[:, 0], -v[:, 1]) * 44) + .003 * np.sin(v[:, 2] * 75 + np.abs(v[:, 0]) * 50) * B(v)); abrir_frente(p, v0, ab, J["joint-neck"][1], z1, z0); solapas(p, "79658f", ab, z0, z1, .014); punos(p, 1.70, "79658f", .020)
    s = p.superficie(); [p.bola(p.frente(s, -.052 - .004 * i, zn - .10 - i * .065, .007)[0], (.0065, .004, .0065), "f0e2b8", 9, 5, tela=True) for i in range(4)]
    ojos(p, "4a3a30", "8a7a72"); pelo_corto(p, "b3aeaa", 2.6, .016, .010, .0, "e2deda", lambda v: np.arctan2(v[:, 0], v[:, 2] - p.ojo["D"][0][2] - .015) * 21); cejas(p, "a39c97", 1.2, .36, .95, .1); rodete(p, "b3aeaa", "e2deda")
    return terminar(p, "aiko", piel(p, "e6b692", "b4605e", "c46a5e", None, .95)), p


if __name__ == "__main__": hacer((kenji, aiko))
