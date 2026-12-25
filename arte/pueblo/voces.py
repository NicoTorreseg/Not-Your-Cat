"""Voces de los vecinos y pasos del gato, sintetizados. Uso: python arte/pueblo/voces.py

Los vecinos no hablan ningun idioma: tararean, como en un dibujo animado. Para que no den miedo,
la voz es redonda (pocos armonicos), va por notas de la escala y nunca arranca ni corta de golpe.
Un parlante de celular casi no da graves: lo que importa tiene que estar arriba de 400 Hz.
"""
import numpy as np
from sintesis import R, curva, filtro, guardar, t_, tono

azar = np.random.default_rng(12); nota = lambda n: 2 ** (n / 12)


def silaba(desde, hasta, s, boca, fuerza=1., tiembla=0.):
    """Una silaba que va de una nota a otra. boca: cuanto se abre, de 0 ('mm') a 1 ('ua')."""
    n = int(R * s); u = np.linspace(0, 1, n); f = np.interp(u, (0, .22, .55, 1), (desde * .95, desde, (desde + hasta) / 2, hasta)); f = f * (1 + tiembla * np.sin(2 * np.pi * 5.2 * u * s) * np.clip(u * 2 - .5, 0, 1)); fase = 2 * np.pi * np.cumsum(f) / R
    abre = boca * np.sin(np.pi * np.clip(u, 0, 1) ** .75) ** .8; F1, F2 = 330 + 430 * abre, 850 + 500 * abre; x = np.zeros(n)
    for k in range(1, 11): h = k * f; x += np.sin(k * fase) / k ** 1.15 * (.36 + np.exp(-((h - F1) / 260) ** 2) + .5 * np.exp(-((h - F2) / 330) ** 2)) * (h < 3200)
    sube, baja = min(.028, s * .3), min(.07, s * .45); e = np.clip(u * s / sube, 0, 1) * np.clip((1 - u) * s / baja, 0, 1); return x * (np.sin(e * np.pi / 2) ** 2) * fuerza


def frase(base, partes, pausa=.028):
    """partes: (nota de arranque, nota final, segundos, boca, fuerza, tiembla). Devuelve la frase con un poco de aire alrededor."""
    x = np.concatenate([np.r_[silaba(base * nota(a), base * nota(b), s, m, f, v), np.zeros(int(R * pausa))] for a, b, s, m, f, v in partes]); x = np.r_[x, np.zeros(int(R * .16))]
    n = int(R * .14); eco = azar.standard_normal(n) * np.exp(-t_(.14)[:n] * 34); eco = filtro(eco, 250, 2200); eco /= np.sqrt((eco ** 2).sum()); return filtro(x + .16 * np.convolve(x, eco)[:len(x)], 90, 3000)


VOCES = {
    # "¿mm-hm?": dos o tres notas que suben, como una pregunta
    "queja_sorpresa": (310, .5, [[(0, 0, .10, .2, .8, 0), (5, 9, .22, .7, 1, 0)], [(4, 2, .09, .3, .8, 0), (2, 2, .08, .3, .7, 0), (7, 11, .22, .8, 1, 0)], [(0, 1, .12, .1, .8, 0), (7, 12, .26, .5, 1, .004)]]),
    # rezongo rapido y saltarin, de dibujito
    "queja_enojo": (285, .55, [[(7, 5, .10, .8, 1, 0), (3, 3, .08, .5, .8, 0), (7, 5, .10, .8, 1, 0), (2, 2, .08, .5, .8, 0), (8, 3, .22, 1, 1, .008)], [(5, 5, .08, .6, .9, 0), (5, 5, .08, .6, .9, 0), (9, 7, .13, 1, 1, 0), (4, 2, .09, .6, .8, 0), (5, 0, .24, .9, 1, .008)], [(3, 5, .09, .7, .9, 0), (7, 8, .10, .9, 1, 0), (3, 5, .09, .7, .9, 0), (7, 8, .10, .9, 1, 0), (10, 5, .20, 1, 1, .006)]]),
    # un suspiro largo que baja
    "queja_cansado": (300, .45, [[(7, 5, .22, .7, 1, 0), (4, -3, .50, .5, .9, .012)], [(5, 5, .14, .4, .8, 0), (7, -1, .58, .7, 1, .012)], [(9, 4, .30, .8, 1, .006), (4, -1, .42, .3, .8, .012)]]),
    # "ooow": sube, se queda y baja apenas
    "queja_carino": (330, .5, [[(0, 4, .16, .3, .8, 0), (7, 4, .48, .45, 1, .010)], [(4, 7, .20, .4, .9, 0), (9, 7, .22, .5, 1, .006), (4, 4, .26, .2, .8, .010)], [(2, 9, .30, .5, 1, .004), (7, 4, .40, .35, .9, .010)]]),
}


def pisada(suelo, k):
    """Una almohadilla: un golpecito blando y el roce contra lo que pisa."""
    s = .085; t = t_(s); cuerpo, dura, (a, b), roce, apaga, llega = {"piedra": (430, 85, (650, 1900), .55, 75, 520), "madera": (330, 60, (500, 1500), .45, 60, 600), "blando": (290, 80, (800, 3000), 1.0, 52, 210)}[suelo]
    f = cuerpo * azar.uniform(.93, 1.08); x = tono(curva(s, 0, f, .3, f * .74, 1, f * .62)) * np.exp(-t * dura)
    if suelo == "madera": x += .5 * np.sin(2 * np.pi * f * 2.3 * t) * np.exp(-t * 75)      # la tabla suena hueca
    r = filtro(azar.standard_normal(len(t)), a, b); x = (x + roce * r / np.abs(r).max() * np.exp(-t * apaga)) * (1 - np.exp(-t * llega))
    if suelo != "blando" and k == 2: i = int(R * .012); x[i:] += .05 * np.sin(2 * np.pi * 2900 * t[:len(t) - i]) * np.exp(-t[:len(t) - i] * 330)      # a veces, una una
    return x


if __name__ == "__main__":
    for nombre, (base, pico, versiones) in VOCES.items():
        for i, v in enumerate(versiones): guardar(f"{nombre}_{i + 1}", frase(base, v), pico, .02)
    for suelo in ("piedra", "madera", "blando"):
        for k in range(4): guardar(f"paso_{suelo}_{k + 1}", pisada(suelo, k), .34, .02)
    print(len(VOCES) * 3, "voces y 12 pasos")
