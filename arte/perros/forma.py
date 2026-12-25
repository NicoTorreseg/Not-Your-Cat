"""La forma de los perros de la banda: un solo molde y una lista de medidas por perro.

Las medidas de Capitan salen de sus fotos (perfil y frente) y estan en cm, con 62 a la cruz. Los demas
estiran ese mismo molde. Ejes: x = costado, y = hacia adelante, z = arriba.
"""
import importlib.util, os
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); BASE = 62.
_s = importlib.util.spec_from_file_location("malla_gato", os.path.join(AQUI, "..", "gato", "1_malla.py")); G = importlib.util.module_from_spec(_s); _s.loader.exec_module(G)
elip, cono, une, resta, seccion, v, normal = G.elip, G.cono, G.une, G.resta, G.seccion, G.v, G.normal

# alzada: cm a la cruz; ancho: del tronco; pata: grosor; pelo: largo de los mechones; hocico: (largo, ancho, alto)
PERROS = {
    "capitan": dict(alzada=62, ancho=1., pata=1., cuello=1., pelo=1., hocico=(1., 1., 1.), craneo=1.06, oreja="caida", cola="enroscada", patas=1., ojo=1.),
    "tic": dict(alzada=33, ancho=.80, pata=.80, cuello=.78, pelo=.0, hocico=(.86, .80, .86), craneo=1.24, oreja="parada", cola="hoz", patas=1.06, ojo=1.34),
    "tac": dict(alzada=33, ancho=.84, pata=.82, cuello=.80, pelo=.0, hocico=(.80, .84, .88), craneo=1.24, oreja="media", cola="hoz", patas=1.04, ojo=1.34),
    "bombo": dict(alzada=70, ancho=1.24, pata=1.32, cuello=1.32, pelo=.0, hocico=(.62, 1.38, 1.22), craneo=1.14, oreja="doblada", cola="gruesa", patas=.93, ojo=.9)}
PESADOS = {"capitan": 11600, "tic": 7600, "tac": 7600, "bombo": 7900}      # triangulos

#        y     lomo   panza  medio ancho
TORSO = [(32, 50., 37., 6.5), (28, 56.5, 32.5, 9.8), (17, 61.6, 30.6, 12.), (6, 61.2, 30.6, 12.4), (-6, 60., 31.6, 11.8), (-16, 59.4, 33.8, 10.6), (-25, 58.2, 37., 9.8), (-31.5, 54.5, 42.5, 7.6)]
HOMBRO, CODO, MUNECA, MANO = (8.6, 22., 42.), (8.8, 14.5, 31.5), (8.8, 16.6, 12.), (8.8, 19., 3.)
CADERA, RODILLA, TALON, PIE = (7.4, -25., 48.), (8.8, -16.5, 33.5), (8.4, -34., 18.5), (8.4, -31., 3.)
CENTRO_CABEZA = v(0, 33., 70.); OJO = (4.9, 41.3, 71.6); R_OJO = 2.15; MIRA = normal(v(.36, .93, .02))
COLAS = {"enroscada": [(0, -30, 55, 3.5), (0, -37, 60, 3.3), (0, -42.5, 67, 3.1), (0, -41, 74.5, 2.9), (0, -34.5, 77.5, 2.6), (0, -28.5, 75, 1.9)],
         "hoz": [(0, -30, 55, 2.5), (0, -37, 60, 2.1), (0, -41, 68, 1.9), (0, -40, 76.5, 1.7), (0, -35, 82, 1.5), (0, -30, 83.5, 1.1)],
         "gruesa": [(0, -30, 54, 4.2), (0, -36, 52, 3.6), (0, -40.5, 46, 3.1), (0, -43, 39, 2.7), (0, -45.5, 33, 2.2), (0, -49, 29, 1.5)]}
BOCA_Z, BOCA_FONDO = 61.8, 38.5


def escalas(d):
    """Del cuerpo a la cabeza: se modela en su medida y despues se agranda alrededor de la nuca."""
    k = d["craneo"]; return k, (lambda p: (p - CENTRO_CABEZA) / k + CENTRO_CABEZA), (lambda p: (np.asarray(p, np.float32) - CENTRO_CABEZA) * k + CENTRO_CABEZA)


