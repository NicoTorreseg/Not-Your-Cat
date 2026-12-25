"""Como se mueven los perros. Primero se decide donde va cada pie y despues se doblan las patas, asi el pie apoyado
queda quieto contra el piso con cualquiera de los cuatro cuerpos.

Todo en el molde: x = costado, y = adelante, z = arriba, en cm. Los giros van en grados alrededor de esos ejes:
x positivo levanta el hocico, z positivo gira hacia la izquierda, y positivo inclina hacia la derecha.
"""
import math
import bpy
import numpy as np
from mathutils import Matrix, Vector
from math import cos, sin, pi, tau
CUADROS = 30
FINO = 2      # cuadros de archivo por cada cuadro: el galope de los mellizos dura tan poco que a 30 la pata pisaba bajo el piso
PATAS = ("mano_D", "mano_I", "pie_D", "pie_I")
S = lambda t, n=1, f=0.: sin(tau * (t * n + f))
sua = lambda a, b, x: (lambda u: u * u * (3 - 2 * u))(min(max((x - a) / (b - a), 0), 1))

# rapidez en m/s a la que el pie apoyado no patina, y segundos de un ciclo. Los usa tambien vista_perro.gd.
RITMO = {"capitan": dict(caminar=(.75, 1.2), correr=(3.3, .54)), "tic": dict(caminar=(.6, .60), correr=(3.4, .36)), "tac": dict(caminar=(.6, .60), correr=(3.4, .36)), "bombo": dict(caminar=(.7, 1.3), correr=(3.0, .60))}


def giro(x=0, y=0, z=0):
    a, b, c = (math.radians(q) for q in (x, y, z)); X = np.array([[1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)]]); Y = np.array([[cos(b), 0, sin(b)], [0, 1, 0], [-sin(b), 0, cos(b)]]); Z = np.array([[cos(c), -sin(c), 0], [sin(c), cos(c), 0], [0, 0, 1]]); return Z @ X @ Y


class Paso:
    """El recorrido de un pie: apoyado va hacia atras a la rapidez del cuerpo y en el aire vuelve adelante."""
    def __init__(s, rapidez, ciclo, apoyo, alza, fases, centro=(0, 0), esc=1.):
        """apoyo: parte del ciclo en el piso. fases: cuando apoya cada pata. centro: donde queda el medio del paso, adelante y atras."""
        s.v, s.T, s.apoyo, s.alza, s.fases, s.centro = rapidez * 100 / esc, round(ciclo * CUADROS) / CUADROS, apoyo, alza, dict(zip(PATAS, fases)), centro; s.medio = s.v * s.T * apoyo / 2
    def cuadros(s): return round(s.T * CUADROS)
    def pie(s, pata, t):
        f = (t - s.fases[pata]) % 1; c = s.centro[pata[0] == "p"]
        if f < s.apoyo: u = f / s.apoyo; return c + s.medio * (1 - 2 * u), 0., -34 * sua(.72, 1, u) ** 1.5 
        u = (f - s.apoyo) / (1 - s.apoyo); m = -2 * s.medio * (1 - s.apoyo) / s.apoyo; y = (2*u**3 - 3*u**2 + 1) * -s.medio + (u**3 - 2*u**2 + u) * m * .7 + (3*u**2 - 2*u**3) * s.medio + (u**3 - u**2) * m * .7
        return c + y, s.alza * sin(pi * u ** .85) ** 1.2, -34 * (1 - sua(0, .30, u)) - 42 * sin(pi * min(u / .72, 1)) + 14 * sin(pi * min(max((u - .62) / .38, 0), 1))


