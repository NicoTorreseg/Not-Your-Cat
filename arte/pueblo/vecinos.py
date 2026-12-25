"""Los tres vecinos y la viajera: cuerpo, ropa y animaciones. Uso: python arte/pueblo/vecinos.py [nombre]"""
import math, os, sys
import bpy
import numpy as np
from mathutils import Euler, Quaternion, Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from taller import limpiar
from humano import Persona, alisar, color, suave
from armado import CARAS, cejas, esqueleto, ojos, piel, terminar
from marcha import Marcha, calzar, piernas, plantado
SALIDA = os.path.join(AQUI, "..", "..", "juego", "personajes", "vecinos"); cos, sin, pi = math.cos, math.sin, math.pi


# ---- piezas de ropa que se repiten ----------------------------------------------------------------
def brazos(p): return lambda q, w=None: np.abs(q[:, 0]) > p.j["joint-l-shoulder"][0] * 1.02
def tronco(p): return lambda q, w=None: np.abs(q[:, 0]) <= p.j["joint-l-shoulder"][0] * 1.25
def corte_mangas(p, parte):
    """Corta las dos mangas: 0 en el hombro, 1 en el codo, 2 en la muneca."""
    r = []
    for l, x in (("l", 1), ("r", -1)):
        h, c, m = (p.j[f"joint-{l}-{k}"] for k in ("shoulder", "elbow", "hand")); a, b = (h, c) if parte < 1 else (c, m); d = b - a; r.append((a + d * (parte % 1 if parte < 2 else 1), d, lambda q, w=None, x=x, h=h: q[:, 0] * x > abs(h[0]) * 1.05))
    return r
def escote(p, ancho, z0, z1, hasta=0.):
    """Abertura en V del frente, de z0 (arriba) a z1. Devuelve el corte y los puntos del borde."""
    return lambda z: hasta + (ancho - hasta) * np.clip((z - z1) / (z0 - z1), 0, 1)
def cuello_cruzado(p, tono, ancho, z0, z1, grosor=.021, cruza=.03, sale=.006, orden=("D", "I")):
    """Las dos bandas de un kimono: rodean la nuca y se cruzan adelante."""
    for k, s in enumerate(orden):
        a = p.superficie(); x = 1 if s == "D" else -1; pts = []; nz = p.j["joint-neck"][2]
        for t in np.linspace(0, 1, 6): q, n = p.frente(a, x * ancho * t, z0 + .032 - .012 * t ** 2, sale, True); pts.append(q)
        q0 = pts[-1]; q1 = p.frente(a, x * ancho * .98, z0 - .02, sale)[0]
        for t in (.3, .6, .85): m = q0 * (1 - t) + q1 * t; m = m + np.array([x * .010 * sin(pi * t), 0, .034 * sin(pi * t)]); pts.append(m)
        for t in np.linspace(0, 1, 12): pts.append(p.frente(a, x * (ancho * (1 - t) - cruza * t), (z0 - .02) * (1 - t) + z1 * t, sale + .003 * k)[0])
        P = alisar(np.array(pts), [[i, i + 1] for i in range(len(pts) - 1)], 0); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4
        c = np.array([0, p.j["joint-neck"][1] + .01, 0]); arriba = np.array([np.cross(np.gradient(P, axis=0)[i], (P[i] - c) * (1, 1, 0)) for i in range(len(P))]); arriba *= np.sign((arriba @ np.array([-x * .2, 0, 1])))[:, None] + 1e-9
        p.tubo(P, (grosor * .5 * .38, grosor), tono, 8, arriba=arriba, tela=True)
def faja(p, z0, z1, tono, extra=.006, caida=0., n=36, tope=.18):
    a = p.superficie(); zs = np.linspace(z1, z0, 5); base = np.maximum.reduce([p.contorno(z, n, 0, arbol=a, tope=tope) for z in zs]); r = [base + extra * (1 - .55 * abs(q / 2 - 1) ** 3) for q in range(5)]
    an = [math.tau * h / n for h in range(n)]; inc = np.array([caida * sin(t) for t in an]); return p.anillos([z + inc for z in zs[::-1]], r[::-1], tono, lambda q: {"raiz": .5, "abdomen": .5})
def zapatilla(p, tela, suela, alto=.09):
    """Tabi (media con forma) y sandalia de paja."""
    p.prenda(lambda v, w: np.full(len(v), .006), [((0, 0, alto), (0, 0, 1), None)], tela, 3, .004)
    for s, l in (("D", "l"), ("I", "r")): suela_de(p, l, s, suela, .014)
def suela_de(p, l, s, tono, alto, ancho=1.18):
    v = p.v[np.array(sorted({i for c, g in zip(p.caras, p.grupo) if g == "body" for i in c}))]; x = 1 if l == "l" else -1; q = v[(v[:, 0] * x > 0) & (v[:, 2] < .03)]; m = q.mean(0); d = p.j[f"joint-{l}-toe-2-3"] - p.j[f"joint-{l}-ankle"]; d[2] = 0; d /= np.linalg.norm(d); la = np.array([-d[1], d[0], 0]); u, w = (q - m) @ d, (q - m) @ la; n = 22; bor = []
    for h in range(n):
        t = math.tau * h / n; k = np.abs(u - (u.max() + u.min()) / 2 - cos(t) * np.ptp(u) / 2) < np.ptp(u) * .12; an = np.abs(w[k]).max() if k.any() else .03; bor.append(m + d * ((u.max() + u.min()) / 2 + cos(t) * np.ptp(u) * .53) + la * (np.sign(sin(t)) * abs(sin(t)) ** .7 * min(an, .045) * ancho + (w.max() + w.min()) / 2))
    b = np.array(bor); an = [np.c_[b[:, :2], np.full(n, z)] for z in (-alto, .002)]; vv = np.concatenate(an); f = [[h, (h + 1) % n, n + (h + 1) % n, n + h] for h in range(n)] + [list(range(n))[::-1], list(range(n, 2 * n))]; p.agregar(vv, f, tono, fijo=f"pie_{s}"); p.piso = min(getattr(p, "piso", 0), -alto)