def hocico(d, p):
    """Un punto de la cabeza llevado al hocico medio: asi el mismo dibujo sirve largo o chato."""
    l, a, h = d["hocico"]; q = p.copy(); t = np.clip((p[..., 1] - 40) / 4, 0, 1); q[..., 1] = np.where(p[..., 1] > 41, 41 + (p[..., 1] - 41) / l, p[..., 1]); q[..., 0] = p[..., 0] / (1 + (a - 1) * t); q[..., 2] = 65 + (p[..., 2] - 65) / (1 + (h - 1) * t); return q
def de_hocico(d, p): l, a, h = d["hocico"]; x, y, z = p; return v(x * a, 41 + (y - 41) * l, 65 + (z - 65) * h)


# Pelo aspero: mechones grandes que nacen de la piel y se acuestan en el sentido en que crece el pelo, como tejas.
# (donde, hacia donde, largo, grosor). Van de un solo lado y se espejan.
def _zonas_cuerpo():
    r = [((x, 34, z), (.12 * x / 8, .22, -1), 8.5, 3.1) for z in (58, 52, 46, 40, 35) for x in (0, 4.2, 8.2)]                      # pechera
    r += [((10, y, z), (.0, -.35, -.95), 8.5, 3.1) for y, z in ((27, 66), (24, 60), (29, 55), (28, 47))]                 # cuello
    r += [((7., y, 30), (.05, -.7, -.7), 7., 2.6) for y in (18, 10, 2, -6, -13)]                                                    # panza
    r += [((9, y, z), (.05, -.62, -.78), 7.5, 2.7) for y, z in ((-34, 48), (-33, 41), (-31, 34), (-33.5, 27))]                      # atras del muslo
    r += [((9, y, z), (.05, -.55, -.83), 6., 2.1) for y, z in ((10, 33), (11, 27), (12, 21), (13, 15))]                            # atras de la pata
    return r + [((0, y, 62), (0, -1, .02), 7., 2.7) for y in (20, 12, 4, -4, -12, -20)]      # lomo
def _zonas_cabeza():
    r = [((x, y, 56), (.05 * x, .30, -1), 6.2 - abs(y - 48) * .25, 2.1) for y in (48.5, 45.5, 42) for x in (0, 2.2)]                  # barba
    r += [((6, y, 64.6), (.42, -.22, -1), 5.2, 1.7) for y in (48.6, 46, 43.4, 40.8)]                                                # bigote
    r += [((x, 43.5, 75.), (.55, .85, -.10 - x * .03), 3.9, 1.35) for x in (2.6, 4.2, 5.8, 7.2)]                                   # ceja
    r += [((9.5, y, z), (.22, -.55, -.85), 7., 2.5) for y, z in ((38, 68), (35, 63.5), (31, 66), (30, 61))]                         # cachete
    return r + [((x, y, 81), (.15 * x / 5, -.85, .42), 5.5, 2.2) for y, x in ((39, 0), (38, 3.4), (35, 1.8), (32, 4.6), (31, 0), (27, 2.6))] + [((x, 41.5, 78), (.1 * x, .8, .55), 4.2, 1.7) for x in (0, 2.4)]      # flequillo
def mechones(d, zona):
    """Tramos (a, b, radio a, radio b): cada mechon son dos, asi se curva."""
    L = d["pelo"]
    if L <= 0: return []
    if (zona, L) not in _hechos:
        f = (lambda p: cuerpo(d, p, False)) if zona == "cuerpo" else (lambda p: cabeza(d, p, False)); g = np.random.default_rng(4); r = []
        for lugar, va, largo, ancho in (_zonas_cuerpo if zona == "cuerpo" else _zonas_cabeza)():
            q = np.array(lugar, np.float32); va = np.array(va, float) + g.normal(size=3) * .10; va /= np.linalg.norm(va); largo *= L * g.uniform(.88, 1.12)
            for _ in range(8): n = _hacia_afuera(f, q); q = q - n * float(f(q[None])[0]) * .9
            n = _hacia_afuera(f, q); t = va - n * (va @ n); t /= np.linalg.norm(t); a = q - n * ancho * .62; m = q + t * largo * .5 + n * ancho * .02; b = q + t * largo + n * largo * (.13 if abs(lugar[0]) < 12 else .03); r += [(v(*a), v(*m), ancho, ancho * .74), (v(*m), v(*b), ancho * .74, .22)]
        _hechos[zona, L] = r
    return _hechos[zona, L]
