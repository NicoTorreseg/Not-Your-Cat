"""Ultimo paso de una persona: ojos, piel pintada, sombra suave, expresiones, esqueleto y malla unica."""
import math
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from humano import CUERPO, HUESOS_MH, NOMBRES, alisar, color, suave
TOPE = 18000
CARAS = {      # expresion: {gesto de MakeHuman: cuanto}
    "furia": {"eyebrows-left-down": 1., "eyebrows-right-down": 1., "nose-compression": .7, "mouth-open": .5, "mouth-upward-retraction": .3},
    "alegria": {"mouth-corner-puller": 1.05, "eye-left-slit": .55, "eye-right-slit": .55, "eyebrows-left-up": .45, "eyebrows-right-up": .45, "mouth-elevation": .25},
    "sorpresa": {"eyebrows-left-up": 1., "eyebrows-right-up": 1., "eye-left-opened-up": .8, "eye-right-opened-up": .8, "mouth-open": .3},
    "cansancio": {"eyebrows-left-inner-up": .9, "eyebrows-right-inner-up": .9, "eye-left-slit": .75, "eye-right-slit": .75, "mouth-open": .5},
    "parpadeo": {"eye-left-closure": 1., "eye-right-closure": 1.}}


def ojos(p, iris, parpados="2a1d1a", abajo=True, iris_tam=1., largo=1., globo=.985):
    """abajo: si lleva pestanas tambien en el parpado de abajo; largo: 1 son las de la base."""
    for s in "DI":
        c, r = p.ojo[s]; c = c + np.array([0, .0004 + r * (globo - .985), 0]); r *= globo; x = 1 if s == "D" else -1
        # mira apenas hacia adentro, como quien enfoca algo cercano
        ad = np.array([-x * .05, -1, -.02]); ad /= np.linalg.norm(ad); la = np.cross(ad, (0, 0, 1)); la /= np.linalg.norm(la); ar = np.cross(la, ad)
        an = [q * iris_tam for q in (0, 9, 10.5, 22, 24, 26.5, 28.5)] + [50, 75, 105, 150]; I = color(iris); tonos = ["140f10", "140f10", I * .55, I * 1.25, I * .75, "2a2322", "e9e3da" if globo < 1 else "f6f1ea", "f3eee6" if globo < 1 else "fbf8f3", "e8ded4", "d8c8bc", "d8c8bc"]; v, t, f, n = [], [], [], 20
        for q, a in enumerate(an):
            for h in range(n): b = math.tau * h / n; g = math.radians(max(a, .3)); v.append(c + r * (ad * math.cos(g) + math.sin(g) * (la * math.cos(b) + ar * math.sin(b)))); t.append(color(tonos[q]) if isinstance(tonos[q], str) else tonos[q] * (1 - .35 * max(0, math.sin(b))))
        for q in range(len(an) - 1):
            for h in range(n): f.append([q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h])
        t = np.array(t); p.agregar(v, f, lambda q, t=t: t, fijo="cabeza", ao=.18 if globo < 1 else .06)
        b = c + r * 1.01 * (ad * .955 + la * .19 * -1 + ar * .22); p.bola(b, r * .10, "ffffff", 7, 4, fijo="cabeza", ao=0)
    v, f, i = p.sacar([f"helper-{l}-eyelashes-{k}" for l in "lr" for k in "12"]); f = f if abajo else _de_arriba(v, f, p.ojo["D"][0][2]); v = _acortar(p, v, largo) if largo != 1 else v; p.agregar(v, f, parpados, cara=True, ao=0); p.partes[-1]["i"] = i if p.gestos != "cara-" else None



def _acortar(p, v, largo):
    """Acerca las pestanas al parpado: cortas parecen una linea, no maquillaje."""
    raiz = np.array([p._piel.find_nearest(Vector(q))[0] for q in v]); return raiz + (v - raiz) * largo


def _ojo_claro(p, v):
    """Cuanta sombra pintar: casi nada alrededor de los ojos, donde parece ojera."""
    return 1 - .8 * sum(np.exp(-(np.linalg.norm(v - p.ojo[s][0], axis=1) / (2.3 * p.ojo[s][1])) ** 4) for s in "DI").clip(0, 1)