def mechon(p, pts, r0, tono, n=7, **k):
    m = len(pts); p.tubo(pts, [(r0 * (sin(pi * (.12 + .84 * q / (m - 1))) ** .7), r0 * .62 * (sin(pi * (.12 + .84 * q / (m - 1))) ** .7)) for q in range(m)], tono, n, **{"fijo": "cabeza", **k})
def pelo_corto(p, tono, linea=1.0, alto=.012, nuca=.0, patilla=.0, vetas=None, peinado=lambda v: np.arctan2(v[:, 0], v[:, 2] - 1.45) * 26):
    """Cubre el craneo. `linea`: altura de la frente en radios de ojo."""
    c, r = p.ojo["D"]; oreja = p.oreja(); zf = c[2] + r * linea
    def grosor(v):
        y, z = v[:, 1], v[:, 2]; ax = np.abs(v[:, 0]); t = suave(c[1] + .012, oreja[1] - .012, y); limite = zf + .006 * suave(.015, .05, ax) - (zf - c[2] - .004 + patilla) * suave(.0, 1., t); atras = suave(oreja[1] + .008, oreja[1] + .05, y); limite = limite * (1 - atras) + (p.j["joint-head"][2] - .012 + nuca) * atras; sobre = suave(.030, .012, np.hypot(y - oreja[1], z - oreja[2])) * (ax > .05); return np.clip((z - limite) * .55, -.012, alto) - .022 * sobre
    base = color(tono); clara = color(vetas) if vetas else base * 1.45
    def pinta(v): k = .5 + .5 * np.sin(peinado(v)); return base + (clara - base) * (k ** 3 * .55)[:, None]
    return p.capa(p.v[:, 2] > p.j["joint-neck"][2] + .02, grosor, pinta, 3, lambda v: .0022 * np.sin(peinado(v)), "pelo"), pinta


# ---- los cuatro -----------------------------------------------------------------------------------
def pescador():
    p = Persona("male", .62, .35, .55, 1.6, 1.13, {"head/head-square": .5, "nose/nose-scale-horiz-incr": .7, "nose/nose-scale-depth-incr": .5, "*cheek/cheek-volume-incr": .5}, ojos=.2); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2]
    # pantalon arremangado y botas de goma
    bota = lambda v: color("28433f") * (1 - .3 * suave(.03, .015, v[:, 2]))[:, None] + color("0a0f0e") * (suave(.03, .015, v[:, 2]) * .3)[:, None]
    p.prenda(lambda v, w: .013 + .007 * suave(.12, .30, v[:, 2]), [((0, 0, .335), (0, 0, 1), None)], bota, 10, .012)
    pl = lambda v, w: .020 * suave(cint + .02, cint - .12, v[:, 2]) + .006 + .012 * suave(.62, .40, v[:, 2])
    p.prenda(pl, [((0, 0, cint + .07), (0, 0, 1), None), ((0, 0, .235), (0, 0, -1), None)], "3d4654", 12, .014, lambda v, w: .0045 * np.sin(v[:, 2] * 95 + v[:, 0] * 30) * suave(.62, .42, v[:, 2]))
    for s, l in (("D", "l"), ("I", "r")): suela_de(p, l, s, "1c2523", .016, 1.32)
    # remera, faja de lana y chaqueta happi abierta
    p.prenda(lambda v, w: np.full(len(v), .009), [((0, 0, cint - .04), (0, 0, -1), T), ((0, J["joint-neck"][1], J["joint-neck"][2] + .012), (0, -.55, 1), T)] + corte_mangas(p, .4), "ece7da", 10, .006)
    faja(p, cint - .045, cint + .07, lambda v: color("b7483a") * (.86 + .14 * np.sin(v[:, 2] * 420))[:, None], .010)
    z0, z1 = J["joint-neck"][2] - .012, cint - .16; ab = lambda z: .052 + .022 * (z0 - z) / (z0 - z1); m = (.022) / (z0 - z1)
    fr = lambda q, w=None: (q[:, 1] < J["joint-neck"][1] - .01) & (np.abs(q[:, 0]) < ab(q[:, 2]) + .03) & T(q)
    cor = [((0, 0, z1), (0, 0, -1), lambda q, w=None: np.abs(q[:, 0]) < .26), ((0, J["joint-neck"][1] + .02, z0 + .052), (0, -.25, 1), T)] + corte_mangas(p, 1.18)
    v0 = len(p.partes); p.prenda(lambda v, w: .016 + .024 * suave(cint + .12, cint - .06, v[:, 2]) + .006 * B(v), cor, "2c5687", 16, .010, minimo=lambda v, w: .019 + .024 * np.exp(-((v[:, 2] - cint) / .10) ** 2) * T(v), pliegues=lambda v, w: .004 * np.sin(v[:, 2] * 70 + np.abs(v[:, 0]) * 55) * B(v) + .003 * np.sin(np.arctan2(v[:, 0], -v[:, 1]) * 9) * suave(cint + .1, cint - .1, v[:, 2])); abrir_frente(p, v0, ab, J["joint-neck"][1] + .005, z1, z0)
    solapas(p, "1c3557", ab, z0, z1, .024)
    # cabeza: pelo canoso, vincha torcida y barba corta
    ojos(p, "5a4028", "7d4f3c"); pelo_corto(p, "8f8c86", 1.9, .011, .0, .02, "cfccc4"); cejas(p, "a29e96", 1.7, .3, 1.0, .15); vincha(p); barba(p, "a8a49b", "d6d2c8")
    return terminar(p, "pescador", piel(p, "d39a72", "a8604c", "b8523a", "7d736a", 1.)), p, 1.