_hechos = {}
def _hacia_afuera(f, q, h=.3): g = np.array([float(f((q + h * e)[None].astype(np.float32))[0] - f((q - h * e)[None].astype(np.float32))[0]) for e in np.eye(3)]); return g / (np.linalg.norm(g) + 1e-6)


def dedos(q, x, y, r):
    f = None
    for dx in (-1.5, -.5, .5, 1.5): g = elip(q, (x + dx * r * 1.12, y - .5 * (abs(dx) > 1), r * 1.12), (r, r * 1.5, r * 1.25)); f = g if f is None else une(f, g, .35)
    return f


def patas(d, q):
    k = d["pata"]; e = min(d["ancho"], 1.12); q = q.copy(); q[..., 0] /= e
    f = cono(q, HOMBRO, CODO, 7.2 * (.6 + .4 * k), 5.1 * k, .82); f = une(f, cono(q, CODO, MUNECA, 5. * k, 3.6 * k, .88), 3.); f = une(f, elip(q, (8.8, 16.7, 11.6), (3.4 * k, 3.7 * k, 3.5 * k)), 2.2); f = une(f, cono(q, MUNECA, (8.8, 17.6, 4.4), 3.3 * k, 3.4 * k, .95), 2.); f = une(f, elip(q, (8.8, 18.8, 3.), (3.9 * k, 4.3 * k, 3.1)), 1.6); f = une(f, dedos(q, 8.8, 21.4 + (k - 1) * 2, 1.5 * k), .7)
    t = elip(q, (7.2, -24., 44.), (5.8 * (.5 + .5 * k), 9., 12.4)); t = une(t, cono(q, CADERA, RODILLA, 7.6 * (.5 + .5 * k), 5. * k, .78), 4.); t = une(t, cono(q, (8.4, -19, 37.), (8.8, -32.5, 21.), 5. * k, 2.9 * k, .82), 4.); t = une(t, cono(q, (8.6, -31, 24), TALON, 3.1 * k, 2.6 * k, .8), 2.4); t = une(t, elip(q, (8.4, -35.2, 18.8), (1.7 * k, 2. * k, 2.3 * k)), 1.4); t = une(t, cono(q, TALON, (8.4, -31.6, 4.2), 2.9 * k, 3. * k, .92), 2.); t = une(t, elip(q, (8.4, -30.4, 2.9), (3.5 * k, 4.2 * k, 3.)), 1.6); t = une(t, dedos(q, 8.4, -28. + (k - 1) * 2, 1.38 * k), .7)
    return np.minimum(f, t) * min(1, e)


def lamina(q, base, punta, frente, medio, grueso, curva=0.):
    """Oreja: una hoja de base a punta; medio(t) es su medio ancho."""
    base, punta = v(*base), v(*punta); eje = punta - base; L = np.linalg.norm(eje); eje /= L; fr = v(*frente); fr = normal(fr - eje * (fr @ eje)); an = np.cross(eje, fr); g = q - base; t = g @ eje / L; a = g @ an; n = g @ fr - curva * np.sin(np.pi * np.clip(t, 0, 1)); m = medio(np.clip(t, 0, 1))
    return np.hypot(np.maximum(np.maximum(np.abs(a) - m, 0), np.maximum(np.maximum(-t - .1, t - 1), 0) * L), np.maximum(np.abs(n + .05 * a * a * np.sign(curva or 1) * .3) - grueso * .45, 0)) - grueso * .55