def _de_arriba(v, f, z):
    """De las cuatro tiras de pestanas, solo las que quedan por encima del ojo."""
    padre = list(range(len(v)))
    def raiz(i):
        while padre[i] != i: i = padre[i]
        return i
    for c in f:
        for i in c[1:]: padre[raiz(i)] = raiz(c[0])
    grupo = np.array([raiz(i) for i in range(len(v))]); alto = {g: v[grupo == g, 2].mean() for g in set(grupo)}
    return [c for c in f if alto[grupo[c[0]]] > z]


def cejas(p, tono, grueso=1., arco=.35, largo=1., caida=0., fina=False):
    a = p.superficie()
    for s, x in (("D", 1), ("I", -1)):
        c, r = p.ojo[s]; pts, rad = [], []
        for q in np.linspace(0, 1, 9):
            px = c[0] + x * r * (-.95 + 2.15 * q * largo); pz = c[2] + r * (1.42 + arco * math.sin(math.pi * (q * .85 + .1)) - caida * q); pts.append(p.frente(a, px, pz, .0026 if fina else .0012)[0]); k = math.sin(math.pi * (.07 + .86 * q ** .85)) ** .7 if fina else math.sin(math.pi * min(q * .8 + .2, 1)) ** .6; rad.append((r * .055 * grueso, r * .30 * grueso * (k + .12) * (1 - .45 * q)))
        P = np.array(pts); P[:, 1] = np.minimum(P[:, 1], np.convolve(np.pad(P[:, 1], 2, "edge"), np.ones(5) / 5, "valid") + .001); p.tubo(P, [(b, a_) for a_, b in rad], tono, 8, arriba=(0, 0, 1), cara=True, ao=.3)


def piel(p, tono, labios, rubor="c8604a", barba=None, edad=0., cuenca=.5):
    B, L, U = color(tono), color(labios), color(rubor); m = p.j["joint-mouth"]; ds = p.ojo["D"][0]; r = p.ojo["D"][1]; fr = p.v[:CUERPO][np.abs(p.v[:CUERPO, 0]) < .004]; mz = p.boca_z; fr = fr[(np.abs(fr[:, 2] - (m[2] if p.gestos == "cara-" else mz)) < .006)]; boca_y = fr[:, 1].min()
    def pinta(v):
        c = np.tile(B, (len(v), 1)); mez = lambda c, d, k: c + (d - c) * np.clip(k, 0, 1)[:, None]; ax = np.abs(v[:, 0]); y, z = v[:, 1], v[:, 2]; cab = suave(p.j["joint-neck"][2], p.j["joint-neck"][2] + .03, z) * (ax < .14)
        g = lambda cx, cy, cz, a, b, e: np.exp(-(((ax - cx) / a) ** 2 + ((y - cy) / b) ** 2 + ((z - cz) / e) ** 2))
        c = mez(c, U, .42 * g(ds[0] * 1.35, ds[1] + .004, (ds[2] + mz) / 2 + .004, .022, .03, .017)); nz = ds[2] - (ds[2] - mz) * .56; c = mez(c, U, .34 * g(0, boca_y - .006, nz, .016, .022, .011)); c = mez(c, U, .4 * (ax > .066 * p.escala / .1 * .1 / p.escala) * 0)
        c = mez(c, B * .62, cuenca * g(ds[0], ds[1] - r * .6, ds[2] + r * .15, r * 1.35, r * 1.5, r * 1.0)); c = mez(c, B * .72, edad * .5 * g(ds[0], ds[1] - r * .8, ds[2] - r * 1.35, r * 1.0, r, r * .45))
        ll = (ax / (.031 * p.ancho_boca)) ** 2 + ((z - mz) / .0088) ** 2; c = mez(c, L, .92 * (1 - suave(.55, 1.15, ll)) * (y < boca_y + .016))
        if barba: c = mez(c, color(barba), .38 * suave(.0, .035, (ds[2] - .035) - z) * suave(.06, .0, y - boca_y - .035) * cab * (ll > .8))
        dentro = p.adentro(v); c = mez(c, color("4a1815"), dentro); return c
    return pinta