def abrir_frente(p, k, ab, yc, z1, z0):
    """Saca de una prenda la franja del centro del frente, siguiendo la linea ab(z)."""
    import bmesh
    q = p.partes[k]; bm = bmesh.new(); vs = [bm.verts.new(x) for x in q["v"]]; [bm.faces.new([vs[i] for i in c]) for c in q["f"] if len(set(c)) == len(c)]
    a0, a1 = ab(z0), ab(z1)
    for x in (1, -1):
        n = Vector((-x * (z0 - z1), 0, x * (a0 - a1))).normalized(); n = -n if n.x * x > 0 else n; fs = [f for f in bm.faces if f.calc_center_median().y < yc and abs(f.calc_center_median().x) < .16]; g = set(fs); [g.update(f.edges) or g.update(f.verts) for f in fs]; bmesh.ops.bisect_plane(bm, geom=list(g), plane_co=(x * a0, 0, z0), plane_no=n)
    fuera = [f for f in bm.faces if (lambda c: c.y < yc and abs(c.x) < ab(c.z))(f.calc_center_median())]; bmesh.ops.delete(bm, geom=fuera, context="FACES"); bm.verts.index_update(); q["v"] = np.array([v.co for v in bm.verts]); q["f"] = [[v.index for v in f.verts] for f in bm.faces]; bm.free()
def solapas(p, tono, ab, z0, z1, ancho):
    a = p.superficie(True); por = []
    for x in (1, -1): por.append([p.frente(a, x * (ab(z) + .007), z, .007)[0] for z in np.linspace(z1 + .003, z0 - .01, 16)])
    nuca = [p.frente(a, x, z0 + .030, .005, True)[0] for x in np.linspace(ab(z0) * .9, -ab(z0) * .9, 7)]; h = por[0][-1]; i = por[1][-1]; hom = lambda u, v: [u * (1 - t) + v * t + np.array([0, 0, .026 * sin(pi * t)]) for t in (.25, .5, .75)]
    P = np.array(por[0] + hom(h, nuca[0]) + nuca + hom(nuca[-1], i) + por[1][::-1]); P[1:-1] = (P[:-2] + 2 * P[1:-1] + P[2:]) / 4; c = np.array([0, p.j["joint-neck"][1] + .01, 0]); T = np.gradient(P, axis=0); up = np.cross(T, (P - c) * (1, 1, 0)); up /= np.linalg.norm(up, axis=1)[:, None] + 1e-9; p.tubo(P, (.0045, ancho), tono, 8, arriba=up, tela=True)
def ruedo(p, k, z, tono, z_abajo, alto):
    q = p.partes[k]; t0 = q["tono"]; q["tono"] = lambda v: (lambda c, m: c + (color(tono) - c) * m[:, None])(t0(v) if callable(t0) else np.tile(color(t0), (len(v), 1)), ((v[:, 2] > z + z_abajo) & (v[:, 2] < z + z_abajo + alto) & (np.abs(v[:, 0]) < .25)) * 1.)
