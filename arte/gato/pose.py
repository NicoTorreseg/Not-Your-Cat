"""Pose del gato: rotaciones por hueso y patas que buscan solas su punto de apoyo.

Aca no hay ninguna animacion: eso vive en animaciones.py. Se piensa en cm, con el gato
mirando a +y. Antes de usarla hay que llamar a `leer_esqueleto`.
"""
import importlib.util, math, os
import numpy as np
from mathutils import Matrix, Quaternion, Vector

AQUI = os.path.dirname(os.path.abspath(__file__))
_datos = importlib.util.spec_from_file_location("malla", os.path.join(AQUI, "1_malla.py"))
M = importlib.util.module_from_spec(_datos); _datos.loader.exec_module(M)

G = math.radians; TAU = math.tau
LADO_OJO = M.normal(M.v(M.MIRA[1], -M.MIRA[0], 0))
LENGUA_ADENTRO = np.array([0, -2.3, .55])      # cuanto se guarda la lengua, que se modela afuera
ini, fin, padre = {}, {}, {}      # hueso: donde empieza y termina en reposo, y de quien cuelga


def leer_esqueleto(esq):
    for b in esq.data.bones:
        ini[b.name], fin[b.name] = (np.array(p, float) * (-100, -100, 100) for p in (b.head_local, b.tail_local)); padre[b.name] = b.parent.name if b.parent else None


def RX(a): return np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]])
def RY(a): return np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]])
def RZ(a): return np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]])


def curva(t, *kv):
    ks = kv[::2]; vs_ = kv[1::2]
    for i in range(len(ks) - 1):
        if t <= ks[i+1]: u = (t-ks[i])/(ks[i+1]-ks[i]); u = u*u*(3-2*u); return vs_[i] + (vs_[i+1]-vs_[i])*u
    return vs_[-1]


class Pose:
    """Rotaciones locales en grados (cabeceo, rolido, guiñada); patas por punto de apoyo."""
    def __init__(s): s.t = np.zeros(3); s.r = {}; s.D = {}; s.p = {}; s.loc = {}; s.pliegue = 1.0      # menos de 1 deja doblar mas las patas, para echarse
    def rot(s, n, x=0, y=0, z=0): s.r[n] = RZ(G(z)) @ RY(G(y)) @ RX(G(x))
    def parpado(s, lado_, k):
        """k: 0 abierto, 1 cerrado."""
        g_ = 1 if lado_ == "D" else -1; eje = Vector((LADO_OJO[0], g_ * LADO_OJO[1], g_ * LADO_OJO[2])); s.r[f"parpado_{lado_}"] = np.array(Matrix.Rotation(-math.radians(80) * k, 3, eje))
    def calc(s, n):
        if n in s.D: return
        pa = padre[n]
        if pa is None: s.D[n] = s.r.get(n, np.eye(3)); s.p[n] = ini[n] + s.t; return
        s.calc(pa); s.p[n] = s.p[pa] + s.D[pa] @ (ini[n] - ini[pa]); s.D[n] = s.D[pa] @ s.r.get(n, np.eye(3))
    def pata(s, huesos, apoyo0, apoyo, fi, codo):
        a, b, c = huesos; s.calc(a); S = s.p[a][1:]; del_ = a.startswith("brazo")
        L1, L2 = np.linalg.norm((ini[b]-ini[a])[1:]), np.linalg.norm((ini[c]-ini[b])[1:])
        for _ in range(12 if del_ else 32):       # si no llega, levanta un poco la muneca o el talon
            T = np.array(apoyo) + (RX(G(fi)) @ (ini[c] - np.array(apoyo0)))[1:]; dd = np.linalg.norm(T - S)
            if dd < (L1 + L2) * .995: break
            fi -= 2
        # limites de la articulacion: nunca se pliega ni se estira de mas
        dd = min(max(dd, (L1+L2) * (.60 if del_ else .56) * s.pliegue), (L1+L2)*.995); u = (T - S) / np.linalg.norm(T - S)
        ca = (L1*L1 + dd*dd - L2*L2) / (2*L1*dd); h_ = math.sqrt(max(0, 1-ca*ca)) * L1
        J = S + u*ca*L1 + codo * h_ * np.array([-u[1], u[0]]); T = S + u*dd
        def ang(v1, v0): return math.atan2(v1[1], v1[0]) - math.atan2(v0[1], v0[0])
        W = {b: RX(ang(T-J, (ini[c]-ini[b])[1:])), a: RX(ang(J-S, (ini[b]-ini[a])[1:])), c: RX(G(fi))}
        for n in (a, b, c):
            pa = padre[n]; s.calc(pa); s.r[n] = s.D[pa].T @ W[n]; s.D.pop(n, None); s.p.pop(n, None); s.calc(n)
        return fi
    def mundo(s, n, x=0, y=0, z=0, parte=1.0):
        """Mantiene un hueso orientado al mundo aunque el cuerpo se mueva."""
        pa = padre[n]; s.calc(pa); q = Matrix(s.D[pa]).to_quaternion()
        s.r[n] = np.array(Quaternion().slerp(q.inverted(), parte).to_matrix()) @ (RZ(G(z)) @ RY(G(y)) @ RX(G(x)))

    def asentar(s, n, y, z):
        """Corre todo el cuerpo para que ese hueso empiece en (y, z). Va antes de apoyar las patas."""
        s.calc(n); d = np.array([0, y - s.p[n][1], z - s.p[n][2]]); s.t = s.t + d
        for q in s.p: s.p[q] = s.p[q] + d
    def _orientar(s, n, D):
        pa = padre[n]; s.calc(pa); s.r[n] = s.D[pa].T @ D; s.D.pop(n, None); s.p.pop(n, None); s.calc(n)
    def apuntar(s, n, hacia):
        """Orienta un hueso para que mire en una direccion del mundo, con el menor giro posible."""
        pa = padre[n]; s.calc(pa); a = Vector(s.D[pa] @ (fin[n] - ini[n])); s._orientar(n, np.array(a.rotation_difference(Vector(hacia)).to_matrix()) @ s.D[pa])