def terminar(p, nombre, pinta, manos="ultimo", detalle=.5):
    """Une todo en una malla con color, sombra, pesos y expresiones."""
    tela = BVHTree.FromPolygons(*_lista([q for q in p.partes if q["tela"]])) if any(q["tela"] for q in p.partes) else None
    v, f, _ = p.sacar(("body",)); v[:, 0] *= 1 - .16 * p.adentro(v); n = p._normales(v, f); tapa = np.array([tela is not None and tela.ray_cast(Vector(a - m * .002), Vector(m), .09)[0] is not None for a, m in zip(v, n)])
    zn = p.j["joint-neck"][2]; tapa = _encoger(tapa, f); tapa &= ~((v[:, 2] > zn - .05) & (np.hypot(v[:, 0], v[:, 1] - p.j["joint-neck"][1]) < .085)); _capas(p); tapa |= (np.abs(v[:, 0]) < p.j["joint-l-shoulder"][0]) & (v[:, 2] < zn - .06); f = [c for c in f if not tapa[c].all()]; v, f = _limpia(v, f); v, f = _reducir(v, f, detalle, p); piezas = [dict(v=v, f=f, tono=pinta, w=None, tela=False, cara=True, ao=1.)]
    piezas = _aligerar(piezas + p.partes, p)
    fuente = {k: _fuente(p, g) for k, g in ((True, ("helper-tights",)), (False, ("body",)))}; deltas = {k: _gesto(p, e) for k, e in CARAS.items()}
    V, F, C, W, D, A = [], [], [], [], {k: [] for k in CARAS}, []; b = 0
    for q in piezas:
        vv = q["v"]; V.append(vv); F += [[b + i for i in c] for c in q["f"]]; b += len(vv); C.append(q["tono"](vv)); A.append(np.full(len(vv), q["ao"]) * (_ojo_claro(p, vv) if q is piezas[0] and p.gestos != "cara-" else 1))
        w = q["w"]
        if w is None:
            w = _pasar(fuente[bool(q["tela"])], vv, p.w)
            if q["tela"]: w = alisar(w, q["f"], 4)
        W.append(w)
        for k, d in deltas.items(): D[k].append(d[q["i"]] if q.get("i") is not None else _pasar(fuente[False], vv, d) if q["cara"] else np.zeros((len(vv), 3)))
    V, C, W, A = np.concatenate(V), np.concatenate(C), np.concatenate(W), np.concatenate(A); D = {k: np.concatenate(d) for k, d in D.items()}
    C = C * _sombra(V, F, A)[:, None]
    me = bpy.data.meshes.new(nombre); me.from_pydata(V.tolist(), [], F); me.validate(); col = me.color_attributes.new("Color", "FLOAT_COLOR", "POINT"); col.data.foreach_set("color", np.c_[np.clip(C, 0, 1), np.ones(len(C))].astype("f").ravel())
    o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); m = bpy.data.materials.new("pintura"); m.use_nodes = True; a = m.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Color"; pr = m.node_tree.nodes["Principled BSDF"]; m.node_tree.links.new(a.outputs[0], pr.inputs["Base Color"]); pr.inputs["Roughness"].default_value = .78; me.materials.append(m)
    bpy.context.view_layer.objects.active = o; o.select_set(True); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(62))
    W[W < .02] = 0; W /= W.sum(1)[:, None]
    for h, x in enumerate(NOMBRES):
        g = o.vertex_groups.new(name=x)
        for i in np.where(W[:, h] > 0)[0]: g.add([int(i)], float(W[i, h]), "REPLACE")
    o.shape_key_add(name="Basis")
    for k, d in D.items(): s = o.shape_key_add(name=k); s.data.foreach_set("co", (V + d).astype("f").ravel()); s.value = 0
    return o


