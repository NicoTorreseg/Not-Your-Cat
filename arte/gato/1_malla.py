"""Paso 1: forma del gato, version 2 (medida sobre referencia/lamina.jpg).

El cuerpo se describe en cm con volumenes suaves que se funden entre si. Torso y
cuello son secciones a lo largo del perfil real de la vista B; patas y cabeza,
volumenes con su articulacion en el lugar anatomico.
Ejes: x = costado, y = hacia adelante, z = arriba. Altura a la cruz = 25 cm.
"""
import os
import numpy as np
import scipy.sparse.csgraph

AQUI = os.path.dirname(os.path.abspath(__file__))
PASO = 0.1

def v(*a): return np.array(a, dtype=np.float32)
def normal(a): return a / np.linalg.norm(a)

def elip(p, c, r):
    q = p - v(*c); r = v(*r)
    k0 = np.linalg.norm(q / r, axis=-1); k1 = np.linalg.norm(q / (r * r), axis=-1)
    return np.where(k0 < .6, (k0 - 1) * r.min(), k0 * (k0 - 1) / np.maximum(k1, 1e-6))

def cono(p, a, b, ra, rb, ax=1.0):
    """Tramo de a hasta b; ax < 1 lo afina de costado sin cambiar el perfil."""
    e = v(1 / ax, 1, 1); a, b = v(*a) * e, v(*b) * e; p = p * e; ab = b - a
    t = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
    return (np.linalg.norm(p - a - t[..., None] * ab, axis=-1) - (ra + (rb - ra) * t)) * (.5 + .5 * ax)