class Cuerpo:
    """El esqueleto en reposo y la cuenta que lleva cada pata a su lugar."""
    def __init__(s, H):
        s.H = {k: (np.array(a, float), np.array(b, float), p) for k, (a, b, p) in H.items()}
        s.largo_dedos = {"mano": s.H["mano_D"][1][1] - s.H["mano_D"][0][1] + 1.5, "pie": s.H["pie_D"][1][1] - s.H["pie_D"][0][1] + 1.}

    def resolver(s, po):
        """po: giros locales por hueso, "raiz_xyz" y "pies": {pata: (adelante, arriba, grados)}. Devuelve el giro de cada hueso en el mundo y el corrimiento de la raiz."""
        D, J = {}, {}; mover = np.array(po.get("raiz_xyz", (0, 0, 0)), float); pies = po.get("pies", {})
        def lugar(h, p):      # donde queda el origen de un hueso
            a, _, pa = s.H[h]
            return a + mover if pa is None else J[pa] + D[pa] @ (a - s.H[pa][0])
        for h, (a, b, p) in s.H.items():
            pata = h.split("_")[0]
            if pata in ("brazo", "antebrazo", "mano", "muslo", "pierna", "metatarso", "pie"): continue
            g = np.array(po.get(h, po.get(pata, (0, 0, 0)) if "_" in h else (0, 0, 0)), float)
            if h.endswith("_I") and h not in po: g = g * (1, -1, -1)
            if pata == "escapula": y = pies.get("mano" + h[-2:], (0, 0, 0)); g = g + (np.clip(y[0] * .55 + y[1] * .5, -16, 20), 0, 0)
            J[h] = lugar(h, p); D[h] = (D[p] if p else np.eye(3)) @ (s._parpado(h, g[0]) if pata == "parpado" else giro(*g))
        for l in ("_D", "_I"): s._delantera(D, J, l, pies.get("mano" + l)); s._trasera(D, J, l, pies.get("pie" + l))
        for h in s.H:      # lo que no fue por lugar sino por giro
            if h in po and h.split("_")[0] in ("brazo", "antebrazo", "mano", "muslo", "pierna", "metatarso", "pie"): D[h] = D[s.H[h][2]] @ giro(*po[h])
        return D, mover

    def _parpado(s, h, grados):
        """Baja girando sobre el ancho de su propio ojo, que mira un poco para afuera."""
        a, b, _ = s.H[h]; eje = np.cross(b - a, (0, 0, 1.)); eje /= np.linalg.norm(eje); return np.array(Matrix.Rotation(math.radians(grados), 3, Vector(eje)))

    def mas_bajo(s, po, puntos, pesos):
        """Altura del punto mas bajo de la piel en una pose."""
        D, mover = s.resolver(po); J, z = {}, np.zeros(len(puntos))
        for i, (h, (a, _, p)) in enumerate(s.H.items()): J[h] = a + mover if p is None else J[p] + D[p] @ (a - s.H[p][0]); k = pesos[:, i] > 0; z[k] += pesos[k, i] * ((puntos[k] - a) @ D[h].T + J[h])[:, 2]
        return z.min()

    def _dos(s, A, a, b, meta, adelante):
        """Dos tramos hasta la meta, mirando de costado. adelante: para que lado va la articulacion del medio."""
        la, lb = np.linalg.norm(a[1:]), np.linalg.norm(b[1:]); d = (meta - A)[1:]; L = min(max(np.linalg.norm(d), abs(la - lb) * 1.05), (la + lb) * .998); base = math.atan2(d[1], d[0]); k = math.acos(np.clip((la * la + L * L - lb * lb) / (2 * la * L), -1, 1)) * (1 if adelante else -1); g1 = base + k; m = A[1:] + la * np.array([cos(g1), sin(g1)]); fin = A[1:] + d / np.linalg.norm(d) * L; g2 = math.atan2(*(fin - m)[::-1])
        return math.degrees(g1 - math.atan2(a[2], a[1])), math.degrees(g2 - math.atan2(b[2], b[1]))

    def _delantera(s, D, J, l, pie):
        H = s.H; e = f"escapula{l}"; A = J[e] + D[e] @ (H[f"brazo{l}"][0] - H[e][0]); J[f"brazo{l}"] = A
        if pie is None: g1 = g2 = g3 = 0; base = D["pecho"]; D[f"brazo{l}"] = D[f"antebrazo{l}"] = D[f"mano{l}"] = base; return
        y, z, g = pie; mu, punta = H[f"mano{l}"][0], H[f"mano{l}"][1]; R = giro(g); piv = np.array([mu[0], mu[1] + (s.largo_dedos["mano"] if g <= 0 else -1.), 0.]); meta = piv + R @ (mu - piv) + (0, y, z)      # gira sobre la punta de los dedos, o sobre el talon si levanta la punta
        g1, g2 = s._dos(A, H[f"antebrazo{l}"][0] - H[f"brazo{l}"][0], mu - H[f"antebrazo{l}"][0], meta, False); D[f"brazo{l}"], D[f"antebrazo{l}"], D[f"mano{l}"] = giro(g1), giro(g2), R

    def _trasera(s, D, J, l, pie):
        H = s.H; A = J["raiz"] + D["raiz"] @ (H[f"muslo{l}"][0] - H["raiz"][0])
        if pie is None: [D.__setitem__(f"{h}{l}", D["raiz"]) for h in ("muslo", "pierna", "metatarso", "pie")]; return
        y, z, g = pie[:3]; p0, ta = H[f"pie{l}"][0], H[f"metatarso{l}"][0]; piv = np.array([p0[0], H[f"pie{l}"][1][1] + .5 if g <= 0 else p0[1] - 2.5, 0.]); R = giro(g); p = piv + R @ (p0 - piv) + (0, y, z); inclina = pie[3] if len(pie) > 3 else np.clip(g * .75 + (p[1] - p0[1]) * .55, -58, 34)
        a, b = H[f"pierna{l}"][0] - H[f"muslo{l}"][0], ta - H[f"pierna{l}"][0]; tope = (np.linalg.norm(a[1:]) + np.linalg.norm(b[1:])) * .985
        for _ in range(40):      # si no llega, el talon se levanta un poco mas
            meta = p + giro(inclina) @ (ta - p0)
            if np.linalg.norm((meta - A)[1:]) <= tope: break
            inclina -= 2
        g1, g2 = s._dos(A, a, b, meta, True); D[f"muslo{l}"], D[f"pierna{l}"], D[f"metatarso{l}"], D[f"pie{l}"] = giro(g1), giro(g2), giro(inclina), R