def vincha(p):
    c, r = p.ojo["D"]; z = c[2] + r * 2.75; a = p.superficie(); n = 44; pts = []; o = np.array([0, p.oreja()[1] - .015])
    for h in range(n):
        t = math.tau * h / n; d = Vector((cos(t), sin(t), 0)); zz = z + .012 * sin(t); hit = a.ray_cast(Vector((o[0], o[1], zz)) + d * .3, -d)[0]; pts.append(np.array(hit) + np.array(d) * .004)
    P = np.array(pts); P = (P + np.roll(P, 1, 0) + np.roll(P, -1, 0)) / 3; ra = (P - np.array([o[0], o[1], 0])) * (1, 1, 0); ra /= np.linalg.norm(ra, axis=1)[:, None]
    for f in (0, 1): ph = np.arange(n) * math.tau * 5 / n + pi * f; p.tubo(P + ra * (.0045 * np.cos(ph))[:, None] + np.array([0, 0, 1]) * (.0075 * np.sin(ph))[:, None], (.0085, .0105), "f3eee2" if f else "dcd6c8", 8, True, fijo="cabeza")
    b = P[n // 8 * 1 + 2] + ra[n // 8 + 2] * .008
def fuera_boca(p): c = np.arange(p.n) < 13380; r = np.ones(p.n, bool); r[c] = p.adentro(p.v[c]) == 0; return r
def barba(p, tono, clara):
    c, r = p.ojo["D"]; o = p.oreja(); mz = p.boca_z; fr = p.frente(p._piel, 0, mz)[0][1]
    def g(v):
        ax, y, z = np.abs(v[:, 0]), v[:, 1], v[:, 2]; t = np.clip((y - fr) / (o[1] - .012 - fr), 0, 1); techo = mz + .016 + (o[2] + .004 - mz - .016) * t ** 1.5; piso = mz - .064 + .040 * t; labio = np.sqrt((ax / .030) ** 2 + ((z - mz + .001) / .0095) ** 2); e = np.minimum(techo - z, z - piso) * .8; e = np.minimum(e, (labio - 1) * .012); e = np.minimum(e, (o[1] - .006 - y) * .6); return np.clip(e, -.003, .0085 + .013 * np.exp(-(ax / .035) ** 2) * suave(mz, mz - .03, z)) - .03 * p.adentro(v)
    ve = lambda v: np.sin(v[:, 0] * 520 + np.sin(v[:, 2] * 90) * 1.6); b, k = color(tono), color(clara); p.capa((p.v[:, 2] > p.j["joint-neck"][2] - .01) & fuera_boca(p), g, lambda v: b + (k - b) * (np.clip(.5 + .5 * ve(v), 0, 1) ** 2)[:, None] * .8, 2, lambda v: .0014 * ve(v), "barba")
    a = p.superficie()
    for x in (1, -1): pts = [p.frente(a, x * u, mz + w, .003)[0] for u, w in ((.002, .0165), (.012, .0150), (.022, .0105), (.031, .002), (.036, -.009))]; mechon(p, pts, .0095, clara, 8, fijo=None, cara=True)


def posadera():
    p = Persona("female", .48, 0, .12, 1.52, 1.13, {"head/head-round": .5, "*cheek/cheek-volume-incr": .3, "mouth/mouth-lowerlip-volume-incr": .4}, ojos=.26, curva_dedos=(38, 13), juntar=6.5); J = p.j; T = tronco(p); cint = J["joint-spine-4"][2] + .03; zn = J["joint-neck"][2]
    flores = lambda b: lambda v: color(b) + (color("d98fa0") - color(b)) * (.55 * suave(.42, .10, v[:, 2]))[:, None]
    zapatilla(p, "f4f0e8", "c9a468")
    a = p.superficie(); zc = J["joint-pelvis"][2]; zs = np.linspace(.095, cint + .02, 15); base = [p.contorno(z, 40, .012, arbol=a) for z in np.linspace(zc - .16, cint + .02, 7)]; cad = np.maximum.reduce(base[:5]); an = np.arange(40) * math.tau / 40; el = lambda rx, ry: 1 / np.sqrt((np.cos(an) / rx) ** 2 + (np.sin(an) / ry) ** 2); radios = []
    for z in zs: t = suave(zc - .10, .095, z); arriba = suave(zc - .02, cint + .02, z); c = p.contorno(max(z, .1), 40, .012, arbol=a) if z > zc - .16 else cad; radios.append((cad * (1 - arriba) + c * arriba) * (1 - t) + el(.150, .150) * t + .0035 * np.sin(an * 7) * t); radios[-1] = np.maximum(radios[-1], p.contorno(max(z, .1), 40, .010, arbol=a))
    cruce = lambda v: suave(.004, .0, np.abs(v[:, 0] - .055 - .02 * (v[:, 2] - .5))) * (v[:, 1] < 0); fl = flores("8c4a63"); p.anillos(list(zs), radios, lambda v: fl(v) * (1 - .5 * cruce(v))[:, None], p.pollera(zc + .02, J["joint-l-knee"][2]))
    v0 = len(p.partes); z0, z1 = zn - .018, cint; ab = lambda z: np.maximum(.040 * (z - (z1 + .06)) / (z0 - z1 - .06), 0)
    p.prenda(lambda v, w: np.full(len(v), .008), [((0, 0, cint - .02), (0, 0, -1), T), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.2, 1), T)] + corte_mangas(p, .5), "f4efe6", 14, .004)
    p.prenda(lambda v, w: .017 + .004 * T(v), [((0, 0, cint - .02), (0, 0, -1), T), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.2, 1), T)] + corte_mangas(p, .8), flores("8c4a63"), 18, .006, minimo=.016); abrir_frente(p, len(p.partes) - 1, ab, J["joint-neck"][1], z1 + .06, z0)
    mangas(p, flores("8c4a63"), "f4efe6", .62, 1.35, .062, .088); cuello_cruzado(p, "f7f2e9", .041, z0, cint + .02, .017, .022, .004); cuello_cruzado(p, "6f3850", .050, z0 - .004, cint + .02, .022, .030, .008)
    faja(p, cint - .045, cint + .085, lambda v: color("d9ae52") + (color("b98a35") - color("d9ae52")) * (np.sin(v[:, 2] * 230) * np.sin(np.arctan2(v[:, 0], v[:, 1]) * 22) > .1)[:, None] * .6, .010); faja(p, cint + .012, cint + .028, "f3ece0", .017)
    q = p.contorno(cint + .02, 36, 0, arbol=p.superficie())[9]; p.tubo([(x, q + .020 - abs(x) * .12, cint + .030) for x in (-.085, -.08, -.04, 0, .04, .08, .085)], [(.010, .030), (.024, .050), (.028, .054), (.028, .054), (.028, .054), (.024, .050), (.010, .030)], "d9ae52", 14, tela=True)
    # delantal
    s = p.superficie(); v, f = [], []; zz = np.linspace(cint - .045, .30, 11); k = 12
    for z in zz:
        for h in range(k + 1): x = (h / k - .5) * 2 * (.105 + .030 * (cint - z) / cint); y = p.frente(s, x, z, .012)[0][1]; v.append((x, y - .003 * abs(sin(h * 1.7)) * (cint - z), z))
    f = [[i * (k + 1) + h, (i + 1) * (k + 1) + h, (i + 1) * (k + 1) + h + 1, i * (k + 1) + h + 1] for i in range(10) for h in range(k)]; w = np.array([p.mezcla(p.pollera(zc + .02, J["joint-l-knee"][2])(np.array(x))) for x in v]); p.agregar(v, f, "f8f4ea", w, tela=True); p.tubo([v[(k + 1) * 10 + h] for h in range(k + 1)], (.003, .004), "ded5c4", 6, pesos=None, tela=True); faja(p, cint - .052, cint - .030, "efe8da", .012)
    # pelo recogido con rodete
    ojos(p, "4a3020"); peina = lambda v: np.arctan2(v[:, 0], v[:, 2] - p.ojo["D"][0][2] - .015) * 21; pelo_corto(p, "2b201f", 2.95, .017, .012, .0, "5a4640", peina); cejas(p, "3a2a26", 1.15, .38, .95, .1); rodete(p, "2b201f", "5a4640"); escoba(p, "D")
    return terminar(p, "posadera", piel(p, "e2ae88", "b0545a", "c8664e", None, .8)), p, .42


