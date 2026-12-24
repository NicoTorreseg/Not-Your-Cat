"""Peinados de una sola pieza: un volumen liso sobre el craneo, con surcos que siguen el peinado."""
import math
import numpy as np
from mathutils import Vector
from humano import color, suave


def direccion(az, el):
    """az: 0 al frente y positivo a su izquierda; el: altura. En grados."""
    a, e = np.radians(az), np.radians(el); return np.stack([np.sin(a) * np.cos(e), -np.cos(a) * np.cos(e), np.sin(e)], -1)


def centro(p): return np.array([0, p.oreja()[1] - .012, p.ojo["D"][0][2] + .022])


def surcos(d, hacia, cuantos, onda=.35):
    """Mechones redondeados con valles finos: de 0 (valle) a 1 (lomo)."""
    a = direccion(*hacia); u = np.cross(a, (0, 0, 1)); u /= np.linalg.norm(u); w = np.cross(a, u); f = np.arctan2(d @ w, d @ u); return np.abs(np.sin(f * cuantos + onda * np.sin(f * 5 + 1.3) + onda * np.sin(f * 2.3))) ** .7


def casco(p, borde, grosor, tono, clara, hacia, cuantos=11, relieve=.0035, n=76, m=20):
    """borde: [(az, el)] de la linea del pelo de un lado, o de los dos si hay az negativos; grosor(az, el): cuanto sobresale."""
    c = centro(p); lista = sorted(borde if any(a < 0 for a, _ in borde) else [(-a, e) for a, e in borde if 0 < a < 180] + list(borde)); xa, xe = np.array(lista, float).T; az = np.linspace(-180, 180, n, endpoint=False)
    eb = np.interp(az, np.r_[xa[-1] - 360, xa, xa[0] + 360], np.r_[xe[-1], xe, xe[0]]); eb = (np.roll(eb, 1) + 2 * eb + np.roll(eb, -1)) / 4
    s = np.linspace(.03, 1, m) ** .9; A = np.tile(az, (m, 1)); E = 90 - (90 - eb)[None] * s[:, None]; D = direccion(A, E); R = np.zeros((m, n))
    for i in range(m):
        for k in range(n): h = p._piel.ray_cast(Vector(c + D[i, k] * .035), Vector(D[i, k]), .3); R[i, k] = h[3] + .035 if h[0] is not None else np.nan
    R = np.where(np.isnan(R), np.nanmedian(R), R)
    for _ in range(3): R = (np.roll(R, 1, 1) + 2 * R + np.roll(R, -1, 1)) / 4
    g = surcos(D, hacia, cuantos); g = .6 + (g - .6) * suave(.02, .30, s)[:, None]; caida = (1 - s ** 7)[:, None] ** .5; T = grosor(A, E) * caida + relieve * (g - .6) * caida; T[-1] = -.004; V = c + D * (R + T)[..., None]
    f = [[i * n + k, (i + 1) * n + k, (i + 1) * n + (k + 1) % n, i * n + (k + 1) % n] for i in range(m - 1) for k in range(n)] + [list(range(n))]
    a, b = color(tono), color(clara); mez = (np.clip(g, 0, 1) ** 2.2 * .8 * (.55 + .45 * np.sin(np.radians(E)))).reshape(-1, 1); t = a * .82 + (b - a * .82) * np.clip(mez, 0, 1)
    return p.agregar(V.reshape(-1, 3), f, lambda q, t=t: t, fijo="cabeza", ao=.7)


def cola(p, puntos, radios, tono, clara, lados=22, anillos=20, chato=.8, cuantos=4):
    """Una cola de caballo: un solo volumen que se ensancha y termina en punta."""
    q = np.linspace(0, 1, anillos); P = np.array(puntos, float); x = np.linspace(0, 1, len(P)); P = np.stack([np.interp(q, x, P[:, e]) for e in range(3)], 1)
    for _ in range(6): P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4
    r = np.interp(q, np.linspace(0, 1, len(radios)), radios); r[1:-1] = (r[:-2] + 2 * r[1:-1] + r[2:]) / 4; T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None]; X = np.array([1., 0, 0]); V, C = [], []; a, b = color(tono), color(clara)
    for i in range(anillos):
        Y = np.cross(T[i], X); Y /= np.linalg.norm(Y)
        for h in range(lados): t = math.tau * h / lados; g = abs(math.sin(cuantos * t + .5 * math.sin(3 * q[i]))) ** .7; k = r[i] * (.88 + .16 * g); V.append(P[i] + X * k * math.cos(t) + Y * k * chato * math.sin(t)); C.append(a * .82 + (b - a * .82) * min(1, g ** 2 * .75))
    f = [[i * lados + h, i * lados + (h + 1) % lados, (i + 1) * lados + (h + 1) % lados, (i + 1) * lados + h] for i in range(anillos - 1) for h in range(lados)] + [list(range(lados))[::-1], [(anillos - 1) * lados + h for h in range(lados)]]
    C = np.array(C); return p.agregar(V, f, lambda q, t=C: t, fijo="cabeza", ao=.6)