# ---------------------------------------------------------------- poses. t va de 0 a 1; d: el perro
QUIETOS = {p: (0, 0, 0) for p in PATAS}
CERRADA = 3.2      # grados que cierran la boca: la malla nace apenas abierta
def base(**k): r = {"pies": dict(QUIETOS), "mandibula": (CERRADA, 0, 0), "parpado": (0, 0, 0)}; r.update(k); return r
def cola(a, onda=0., t=0., n=1, lado=0.): return {f"cola{i}": (a * (1 if i == 1 else .35), 0, lado * S(t, n, -.08 * i) + onda * S(t, n, -.1 * i)) for i in range(1, 5)}
def parpadeo(t, cuando=.6): return -72 * max(0., 1 - abs(t - cuando) / .035)


def quieto(t, d): r = S(t); return base(raiz_xyz=(0, 0, -.6 + .25 * r), pecho=(.6 * r, 0, 0), cuello=(1.2 * r, 0, 4 * S(t, 1, .2)), cabeza=(-1. * r, 0, 5 * S(t, 1, .1)), parpado=(parpadeo(t), 0, 0), oreja=(0, 0, 3 * S(t, 2)), **cola(0, 0, t, 2, 7))
def caminar(t, d, paso):
    b = S(t, 2, .1); return base(raiz_xyz=(.7 * S(t), 0, -2.2 + .55 * b), raiz=(.6 * S(t, 2), 0, 3 * S(t)), lomo=(0, 0, -2.5 * S(t)), pecho=(-.8 * b, 0, -2.5 * S(t)), cuello=(-4 + 2.4 * S(t, 2, .32), 0, 1.5 * S(t)), cabeza=(3 - 1.6 * S(t, 2, .32), 0, 0), oreja=(0, 0, 5 * S(t, 2, .2)), **cola(0, 0, t, 1, 9)) | {"pies": {p: paso.pie(p, t) for p in PATAS}}
def correr(t, d, paso):
    """Galope: el lomo se junta cuando las patas de atras alcanzan a las de adelante, y se estira al salir."""
    j = S(t, 1, .20); r = {"pies": {p: paso.pie(p, t) for p in PATAS}}
    return base(raiz_xyz=(0, 0, -3.4 + 2.0 * S(t, 1, .02)), raiz=(-11 * j - 2, 0, 0), lomo=(9.5 * j, 0, 0), pecho=(8.5 * j + 4 * S(t, 1, -.12), 0, 0), cuello=(-20 - 6 * j, 0, 0), cabeza=(15 + 2 * j, 0, 0), mandibula=(-9 + 3 * S(t), 0, 0), lengua=(-3, 0, 0), oreja=(0, 0, 26 + 12 * S(t, 1, .3)), oreja2=(0, 0, 14 + 16 * S(t, 1, .15)), ceja=(-3, 0, 0), parpado=(-12, 0, 0), **cola(-14 + 9 * S(t, 1, .3), 0, t, 1, 4)) | r