def mangas(p, tono, forro, t0, t1, r0, r1):
    """Mangas anchas: un tubo que se abre del brazo a la muneca."""
    for s, l in (("D", "l"), ("I", "r")):
        h, c, m = (p.j[f"joint-{l}-{k}"] for k in ("shoulder", "elbow", "hand")); en = lambda t: h + (c - h) * t if t < 1 else c + (m - c) * (t - 1); ts = np.linspace(t0, t1, 8); P = np.array([en(t) for t in ts]); P = np.r_[P[:1], (P[:-2] + 2 * P[1:-1] + P[2:]) / 4, P[-1:]]; r = [r0 + (r1 - r0) * suave(0, 1, k / 7) for k in range(8)]; ab = np.array([0, 0, -1.])
        w = []
        for t in ts: b = float(suave(.75, 1.3, t)); w += [p.mezcla({f"brazo_{s}": 1 - b + 1e-4, f"antebrazo_{s}": b})] * 14
        P2 = P + ab * np.array([(q - r0) * .55 for q in r])[:, None]; v, f = [], []; p.tubo(P2, [(q * .74, q * 1.05) for q in r], tono, 14, arriba=ab, tela=True, pesos=np.array(w)); q = p.partes[-1]; q["f"] = q["f"][:-2]
        # forro: el mismo tubo por dentro
        i = p.partes[-1]; n = len(i["v"]); cen = np.repeat(P2, 14, 0); den = cen + (i["v"] - cen) * .90; k = 5 * 14; p.agregar(np.r_[i["v"][k:], den[k:]], [c[::-1] for c in [[a - k + (n - k) for a in g] for g in i["f"] if min(g) >= k]] + [[2 * 14 + h, 2 * 14 + (h + 1) % 14, n - k + 2 * 14 + (h + 1) % 14, n - k + 2 * 14 + h] for h in range(14)], forro, np.r_[np.array(w)[k:], np.array(w)[k:]], tela=False)
def rodete(p, tono, clara):
    c, r = p.ojo["D"]; o = p.oreja(); q = np.array([0, o[1] + .060, c[2] + r * 3.3]); b, k = color(tono), color(clara); p.bola(q, (.050, .044, .046), lambda v: b + (k - b) * (np.clip(np.sin(np.arctan2(v[:, 0], v[:, 2] - q[2]) * 3 + np.hypot(v[:, 0], v[:, 2] - q[2]) * 260), 0, 1) ** 2 * .7)[:, None], 18, 12, fijo="cabeza"); d = np.array([0, .75, .66]); anillo = [q - d * .026 + np.array([cos(t), -sin(t) * .66, sin(t) * .75]) * .042 for t in np.linspace(0, math.tau, 20, False)]; p.tubo(anillo, (.006, .006), "c9524f", 6, True, fijo="cabeza"); e = np.array([1, .12, .28]); e /= np.linalg.norm(e); p.tubo([q - e * .075, q, q + e * .085], (.0026, .0026), "a8432f", 6, fijo="cabeza"); p.bola(q + e * .087, .0075, "e8c25a", 8, 6, fijo="cabeza")
def palma(p, l): return (p.j[f"joint-{l}-hand"] * .35 + p.j[f"joint-{l}-finger-3-1"] * .65) + np.array([(-1 if l == "l" else 1) * .012, -.008, -.022])
def escoba(p, s):
    """Queda hacia atras al caminar y baja al piso al barrer."""
    c = palma(p, "l" if s == "D" else "r"); d = np.array([.45, .60, -.66]); k = dict(fijo=f"mano_{s}"); a = lambda t: c + d * t; p.tubo([a(-.52), a(.44)], (.0085, .0085), "a8794a", 8, **k); p.tubo([a(.42), a(.47)], (.018, .018), "7d3b34", 8, **k); la = np.array([.83, 0, .56]); p.tubo([a(.45), a(.52), a(.62), a(.70)], [(.017, .02), (.024, .05), (.024, .085), (.020, .10)], lambda v: color("d6b063") * (.8 + .2 * np.sin(v[:, 0] * 700))[:, None], 14, arriba=la, **k)


def monje():
    p = Persona("male", .72, -.25, -.35, 1.58, 1.13, {"head/head-oval": .6, "nose/nose-scale-depth-incr": .4}, ojos=.22, juntar=6.); J = p.j; T = tronco(p); cint = J["joint-spine-4"][2] + .015; zn = J["joint-neck"][2]; N = "d97a28"; zapatilla(p, "f1ece2", "b98d52")
    a = p.superficie(); zc = J["joint-pelvis"][2]; zs = np.linspace(.13, cint + .02, 14); cad = np.maximum.reduce([p.contorno(z, 40, .020, arbol=a) for z in np.linspace(zc - .16, zc + .06, 5)]); an = np.arange(40) * math.tau / 40; el = lambda r: np.full(40, r); radios = []
    for z in zs: t = suave(zc - .05, .13, z); arriba = suave(zc + .02, cint + .02, z); c = p.contorno(z, 40, .020, arbol=a) if z > zc - .1 else cad; radios.append((cad * (1 - arriba) + c * arriba) * (1 - t) + el(.200) * t + .009 * np.sin(an * 11 + .4) * suave(zc + .08, .2, z)); radios[-1] = np.maximum(radios[-1], p.contorno(z, 40, .012, arbol=a))
    pl = p.pollera(zc + .02, J["joint-l-knee"][2]); p.anillos(list(zs), radios, N, pl); bajo = [r * .93 for r in radios[:3]]; p.anillos([.085, .13, .17], [el(.178), bajo[0], bajo[1]], "f3eee2", pl)
    p.prenda(lambda v, w: np.full(len(v), .008), [((0, 0, cint - .02), (0, 0, -1), T), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.2, 1), T)] + corte_mangas(p, .5), "f3eee2", 14, .004); z0, z1 = zn - .016, cint; ab = lambda z: np.maximum(.040 * (z - (z1 + .07)) / (z0 - z1 - .07), 0)
    p.prenda(lambda v, w: .018 + .005 * T(v), [((0, 0, cint - .02), (0, 0, -1), T), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.2, 1), T)] + corte_mangas(p, .8), N, 18, .006, minimo=.020); abrir_frente(p, len(p.partes) - 1, ab, J["joint-neck"][1], z1 + .07, z0)
    mangas(p, N, "b8611c", .58, 1.78, .070, .118); cuello_cruzado(p, "f7f3ea", .041, z0, cint + .02, .018, .024, .004); cuello_cruzado(p, "b8611c", .051, z0 - .004, cint + .02, .024, .032, .008); faja(p, cint - .03, cint + .045, "6b4428", .009)
    # kesa: el pano marron cruzado sobre un hombro
    s = p.superficie(True); o = np.array([0, .01, 0]); pts, ups = [], []
    for t in np.linspace(0, math.tau, 40, False):
        d = np.array([cos(t), sin(t) * .0, 0]); e = np.array([.62, 0, .78]) * cos(t) + np.array([0, -1, 0]) * sin(t); c = np.array([.0, J["joint-spine-2"][1], (cint + zn) / 2 - .01]); h = s.ray_cast(Vector(c + e * .5), Vector(-e), .5)[0]; pts.append(np.array(h) + e * .008); ups.append(np.array([-.78, 0, .62]))
    P = np.array(pts); P = (P + np.roll(P, 1, 0) + np.roll(P, -1, 0)) / 3; p.tubo(P, (.006, .038), "7a4a2b", 10, True, arriba=np.array(ups), tela=True); p.bola(P[9] + np.array([.0, -.010, 0]), (.022, .010, .022), "c9a45a", 12, 6, tela=True)
    s = p.superficie(); n = 26
    for h in range(n): t = pi * h / (n - 1); x, z = .066 * cos(t), zn - .02 - .135 * sin(t); p.bola(p.frente(s, x, z, .006)[0], .0085, "4d2a1e", 7, 5, tela=True)
    ojos(p, "4a3524", "94634d"); cejas(p, "d9d5cb", 1.9, .3, 1.05, .05); return terminar(p, "monje", piel(p, "dfa983", "b06a58", "c05f48", None, 1.)), p, .5