def _triangulos(f): return sum(len(c) - 2 for c in f)
def _aligerar(piezas, p):
    """Baja la ropa y el cuerpo hasta TOPE. Los ojos, las cejas y las pestanas no se tocan, y del cuerpo se cuida la cara:
    ahi es donde se nota. El tope sale de PLAN.md: una persona, de 16.000 a 20.000 triangulos."""
    baja = [q is piezas[0] or (_triangulos(q["f"]) > 700 and not q["cara"]) for q in piezas]; fijo = sum(_triangulos(q["f"]) for q, b in zip(piezas, baja) if not b)
    k = min(1, (TOPE - fijo) / sum(_triangulos(q["f"]) for q, b in zip(piezas, baja) if b)); listas = []
    for q, b in zip(piezas, baja):
        if b and k < 1:
            a, f = _reducir(q["v"], q["f"], k, *((p, (.095, .13)) if q is piezas[0] else ())); tono = q["tono"]
            if len(tono(a)) != len(a): c = _cercano(q["v"], tono(q["v"]), a); tono = lambda _, c=c: c      # el pelo trae su color vertice por vertice
            q = dict(q, v=a, f=f, tono=tono, w=None if q["w"] is None else _cercano(q["v"], q["w"], a))
        listas.append(q)
    return listas


def _gesto(p, e): return sum(k * np.stack([d[:, 0], -d[:, 2], d[:, 1]], 1) for k, d in ((k, p.blanco(p.gestos + g)) for g, k in e.items())) * .1 * p.escala * p.cabeza
def _encoger(t, caras, veces=2):
    """Saca de la seleccion los bordes, que se pueden ver de costado."""
    for _ in range(veces):
        n = t.copy()
        for c in caras:
            if not t[c].all(): n[c] = False
        t = n
    return t
def _capas(p):
    """Lo que queda debajo de otra prenda no se ve: se saca, asi no asoma ni gasta triangulos."""
    telas = [q for q in p.partes if q["tela"]]
    for i, q in enumerate(telas):
        tapan = [t for t in telas[i + 1:] if len(t["f"]) > 300]      # un cinturon no alcanza para tapar
        if len(q["f"]) < 300 or not tapan: continue
        a = BVHTree.FromPolygons(*_lista(tapan)); n = p._normales(q["v"], q["f"]); t = np.array([a.ray_cast(Vector(x - m * .022), Vector(m), .07)[0] is not None for x, m in zip(q["v"], n)]); t = _encoger(t, q["f"]); f = [c for c in q["f"] if not t[c].all()]
        if q["w"] is not None or len(f) < 8 or len(f) == len(q["f"]): continue
        q["v"], q["f"] = _limpia(q["v"], f)
def _lista(ps):
    v, f = [], []
    for q in ps: b = len(v); v += [Vector(x) for x in q["v"]]; f += [[b + i for i in c] for c in q["f"]]
    return v, f