def olfatear(t, d):
    """La nariz recorre el piso a los costados, con golpes cortos de olfato."""
    a = 9 * S(t); return base(raiz_xyz=(0, 1.5, -5), raiz=(-3, 0, 0), lomo=(-5, 0, 0), pecho=(-15, 0, a * .3), cuello=(-62, 0, a), cabeza=(18 + 1.6 * S(t, 10), 0, a), oreja=(0, 0, 8), parpado=(-22, 0, 0), pies={"mano_D": (3, 0, 0), "mano_I": (-2.5, 0, 0), "pie_D": (0, 0, 0), "pie_I": (2, 0, 0)}, **cola(10, 0, t, 4, 12))
def ladrar(t, d):
    k = max(0., sin(pi * min(t / .42, 1))) ** .8; return base(raiz_xyz=(0, -2 + 3 * k, -3), raiz=(3 * k, 0, 0), pecho=(4 + 5 * k, 0, 0), cuello=(6 + 9 * k, 0, 0), cabeza=(-6 + 12 * k, 0, 0), mandibula=(CERRADA - 27 * k, 0, 0), lengua=(3 * k, 0, 0), oreja=(0, 0, -6 + 18 * k), ceja=(-6, 0, 0), parpado=(-20, 0, 0), pies={"mano_D": (3, 1.6 * k, 0), "mano_I": (0, 1.2 * k, 0), "pie_D": (-2, 0, 0), "pie_I": (2, 0, 0)}, **cola(12, 0, t, 1, 3))
def grunir(t, d):
    """Cabeza baja y adelante, dientes a la vista, sin sacarte los ojos de encima."""
    v = .5 * S(t, 14); return base(raiz_xyz=(0, 1.5, -4.5), raiz=(-2, 0, 0), pecho=(-9, 0, 0), cuello=(-30, 0, 2 * S(t)), cabeza=(26 + v, 0, 2 * S(t)), mandibula=(-6 + v, 0, 0), oreja=(0, 0, 20), ceja=(-13, 0, 0), parpado=(-32, 0, 0), pies={"mano_D": (6, 0, 0), "mano_I": (-1, 0, 0), "pie_D": (-3, 0, 0), "pie_I": (3, 0, 0)}, **cola(20, 0, t, 1, 2))
def derrapar(t, d):
    """Se pasa de largo en la curva: clava las cuatro y se sienta un poco."""
    v = S(t, 5); return base(raiz_xyz=(0, -6, -11), raiz=(13, 6, 0), lomo=(2, 0, -5), pecho=(0, 4, -5), cuello=(6, -6, -9), cabeza=(-10, -4, -8 + v), mandibula=(-8, 0, 0), oreja=(0, 0, 30 + 4 * v), ceja=(6, 0, 0), pies={"mano_D": (11 + .4 * v, 0, 10), "mano_I": (8 - .4 * v, 0, 10), "pie_D": (13, 0, 8, 16), "pie_I": (10, 0, 8, 14)}, **cola(26, 0, t, 3, 14))
def pared(t, d):
    """Parado contra la pared, araña con las manos y no llega."""
    k = S(t, 2); r = base(raiz_xyz=(0, 13, 4), raiz=(62, 0, 3 * k), lomo=(5, 0, 0), pecho=(4, 0, -3 * k), cuello=(2, 0, 4 * k), cabeza=(-12 + 3 * S(t, 4), 0, 4 * S(t)), mandibula=(-15 - 6 * abs(S(t, 2)), 0, 0), oreja=(0, 0, 12), escapula=(20, 0, 0), pies={"pie_D": (4, 0, -14, -10), "pie_I": (0, 0, -14, -10)}, **cola(-20, 0, t, 3, 14)); r["pies"]["mano_D"] = r["pies"]["mano_I"] = None
    for l, s in (("_D", 1), ("_I", -1)): q = S(t, 2, .25 * (1 - s)); r["brazo" + l] = (36 + 12 * q, 0, 0); r["antebrazo" + l] = (-6 - 18 * q, 0, 0); r["mano" + l] = (-22 + 24 * q, 0, 0)
    return r
