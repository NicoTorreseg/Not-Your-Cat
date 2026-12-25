"""De la forma al perro del juego: ojos, dientes, color, esqueleto, pesos y animaciones.

Uso: python arte/perros/perro.py [capitan] [tic] [tac] [bombo]      (con --solo-mover no vuelve a esculpir)
"""
import math, os, sys
import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
import forma as F
from andar import animar, CUADROS, FINO
SALIDA = os.path.join(AQUI, "..", "..", "juego", "personajes", "perros"); GIRO = np.diag([-1., -1., 1.])      # el molde mira a +y y Blender exporta mirando a -y
suave = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def color(t): return np.array([((v / 12.92) if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in (int(t[i:i + 2], 16) / 255 for i in (0, 2, 4))])

PELAJES = {      # base, lomo, claro (cara, pecho, panza y patas), oreja, nariz, iris
    "capitan": dict(base="e8cb9b", lomo="d6a869", claro="f5e6ca", oreja="c98d4f", nariz="2a2323", iris="3f2413", rayas=None, mascara=None, claridad=1.),
    "tic": dict(base="cf8f4c", lomo="b06f33", claro="efd0a0", oreja="9c5c2c", nariz="2a2020", iris="5a3318", rayas=None, mascara=None, claridad=.8),
    "tac": dict(base="6f4931", lomo="4d3223", claro="c0925f", oreja="4a2f21", nariz="1f1817", iris="6b3f1c", rayas=None, mascara=None, claridad=.62),
    "bombo": dict(base="7a5a3d", lomo="5a412d", claro="e9e0d2", oreja="33261f", nariz="1c1716", iris="5a3a1e", rayas="2f231c", mascara="332720", claridad=.55)}
VOL = np.random.default_rng(9).random((48, 48, 48)).astype(np.float32)
def ruido(c): from scipy import ndimage; return ndimage.map_coordinates(VOL, np.moveaxis(np.asarray(c, np.float32), -1, 0), order=1, mode="grid-wrap")


def pintar(d, tono, p, n):
    """El color de cada punto: lomo mas oscuro, cara, pecho, panza y patas claras, y hebras en el sentido del pelo."""
    C = {k: color(x) for k, x in tono.items() if isinstance(x, str)}; q = F.acortar(d, p.astype(np.float32)); q[:, 0] = np.abs(q[:, 0]); x, y, z = q.T; c = F.escalas(d)[1](q); h = F.hocico(d, c); mez = lambda a, b, k: a + (b - a) * np.clip(k, 0, 1)[:, None]; cab = suave(27, 32, c[:, 1]) * suave(55, 60, c[:, 2])
    hebra = ruido(np.stack([p[:, 0] * .55, p[:, 1] * .10 + 3, p[:, 2] * .30], -1)) - .5; onda = ruido(p * .07 + 5) - .5; r = np.tile(C["base"], (len(p), 1)); K = tono["claridad"]
    r = mez(r, C["lomo"], suave(49, 60, z + onda * 9) * (1 - cab) * (y > -36) * .85 + suave(24, -30, y) * .22 * (z > 36)); cola = (y < -33) & (z > 45); r = mez(r, C["lomo"], cola * .35 * suave(.2, -.6, n[:, 1]))
    if C.get("rayas") is not None: r = mez(r, C["rayas"], suave(.05, .55, np.sin(y * .72 + onda * 7 + z * .13)) * suave(24, 36, z + onda * 8) * .8 * (1 - cab * .5))
    claro = np.max([suave(20, 30, y + onda * 6) * suave(62, 50, z) * suave(12, 7, x) * (1 - cab), suave(-.25, -.75, n[:, 2]) * (z > 26) * (z < 42) * (1 - cab), suave(28, 12, z + onda * 6), cab * suave(8.5, 5, np.abs(c[:, 0]) + (c[:, 2] - 70) * .35 + onda * 4) * suave(37, 43, c[:, 1])], 0); r = mez(r, C["claro"], claro * K)
    if C.get("mascara") is not None: r = mez(r, C["mascara"], suave(38, 44, h[:, 1]) * suave(75, 69, h[:, 2]) * cab)
    t = F.oreja(d, c); r = mez(r, C["oreja"], suave(.75, -.2, t) * cab); r *= (1 + hebra * .30)[:, None]
    if d["oreja"] in ("parada", "media"): r = mez(r, color("e3b0a0"), suave(.3, -.4, t) * (n[:, 1] > .45) * suave(79, 82, c[:, 2]) * suave(92, 86, c[:, 2]) * .8)
    r = mez(r, C["nariz"], suave(.35, -.1, F.elip(h, (0, 50.9, 67.), (2.6, 1.8, 1.9)))); b = F.boca_abre(d, h); adentro = (b < .4) & (h[:, 1] > F.BOCA_FONDO) & (np.abs(n[:, 2]) > .6) & (np.abs(h[:, 0]) < F.ancho_boca(h) - .5) & (h[:, 1] < 47.2); r = mez(r, color("8c3b3a"), adentro * 1.); r = mez(r, C["nariz"], suave(1.0, .3, b) * (h[:, 1] > 42) * ~adentro * .55)
    o = F.ojo_plano((c - F.v(*F.OJO)) / d["ojo"] + F.v(*F.OJO)); r = mez(r, C["nariz"], suave(.75, .1, o[3]) * (o[2] > -.2) * cab * .85); nud = suave(2.6, 1.2, z) * suave(.35, .1, np.abs(ruido(np.stack([x * .7, y * .02, z * .02], -1)) - .5)) * (z < 4); return mez(r, C["nariz"], suave(-.7, -.95, n[:, 2]) * (z < 2) * .8 + nud * .15)


def ojos(d, tono):
    """Globos, brillo y parpados. Los parpados son un casquete aparte que gira: con eso se enoja, pide y duerme."""
    r = F.R_OJO * d["ojo"]; piezas = []
    for s in (1, -1):
        c = np.array(F.OJO) * (s, 1, 1); ad = F.normal(np.array([F.MIRA[0] * s * .8, F.MIRA[1], -.03])); la = F.normal(np.cross(ad, (0, 0, 1))); ar = np.cross(la, ad); an = [0, 13, 15, 40, 44, 52, 90, 140]; I = color(tono["iris"]); neg = color("140d0a"); ts = [neg, neg, I * 1.5, I * .8, neg, color("d9cdbf"), color("cdbfb0"), color("cdbfb0")]; v, t, f, m = [], [], [], 18
        for q, a in enumerate(an):
            for h in range(m): b = math.tau * h / m; g = math.radians(max(a, .4)); v.append(c + r * (ad * math.cos(g) + math.sin(g) * (la * math.cos(b) + ar * math.sin(b)))); t.append(ts[q] * (1.25 - .4 * math.sin(b)) if 1 < q < 4 else ts[q])
        f = [[q * m + h, q * m + (h + 1) % m, (q + 1) * m + (h + 1) % m, (q + 1) * m + h] for q in range(len(an) - 1) for h in range(m)]; piezas.append((np.array(v), f, np.array(t), "cabeza"))
        b = c + r * .99 * F.normal(ad * .93 + np.array([-.22, 0, .34])); k = 6; piezas.append((np.array([b + r * .24 * (la * math.cos(math.tau * h / k) + ar * math.sin(math.tau * h / k)) + ad * r * .0 for h in range(k)] + [b + ad * r * .035]), [[h, (h + 1) % k, k] for h in range(k)], np.ones((k + 1, 3)), "cabeza"))
        v, f = [], []; R = r * 1.13; n1, n2 = 6, 12      # el parpado gira sobre las dos puntas del ojo, como uno de verdad
        for i in range(n1 + 1):
            for j in range(n2 + 1): e = math.radians(36 + 100 * i / n1); w = math.radians(6 + 168 * j / n2); v.append(c + R * (-la * math.cos(w) + math.sin(w) * (ad * math.cos(e) + ar * math.sin(e))))
        f = [[i * (n2 + 1) + j, i * (n2 + 1) + j + 1, (i + 1) * (n2 + 1) + j + 1, (i + 1) * (n2 + 1) + j] for i in range(n1) for j in range(n2)]; b = color(tono["mascara"] or tono["claro"]) * (.62 if not tono["mascara"] else 1.); t = np.tile(b, (len(v), 1)); t[:n2 + 1] = color(tono["nariz"]); piezas.append((np.array(v), f, t, f"parpado_{'D' if s > 0 else 'I'}"))
    k, _, de = F.escalas(d); return [(np.array(de(v), float), f, t, h) for v, f, t, h in piezas]


def boca(d):
    """Colmillos y lengua. Solo se ven cuando la abre."""
    piezas = []; z = F.BOCA_Z; ll = d["hocico"]
    def cono(c, r, alto, hueso, t, n=6): v = [np.array(c) + (r * math.cos(math.tau * h / n), r * math.sin(math.tau * h / n), 0) for h in range(n)] + [np.array(c) + (0, .1, alto)]; piezas.append((np.array([F.de_hocico(d, q) for q in v], float), [[h, (h + 1) % n, n] if alto > 0 else [(h + 1) % n, h, n] for h in range(n)], np.tile(color("f7f1e4"), (n + 1, 1)), hueso))
    for s in (1, -1):
        cono((2.4 * s, 46.6, z + .7), .55, -1.9, "cabeza", 0); cono((1.9 * s, 46.0, z - .7), .5, 1.6, "mandibula", 0)
        for i in range(3): cono(((2.9 + i * .4) * s, 44.4 - i * 2., z + .6), .5, -1.05, "cabeza", 0)
        for i in range(2): cono((.9 * s * (i * 1.1 + .55), 47.9 - i * .4, z + .5), .36, -.75, "cabeza", 0)
    v, f = [], []; n, m = 8, 6      # lengua: una tira que se afina
    for i in range(m + 1):
        t = i / m; c = np.array([0, 39.5 + 8.6 * t, z - .25 + .35 * math.sin(math.pi * t)]); w = 2.5 * (1 - .5 * t ** 3)
        for h in range(n): a = math.tau * h / n; v.append(F.de_hocico(d, c + (w * math.cos(a), 0, .42 * math.sin(a) - .3 * abs(math.cos(a)) ** 2 * -1)))
    f = [[i * n + h, i * n + (h + 1) % n, (i + 1) * n + (h + 1) % n, (i + 1) * n + h] for i in range(m) for h in range(n)] + [[m * n + h for h in range(n)], list(range(n))[::-1]]; piezas.append((np.array(v, float), f, np.tile(color("e88a8c"), (len(v), 1)), "lengua")); de = F.escalas(d)[2]; return [(np.array(de(v), float), f, t, h) for v, f, t, h in piezas]


def huesos(d):
    """nombre: (cabeza, cola, padre), en cm del perro."""
    R = lambda p, z="cuerpo": F.real(d, p, z); H = {"raiz": (R((0, -24, 52)), R((0, -14, 53)), None), "lomo": (R((0, -14, 53)), R((0, 4, 54)), "raiz"), "pecho": (R((0, 4, 54)), R((0, 19, 55)), "lomo"), "cuello": (R((0, 19, 55)), R((0, 30, 68)), "pecho"), "cabeza": (R((0, 30, 68)), R((0, 44, 71), "cabeza"), "cuello"),
         "mandibula": (R((0, 36.5, 63), "cabeza"), R((0, 47, 60), "hocico"), "cabeza"), "lengua": (R((0, 40, 61), "hocico"), R((0, 49, 61), "hocico"), "mandibula")}
    o = F.OREJAS[d["oreja"]]; b, p = np.array(o["base"], float), np.array(o["punta"], float); co = np.array(F.COLAS[d["cola"]])[:, :3]
    for s, l in (("D", 1), ("I", -1)):
        e = np.array([l, 1, 1]); q = lambda x, z="pata": R(np.array(x, float), z) * e; H[f"oreja_{s}"] = (q(b, "cabeza"), q((b + p) / 2, "cabeza"), "cabeza"); H[f"oreja2_{s}"] = (q((b + p) / 2, "cabeza"), q(p, "cabeza"), f"oreja_{s}")
        c = np.array(F.OJO); H[f"ceja_{s}"] = (q(c + (0, -1, 3), "cabeza"), q(c + (.5, 2, 3.4), "cabeza"), "cabeza"); H[f"parpado_{s}"] = (q(c, "cabeza"), q(c + F.normal(F.MIRA * (.8, 1, 1)) * 3, "cabeza"), "cabeza")
        H[f"escapula_{s}"] = (q((7.4, 13.5, 56)), q(F.HOMBRO), "pecho"); H[f"brazo_{s}"] = (q(F.HOMBRO), q(F.CODO), f"escapula_{s}"); H[f"antebrazo_{s}"] = (q(F.CODO), q(F.MUNECA), f"brazo_{s}"); H[f"mano_{s}"] = (q(F.MUNECA), q((8.8, 21.5, 1.6)), f"antebrazo_{s}")
        H[f"muslo_{s}"] = (q(F.CADERA), q(F.RODILLA), "raiz"); H[f"pierna_{s}"] = (q(F.RODILLA), q(F.TALON), f"muslo_{s}"); H[f"metatarso_{s}"] = (q(F.TALON), q(F.PIE), f"pierna_{s}"); H[f"pie_{s}"] = (q(F.PIE), q((8.4, -27, 1.4)), f"metatarso_{s}")
    for i in range(4): H[f"cola{i + 1}"] = (R(co[i]), R(co[i + 1] if i < 3 else co[-1]), "raiz" if i == 0 else f"cola{i}")
    return H


def pesos(d, p, f, H):
    """Primero de que parte del cuerpo es cada punto y despues que hueso de esa parte lo lleva. Al final se alisa."""
    N = list(H); W = np.zeros((len(p), len(N))); I = {n: i for i, n in enumerate(N)}; q = F.acortar(d, p.astype(np.float32)); lado = np.where(p[:, 0] >= 0, 0, 1); q[:, 0] = np.abs(q[:, 0]); w = q.copy(); w[:, 0] /= d["ancho"]; c = F.escalas(d)[1](q); y, z = q[:, 1], q[:, 2]
    pata = q.copy(); pata[:, 0] /= min(d["ancho"], 1.12); k = d["pata"]; tr = lambda *a: np.min([F.cono(pata, *x) for x in a], 0)
    del_ = tr((F.HOMBRO, F.CODO, 6., 5 * k), (F.CODO, F.MUNECA, 5 * k, 3.6 * k), (F.MUNECA, (8.8, 20, 3), 3.4 * k, 3.6 * k)); tra = tr(((7.4, -25, 44), F.RODILLA, 8., 5.2 * k), (F.RODILLA, F.TALON, 5 * k, 3 * k), (F.TALON, (8.4, -29, 3), 3 * k, 3.4 * k)); partes = np.stack([F.seccion(w, F.TORSO, 1), F.cono(q, (0, 29, 65), (0, 20, 52), 8.4, 11.), F.cabeza(d, c, False), del_ + suave(36, 44, z) * 5, tra + suave(40, 52, z) * 6, F.cola(d, q)], 1)
    partes[:, 2] += suave(30, 26, c[:, 1]) * 9 + suave(58, 54, c[:, 2]) * 9; partes[:, 5] += suave(-34, -31, y) * 6; a = np.exp(-np.maximum(partes - partes.min(1, keepdims=True), 0) / 1.5); a /= a.sum(1, keepdims=True)
    def pone(n, k, s=False): W[np.arange(len(p)), np.where(lado == 0, I[n + "_D"], I[n + "_I"]) if s else I[n]] += k
    def cadena(k, eje, cortes, ns, s=False, ancho=2.2):      # reparte entre huesos seguidos segun cuanto avanzo
        antes = np.ones(len(p))
        for i, n in enumerate(ns): sig = suave(cortes[i] - ancho, cortes[i] + ancho, eje) if i < len(cortes) else np.zeros(len(p)); pone(n, k * antes * (1 - sig), s); antes = antes * sig
    cadena(a[:, 0], y, (-14, 5), ("raiz", "lomo", "pecho"), ancho=9); eje = ((y - 19) * 11 + (z - 55) * 13) / 290.; cadena(a[:, 1], eje, (.06, .92), ("pecho", "cuello", "cabeza"), ancho=.30)
    h = F.hocico(d, c); linea = F.linea_boca(h); jaw = suave(.12, -.12, h[:, 2] - linea) * suave(33, 38, h[:, 1]) * suave(1.3, .5, np.abs(h[:, 0]) - F.ancho_boca(h)); t = F.oreja(d, c); o = F.OREJAS[d["oreja"]]; b_, p_ = np.array(o["base"]), np.array(o["punta"]); L = np.linalg.norm(p_ - b_); av = ((c - b_) @ (p_ - b_)) / L ** 2; ore = suave(.8, -.1, t) * suave(-.05, .22, av); ce = np.exp(-(((c - (np.array(F.OJO) + (.3, 1.2, 3.6))) / (3., 2.6, 1.7)) ** 2).sum(1)) * (1 - ore); resto = a[:, 2]
    pone("mandibula", resto * jaw * (1 - ore)); pone("oreja", resto * ore * (1 - suave(.35, .75, av)), True); pone("oreja2", resto * ore * suave(.35, .75, av), True); pone("ceja", resto * ce * (1 - jaw), True); pone("cabeza", resto * np.clip(1 - jaw * (1 - ore) - ore - ce * (1 - jaw), 0, 1))
    cadena(a[:, 3], -z, (-41, -31.5, -12), ("escapula", "brazo", "antebrazo", "mano"), True, 2.6); _trasera(a[:, 4], y, z, pone)
    co = np.array(F.COLAS[d["cola"]])[:, :3]; dd = np.linalg.norm(q[:, None] - co[None], axis=2); u = (np.exp(-dd / 1.6) @ np.arange(len(co))) / np.maximum(np.exp(-dd / 1.6).sum(1), 1e-12); cadena(a[:, 5], u, (.35, 1.3, 2.3, 3.3), ("raiz", "cola1", "cola2", "cola3", "cola4"), ancho=.45)
    W /= np.maximum(W.sum(1, keepdims=True), 1e-9); e = np.unique(np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1), axis=0); g = np.bincount(e.ravel(), minlength=len(p))[:, None]; fijo = ((jaw > .02) & (jaw < .98) | (np.abs(F.boca_abre(d, h)) < 1.2) & (h[:, 1] > 38))[:, None]
    for _ in range(3): s = np.zeros_like(W); np.add.at(s, e[:, 0], W[e[:, 1]]); np.add.at(s, e[:, 1], W[e[:, 0]]); W = np.where(fijo, W, W * .5 + .5 * s / g)
    return W


