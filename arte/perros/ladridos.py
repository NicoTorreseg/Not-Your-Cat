"""Las voces de los perros, sintetizadas. Uso: python arte/perros/ladridos.py"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "pueblo"))
from sintesis import R, curva, filtro, guardar, t_

azar = np.random.default_rng(11)
ruido = lambda s: azar.standard_normal(int(R * s))


def garganta(f, formantes, aspero):
    """Armonicos de la voz pasados por la forma de la boca. `aspero` le mete temblor: un perro no canta."""
    f = f * (1 + aspero * filtro(azar.standard_normal(len(f)), 20, 140) * 3)
    fase, x = 2 * np.pi * np.cumsum(f) / R, np.zeros(len(f))
    for k in range(1, 40):
        h = k * f
        x += np.sin(k * fase + k * k * .7) * sum(a * np.exp(-((h - F) / B) ** 2) for F, B, a in formantes) * (h < R * .45)
    return x


def ladrido(grave, s, formantes):
    """Golpe de aire, la voz que sube y cae, y un resto de aliento."""
    f = curva(s, 0, grave * .9, .16, grave * 1.75, .45, grave * 1.35, 1, grave * .7)
    fuerza = curva(s, 0, 0, .05, 1, .30, .9, .6, .35, 1, 0) ** 1.2
    aire = filtro(ruido(s), formantes[0][0] * .7, 3800) * curva(s, 0, 0, .03, 1, .2, .45, 1, 0) ** 1.5
    voz = garganta(f, formantes, .05)
    return np.tanh(2.2 * (voz / np.abs(voz).max() + .35 * aire / np.abs(aire).max())) * fuerza


def grunido(grave, s):
    tt = t_(s); f = np.full(len(tt), grave) * (1 + .06 * np.sin(2 * np.pi * 3 * tt))
    pulso = .55 + .45 * np.sin(2 * np.pi * 23 * tt + 2 * filtro(azar.standard_normal(len(tt)), 2, 12))
    return garganta(f, [(260, 160, 1), (620, 260, .6), (1500, 500, .15)], .12) * pulso * curva(s, 0, 0, .15, .8, .7, 1, 1, 0)


GRANDE = [(520, 230, 1), (1050, 320, .8), (2300, 600, .28)]
CHICO = [(950, 350, 1), (1900, 520, .75), (3600, 800, .3)]
for i, (g, s) in enumerate(((150, .26), (135, .30), (168, .22))): guardar(f"ladrido_grande_{i + 1}", ladrido(g, s, GRANDE), .85, .03)
for i, (g, s) in enumerate(((430, .15), (470, .13), (395, .17))): guardar(f"ladrido_chico_{i + 1}", ladrido(g, s, CHICO), .6, .02)
for i, (g, s) in enumerate(((72, 1.1), (64, 1.3))): guardar(f"grunido_{i + 1}", grunido(g, s), .6, .08)
s = 1.5; tt = t_(s); guardar("jadeo", filtro(ruido(s), 700, 3600) * (np.abs(np.sin(2 * np.pi * 2.6 * tt)) ** 1.6) * (.7 + .3 * np.sign(np.sin(2 * np.pi * 2.6 * tt))) * curva(s, 0, 0, .1, 1, .8, .8, 1, 0), .3, .1)
s = .7; f = curva(s, 0, 620, .3, 1050, .7, 820, 1, 560) * (1 + .02 * np.sin(2 * np.pi * 11 * t_(s))); guardar("gemido", garganta(f, [(900, 420, 1), (2000, 500, .3)], .005) * curva(s, 0, 0, .15, 1, .6, .7, 1, 0), .45, .05)
print("voces de perro: listas")