def sacudir(t, d):
    a = sin(pi * t) ** .6; k = a * S(t, 9); q = a * S(t, 9, -.12); return base(raiz_xyz=(0, 0, -3), raiz=(0, 7 * a * S(t, 9, -.25), 0), lomo=(0, 8 * q, 0), pecho=(0, 9 * q, 0), cuello=(-10, 14 * k, 0), cabeza=(2, 20 * k, 0), oreja_D=(0, 30 * k, 22 * a), oreja_I=(0, 30 * k, -22 * a), oreja2_D=(0, 30 * q, 20 * a), oreja2_I=(0, 30 * q, -20 * a), parpado=(-72 * a, 0, 0), pies={"mano_D": (3, 0, 0), "mano_I": (-1, 0, 0), "pie_D": (0, 0, 0), "pie_I": (-2, 0, 0)}, **cola(4, 0, t, 9, 24 * a))
def jadear(t, d):
    """Cansado: cabeza baja, lengua afuera y las costillas que van y vienen."""
    r = S(t, 5); return base(raiz_xyz=(0, 0, -3.4 + .5 * r), raiz=(-2, 0, 0), pecho=(-5 + 1.8 * r, 0, 0), cuello=(-26 + 2.5 * r, 0, 3 * S(t)), cabeza=(14 - 2 * r, 0, 0), mandibula=(-19 - 3 * r, 0, 0), lengua=(-9 - 3 * r, 0, 0), oreja=(0, 0, 4), ceja=(7, 0, 0), parpado=(-18, 0, 0), pies={"mano_D": (4, 0, 0), "mano_I": (0, 0, 0), "pie_D": (0, 0, 0), "pie_I": (3, 0, 0)}, **cola(32, 0, t, 1, 3))
def feliz(t, d): a = S(t, 4); return base(raiz_xyz=(1. * a, 0, -2), raiz=(0, 0, 6 * a), lomo=(0, 0, -5 * a), pecho=(1, 0, -3 * a), cuello=(4, 0, 2 * a), cabeza=(3, 5 * S(t), 0), mandibula=(-13, 0, 0), lengua=(-4, 0, 0), oreja=(0, 0, 14), ceja=(9, 0, 0), parpado=(6 + parpadeo(t, .3), 0, 0), **cola(-4, 0, t, 4, 30))
def sentado(t, d): r = S(t); return base(raiz_xyz=(0, -7 * _k(d), (-27.5 + .2 * r) * _k(d)), raiz=(33, 0, 0), lomo=(5, 0, 0), pecho=(-1 + .6 * r, 0, 0), cuello=(-14 + r, 0, 4 * S(t, 1, .2)), cabeza=(-22, 0, 5 * S(t, 1, .1)), parpado=(parpadeo(t), 0, 0), oreja=(0, 0, 3 * S(t, 2)), pies={"mano_D": (-6, 0, 0), "mano_I": (-6, 0, 0), "pie_D": (9, 0, 0, 58), "pie_I": (9, 0, 0, 58)}, **cola(-38, 0, t, 2, 10))
def echado(t, d, dormido=False):
    r = S(t); k = _k(d); p = base(raiz_xyz=(0, -3, (-34.5 + .3 * r) * k), raiz=(2, 0, 0), lomo=(0, 0, 0), pecho=(-1 + .8 * r, 0, 0), cuello=(4 + r, 0, 5 * S(t, 1, .2)), cabeza=(-4, 0, 6 * S(t, 1, .1)), parpado=(parpadeo(t), 0, 0), oreja=(0, 0, 2), pies={"mano_D": (22 * k, 0, 0), "mano_I": (20 * k, 0, 0), "pie_D": (15 * k, 0, 0, 66), "pie_I": (15 * k, 0, 0, 66)}, **cola(30, 0, t, 1, 4))
    if dormido: p.update(cuello=(-46 + 1.2 * r, 0, 12), cabeza=(38 - .8 * r, 6, 10), parpado=(-76, 0, 0), oreja=(0, 0, 2 * S(t, 1)), ceja=(3, 0, 0))
    return p
