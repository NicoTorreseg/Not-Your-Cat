"""Todos los sonidos, sintetizados: no hay grabaciones ajenas. Uso: python arte/pueblo/sonidos.py"""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt
R = 22050; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "sonidos"); rng = np.random.default_rng(7)
t_ = lambda s: np.arange(int(R * s)) / R
def ruido(s): return rng.standard_normal(int(R * s))
def filtro(x, a, b=None, tipo="band"): return sosfilt(butter(2, (a, b) if b else a, tipo, fs=R, output="sos"), x)
def curva(s, *kv): return np.interp(np.linspace(0, 1, int(R * s)), kv[::2], kv[1::2])
def tono(f): return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(f, np.shape(f))) / R)
def guardar(n, x, pico=.8, suelta=.01):
    k = min(int(R * suelta), len(x) // 2); x = np.array(x, float); x[-k:] *= np.linspace(1, 0, k); x = x / (np.abs(x).max() + 1e-9) * pico
    with wave.open(os.path.join(OUT, n + ".wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
def voz(f, formantes, s):
    """Cuerda vocal (armonicos) pasada por la forma de la boca, que cambia con el tiempo."""
    x = np.zeros(int(R * s)); fase = 2 * np.pi * np.cumsum(f) / R
    for k in range(1, 26):
        h = k * f; g = sum(a * np.exp(-((h - F) / B) ** 2) for F, B, a in formantes); x += np.sin(k * fase) * g / k ** .35 * (h < R * .45)
    return x

def maullido(base, s=.62):
    f = curva(s, 0, base * .78, .22, base * 1.22, .55, base * 1.12, 1, base * .72) * (1 + .012 * np.sin(2 * np.pi * 6.5 * t_(s)))
    F1 = curva(s, 0, 420, .3, 1050, .7, 900, 1, 420); F2 = curva(s, 0, 2300, .3, 1750, .7, 1350, 1, 950); return voz(f, [(F1, 330, 1), (F2, 420, .6), (3600, 700, .14)], s) * curva(s, 0, 0, .1, .8, .4, 1, .75, .7, 1, 0)
for i, b in enumerate((560, 620, 510)): guardar(f"maullido_{i+1}", maullido(b, (.62, .5, .74)[i]), .7)
s = 2.0; tt = t_(s); pulso = (.5 + .5 * np.sin(2 * np.pi * 25 * tt)) ** 3; guardar("ronroneo", filtro(ruido(s), 60, 420) * pulso * (.65 + .35 * np.sin(2 * np.pi * 1.0 * tt) ** 2), .5, .001)
def queja(base, notas, s=.17):      # vecinos: silabas sin palabras
    p = []
    for k, (n, F1, F2) in enumerate(notas):
        d = s * (1.5 if k == len(notas) - 1 else 1); f = base * n * curva(d, 0, 1.06, .3, 1, 1, .9); p += [voz(f, [(F1, 160, 1), (F2, 260, .55), (2600, 400, .15)], d) * curva(d, 0, 0, .15, 1, .7, .8, 1, 0), np.zeros(int(R * .025))]
    return np.concatenate(p)
guardar("queja_sorpresa", queja(150, [(1.0, 420, 900), (1.55, 700, 1200)]), .7); guardar("queja_enojo", queja(165, [(1.3, 720, 1150), (1.0, 380, 1900), (1.4, 720, 1150), (1.15, 500, 900), (1.5, 740, 1200)], .13), .8)
guardar("queja_cansado", queja(125, [(1.0, 600, 1000), (.8, 400, 850)], .36) + .25 * filtro(ruido(1), 500, 2500)[:1].sum() * 0, .55); guardar("queja_carino", queja(185, [(1.0, 420, 1900), (1.3, 700, 1250), (1.55, 420, 2100)], .2), .6)
for i in range(3): guardar(f"paso_{i+1}", filtro(ruido(.06), 250 + 90 * i, 1300) * np.exp(-t_(.06) * 85), .28)
guardar("salto", filtro(ruido(.16), 500, 2400) * curva(.16, 0, 0, .3, 1, 1, 0) + 0, .25); guardar("aterriza", tono(curva(.14, 0, 150, 1, 70)) * np.exp(-t_(.14) * 28) + .25 * filtro(ruido(.14), 200, 1200) * np.exp(-t_(.14) * 45), .42)
guardar("zarpazo", filtro(ruido(.17), 1200, 5200) * curva(.17, 0, 0, .35, 1, 1, 0) ** 1.5, .4)
guardar("golpe", tono(curva(.16, 0, 310, 1, 170)) * np.exp(-t_(.16) * 30) + .5 * filtro(ruido(.16), 600, 3200) * np.exp(-t_(.16) * 70), .6)
x = np.zeros(int(R * .7))
for k in range(16): d = int(R * rng.uniform(0, .11) ** 1.0); f = rng.uniform(2100, 6900); n = len(x) - d; x[d:] += np.sin(2 * np.pi * f * np.arange(n) / R) * np.exp(-np.arange(n) / R * rng.uniform(12, 34)) * rng.uniform(.3, 1)
x[:int(R * .05)] += 2.2 * filtro(ruido(.05), 1500, 7000) * np.exp(-t_(.05) * 60); guardar("rompe", x, .6)
s = .9; guardar("chapuzon", filtro(ruido(s), 300, 2600) * curva(s, 0, 0, .04, 1, .25, .45, 1, 0) ** 1.4 + .5 * tono(curva(s, 0, 420, .25, 160, 1, 110)) * np.exp(-t_(s) * 9), .7)
s = 3.2; tt = t_(s); guardar("campana", sum(a * np.sin(2 * np.pi * f * tt) * np.exp(-tt * d) for f, a, d in ((98, 1, .9), (196.8, .8, 1.2), (233, .5, 1.6), (293, .5, 1.9), (392, .4, 2.6), (587, .25, 4), (910, .18, 7))) * (1 + .12 * np.sin(2 * np.pi * 2.3 * tt)), .8)
s = .28; guardar("rasguno", filtro(ruido(s), 1400, 6000) * (.4 + .6 * (np.sin(2 * np.pi * 34 * t_(s)) > 0)) * curva(s, 0, 0, .1, 1, .8, .8, 1, 0), .45)
guardar("toma", tono(curva(.09, 0, 420, 1, 700)) * curva(.09, 0, 0, .2, 1, 1, 0), .35)
def arpegio(notas, d, cola): 
    x = np.zeros(int(R * (d * len(notas) + cola)))
    for k, n in enumerate(notas): i = int(R * d * k); tt = np.arange(len(x) - i) / R; f = 440 * 2 ** (n / 12); x[i:] += (np.sin(2 * np.pi * f * tt) + .35 * np.sin(4 * np.pi * f * tt) + .12 * np.sin(8 * np.pi * f * tt)) * np.exp(-tt * 6)
    return x
guardar("travesura", arpegio((3, 7, 10, 15, 19), .085, .6), .55); guardar("atrapado", arpegio((8, 6, 3, -4), .15, .6), .5)
# mar y grillos lejanos, en bucle sin corte
s = 8.0; n = int(R * s); espectro = np.fft.rfft(rng.standard_normal(n)); fr = np.fft.rfftfreq(n, 1 / R); espectro *= (fr > 90) * (fr < 1500) / (1 + (fr / 260) ** 1.6); mar = np.fft.irfft(espectro, n); tt = np.arange(n) / R
guardar("mar", mar * (.55 + .45 * np.sin(2 * np.pi * tt / 8 * 1) ** 2), .32, .0005)
# musica de sueno: escala pentatonica japonesa, lenta
s = 24.0; x = np.zeros(int(R * s)); esc = (0, 1, 5, 7, 8, 12, 13, 17); r = np.random.default_rng(21); k = 0; q = 0.
while q < s - 5:
    n = esc[(k * 3 + int(r.integers(0, 3))) % 8] - 5; i = int(R * q); tt = np.arange(len(x) - i) / R; f = 440 * 2 ** (n / 12); x[i:] += (np.sin(2 * np.pi * f * tt) + .4 * np.sin(4 * np.pi * f * tt + .5) + .2 * np.sin(6 * np.pi * f * tt)) * np.exp(-tt * 1.5) * r.uniform(.5, 1); q += float(r.choice((.5, 1., 1., 1.5))); k += 1
guardar("sueno", x, .5, 2.)
# campo: brisa en los arboles, el rio lejos, grillos y pajaros que se contestan; tambien en bucle
s = 16.0; n = int(R * s); r = np.random.default_rng(33); tt = np.arange(n) / R; fr = np.fft.rfftfreq(n, 1 / R)
def fondo(a, b, k): e = np.fft.rfft(r.standard_normal(n)); return np.fft.irfft(e * (fr > a) * (fr < b) / (1 + (fr / k) ** 1.4), n)
x = fondo(120, 2400, 420) * (.5 + .5 * np.sin(2 * np.pi * tt / 8) ** 2); x /= np.abs(x).max(); agua_ = fondo(500, 5000, 1600); x += .35 * agua_ / np.abs(agua_).max(); x += .035 * np.sin(2 * np.pi * 4300 * tt) * (np.sin(2 * np.pi * 21 * tt) > .2) * (np.sin(2 * np.pi * tt / 2) > .1)
for k in range(15):
    i = int(R * (.4 + k * 1.0 + r.uniform(0, .4))); base, vol = r.choice((2300, 2900, 3500)), r.uniform(.15, .5)
    for j in range(int(r.integers(2, 6))): d = r.uniform(.05, .11); g = tono(curva(d, 0, base * r.uniform(.9, 1.2), .5, base * r.uniform(1.1, 1.4), 1, base * r.uniform(.85, 1.1))) * curva(d, 0, 0, .2, 1, 1, 0) * vol; x[i:i + len(g)] += g[:max(0, n - i)]; i += int(R * (d + r.uniform(.03, .09)))
guardar("campo", x, .4, .0005)
print(len(os.listdir(OUT)), "sonidos")
