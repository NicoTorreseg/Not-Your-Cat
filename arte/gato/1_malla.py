"""Paso 1: forma del gato.

Describe el cuerpo como volumenes suaves que se funden entre si (en cm) y lo
convierte en malla. Para cambiar proporciones, tocar los numeros de `cuerpo`.
Ejes: x = costado, y = hacia adelante, z = arriba.
"""
import os
import numpy as np
from skimage import measure

AQUI = os.path.dirname(os.path.abspath(__file__))
PASO = 0.16

def v(*a): return np.array(a, dtype=np.float32)

def elip(p, c, r):
    q = p - v(*c); r = v(*r)
    k0 = np.linalg.norm(q / r, axis=-1); k1 = np.linalg.norm(q / (r * r), axis=-1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)

def cono(p, a, b, ra, rb):
    a, b = v(*a), v(*b); ab = b - a
    t = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(p - a - t[..., None] * ab, axis=-1) - (ra + (rb - ra) * t)

def une(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25

def resta(a, b, k): return -une(-a, b, k)

OJO = (2.1, 18.55, 28.6); R_OJO = 1.3
# recorrido de la cola: x, y, z, radio
COLA = [(0,-12.6,22.4,2.0),(0,-16.4,21.6,1.55),(0,-19.6,18.4,1.42),(0,-22.2,14.4,1.36),
        (0,-25.2,11.2,1.3),(0,-29.0,9.7,1.2),(0,-32.4,10.6,0.85)]

def normal(a): return a / np.linalg.norm(a)

def pata_delantera(q):
    f = cono(q, (2.7, 7.0, 18.8), (3.1, 4.9, 12.8), 3.3, 2.15)
    f = une(f, cono(q, (3.1, 4.9, 12.8), (2.85, 6.2, 4.8), 2.05, 1.42), 1.2)
    f = une(f, cono(q, (2.85, 6.2, 4.8), (2.85, 6.8, 1.7), 1.42, 1.38), 1.0)
    f = une(f, elip(q, (2.85, 7.6, 1.35), (1.72, 2.1, 1.35)), 0.9)
    for dx in (-1.08, -0.37, 0.37, 1.08):
        f = une(f, elip(q, (2.85 + dx, 9.25 - 0.55 * abs(dx), 0.95), (0.5, 0.85, 0.86)), 0.2)
    return f

def pata_trasera(q):
    t = cono(q, (2.7, -9.6, 18.4), (3.5, -6.8, 12.4), 4.3, 2.75)
    t = une(t, cono(q, (3.5, -6.8, 12.4), (3.2, -13.2, 7.5), 2.55, 1.3), 1.8)
    t = une(t, cono(q, (3.2, -13.2, 7.5), (3.2, -11.7, 1.8), 1.3, 1.32), 0.9)
    t = une(t, elip(q, (3.2, -10.4, 1.3), (1.62, 2.3, 1.28)), 0.9)
    for dx in (-1.02, -0.35, 0.35, 1.02):
        t = une(t, elip(q, (3.2 + dx, -8.6 - 0.55 * abs(dx), 0.93), (0.48, 0.85, 0.83)), 0.2)
    return t

def oreja(q):
    base, punta = v(2.75, 15.5, 30.6), v(4.2, 15.1, 35.4)
    eje = punta - base; largo = np.linalg.norm(eje); eje /= largo
    frente = v(0.5, 0.86, 0.1); frente = normal(frente - eje * (frente @ eje))
    ancho = np.cross(eje, frente)
    g = q - base
    t = g @ eje / largo; a = g @ ancho; n = g @ frente
    medio = 2.1 * np.clip(1 - t, 0, 1) ** 0.72 + 0.05
    curva = 0.30 * a * a - 0.55 * (1 - t)
    lamina = np.abs(n - curva) / np.sqrt(1 + (0.6 * a) ** 2) - (0.17 + 0.12 * np.clip(1 - t, 0, 1))
    borde = np.maximum(np.abs(a) - medio, (t - 1) * largo)
    return -une(-lamina, -np.maximum(borde, -(t + 0.25) * largo), 0.35)

def cuerpo(p):
    from scipy.interpolate import CubicSpline
    q = p.copy(); q[..., 0] = np.abs(q[..., 0])
    d = elip(p, (0, 6.0, 18.9), (4.7, 6.2, 6.2))
    d = une(d, elip(p, (0, 1.0, 19.0), (4.95, 7.0, 5.7)), 3)
    d = une(d, elip(p, (0, -4.5, 19.2), (4.65, 6.5, 5.1)), 3)
    d = une(d, elip(p, (0, -9.4, 19.9), (4.6, 5.2, 5.2)), 3)
    d = une(d, cono(p, (0, 8.3, 20.4), (0, 14.0, 26.6), 5.0, 4.0), 3)
    d = une(d, pata_delantera(q), 2.2)
    d = une(d, pata_trasera(q), 2.2)
    pts = np.array(COLA); u = np.arange(len(pts))
    fino = CubicSpline(u, pts)(np.linspace(0, len(pts) - 1, 25))
    c = None
    for a, b in zip(fino[:-1], fino[1:]):
        s = cono(p, a[:3], b[:3], a[3], b[3]); c = s if c is None else np.minimum(c, s)
    d = une(d, c, 2.0)
    # cabeza
    h = elip(p, (0, 15.8, 28.5), (4.4, 4.3, 3.85))
    h = une(h, elip(q, (2.25, 16.7, 27.0), (2.45, 2.7, 2.3)), 1.8)
    h = une(h, cono(p, (0, 18.0, 29.2), (0, 20.7, 27.75), 1.6, 0.95), 1.5)
    h = une(h, elip(q, (0.85, 20.1, 26.75), (1.35, 1.45, 1.1)), 1.0)
    h = une(h, elip(p, (0, 19.5, 25.65), (1.35, 1.45, 0.85)), 0.8)
    h = une(h, elip(p, (0, 21.35, 27.75), (0.68, 0.42, 0.42)), 0.35)
    h = resta(h, elip(p, (0, 21.45, 27.05), (0.09, 0.5, 0.45)), 0.18)
    # parpados: envoltura del ojo y abertura almendrada
    h = une(h, elip(q, OJO, (R_OJO + .24,) * 3), 0.9)
    g = q - v(*OJO)
    n = normal(v(0.40, 0.9, 0.06)); lado = normal(v(0.9, -0.40, 0.20))
    alto = np.cross(lado, n); alto *= np.sign(alto[2])
    a, b, e = g @ lado, g @ alto, g @ n
    almendra = np.maximum(np.hypot(a, b + 0.60) - 1.44, np.hypot(a, b - 0.55) - 1.42)
    h = resta(h, np.maximum(almendra, 0.2 - e), 0.16)
    h = une(h, oreja(q), 0.8)
    return une(d, h, 1.8)

if __name__ == "__main__":
    lo, hi = v(-7.2, -35, -0.6), v(7.2, 23.5, 38)
    ejes = [np.arange(lo[i], hi[i], PASO, dtype=np.float32) for i in range(3)]
    vol = np.empty([len(e) for e in ejes], np.float32)
    Y, Z = np.meshgrid(ejes[1], ejes[2], indexing="ij")
    for i, x in enumerate(ejes[0]):
        vol[i] = cuerpo(np.stack([np.full_like(Y, x), Y, Z], -1))
    vs, fs, _, _ = measure.marching_cubes(vol, 0, spacing=(PASO,) * 3)
    vs += lo
    vs[:, 2] = np.maximum(vs[:, 2], 0)
    np.savez(os.path.join(AQUI, "_malla.npz"), v=vs, f=fs[:, ::-1])
    print("malla", len(vs), len(fs), vs.min(0), vs.max(0))