def dormir(t, d): return echado(t, d, True)
def rendirse(t, d):
    """Panza arriba: el que se rinde muestra que no quiere pelear."""
    q = S(t, 2); k = _k(d); r = base(raiz_xyz=(0, 0, -35 * k), raiz=(0, 165, 0), lomo=(-5, 0, 0), pecho=(-4 + q, 0, 0), cuello=(-10, 0, 8), cabeza=(-8, 10 * S(t), 8), mandibula=(-10, 0, 0), lengua=(-2, 0, 0), oreja=(0, 0, 14), ceja=(11, 0, 0), parpado=(4 + parpadeo(t, .4), 0, 0), pies={}, **cola(-24, 0, t, 3, 16))
    for l, s in (("_D", 1), ("_I", -1)): w = S(t, 2, .2 * s); r["brazo" + l] = (18 + 5 * w, 0, 0); r["antebrazo" + l] = (62 + 8 * w, 0, 0); r["mano" + l] = (-70, 0, 0); r["muslo" + l] = (34 + 4 * w, 0, 0); r["pierna" + l] = (-46, 0, 0); r["metatarso" + l] = (52, 0, 0); r["pie" + l] = (-20, 0, 0)
    return r
def _k(d): return d["patas"]


ACCIONES = [("quieto", 4., quieto), ("caminar", None, caminar), ("correr", None, correr), ("olfatear", 2., olfatear), ("ladrar", .6, ladrar), ("grunir", 2., grunir), ("derrapar", .8, derrapar), ("pared", 1.2, pared), ("sacudir", 1.1, sacudir), ("jadear", 2., jadear), ("feliz", 1.4, feliz), ("sentado", 3., sentado), ("echado", 3., echado), ("dormir", 4., dormir), ("rendirse", 2., rendirse)]


def pasos(nombre, esc):
    r = RITMO[nombre]; e = esc * 100; ca = Paso(*r["caminar"], .62, 5.5, (.25, .75, .0, .5), (1.5, 1.), e); co = Paso(*r["correr"], .24, 13., (.42, .56, .0, .11), (3., 6.), e); return {"caminar": ca, "correr": co}


EN_EL_PISO = ("echado", "dormir", "rendirse")      # se apoya la panza o el lomo: la altura depende de cada cuerpo
def animar(nombre, d, e, H, esc, GIRO, puntos, pesos):
    c = Cuerpo(H); pa = pasos(nombre, esc); B = GIRO
    for b in e.pose.bones: b.rotation_mode = "QUATERNION"
    for n, dura, fn in ACCIONES:
        va = pa.get(n); cu = va.cuadros() if va else round(dura * CUADROS); ac = bpy.data.actions.new(n); ac.use_fake_user = True; e.animation_data_create(); e.animation_data.action = ac
        sube = 0.
        for _ in range(6 if n in EN_EL_PISO else 0): po = fn(0., d); x, y, z = po["raiz_xyz"]; po["raiz_xyz"] = (x, y, z + sube); sube += .4 - c.mas_bajo(po, puntos, pesos)
        for k in range(cu * FINO + 1):
            if k % (FINO if va or n in ("ladrar", "sacudir") else FINO * 2) and k != cu * FINO and n != "correr": continue
            t = k / (cu * FINO) % 1; po = fn(t, d, va) if va else fn(t, d); po["pies"] = {p: x for p, x in po["pies"].items() if x is not None}; po["raiz_xyz"] = tuple(np.array(po["raiz_xyz"]) + (0, 0, sube)); D, mover = c.resolver(po)
            for b in e.pose.bones:
                p = H[b.name][2]; L = B @ ((D[p].T if p else np.eye(3)) @ D[b.name]) @ B.T; R = b.bone.matrix_local.to_3x3(); b.rotation_quaternion = (R.inverted() @ Matrix(L.tolist()) @ R).to_quaternion(); b.keyframe_insert("rotation_quaternion", frame=k)
                if b.name == "raiz": b.location = R.inverted() @ Vector((B @ mover * esc).tolist()); b.keyframe_insert("location", frame=k)
        pista = e.animation_data.nla_tracks.new(); pista.name = n; pista.strips.new(n, 0, ac); pista.mute = True
    e.animation_data.action = None