def _trasera(k, y, z, pone):
    """La rodilla va adelante y el talon atras: los cortes se inclinan con la pata."""
    c = suave(-52, -44, -z); r = suave(-37, -31, -(z - (y + 16.5) * .5)); t = suave(-21.5, -16.5, -(z + (y + 34) * .25)); p = suave(-6, -3, -z); pone("raiz", k * (1 - c)); pone("muslo", k * c * (1 - r), True); pone("pierna", k * c * r * (1 - t), True); pone("metatarso", k * c * r * t * (1 - p), True); pone("pie", k * c * r * t * p, True)


def sombra(v, f, n, rayos=36, lejos=16.):
    a = BVHTree.FromPolygons([Vector(x) for x in v], f.tolist()); r = np.random.default_rng(1).normal(size=(rayos, 3)); r /= np.linalg.norm(r, axis=1)[:, None]; s = np.ones(len(v))
    for i in range(len(v)):
        o = Vector(v[i] + n[i] * .25); t = 0
        for q in r: h = a.ray_cast(o, Vector(q if q @ n[i] > 0 else -q), lejos)[3]; t += 0 if h is None else 1 - h / lejos
        s[i] = 1 - .55 * min(t / rayos * 1.5, 1)
    return s * (.93 + .09 * np.clip(n[:, 2], -1, 1))