OREJAS = {"caida": dict(base=(7.4, 31.5, 78.4), punta=(11.2, 35.6, 67.), frente=(1., .22, .3), medio=lambda t: 5.3 * np.sin(np.pi * (.20 + .74 * t)) ** .75, grueso=1.1, curva=1.7),
          "parada": dict(base=(5.4, 31., 77.), punta=(9.4, 31.5, 93.5), frente=(.35, 1., 0), medio=lambda t: 4.5 * (1 - t ** 2.2) ** .7 + .25, grueso=.95, curva=-.8),
          "media": dict(base=(5.6, 31., 77.), punta=(11.2, 32.5, 90.5), frente=(.35, 1., 0), medio=lambda t: 4.6 * (1 - t ** 2.2) ** .7 + .25, grueso=.95, curva=-.8),
          "doblada": dict(base=(7.4, 31.5, 78.), punta=(12.6, 36.5, 71.), frente=(.7, .35, .8), medio=lambda t: 3.9 * np.sin(np.pi * (.24 + .72 * t)) ** .8, grueso=1.25, curva=1.5)}
def oreja(d, q): return lamina(q, **OREJAS[d["oreja"]])


def ojo_plano(q):
    g = q - v(*OJO); lado = normal(v(MIRA[1], -MIRA[0], 0)); alto = np.cross(lado, MIRA); alto *= np.sign(alto[2]); a, b, e = g @ lado, g @ alto, g @ MIRA
    return a, b, e, np.maximum(np.hypot(a, b + .5) - 1.95, np.hypot(a, b - .75) - 2.35)


def linea_boca(h): return BOCA_Z + 1.1 * np.clip((44 - h[..., 1]) / 6, 0, 1) ** 2
def ancho_boca(h): return np.interp(h[..., 1], [36, 42, 47, 50], [6.4, 5.2, 3.9, 2.6]).astype(np.float32)
def boca_abre(d, h):
    """La rendija de la boca: separa la mandibula de verdad, asi puede abrirla. No corta el bigote, que cae por afuera."""
    return np.maximum(np.maximum(np.abs(h[..., 2] - linea_boca(h)) - .26, BOCA_FONDO + np.abs(h[..., 0]) * .25 - h[..., 1]), np.abs(h[..., 0]) - ancho_boca(h) - 1.1)


def cabeza(d, q, pelo=True):
    """pelo=False: solo el craneo, para apoyar los mechones."""
    h = hocico(d, q); ojos = d["ojo"]
    c = elip(q, (0, 32.6, 71.4), (8.7, 9.2, 8.)); c = une(c, elip(q, (0, 38, 73.4), (6., 4.6, 4.2)), 3.); c = une(c, elip(q, (5.2, 36., 66.6), (4.6, 6.4, 5.2)), 3.); c = une(c, elip(q, (4.6, 40.2, 74.9), (2.9, 2.2, 1.6)), 2.)
    m = cono(h, (0, 38, 66.4), (0, 47.6, 64.8), 6.4, 4.5, 1.); m = une(m, cono(h, (0, 39, 70.6), (0, 48.8, 66.8), 3.4, 2.8, 1.1), 2.); m = une(m, elip(h, (2.3, 47.4, 63.8), (3.1, 4., 2.6)), 1.4); lz = linea_boca(h); m = resta(m, h[..., 2] - lz, .9)
    j = cono(h, (0, 35, 59.6), (0, 46.6, 60.2), 3.9, 2.5, 1.12); m = np.minimum(m, np.maximum(j, h[..., 2] - lz))
    if d["hocico"][1] > 1.2: m = une(m, elip(h, (5.7, 43., 61.8), (1.35, 4.4, 3.7)), 1.2)      # belfos: cuelgan por afuera de la mandibula
    c = une(c, m, 2.6); c = une(c, elip(h, (0, 50.9, 67.), (2.6, 1.7, 1.85)), .7)
    if not pelo: return c
    for a, b, r, s in mechones(d, "cabeza"): c = une(c, cono(q, a, b, r, s), 1.2)
    c = resta(c, boca_abre(d, h), .35); c = une(c, elip(q, OJO, (R_OJO * ojos + .35,) * 3), 1.2); a, b, e, abre = ojo_plano((q - v(*OJO)) / ojos + v(*OJO)); c = resta(c, np.maximum(abre * ojos, .7 * ojos - e * ojos), .3); return une(c, oreja(d, q), .9)