def viajera():
    p = Persona("female", .0, .15, -.1, 1.56, 1.12, {"mouth/mouth-lowerlip-volume-incr": .3}, ojos=.28); J = p.j; T, B = tronco(p), brazos(p); cint = J["joint-spine-4"][2] + .02; zn = J["joint-neck"][2]
    p.prenda(lambda v, w: .009 + .004 * suave(.5, .3, v[:, 2]), [((0, 0, cint + .02), (0, 0, 1), None), ((0, 0, .20), (0, 0, -1), None)], "4a4c5e", 8, .008)
    p.prenda(lambda v, w: .012 + .006 * suave(.16, .34, v[:, 2]), [((0, 0, .345), (0, 0, 1), None)], "6b452e", 8, .012, minimo=.018)
    for s, l in (("D", "l"), ("I", "r")): suela_de(p, l, s, "3b2820", .018, 1.2)
    p.prenda(lambda v, w: np.full(len(v), .009), [((0, 0, cint - .05), (0, 0, -1), T), ((0, J["joint-neck"][1] + .01, zn + .026), (0, -.3, 1), T)] + corte_mangas(p, 1.9), "e8dfcc", 12, .006)
    # saco largo, abierto adelante
    a = p.superficie(); zc = J["joint-pelvis"][2]; zb = .43; n = 40; an = np.arange(n) * math.tau / n; zs = np.linspace(zb, cint + .02, 9); radios = []; v, f, w = [], [], []; pl = p.pollera(zc + .03, J["joint-l-knee"][2]); A = np.linspace(-pi / 2 + .30, 1.5 * pi - .30, n)
    for z in zs:
        r = p.contorno(max(z, zc - .12), 72, .016, arbol=a); t = float(suave(cint, zb, z))
        for h, t_ in enumerate(A): abre = .10 * t * (1 if t_ < pi / 2 else -1); u = t_ + abre * abs(cos((t_ + pi / 2) / 2)); k = (u % math.tau) / math.tau * 72; i = int(k) % 72; rr = r[i] + (r[(i + 1) % 72] - r[i]) * (k % 1) + .070 * t + .006 * sin(t_ * 9) * t; v.append((rr * cos(u), rr * sin(u), z))
    f = [[q * n + h, q * n + h + 1, (q + 1) * n + h + 1, (q + 1) * n + h] for q in range(8) for h in range(n - 1)]; v = np.array(v); w = np.array([p.mezcla(pl(q)) for q in v]); den = v * (.965, .965, 1); p.agregar(np.r_[v, den], f + [[c + len(v) for c in q[::-1]] for q in f] + [[h + 1, h, len(v) + h, len(v) + h + 1] for h in range(n - 1)], "35507a", np.r_[w, w], tela=True)
    z0, z1 = zn - .02, cint - .01; ab = lambda z: .040 + .026 * (z0 - z) / (z0 - z1); v0 = len(p.partes); p.prenda(lambda v, w: .019 + .004 * B(v), [((0, 0, z1), (0, 0, -1), T), ((0, J["joint-neck"][1] + .02, zn + .034), (0, -.25, 1), T)] + corte_mangas(p, 1.72), "35507a", 16, .010, minimo=.018, pliegues=lambda v, w: .003 * np.sin(v[:, 2] * 80 + np.abs(v[:, 0]) * 60) * B(v)); abrir_frente(p, v0, ab, J["joint-neck"][1], z1, z0); solapas(p, "263b5e", ab, z0, z1, .022); faja(p, cint - .028, cint + .012, "8a5a34", .008); s = p.superficie(); q = p.frente(s, 0, cint - .008, .003)[0]; p.tubo([q + np.array([x, 0, z]) for x, z in ((-.02, -.018), (.02, -.018), (.02, .018), (-.02, .018))], (.003, .004), "d9b25a", 6, True, tela=True)
    # bufanda, pelo largo y sombrero
    c = np.array([0, J["joint-neck"][1] + .012, zn + .012])
    for k, (r, z, g) in enumerate(((.082, -.006, .026), (.074, .020, .022))): p.tubo([c + np.array([r * cos(t), r * .95 * sin(t), z - .012 * sin(t) * -1 + .004 * sin(3 * t + k)]) for t in np.linspace(0, math.tau, 26, False)], (g * .75, g), ("b8483c", "c75a48")[k], 10, True, tela=True)
    ojos(p, "4f6b4a"); peina = lambda v: np.arctan2(v[:, 0], v[:, 2] - p.ojo["D"][0][2]) * 17; pelo_corto(p, "4a2f22", 2.3, .018, -.01, .012, "8a5c40", peina); cejas(p, "4a2f22", 1.25, .4, .95, .05); o = p.oreja(); e = p.ojo["D"][0]; r = p.ojo["D"][1]
    for x in (1, -1):
        for i in range(3): b = np.array([x * (.074 - i * .003), o[1] - .024 + i * .020, o[2] + .034]); mechon(p, [b, b + (x * .010, -.010, -.045), b + (x * .012, -.012, -.095), b + (x * .004, -.022, -.150 - .02 * i), b + (-x * .006, -.030, -.195 - .02 * i)], .017 - i * .002, ("4a2f22", "5c3b2a", "4a2f22")[i], 8)
    for i in range(7): x = (i - 3) * .021; b = np.array([x, o[1] + .062 - abs(x) * .5, o[2] + .02]); mechon(p, [b, b + (x * .2, .014, -.06), b + (x * .3, .018, -.13), b + (x * .25, .024, -.20), b + (0, .02, -.265 + abs(x))], .021, ("4a2f22", "5f3d2b")[i % 2], 8, fijo=None, tela=True)
    z = e[2] + r * 3.0; cy = o[1] - .006; incl = lambda R, t, zz: (R * cos(t), cy + R * 1.06 * sin(t), zz + .10 * R * sin(t)); n = 32; A = [math.tau * h / n for h in range(n)]
    perfil = [(.088, .0), (.150, -.006), (.205, -.016), (.207, -.010), (.150, .002), (.102, .010), (.098, .046), (.088, .078), (.045, .090), (.004, .078)]; v = [incl(R * (1 + .012 * sin(3 * t) * (R > .12)), t, z + h + .010 * cos(2 * t) * (R > .12)) for R, h in perfil for t in A]; f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(len(perfil) - 1) for h in range(n)]; paja = lambda v: color("c49a5a") * (.86 + .14 * np.sin(np.hypot(v[:, 0], v[:, 1] - cy) * 620))[:, None]; p.agregar(v, f, paja, fijo="cabeza"); p.tubo([incl(.103, t, z + .022) for t in A], (.004, .011), "8f3f3a", 6, True, fijo="cabeza")
    # farol
    m = palma(p, "l"); k = dict(fijo="mano_D"); d = np.array([.56, 0, -.83]); Z = np.array([.83, 0, .56]); q = lambda t: m + d * t; p.tubo([q(.0), q(.05)], (.0035, .0035), "2e2a2c", 6, **k)
    for t0, t1, rr, c in ((.045, .060, .034, "2e2a2c"), (.062, .150, .029, "ffd98a"), (.150, .166, .036, "2e2a2c")): p.tubo([q(t0), q((t0 + t1) / 2), q(t1)], (rr, rr), c, 14, arriba=Z, ao=0 if c == "ffd98a" else 1, **k)
    for h in range(4): t = math.tau * h / 4; u = np.cross(d, Z); o_ = (Z * cos(t) + u * sin(t)) * .032; p.tubo([q(.055) + o_, q(.155) + o_], (.003, .003), "2e2a2c", 5, **k)
    return terminar(p, "viajera", piel(p, "e2ab86", "b8584f", "c8604a")), p, 1.