def _limpia(v, f): i = np.unique(np.concatenate(f)); m = {k: q for q, k in enumerate(i)}; return v[i], [[m[k] for k in c] for c in f]
def _cercano(a, w, b): from scipy.spatial import cKDTree; return w[cKDTree(a).query(b)[1]]
def _reducir(v, f, k, p=None, cerca=(.045, .085)):
    """Con `p` cuida ojos, nariz y boca, que son los que se mueven. cerca: hasta donde, en metros desde el medio de la cara."""
    me = bpy.data.meshes.new("t"); me.from_pydata(np.asarray(v).tolist(), [], f); o = bpy.data.objects.new("t", me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new("d", "DECIMATE"); m.ratio = k
    if p is not None:
        q = np.asarray(v); g = o.vertex_groups.new(name="g"); c = p.ojo["D"][0]; z = (c[2] + p.boca_z) / 2; d = np.sqrt((q[:, 0] / 1.15) ** 2 + ((q[:, 2] - z) / 1.1) ** 2 + ((q[:, 1] - c[1]) / 1.1) ** 2)
        for i, x in enumerate(d): g.add([i], float(suave(*cerca, x)) * .97 + .03, "REPLACE")
        m.vertex_group = "g"
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    a = np.array([q.co for q in e.vertices]); b = [list(q.vertices) for q in e.polygons]; bpy.data.objects.remove(o); return a, b
def _fuente(p, grupos):
    v, f, i = p.sacar(grupos); t = [x for c in f for x in ([[c[0], c[1], c[2]], [c[0], c[2], c[3]]] if len(c) == 4 else [c])]; return BVHTree.FromPolygons([Vector(x) for x in v], t), v, np.array(t), i
def _pasar(fuente, puntos, datos):
    a, v, t, i = fuente; out = np.zeros((len(puntos), datos.shape[1]))
    for k, q in enumerate(puntos):
        pos, _, cara, _ = a.find_nearest(Vector(q)); x = v[t[cara]]; e0, e1, e2 = x[1] - x[0], x[2] - x[0], np.array(pos) - x[0]; d00, d01, d11, d20, d21 = e0 @ e0, e0 @ e1, e1 @ e1, e2 @ e0, e2 @ e1; z = d00 * d11 - d01 * d01 + 1e-18; b, c = (d11 * d20 - d01 * d21) / z, (d00 * d21 - d01 * d20) / z; out[k] = np.array([1 - b - c, b, c]) @ datos[i[t[cara]]]
    return out
def _sombra(v, f, cuanto, rayos=40, lejos=.22):
    a = BVHTree.FromPolygons([Vector(x) for x in v], f); n = np.zeros_like(v)
    for c in f: q = v[c]; n[c] += np.cross(q[1] - q[0], q[2] - q[0])
    n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; r = np.random.default_rng(1).normal(size=(rayos, 3)); r /= np.linalg.norm(r, axis=1)[:, None]; s = np.ones(len(v))
    for i in range(len(v)):
        if cuanto[i] == 0: continue
        o = Vector(v[i] + n[i] * .003); t = 0
        for d in r:
            if d @ n[i] < 0: d = -d
            h = a.ray_cast(o, Vector(d), lejos)[3]; t += 0 if h is None else 1 - h / lejos
        s[i] = 1 - cuanto[i] * .62 * min(t / rayos * 1.5, 1)
    return s * (.93 + .1 * np.clip(n[:, 2], -1, 1))


def esqueleto(p, o):
    j = p.j; M = {"raiz": ("joint-pelvis", "joint-spine-3"), "abdomen": ("joint-spine-3", "joint-spine-2"), "torso": ("joint-spine-2", "joint-neck"), "cuello": ("joint-neck", "joint-head"), "cabeza": ("joint-head", "joint-head-2")}; padre = {"raiz": None, "abdomen": "raiz", "torso": "abdomen", "cuello": "torso", "cabeza": "cuello"}
    for s, l in (("D", "l"), ("I", "r")):
        M.update({f"hombro_{s}": (f"joint-{l}-clavicle", f"joint-{l}-shoulder"), f"brazo_{s}": (f"joint-{l}-shoulder", f"joint-{l}-elbow"), f"antebrazo_{s}": (f"joint-{l}-elbow", f"joint-{l}-hand"), f"mano_{s}": (f"joint-{l}-hand", f"joint-{l}-finger-3-1"), f"muslo_{s}": (f"joint-{l}-upper-leg", f"joint-{l}-knee"), f"pierna_{s}": (f"joint-{l}-knee", f"joint-{l}-ankle"), f"pie_{s}": (f"joint-{l}-ankle", f"joint-{l}-foot-1")})
        padre.update({f"hombro_{s}": "torso", f"brazo_{s}": f"hombro_{s}", f"antebrazo_{s}": f"brazo_{s}", f"mano_{s}": f"antebrazo_{s}", f"muslo_{s}": "raiz", f"pierna_{s}": f"muslo_{s}", f"pie_{s}": f"pierna_{s}"})
    ar = bpy.data.armatures.new("esqueleto"); e = bpy.data.objects.new("esqueleto", ar); bpy.context.scene.collection.objects.link(e); bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = e; e.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for h in NOMBRES: b = ar.edit_bones.new(h); b.head, b.tail = j[M[h][0]], j[M[h][1]]
    for h in NOMBRES: ar.edit_bones[h].parent = ar.edit_bones[padre[h]] if padre[h] else None
    bpy.ops.object.mode_set(mode="OBJECT"); o.parent = e; m = o.modifiers.new("esqueleto", "ARMATURE"); m.object = e; return e