def cola(d, p):
    from scipy.interpolate import CubicSpline
    pts = np.array(COLAS[d["cola"]], float); f = CubicSpline(np.arange(len(pts)), pts)(np.linspace(0, len(pts) - 1, 22)); r = np.min([cono(p, a[:3], b[:3], a[3], b[3]) for a, b in zip(f[:-1], f[1:])], 0)
    if d["pelo"] > 0:      # penacho: abanico hacia afuera de la curva
        g = np.random.default_rng(3); T = np.gradient(f[:, :3], axis=0); T /= np.linalg.norm(T, axis=1)[:, None]
        for i in range(3, 22, 2):
            fuera = np.cross(T[i], (1, 0, 0)); fuera *= -1 if fuera @ (f[i, :3] - f[:, :3].mean(0)) < 0 else 1
            for x in (-1.3, 1.3): a = v(*(f[i, :3] + (x * .5, 0, 0))); w = fuera * 5. + T[i] * 5.6 + (x * .9, 0, 0) + g.normal(size=3) * .5; m = a + w * .55 * d["pelo"]; r = une(r, np.minimum(cono(p, a, m, 3., 2.1), cono(p, m, m + (w * .5 + T[i] * 1.5) * d["pelo"], 2.1, .25)), 1.4)
    return r


def acortar(d, p):
    """Patas mas largas o mas cortas sin tocar el tronco."""
    q = p.copy(); z = p[..., 2]; k = d["patas"]; q[..., 2] = np.where(z < 30 * k, z / k, z - 30 * k + 30); return q


def cuerpo(d, p, pelo=True):
    """Distancia a la superficie, en cm del molde. pelo=False: sin cabeza ni mechones, para apoyarlos."""
    p = acortar(d, p); q = p.copy(); q[..., 0] = np.abs(q[..., 0]); w = p.copy(); w[..., 0] /= d["ancho"]; c = d["cuello"]
    f = seccion(w, TORSO, 1) * min(1, d["ancho"]); f = une(f, cono(p, (0, 29, 65), (0, 20, 50), 9.4 * c, 12.4 * (.4 + .6 * c), .84), 4.); f = une(f, elip(w, (0, 27., 43.5), (8.4, 8.2, 9.8)), 4.); f = une(f, elip(q, (8.2 * d["ancho"], 17.5, 47.), (4.4, 7.6, 11.)), 3.4)
    f = une(f, patas(d, q), 3.2); f = une(f, cola(d, p), 2.4)
    if not pelo: return f
    for a, b, r, s in mechones(d, "cuerpo"): f = une(f, cono(q, a, b, r, s), 1.6)
    k, a, _ = escalas(d); return une(f, cabeza(d, a(q)) * k, 2.4)


def malla(d, paso=.42):
    """Solo calcula cerca de la superficie: el resto se completa con el valor grueso."""
    from skimage import measure
    c0, c1 = v(-22, -56, -1.2), v(22, 62, 100); B = 10; n = [int(np.ceil((c1[i] - c0[i]) / paso / B)) * B for i in range(3)]; ej = [c0[i] + np.arange(n[i], dtype=np.float32) * paso for i in range(3)]; ce = [e[::B] + paso * (B - 1) / 2 for e in ej]
    gr = cuerpo(d, np.stack(np.meshgrid(*ce, indexing="ij"), -1).astype(np.float32)); vol = np.repeat(np.repeat(np.repeat(gr, B, 0), B, 1), B, 2).astype(np.float32); cerca = np.argwhere(np.abs(gr) < paso * B * 2.); loc = np.stack(np.meshgrid(*[np.arange(B)] * 3, indexing="ij"), -1)
    for i in range(0, len(cerca), 500):
        ix = cerca[i:i + 500, None, None, None] * B + loc; vol[ix[..., 0], ix[..., 1], ix[..., 2]] = cuerpo(d, np.stack([ej[k][ix[..., k]] for k in range(3)], -1))
    vs, fs, _, _ = measure.marching_cubes(vol, 0, spacing=(paso,) * 3); vs += c0; vs[:, 2] = np.maximum(vs[:, 2], 0); return una_pieza(vs, fs)