G = math.radians; C = lambda t: math.cos(math.tau * t); S = lambda t, k=1, d=0: math.sin(math.tau * (t * k + d))
def quieto(t): return {"torso": (1.5*S(t), 0, 0), "cabeza": (0, 0, 9*S(t)), "brazo_D": (2*S(t), 0, 0), "brazo_I": (2*S(t), 0, 0)}
PASO = 1.0      # las tunicas dan pasos cortos: si no, las piernas las atraviesan
def marchas():
    """A que rapidez va cada una sin patinar: son las mismas PASO_CAMINAR y PASO_CORRER de vista_vecino.gd."""
    k = .4 + .6 * PASO; return {"caminar": Marcha(1.0, 1.0 * k, .60, .045, 17, 32, .036, .012, .05), "correr": Marcha(2.6, .57 * k, .36, .17, 6, 40, .055, .028, .18)}
def caminar(t, a=20, codo=-24, incl=3):
    """Solo de la cintura para arriba: en t=0 llega al piso el talon derecho. Las piernas las pone la marcha."""
    c = C(t); return {"torso": (incl, 1.5*S(t), 6*c), "cabeza": (-incl*.6, -1*S(t), -5*c), "brazo_D": (a*c - 3, 0, 0), "brazo_I": (-a*c - 3, 0, 0), "antebrazo_D": (-codo - a*.6*(1 - c), 0, 0), "antebrazo_I": (-codo - a*.6*(1 + c), 0, 0)}
def correr(t):
    p = caminar(t, 38, 26, 14); p.update({"ceja_D": (0, -26, 0), "ceja_I": (0, 26, 0), "ceja_z": -.012, "boca_s": (1.1, 1, 2.6)}); return p
def trabajar(t): return {"torso": (17 + 4*S(t, 2), 0, 0), "cabeza": (6, 0, 0), "brazo_D": (-42 + 15*S(t, 2), 0, 0), "brazo_I": (-42 - 15*S(t, 2), 0, 0), "antebrazo_D": (-28, 0, 0), "antebrazo_I": (-28, 0, 0)}
def enojo(t):
    z = abs(S(t, 2)); return {"raiz_z": .028*z, "torso": (4 + 4*S(t, 4), 0, 0), "cabeza": (4, 6*S(t, 4), 0), "brazo_D": (-92 + 16*S(t, 4), 0, 0), "antebrazo_D": (-78 - 14*S(t, 4), 0, 0), "brazo_I": (14, 22, 0), "antebrazo_I": (-72, 0, 30),
        "ceja_D": (0, -28, 0), "ceja_I": (0, 28, 0), "ceja_z": -.016, "boca_s": (1.15, 1, 3.4)}
def cansado(t):
    r = S(t, 2); return {"raiz_z": -.045, "torso": (36 + 5*r, 0, 0), "cabeza": (-14 + 4*r, 0, 0), "muslo_D": (-24, 0, 0), "muslo_I": (-24, 0, 0), "pierna_D": (40, 0, 0), "pierna_I": (40, 0, 0), "brazo_D": (-50, 0, 0), "brazo_I": (-50, 0, 0),
        "antebrazo_D": (6, 0, 0), "antebrazo_I": (6, 0, 0), "ceja_D": (0, 16, 0), "ceja_I": (0, -16, 0), "ceja_z": .01, "boca_s": (.9, 1, 2.4 + .8*r)}
