"""Lo que suena en la calle de Tokio, sintetizado. Uso: python arte/tokio/sonidos.py"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "pueblo"))
from sintesis import R, curva, filtro, guardar, t_, tono

azar = np.random.default_rng(23)
ruido = lambda s: azar.standard_normal(int(R * s))


def en_bucle(largo, a, b, caida):
    """Ruido que empieza y termina igual: se arma por frecuencias enteras."""
    n = int(R * largo); f = np.fft.rfftfreq(n, 1 / R); e = np.fft.rfft(azar.standard_normal(n)) * (f > a) * (f < b) / (1 + (f / caida) ** 1.5); x = np.fft.irfft(e, n); return x / np.abs(x).max()


# motor chico de tres cilindros: 24 explosiones por segundo, dos segundos justos
s = 2.0; tt = np.arange(int(R * s)) / R; golpes = np.exp(-((tt * 24) % 1) * 7); vaiven = 1 + .18 * np.sin(2 * np.pi * 8 * tt)
guardar("motor", (sum(np.sin(2 * np.pi * 24 * k * tt + k) / k ** .8 for k in range(1, 14)) * .35 + golpes * en_bucle(s, 60, 900, 260) * 2.2) * vaiven, .5, .0005)
s = .55; f = curva(s, 0, 1, 1, 1); guardar("bocina", (np.sign(tono(f * 392)) + np.sign(tono(f * 494))) * .5 * curva(s, 0, 0, .04, 1, .9, 1, 1, 0) + .2 * tono(f * 784), .34, .03)
s = .7; guardar("frenada", filtro(ruido(s), 900, 3200) * curva(s, 0, 0, .1, .8, .6, 1, 1, 0) * .5 + tono(curva(s, 0, 1480, 1, 980) * (1 + .02 * np.sin(2 * np.pi * 37 * t_(s)))) * curva(s, 0, 0, .2, .7, .8, .5, 1, 0), .4, .05)
s = .5; guardar("vidrio", sum(np.sin(2 * np.pi * g * t_(s)) * np.exp(-t_(s) * d) for g, d in ((620, 26), (1370, 34), (2210, 48))) + .7 * filtro(ruido(s), 400, 2600) * np.exp(-t_(s) * 40), .6)
# de fondo: rumor de ciudad, gente lejos, zumbido de los carteles y un tren que pasa cada tanto. Ocho segundos justos
s = 8.0; tt = np.arange(int(R * s)) / R; x = en_bucle(s, 40, 400, 110) * .7 + en_bucle(s, 300, 1500, 600) * .16 * (.6 + .4 * np.sin(2 * np.pi * tt / s * 3)) + .035 * (np.sin(2 * np.pi * 100 * tt) + .5 * np.sin(2 * np.pi * 300 * tt))
x += en_bucle(s, 60, 700, 180) * .5 * np.exp(-((tt - 4.2) / 1.3) ** 2) * (1 + .5 * np.sin(2 * np.pi * 3 * tt)); guardar("calle", x, .3, .0005)
print("calle: lista")
