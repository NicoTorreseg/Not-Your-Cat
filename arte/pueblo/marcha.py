"""Como camina y corre una persona: primero se decide donde va cada pie y despues se doblan las piernas.

El pie apoyado viaja hacia atras a la misma velocidad con la que el juego lleva el cuerpo hacia
adelante: asi queda quieto contra el piso y no patina. El cuerpo mira a -y, en metros.
"""
import math
import numpy as np
from math import cos, sin, pi

CUADROS = 30                # por segundo
TALON, PUNTA = .045, .165   # de la vertical del tobillo al talon y a la punta; cada persona trae las suyas


class Marcha:
    def __init__(s, rapidez, ciclo, apoyo, alza, talon, punta, cadera, rebote, fase_rebote):
        """rapidez en m/s, ciclo en segundos, apoyo: parte del ciclo con el pie en el piso. alza: cuanto sube el pie
        en el aire. talon y punta: grados con los que llega y con los que se despega. cadera: cuanto baja el cuerpo."""
        s.v, s.T, s.apoyo, s.alza, s.talon, s.punta, s.cadera, s.rebote, s.fase = rapidez, round(ciclo * CUADROS) / CUADROS, apoyo, alza, talon, punta, cadera, rebote, fase_rebote
        s.medio = rapidez * s.T * apoyo / 2; s.atras, s.adelante = TALON, PUNTA

    def cuadros(s): return round(s.T * CUADROS)
    def altura(s, t): return -s.cadera + s.rebote * -cos(2 * math.tau * (t - s.fase))

    def _apoyado(s, u, alto):
        """u: de 0, cuando llega, a 1, cuando se despega. Devuelve atras, arriba y grados del tobillo."""
        y = -s.medio + 2 * s.medio * u; llega = max(0., 1 - u / .22); sale = max(0., (u - .55) / .45) ** 1.6
        if llega > 0: g = -s.talon * llega; a = math.radians(g); dy, dz = -s.atras, alto; return y + s.atras + dy * cos(a) - dz * sin(a), dy * sin(a) + dz * cos(a) - alto, g
        g = s.punta * sale; a = math.radians(g); dy, dz = s.adelante, alto; return y - s.adelante + dy * cos(a) - dz * sin(a), dy * sin(a) + dz * cos(a) - alto, g

    def pie(s, f, alto):
        """f: momento del ciclo de esa pierna; en 0 el talon toca el piso."""
        f %= 1
        if f < s.apoyo: return s._apoyado(f / s.apoyo, alto)
        u = (f - s.apoyo) / (1 - s.apoyo); y0, z0, g0 = s._apoyado(1, alto); y1, z1, g1 = s._apoyado(0, alto); m = s.v * s.T * (1 - s.apoyo)
        h = (2*u**3 - 3*u**2 + 1, u**3 - 2*u**2 + u, -2*u**3 + 3*u**2, u**3 - u**2); y = h[0] * y0 + h[1] * m * .8 + h[2] * y1 + h[3] * m * .8
        k = u * u * (3 - 2 * u); return y, z0 + (z1 - z0) * k + s.alza * sin(pi * u ** .8) ** 1.3, g0 + (g1 - g0) * (1 - (1 - u) ** 2)


def calzar(marchas, cuerpo, esqueleto):
    """Cada zapato mide distinto: el pie gira sobre su propio talon y su propia punta, y asi no se hunde en el piso."""
    g = cuerpo.vertex_groups["pie_D"].index; t = esqueleto.data.bones["pie_D"].head_local
    q = np.array([v.co.y for v in cuerpo.data.vertices if v.co.z < .05 and any(e.group == g and e.weight > .6 for e in v.groups)]) - t.y
    for m in marchas.values(): m.atras, m.adelante = q.max() - .008, -q.min() - .012
    return marchas


def angulo(d): return math.atan2(d[0], -d[1])      # de una direccion (atras, arriba), contado desde abajo
def doblar(cadera, rodilla, tobillo, y, z, grados):
    """Cuanto gira cada hueso para que el tobillo quede en (y, z). La rodilla siempre va adelante."""
    H, K, A = (np.array(p)[1:] for p in (cadera, rodilla, tobillo)); a, b = np.linalg.norm(K - H), np.linalg.norm(A - K); d = np.array([y, z]) - H; largo = min(np.linalg.norm(d), (a + b) * .9985)
    muslo = angulo(d) - math.acos((a * a + largo * largo - b * b) / (2 * a * largo)); k = H + a * np.array([sin(muslo), -cos(muslo)]); fin = H + d / np.linalg.norm(d) * largo
    g1 = muslo - angulo(K - H); g2 = angulo(fin - k) - angulo(A - K); return math.degrees(g1), math.degrees(g2 - g1), grados - math.degrees(g2)


def piernas(huesos, marcha, t, sube):
    """Los giros de las dos piernas en ese momento. `huesos` son los del esqueleto en reposo; `sube`, lo que se movio la cadera."""
    r = {}
    for s, f in (("D", t), ("I", t + .5)):
        c, k, a = (np.array(huesos[f"{n}_{s}"].head_local) for n in ("muslo", "pierna", "pie")); y, z, g = marcha.pie(f, a[2])
        for n, x in zip(("muslo", "pierna", "pie"), doblar(c, k, a, c[1] + y, a[2] + z - sube, g)): r[f"{n}_{s}"] = (x, 0, 0)
    return r


def plantado(huesos, sube):
    """Las piernas cuando el cuerpo baja o sube y los pies no se mueven de su lugar."""
    r = {}
    for s in "DI":
        c, k, a = (np.array(huesos[f"{n}_{s}"].head_local) for n in ("muslo", "pierna", "pie"))
        for n, x in zip(("muslo", "pierna", "pie"), doblar(c, k, a, a[1], a[2] - sube, 0)): r[f"{n}_{s}"] = (x, 0, 0)
    return r