# ---- apoyos y cola
DEL = lambda s_: (f"brazo_{s_}", f"antebrazo_{s_}", f"mano_{s_}")
TRA = lambda s_: (f"muslo_{s_}", f"pierna_{s_}", f"pie_{s_}")
A_D, A_T = (2.6, 8.9, .5), (3.0, -10.3, .9)
def apoya(po, s_, del_=True, dy=0, dz=0, fi=0):
    x = 1 if s_ == "D" else -1; a0 = A_D if del_ else A_T; a0 = (x*a0[0], a0[1], a0[2])
    f = po.pata(DEL(s_) if del_ else TRA(s_), a0, (a0[1] + dy, a0[2] + dz), fi, -1 if del_ else 1)
    if not del_: po.rot(f"dedos_{s_}", -f * (.85 if dz < .3 else .4))
TALON_AL_PISO = 52      # cuanto gira el pie para apoyar entero, como en un gato sentado
def mano_en(po, s_, y, z, fi, adentro=0):
    """Lleva la muneca a un punto del aire. adentro: grados que el antebrazo cierra hacia el medio."""
    x = 1 if s_ == "D" else -1; a0 = np.array((x*A_D[0], *A_D[1:])); T = np.array([y, z]) - (RX(G(fi)) @ (ini[f"mano_{s_}"] - a0))[1:]
    po.pata(DEL(s_), a0, T, fi, -1)
    if adentro:
        n, m = f"antebrazo_{s_}", f"mano_{s_}"; d = po.D[n] @ (fin[n] - ini[n]); largo = np.linalg.norm(d)
        gira = np.array(Vector(d).rotation_difference(Vector(d - (x * largo * math.tan(G(adentro)), 0, 0))).to_matrix()); po._orientar(n, gira @ po.D[n]); po.D.pop(m, None); po.p.pop(m, None)
def cola_al_piso(po, guinada, alto=1.45, punta=0, parte=1.0):
    """La cola nunca atraviesa el piso: el tramo que llegaria mas abajo se acuesta y sigue apoyado.
    guinada: cuanto dobla de costado cada tramo, sumando. punta: cuanto levanta el final. parte: 0 a 1, para ir entrando."""
    g_ = 0
    for i in range(1, 7):
        n = f"cola{i}"; po.calc(n); largo = np.linalg.norm(fin[n] - ini[n]); d = po.D[n] @ (fin[n] - ini[n]) / largo; g_ += guinada[i-1] * parte
        piso = alto + punta * parte * max(0, i - 3); baja = max(d[2], min((piso - po.p[n][2]) / largo, .8)); lado = math.asin(max(-1, min(1, d[0]))) * (1 - parte)
        if baja <= d[2] and not g_: continue
        r_ = math.sqrt(1 - baja*baja); po.apuntar(n, (r_ * math.sin(G(g_) + lado), -r_ * math.cos(G(g_) + lado), baja))
def mezcla(a, b, k):
    """Una pose entre dos: 0 es `a`, 1 es `b`."""
    po = Pose(); po.t = a.t + (b.t - a.t) * k; q = lambda p, n: Matrix(p.r.get(n, np.eye(3))).to_quaternion(); nada = np.zeros(3)
    for n in ini: po.r[n] = np.array(q(a, n).slerp(q(b, n), k).to_matrix())
    for n in {*a.loc, *b.loc}: po.loc[n] = a.loc.get(n, nada) * (1 - k) + b.loc.get(n, nada) * k
    return po
def cola(po, t, base=0, amp=6, lat=8, v=1):
    for i in range(1, 7): po.rot(f"cola{i}", base * (1.0 if i < 3 else .4) + amp * math.sin(TAU*(t*v) - i*.7) * .5, 0, lat * math.sin(TAU*(t*v) - i*.8) * (.4 + i*.15))