def carino(t):
    return {"raiz_z": -.02, "torso": (9, 5*S(t, 1), 0), "cabeza": (5, 11*S(t, 1), 0), "brazo_D": (-24, 0, -8), "brazo_I": (-24, 0, 8), "antebrazo_D": (-82, 0, -34), "antebrazo_I": (-82, 0, 34), "ceja_D": (0, 10, 0), "ceja_I": (0, -10, 0), "ceja_z": .022, "boca_s": (1.45, 1, 1.7)}
ACC = [("quieto", 75, quieto), ("caminar", 30, caminar), ("correr", 17, correr), ("trabajar", 66, trabajar), ("enojo", 30, enojo), ("cansado", 60, cansado), ("carino", 60, carino)]



BAJAR = 34.     # la malla nace con los brazos abiertos; esto los deja caer al costado
GESTOS = {"correr": {"furia": .7}, "enojo": {"furia": 1.}, "cansado": {"cansancio": 1.}, "carino": {"alegria": 1.}, "quieto": {}, "trabajar": {}, "caminar": {}}


def pose_de(nombre, fn, t):
    """Lleva las poses, pensadas para un muneco simple, a este esqueleto."""
    q = fn(t); r = {k: v for k, v in q.items() if k in ("raiz_z", "brazo_D", "brazo_I", "antebrazo_D", "antebrazo_I", "muslo_D", "muslo_I", "pierna_D", "pierna_I", "raiz")}; a = q.get("torso", (0, 0, 0)); r["abdomen"] = tuple(k * .45 for k in a); r["torso"] = tuple(k * .55 for k in a); c = q.get("cabeza", (0, 0, 0)); r["cuello"] = tuple(k * .35 for k in c); r["cabeza"] = tuple(k * .65 for k in c)
    for s in "DI": r[f"pie_{s}"] = tuple(-.75 * (u + v) for u, v in zip(q.get(f"muslo_{s}", (0, 0, 0)), q.get(f"pierna_{s}", (0, 0, 0))))
    return r


def animar(e, o, piso, sin_torcer=()):
    for b in e.pose.bones: b.rotation_mode = "QUATERNION"
    llaves = o.data.shape_keys; pasos = calzar(marchas(), o, e)
    for nombre, n, fn in ACC:
        va = pasos.get(nombre); n = va.cuadros() if va else n
        ac = bpy.data.actions.new(nombre); ac.use_fake_user = True; e.animation_data_create(); e.animation_data.action = ac
        for k in range(0, n + 1):
            if k % 2 and k != n and not va: continue
            t = (k % n) / n; po = pose_de(nombre, fn, t)
            if not va and po.get("raiz_z", 0) < 0: po.update(plantado(e.data.bones, po["raiz_z"]))
            if va: po["raiz_z"] = va.altura(t); po.update(piernas(e.data.bones, va, t, po["raiz_z"]))
            for b in e.pose.bones:
                R = b.bone.matrix_local.to_3x3(); x, y, z = po.get(b.name, (0, 0, 0)); giro = Euler((G(x), G(y), G(z))).to_matrix()
                if b.name.startswith("brazo"): giro = giro @ Euler((0, G(BAJAR if b.name.endswith("D") else -BAJAR), 0)).to_matrix()
                q = (R.inverted() @ giro @ R).to_quaternion(); lado = 1 if b.name.endswith("D") else -1
                if b.name[:4] in ("mano", "ante") and b.name not in sin_torcer: q = q @ Quaternion((0, 1, 0), G((16 if b.name[:4] == "mano" else 12) * lado))
                b.rotation_quaternion = q; b.keyframe_insert("rotation_quaternion", frame=k)
                if b.name == "raiz": b.location = R.inverted() @ Vector((0, 0, po.get("raiz_z", 0) - piso)); b.keyframe_insert("location", frame=k)
        pista = e.animation_data.nla_tracks.new(); pista.name = nombre; pista.strips.new(nombre, 0, ac); pista.mute = True
        ag = bpy.data.actions.new(nombre + "_cara"); ag.use_fake_user = True; llaves.animation_data_create(); llaves.animation_data.action = ag; pesos = GESTOS[nombre]
        for c in CARAS:
            for k in (range(0, n + 1, 3) if c == "parpadeo" else (0, n)):
                v = pesos.get(c, 0.)
                if c == "parpadeo" and nombre in ("quieto", "caminar", "trabajar"): v = max(0., 1 - abs(k - n * .6) / 3.5)
                llaves.key_blocks[c].value = v; llaves.key_blocks[c].keyframe_insert("value", frame=k)
        pista = llaves.animation_data.nla_tracks.new(); pista.name = nombre; pista.strips.new(nombre, 0, ag); pista.mute = True
    e.animation_data.action = None; llaves.animation_data.action = None


def nombre_de(fn): return fn.__name__


def exportar(ruta):
    bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_animations=True, export_animation_mode="NLA_TRACKS", export_materials="EXPORT", export_texcoords=False, export_morph=True, export_morph_normal=False, export_morph_animation=True)


if __name__ == "__main__":
    for fn in (pescador, posadera, monje, viajera):
        if len(sys.argv) > 1 and fn.__name__ not in sys.argv[1:]: continue
        limpiar(); o, p, PASO = fn(); animar(esqueleto(p, o), o, getattr(p, "piso", 0), ("mano_D", "antebrazo_D") if nombre_de(fn) in ("posadera", "viajera") else ()); os.makedirs(SALIDA, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=f"/tmp/{fn.__name__}.blend"); exportar(os.path.join(SALIDA, fn.__name__ + ".glb")); print(fn.__name__, sum(len(q.vertices) - 2 for q in o.data.polygons), "triangulos")