def une(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25
def resta(a, b, k): return -une(-a, b, k)

def seccion(p, est, eje):
    """Tubo de secciones ovaladas a lo largo de y (eje=1) o de z (eje=2).
    est: (posicion, borde alto, borde bajo, medio ancho)."""
    from scipy.interpolate import PchipInterpolator
    est = np.array(sorted(est)); s = p[..., eje]; o = p[..., 3 - eje]
    c = np.clip(s, est[0, 0], est[-1, 0])
    m = PchipInterpolator(est[:, 0], est[:, 1:])(c.ravel()).reshape(*c.shape, 3).astype(np.float32)
    med, rad, an = (m[..., 0] + m[..., 1]) / 2, np.maximum((m[..., 0] - m[..., 1]) / 2, .05), np.maximum(m[..., 2], .05)
    q = np.stack([p[..., 0] / an, (o - med) / rad], -1); k0 = np.linalg.norm(q, axis=-1)
    k1 = np.linalg.norm(np.stack([p[..., 0] / an ** 2, (o - med) / rad ** 2], -1), axis=-1)
    d = np.where(k0 < .6, (k0 - 1) * np.minimum(an, rad), k0 * (k0 - 1) / np.maximum(k1, 1e-5))
    fuera = np.abs(s - c)                                     # tapas redondeadas
    return np.where(fuera > 0, np.hypot(np.maximum(d + 1, 0), fuera) - 1, d)

#          y     lomo   panza  medio ancho
TORSO = [(9.5, 23.1, 13.9, 3.7), (8, 24.0, 12.6, 4.1),
         (5, 24.7, 11.6, 4.3), (2, 24.9, 11.8, 4.5), (-2, 25.15, 11.8, 4.65), (-6, 25.25, 11.0, 4.55),
         (-9, 25.05, 11.4, 4.35), (-12, 24.4, 13.0, 4.1), (-14.5, 23.1, 14.8, 3.6)]
#          z     garganta nuca  medio ancho
CUELLO = [(13.5, 9.0, 4.0, 2.6), (16, 11.7, 4.0, 3.3), (18, 13.0, 4.0, 3.45), (20, 13.25, 4.4, 3.25), (22, 13.8, 5.0, 3.1),
          (24, 14.4, 5.6, 3.1), (25.5, 14.4, 7.4, 3.0)]
COLA = [(0, -14.5, 21.1, 2.0), (0, -17.25, 19.25, 1.72), (0, -19.6, 15.05, 1.5), (0, -21.55, 10.55, 1.36),
        (0, -23.9, 7.75, 1.25), (0, -26.8, 6.8, 1.08), (0, -28.4, 6.75, 0.9)]
# --- cabeza en estilo animado: se modela a escala real y despues se agranda
CAB_E, CAB_C = 1.10, v(0, 12.5, 25.2)
def a_cab(p): return (p - CAB_C) / CAB_E + CAB_C          # del cuerpo a la cabeza
def de_cab(p): return (np.asarray(p, np.float32) - CAB_C) * CAB_E + CAB_C
MIRA = normal(v(0.24, 0.97, 0.0))
OJO = (1.98, 15.72, 26.55); R_OJO = 1.95                  # globo grande: se ve solo el iris, nunca blanco alrededor
GLOBO, R_GLOBO = tuple(float(a) for a in de_cab(v(*OJO) + MIRA * .30)), R_OJO * CAB_E
def ojo_plano(q):
    """Coordenadas del ojo (costado, alto, frente) y distancia al borde de la abertura."""
    g = q - v(*OJO); lado = normal(v(MIRA[1], -MIRA[0], .10)); alto = np.cross(lado, MIRA); alto *= np.sign(alto[2])
    a, b, e = g @ lado, g @ alto, g @ MIRA
    # arco de arriba redondo, el de abajo mas plano: ojo grande que sonrie
    return a, b, e, np.maximum(np.hypot(a, b + .26) - 1.36, np.hypot(a, b - 1.05) - 2.20)
# articulaciones: las usa tambien el esqueleto
HOMBRO, CODO, MUNECA, MANO = (2.9, 8.3, 17.4), (2.85, 6.2, 11.4), (2.6, 7.6, 3.7), (2.6, 8.6, 1.3)
CADERA, RODILLA, TALON, PIE = (2.6, -12.0, 18.6), (3.35, -9.6, 11.4), (3.0, -14.0, 6.4), (3.0, -11.0, 1.5)

def dedos(q, x, y, r, sep):
    f = None
    for i, dx in enumerate((-1.5, -.5, .5, 1.5)):
        d = elip(q, (x + dx * sep, y - .32 * (abs(dx) > 1), r[2] * .98), r)
        f = d if f is None else une(f, d, .10)
    return f

def pata_delantera(q):
    f = cono(q, HOMBRO, CODO, 2.8, 2.3, .82)
    f = une(f, cono(q, CODO, MUNECA, 2.3, 1.3, .84), 2.4)
    f = une(f, elip(q, (2.6, 7.65, 3.6), (.96, 1.27, 1.3)), 1.6)               # muneca
    f = une(f, cono(q, MUNECA, (2.6, 7.9, 1.6), 1.3, 1.22, .86), 1.0)
    f = une(f, elip(q, (2.6, 8.7, 1.2), (1.45, 1.75, 1.2)), .7)
    return une(f, dedos(q, 2.6, 10.0, (.47, .95, .86), .74), .28)

def pata_trasera(q):
    t = elip(q, (2.45, -11.9, 17.6), (2.5, 4.9, 5.4))                       # cadera y muslo
    t = une(t, cono(q, (2.9, -11.4, 15.5), RODILLA, 3.25, 2.05, .75), 2.8)
    t = une(t, elip(q, (2.7, -9.8, 14.8), (1.8, 2.3, 2.7)), 2.6)               # pliegue del flanco
    t = une(t, cono(q, (2.9, -12.8, 14.5), (3.05, -13.5, 9.2), 2.0, 1.3, .75), 2.0)  # femoral
    t = une(t, cono(q, RODILLA, (3.05, -13.0, 7.2), 2.15, 1.6, .75), 2.2)
    t = une(t, cono(q, (3.05, -13.0, 7.2), TALON, 1.6, 1.2, .78), 1.4)
    t = une(t, elip(q, (3.0, -14.4, 6.7), (.7, .85, .95)), .7)                # punta del talon
    t = une(t, cono(q, TALON, PIE, 1.2, 1.2, .9), 1.2)
    t = une(t, elip(q, (3.0, -10.15, 1.22), (1.4, 1.95, 1.22)), .7)
    return une(t, dedos(q, 3.0, -8.75, (.45, .95, .82), .71), .28)

def oreja_plano(q):
    base, punta = v(2.95, 13.8, 29.1), v(4.35, 14.9, 34.3)
    eje = punta - base; largo = np.linalg.norm(eje); eje /= largo
    fr = v(0.42, 0.90, 0.0); fr = normal(fr - eje * (fr @ eje)); an = np.cross(eje, fr)
    g = q - base; t = g @ eje / largo; a = g @ an; n = g @ fr; u = np.clip(t, 0, 1)
    medio = 1.98 * np.clip(1 - u ** 2.1, 0, 1) ** .60 * np.clip((t + .42) / .62, .01, 1) ** .6
    return t, a, n - (.30 * a * a - .75 * (1 - u) - .1), medio, largo

def oreja(q):
    t, a, n, medio, largo = oreja_plano(q); u = np.clip(t, 0, 1)
    lam = np.abs(n) / np.sqrt(1 + (.60 * a) ** 2) - (.17 + .17 * (1 - u))
    borde = np.maximum(np.maximum((np.abs(a) - medio) * .8, (t - 1) * largo), -(t + .3) * largo)
    return -une(-lam, -borde, .34)

# boca en "Y" invertida: tallo desde la nariz y dos ramas bajo las almohadillas (x, z, grosor)
BOCA = [(0, 24.78, .05), (0, 24.55, .07), (0, 24.28, .08), (.26, 24.08, .08), (.56, 24.02, .08), (.86, 24.10, .08), (1.12, 24.32, .06), (1.24, 24.52, .03)]
_linea = []
def curva_boca(q):
    if not _linea:                                                            # se apoya sobre la superficie
        ys = np.linspace(20.5, 15, 1101, dtype=np.float32)
        for x, z, g in BOCA:
            d = cabeza(np.stack([np.full_like(ys, x), ys, np.full_like(ys, z)], -1), False); _linea.append(((x, float(ys[np.argmax(d < 0)]), z), g))
    return np.min([cono(q, a, b, ga, gb) for (a, ga), (b, gb) in zip(_linea[:-1], _linea[1:])], 0)

def cabeza(q, boca=True):
    """Cara tierna: craneo redondo, cachetes llenos, hocico chico y corto, sonrisa apenas marcada."""
    h = elip(q, (0, 14.2, 27.3), (4.45, 4.05, 3.85))
    h = une(h, elip(q, (0, 15.3, 28.2), (3.0, 2.5, 2.1)), 1.8)                # frente
    h = une(h, elip(q, (2.2, 14.7, 25.45), (2.35, 2.6, 2.1)), 1.9)            # cachetes
    h = une(h, elip(q, (0, 15.6, 24.0), (1.8, 2.3, 1.05)), 1.0)
    h = une(h, elip(q, (0, 16.75, 24.75), (1.6, 1.5, 1.15)), 1.5)             # hocico
    h = une(h, cono(q, (0, 16.4, 26.6), (0, 17.75, 25.35), 1.0, .65), 1.5)
    h = une(h, elip(q, (0, 17.05, 23.62), (.80, .80, .50)), .7)               # menton
    h = une(h, elip(q, (.58, 17.45, 24.42), (.86, .92, .62)), .6)             # almohadillas
    h = une(h, elip(q, (0, 18.52, 25.22), (.52, .36, .24)), .22)              # nariz: botoncito triangular
    h = une(h, elip(q, (0, 18.52, 24.98), (.24, .30, .20)), .22)
    if not boca: return h
    h = resta(h, curva_boca(q), .10)
    h = une(h, elip(q, OJO, (R_OJO + .13,) * 3), .9)
    a, b, e, abre = ojo_plano(q)
    h = resta(h, np.maximum(abre, .9 - e), .22)
    return une(h, oreja(q), 1.0)

def cola(p):
    from scipy.interpolate import CubicSpline
    pts = np.array(COLA); fino = CubicSpline(np.arange(len(pts)), pts)(np.linspace(0, len(pts) - 1, 25))
    return np.min([cono(p, a[:3], b[:3], a[3], b[3]) for a, b in zip(fino[:-1], fino[1:])], 0)

def cuerpo(p):
    q = p.copy(); q[..., 0] = np.abs(q[..., 0])
    d = une(seccion(p, TORSO, 1), seccion(p, CUELLO, 2), 2.0)
    d = une(d, cono(p, (0, 11.8, 27.7), (0, 8.1, 23.4), 2.85, 2.9), 1.6)      # nuca
    d = une(d, elip(p, (0, 9.0, 18.5), (3.5, 3.55, 4.5)), 2.0)                  # pecho
    d = une(d, elip(q, (3.0, 6.9, 19.3), (1.75, 2.5, 4.6)), 1.6)               # omoplato
    d = une(d, pata_delantera(q), 1.7)
    d = une(d, pata_trasera(q), 2.6)
    d = une(d, cola(p), 2.0)
    return une(d, cabeza(a_cab(q)) * CAB_E, 1.2)

CAJA = v(-6.8, -31.6, -.8), v(6.8, 21.2, 36.6)

def malla():
    """Solo calcula cerca de la superficie: el resto se completa con el valor grueso."""
    from skimage import measure
    B = 12; n = [int(np.ceil((CAJA[1][i] - CAJA[0][i]) / PASO / B)) * B for i in range(3)]
    ej = [CAJA[0][i] + np.arange(n[i], dtype=np.float32) * PASO for i in range(3)]
    ce = [e[::B] + PASO * (B - 1) / 2 for e in ej]
    gr = cuerpo(np.stack(np.meshgrid(*ce, indexing="ij"), -1).astype(np.float32))
    vol = np.repeat(np.repeat(np.repeat(gr, B, 0), B, 1), B, 2).astype(np.float32)
    cerca = np.argwhere(np.abs(gr) < PASO * B * 2.2); loc = np.stack(np.meshgrid(*[np.arange(B)] * 3, indexing="ij"), -1)
    for i in range(0, len(cerca), 400):
        ix = cerca[i:i + 400, None, None, None] * B + loc
        val = cuerpo(np.stack([ej[k][ix[..., k]] for k in range(3)], -1)); vol[ix[..., 0], ix[..., 1], ix[..., 2]] = val
    vs, fs, _, _ = measure.marching_cubes(vol, 0, spacing=(PASO,) * 3)
    vs += CAJA[0]; vs[:, 2] = np.maximum(vs[:, 2], 0)
    return vs, fs[:, ::-1]

def tamano(p):
    """Largo de arista por zona, en cm: chico donde se mira o se dobla, grande en el resto."""
    q = p.copy(); q[:, 0] = np.abs(q[:, 0]); x, y, z = q.T; t = np.full(len(p), 1.15)
    t[(z > 8.5) & (z < 20) & (((y > 3) & (y < 11.5)) | ((y < -6) & (y > -16)))] = .84       # hombros y caderas
    t[(z < 10.5) | (y < -16)] = .68; t[(y > 9.5) & (z > 21.5)] = .68
    t[(z < 2.7) & (y > -18)] = .42
    c = a_cab(q); x, y, z = c.T
    t[(y > 13.2) & (z > 22.5)] = .42; t[(z > 29.2) & (x > 1.0)] = .36
    t[(y > 15.8) & (z > 22.9) & (z < 29.2)] = .27
    a, b, e, abre = ojo_plano(c); t[(np.abs(abre) < .38) & (e > .5)] = .16
    t[(x < 1.45) & (z > 23.7) & (z < 25.6) & (y > 16.9)] = .13
    return t

def simplifica(vs, fs):
    import pymeshlab as ml
    vs, fs = vs.astype(np.float64), fs.astype(np.int32)
    for largo in (.13, .16, .27, .36, .42, .68, .84, 1.15):       # de lo fino a lo grueso: transiciones graduales
        c = vs[fs].mean(1).astype(np.float32); ms = ml.MeshSet(verbose=False)
        ms.add_mesh(ml.Mesh(vs, fs, f_scalar_array=(tamano(c) >= largo - 1e-6).astype(np.float64)))
        ms.compute_selection_by_condition_per_face(condselect="fq > 0.5")
        ms.meshing_isotropic_explicit_remeshing(iterations=8, selectedonly=True, targetlen=ml.PureValue(largo), featuredeg=75, checksurfdist=True, maxsurfdist=ml.PureValue(max(.02, largo * .10)))
        m = ms.current_mesh(); vs, fs = m.vertex_matrix(), m.face_matrix()
    return vs.astype(np.float32), fs

if __name__ == "__main__":
    from scipy import sparse
    vs, fs = malla(); print("malla fina", len(fs), vs.min(0), vs.max(0))
    e = sparse.coo_matrix((np.ones(len(fs) * 3), (fs.ravel(), np.roll(fs, 1, 1).ravel())), (len(vs), len(vs)))
    n, et = sparse.csgraph.connected_components(e, False); ok = et == np.bincount(et).argmax(); nuevo = np.cumsum(ok) - 1    # una sola pieza
    fs = nuevo[fs[ok[fs].all(1)]]; vs = vs[ok]
    np.savez(os.path.join(AQUI, "_fina.npz"), v=vs, f=fs)
    vs, fs = simplifica(vs, fs); np.savez(os.path.join(AQUI, "_malla.npz"), v=vs, f=fs); print("malla del juego", len(fs), "triangulos")