def una_pieza(vs, fs):
    from scipy import sparse
    e = sparse.coo_matrix((np.ones(len(fs) * 3), (fs.ravel(), np.roll(fs, 1, 1).ravel())), (len(vs), len(vs))); _, et = sparse.csgraph.connected_components(e, False); ok = et == np.bincount(et).argmax(); nuevo = np.cumsum(ok) - 1; return vs[ok], nuevo[fs[ok[fs].all(1)]]


def tamano(d, p):
    """Largo de arista por zona: chico donde se mira o se dobla, grande en el lomo."""
    k, a, _ = escalas(d); q = acortar(d, p.astype(np.float32)); q[:, 0] = np.abs(q[:, 0]); y, z = q[:, 1], q[:, 2]; t = np.full(len(p), 2.7); t[(z < 34)] = 2.0; t[z < 7] = 1.35; t[(y < -33) & (z > 40)] = 1.9; c = a(q); h = hocico(d, c); t[(c[:, 1] > 24) & (c[:, 2] > 56)] = 1.75
    t[(c[:, 1] > 37) & (c[:, 2] > 56)] = 1.2; b = boca_abre(d, h); t[(np.abs(b) < .9) & (h[:, 1] > 41)] = .85; o = ojo_plano(c)[3]; t[(np.abs(o) < 1.1) & (c[:, 1] > 38)] = .6; t[(h[:, 1] > 51) & (h[:, 2] > 64.5)] = .8; return t


def simplifica(d, vs, fs, tope):
    import pymeshlab as ml
    vs, fs = vs.astype(np.float64), fs.astype(np.int32)
    for largo in (.6, .8, .85, 1.2, 1.35, 1.75, 1.9, 2., 2.7):
        c = vs[fs].mean(1); ms = ml.MeshSet(verbose=False); ms.add_mesh(ml.Mesh(vs, fs, f_scalar_array=(tamano(d, c) >= largo - 1e-6).astype(np.float64))); ms.compute_selection_by_condition_per_face(condselect="fq > 0.5")
        ms.meshing_isotropic_explicit_remeshing(iterations=6, selectedonly=True, targetlen=ml.PureValue(largo), featuredeg=60, checksurfdist=True, maxsurfdist=ml.PureValue(max(.06, largo * .12))); m = ms.current_mesh(); vs, fs = m.vertex_matrix(), m.face_matrix()
    if len(fs) > tope: ms = ml.MeshSet(verbose=False); ms.add_mesh(ml.Mesh(vs, fs)); ms.meshing_decimation_quadric_edge_collapse(targetfacenum=tope, preservenormal=True, preservetopology=True, qualitythr=.4); m = ms.current_mesh(); vs, fs = m.vertex_matrix(), m.face_matrix()
    return vs.astype(np.float32), fs


def real(d, p, zona="cuerpo"):
    """Un punto del molde llevado a donde queda en este perro. zona: cuerpo, pata, cabeza u hocico."""
    p = np.array(p, float); k = d["patas"]
    if zona == "hocico": p = np.array(de_hocico(d, p), float)
    if zona in ("cabeza", "hocico"): p = np.array(escalas(d)[2](p), float)
    if zona == "pata": p[0] *= min(d["ancho"], 1.12)
    p[2] = p[2] * k if p[2] < 30 else p[2] + 30 * (k - 1); return p


def gradiente(d, p, h=.15):
    g = np.stack([cuerpo(d, (p + h * e).astype(np.float32)) - cuerpo(d, (p - h * e).astype(np.float32)) for e in np.eye(3)], -1); return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-6)


if __name__ == "__main__":
    import sys, time
    for n in sys.argv[1:] or PERROS:
        t = time.time(); d = PERROS[n]; vs, fs = malla(d); f0 = len(fs); vs, fs = simplifica(d, vs, fs, PESADOS[n]); np.savez(f"/tmp/perro_{n}.npz", v=vs, f=fs); print(n, f0, len(fs), vs.min(0).round(1), vs.max(0).round(1), f"{time.time() - t:.0f}s")