def armar(nombre, solo_mover=False):
    d, tono = F.PERROS[nombre], PELAJES[nombre]; molde = f"/tmp/perro_{nombre}.npz"
    if not (solo_mover and os.path.exists(molde)): vs, fs = F.malla(d); vs, fs = F.simplifica(d, vs, fs, F.PESADOS[nombre] - 900); np.savez(molde, v=vs, f=fs)
    m = np.load(molde); v, f = m["v"].astype(float), m["f"]; n = F.gradiente(d, v.astype(np.float32)); H = huesos(d); N = list(H); W = pesos(d, v, f, H); col = pintar(d, tono, v, n) * sombra(v, f, n)[:, None]
    V, FF, C, P, NN = [v], [t.tolist() for t in f], [col], [W], [n]; b = len(v)
    for pv, pf, pc, h in ojos(d, tono) + boca(d): pv = pv + (0, 0, 30 * (d["patas"] - 1)); w = np.zeros((len(pv), len(N))); w[:, N.index(h)] = 1; V.append(pv); FF += [[b + i for i in c] for c in pf]; b += len(pv); C.append(pc); P.append(w); NN.append(np.zeros((len(pv), 3)))
    V, C, W, NN = np.concatenate(V), np.concatenate(C), np.concatenate(P), np.concatenate(NN); esc = d["alzada"] / F.BASE * .01
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps = CUADROS * FINO; me = bpy.data.meshes.new(nombre); me.from_pydata((V @ GIRO * esc).tolist(), [], FF); c = me.color_attributes.new("Color", "FLOAT_COLOR", "POINT"); c.data.foreach_set("color", np.c_[np.clip(C, 0, 1), np.ones(len(C))].astype("f").ravel()); o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o)
    mt = bpy.data.materials.new("pintura"); mt.use_nodes = True; a = mt.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Color"; pr = mt.node_tree.nodes["Principled BSDF"]; mt.node_tree.links.new(a.outputs[0], pr.inputs["Base Color"]); pr.inputs["Roughness"].default_value = .8; me.materials.append(mt); me.shade_smooth(); me.update()
    real = np.array([x.normal for x in me.vertices]); q = np.where((np.linalg.norm(NN, axis=1) > .5)[:, None], NN @ GIRO * .55 + real * .45, real); me.normals_split_custom_set_from_vertices((q / np.linalg.norm(q, axis=1)[:, None]).tolist())
    ar = bpy.data.armatures.new("esqueleto"); e = bpy.data.objects.new("esqueleto", ar); bpy.context.scene.collection.objects.link(e); bpy.context.view_layer.objects.active = e; e.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for h, (x, y, _) in H.items(): z = ar.edit_bones.new(h); z.head, z.tail = Vector(x @ GIRO * esc), Vector(y @ GIRO * esc)
    for h, (_, _, p) in H.items(): ar.edit_bones[h].parent = ar.edit_bones[p] if p else None
    bpy.ops.object.mode_set(mode="OBJECT"); W[W < .02] = 0; k = np.argsort(-W, 1)[:, 4:]; np.put_along_axis(W, k, 0, 1); W /= W.sum(1, keepdims=True)
    for i, h in enumerate(N):
        g = o.vertex_groups.new(name=h)
        for j in np.where(W[:, i] > 0)[0]: g.add([int(j)], float(W[j, i]), "REPLACE")
    o.parent = e; x = o.modifiers.new("esqueleto", "ARMATURE"); x.object = e; animar(nombre, d, e, H, esc, GIRO, V, W); os.makedirs(SALIDA, exist_ok=True); bpy.ops.wm.save_as_mainfile(filepath=f"/tmp/{nombre}.blend")
    bpy.ops.export_scene.gltf(filepath=os.path.join(SALIDA, nombre + ".glb"), export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_animations=True, export_animation_mode="NLA_TRACKS", export_materials="EXPORT", export_texcoords=False, export_morph=False); print(nombre, sum(len(c) - 2 for c in FF), "triangulos", len(V), "puntos")


if __name__ == "__main__":
    for x in [a for a in sys.argv[1:] if a[0] != "-"] or F.PERROS: armar(x, "--solo-mover" in sys.argv)
