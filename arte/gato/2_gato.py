"""Paso 2: de la malla al personaje del juego.

Simplifica, despliega UV, pinta las mascaras del pelaje, arma el esqueleto,
crea las animaciones y exporta gato.blend y gato.glb.
Todo se piensa en cm con el gato mirando a +y; `P` lo pasa a metros y a -Y de
Blender, que en glTF/Godot/Unity queda mirando a +Z.
"""
import importlib.util, json, math, os, sys
import bpy, bmesh
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from scipy import ndimage

AQUI = os.path.dirname(os.path.abspath(__file__))
JUEGO = os.path.join(AQUI, "..", "..", "juego")
SALIDA = os.path.join(JUEGO, "personajes", "gato")
spec = importlib.util.spec_from_file_location("malla", os.path.join(AQUI, "1_malla.py"))
M = importlib.util.module_from_spec(spec); spec.loader.exec_module(M)
TRIS = 12000
TEX = 2048
def P(x, y, z): return Vector((-x * .01, -y * .01, z * .01))

bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene
esc.render.fps = 30

# ---------------------------------------------------------------- malla
d = np.load(os.path.join(AQUI, "_malla.npz"))
me = bpy.data.meshes.new("gato")
me.from_pydata((d["v"] * [-.01, -.01, .01]).tolist(), [], d["f"].tolist())
gato = bpy.data.objects.new("gato", me); esc.collection.objects.link(gato)
bpy.context.view_layer.objects.active = gato; gato.select_set(True)
bm = bmesh.new(); bm.from_mesh(me)
restos, islas = set(bm.verts), []
while restos:                                   # solo la pieza principal
    pila = [restos.pop()]; isla = [pila[0]]
    while pila:
        for e in pila.pop().link_edges:
            for w in e.verts:
                if w in restos: restos.discard(w); pila.append(w); isla.append(w)
    islas.append(isla)
islas.sort(key=len)
for i in islas[:-1]: bmesh.ops.delete(bm, geom=i, context="VERTS")
bm.to_mesh(me); bm.free()
g = gato.vertex_groups.new(name="detalle")      # mas poligonos en cara y dedos
for w in me.vertices:
    y, z = -w.co.y * 100, w.co.z * 100
    peso = 1.0 if (y > 11 and z > 23.5) else (.5 if z < 3 else (.62 if y < -15.5 else .3))
    g.add([w.index], 1 - peso * .72, "REPLACE")
s = gato.modifiers.new("suave", "SMOOTH"); s.factor = .5; s.iterations = 4
bpy.ops.object.modifier_apply(modifier="suave")
dec = gato.modifiers.new("dec", "DECIMATE"); dec.ratio = TRIS / len(me.polygons)
dec.vertex_group = "detalle"; dec.vertex_group_factor = 1.0; dec.use_symmetry = True; dec.symmetry_axis = "X"
bpy.ops.object.modifier_apply(modifier="dec")
gato.vertex_groups.clear()
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.uv.smart_project(angle_limit=math.radians(70), island_margin=.004, scale_to_bounds=False)
bpy.ops.object.mode_set(mode="OBJECT")
me.shade_smooth()
print("triangulos cuerpo", len(me.polygons))

# ---------------------------------------------------------------- texturas
def hornea():
    me.calc_loop_triangles()
    uv = np.empty(len(me.loops) * 2, np.float32); me.uv_layers[0].data.foreach_get("uv", uv); uv = uv.reshape(-1, 2)
    co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3) * [-100, -100, 100]
    no = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("normal", no); no = no.reshape(-1, 3) * [-1, -1, 1]
    pos = np.zeros((TEX, TEX, 3), np.float32); nor = pos.copy(); hay = np.zeros((TEX, TEX), bool)
    for t in me.loop_triangles:
        a = uv[list(t.loops)] * TEX - .5; vi = list(t.vertices)
        lo = np.maximum(np.floor(a.min(0)).astype(int), 0); hi = np.minimum(np.ceil(a.max(0)).astype(int), TEX - 1)
        X, Y = np.meshgrid(np.arange(lo[0], hi[0] + 1), np.arange(lo[1], hi[1] + 1))
        den = (a[1,1]-a[2,1])*(a[0,0]-a[2,0]) + (a[2,0]-a[1,0])*(a[0,1]-a[2,1])
        if abs(den) < 1e-9: continue
        l0 = ((a[1,1]-a[2,1])*(X-a[2,0]) + (a[2,0]-a[1,0])*(Y-a[2,1])) / den
        l1 = ((a[2,1]-a[0,1])*(X-a[2,0]) + (a[0,0]-a[2,0])*(Y-a[2,1])) / den
        l = np.stack([l0, l1, 1 - l0 - l1], -1); ok = (l > -.02).all(-1)
        pos[Y[ok], X[ok]] = l[ok] @ co[vi]; nor[Y[ok], X[ok]] = l[ok] @ no[vi]; hay[Y[ok], X[ok]] = True
    return pos, nor / np.maximum(np.linalg.norm(nor, axis=-1, keepdims=True), 1e-6), hay

rng = np.random.default_rng(9)
VOL = rng.random((64, 64, 64)).astype(np.float32)
def ruido(c, orden=1): return ndimage.map_coordinates(VOL, np.moveaxis(c, -1, 0), order=orden, mode="grid-wrap")
def suave(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def pinta(p, n):
    x, y, z = p[:, 0], p[:, 1], p[:, 2]; ax = np.abs(x)
    cab = suave(10.5, 14.5, y + (z - 24) * .5) * (z > 20)
    cola = suave(-13.5, -15, y) * suave(4.5, 7, z) * (ax < 2.4)
    pata = suave(14.5, 11.5, z) * (1 - cola)
    torso = np.clip(1 - cab - cola - pata, 0, 1)
    # --- pelo: hebras alargadas en el sentido en que crece
    def hebra(c): return ruido(c) * .6 + ruido(c * 2.1 + 7) * .4
    h_t = hebra(np.stack([x * 7, y * .9, (z + .25 * y) * 7], -1)); h_p = hebra(np.stack([x * 7, y * 7, z * .9], -1))
    nz = p - M.v(0, 21.3, 27.7); r = np.linalg.norm(nz, axis=1) + 1e-3
    h_c = hebra(np.stack([nz[:, 0] / r * 34, nz[:, 2] / r * 34, r * 1.1], -1))
    pelo = h_t * torso + h_p * (pata + cola) + h_c * cab
    pelo = np.clip((pelo - .5) * 1.7 + .5, 0, 1)
    ondas = ruido(p * .45, 3) - .5
    # --- rayas de atigrado
    lomo = np.sin(y * 1.45 + ondas * 5 + ax * .25 + (z - 19) * .10)
    r_t = suave(.05, .75, lomo) * suave(13.5, 18, z) * (.55 + .45 * suave(17, 23, z))
    r_t = np.maximum(r_t, suave(1.15, .5, ax) * suave(21, 23.5, z) * (y < 12))
    r_p = suave(.25, .85, np.sin(z * 1.55 + ondas * 4)) * suave(1.8, 4, z)
    largo = -y + (22 - z) * .6
    r_c = np.maximum(suave(0, .6, np.sin(largo * 1.25 + ondas * 2)), suave(-29, -31, y))
    frente = suave(.15, .8, np.cos(x * 2.75 + ondas * 1.2)) * suave(29.6, 30.8, z) * (n[:, 1] > -.6)
    mejilla = suave(.35, .85, np.sin((z - 27.5) * 2.1 + ax * .9 + ondas * 2)) * suave(2.7, 3.7, ax) * suave(31, 29.5, z)
    r_h = np.maximum(frente, mejilla)
    rayas = np.clip(r_t * torso + r_p * pata + r_c * cola + r_h * cab, 0, 1)
    rayas = np.clip(rayas + (pelo - .5) * .5 * (rayas > .04), 0, 1)
    # --- zonas blancas: hocico, pecho, panza y medias
    j = (pelo - .5) * 1.2 + ondas * 2.2
    hocico = suave(1.0, .2, M.elip(p, (0, 20.0, 26.0), (2.3, 2.6, 1.9)) + j * .25)
    pecho = suave(3.6, 2.6, ax + j * .6) * suave(8.6, 10.2, y + j * .4) * suave(13, 15, z) * suave(27, 25, z + j * .3)
    panza = suave(-.45, -.8, n[:, 2] + j * .12) * (z > 11) * (z < 26) * (1 - cola)
    media = suave(4.6, 3.4, z + j * .5) * (1 - cola)
    blanco = np.clip(np.max([hocico, pecho, panza, media], 0), 0, 1)
    # --- manchas (gata tricolor): ruido repartido parejo de 0 a 1
    m = ruido(p * .105 + 11.3, 3) + ruido(p * .27 + 3, 3) * .3 + (pelo - .5) * .05
    manchas = np.argsort(np.argsort(m)) / len(m)
    # --- piel: nariz, oreja por dentro, almohadillas; linea oscura de ojos y boca
    nariz = suave(.22, .02, M.elip(p, (0, 21.4, 27.8), (.75, .55, .5)))
    og = np.stack([ax, y, z], -1) - M.v(2.75, 15.5, 30.6)
    oreja = suave(.35, .75, n @ M.normal(M.v(0, .86, .1)) + np.abs(n[:, 0]) * .1) * suave(31.4, 32.8, z) * suave(.80, .45, np.abs(ax - 3.35 - (z - 33) * .25) / (2.1 * np.clip(1 - (z - 30.6) / 4.8, .02, 1) ** .72))
    almoh = suave(-.8, -.95, n[:, 2]) * (z < .8)
    piel = np.clip(np.max([nariz, oreja * .85, almoh], 0), 0, 1)
    ojo = np.linalg.norm(np.stack([ax, y, z], -1) - M.v(*M.OJO), axis=1)
    linea = suave(1.56, 1.40, ojo)
    boca = suave(.13, .04, np.abs(z - 26.35 + .16 * ax + .0)) * (y > 18.9) * (ax < 1.9) * (z < 27)
    filtro = suave(.1, .03, ax) * (y > 20.6) * (z > 26.2) * (z < 27.4)
    # --- sombra propia, medida contra la forma original
    ao = np.zeros(len(p), np.float32)
    for hh, w in ((.7, .3), (1.8, .35), (4, .35)):
        for i in range(0, len(p), 200000):
            sl = slice(i, i + 200000)
            ao[sl] += w * np.clip(M.cuerpo((p[sl] + n[sl] * hh).astype(np.float32)) / hh, 0, 1)
    ao = .45 + .55 * ao
    ao *= 1 - .85 * np.clip(np.max([linea, boca, filtro], 0), 0, 1)
    return np.stack([rayas, blanco, manchas], -1), np.stack([pelo, piel, ao], -1)

pos, nor, hay = hornea()
A, B = pinta(pos[hay], nor[hay])
idx = ndimage.distance_transform_edt(~hay, return_distances=False, return_indices=True)
def llena(c):
    t = np.zeros((TEX, TEX, 3), np.float32); t[hay] = c; return t[idx[0], idx[1]]
masc, det = llena(A), llena(B)
from PIL import Image
def guarda(a, n):
    os.makedirs(SALIDA, exist_ok=True)
    Image.fromarray((np.clip(a[::-1], 0, 1) * 255).astype(np.uint8)).save(os.path.join(SALIDA, n))
guarda(masc, "gato_mascaras.png"); guarda(det, "gato_detalle.png")
print("texturas listas")

GATOS = json.load(open(os.path.join(JUEGO, "datos", "gatos.json"), encoding="utf8"))
def lin(h): c = np.array([int(h[i:i+2], 16) for i in (1, 3, 5)]) / 255; return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
def albedo(k):
    c = GATOS[k]; m = lambda a, b, t: a + (b - a) * t[..., None]
    r = m(np.broadcast_to(lin(c["base"]), masc.shape), lin(c["rayas"]), masc[..., 0] * c["fuerza_rayas"])
    r = m(r, lin(c["mancha_a"]), suave(c["umbral_a"] - .015, c["umbral_a"] + .015, masc[..., 2]))
    r = m(r, lin(c["mancha_b"]), suave(c["umbral_b"] - .015, c["umbral_b"] + .015, masc[..., 2]))
    r = m(r, lin(c["blanco"]), masc[..., 1] * c["fuerza_blanco"])
    r = r * (.62 + .76 * det[..., :1]); r = m(r, lin(c["piel"]), det[..., 1]) * det[..., 2:]
    return np.where(r <= .0031308, r * 12.92, 1.055 * np.clip(r, 0, 1) ** (1 / 2.4) - .055)
RENDERS = os.path.join(AQUI, "renders"); os.makedirs(RENDERS, exist_ok=True)
for k in GATOS: Image.fromarray((np.clip(albedo(k)[::-1], 0, 1) * 255).astype(np.uint8)).save(os.path.join("/tmp", f"albedo_{k}.png"))

# ojo: R = brillo del iris, G = pupila
yy, xx = np.mgrid[-1:1:256j, -1:1:256j]; rr = np.hypot(xx, yy); an = np.arctan2(yy, xx)
iris = (.62 + .38 * suave(.05, .6, rr)) * (.9 + .1 * np.sin(an * 37 + np.sin(an * 11) * 3)) * (1 - .8 * suave(.66, .82, rr))
pup = suave(1.12, .95, np.hypot(xx / .20, yy / .60))
Image.fromarray((np.stack([iris * (1 - pup), pup, iris * 0], -1)[::-1].clip(0, 1) * 255).astype(np.uint8)).save(os.path.join(SALIDA, "gato_ojo.png"))
def ojo_color(k):
    o = (iris * (1 - pup))[..., None] * lin(GATOS[k]["ojos"]) * 1.25 + .002
    o = np.where(o <= .0031308, o * 12.92, 1.055 * np.clip(o, 0, 1) ** (1 / 2.4) - .055)
    Image.fromarray((o[::-1].clip(0, 1) * 255).astype(np.uint8)).save(f"/tmp/ojo_{k}.png")
for k in GATOS: ojo_color(k)

def material(nombre, img=None, rug=.75, color=None):
    m = bpy.data.materials.new(nombre); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rug
    if img:
        t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(img); t.image.pack(); t.name = "albedo"
        m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    if color: b.inputs["Base Color"].default_value = (*color, 1)
    return m
me.materials.append(material("pelaje", "/tmp/albedo_naranja.png", .8))
me.materials.append(material("ojos", "/tmp/ojo_naranja.png", .08))
me.materials.append(material("bigotes", None, .5, (.85, .83, .8)))

# ojos y bigotes, unidos a la misma malla
extra = []
for sx in (1, -1):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=M.R_OJO * .01, location=P(sx * M.OJO[0], M.OJO[1], M.OJO[2]))
    o = bpy.context.object; bpy.ops.object.transform_apply(location=True)
    mir = Vector((-sx * .20, -.97, .04)).normalized(); lado = Vector((0, 0, 1)).cross(mir).normalized(); alto = mir.cross(lado)
    c = P(sx * M.OJO[0], M.OJO[1], M.OJO[2]); u = o.data.uv_layers[0].data
    for l in o.data.loops:
        q = (o.data.vertices[l.vertex_index].co - c) / (M.R_OJO * .01)
        a, b = q.dot(lado), q.dot(alto); f = 1.0 if q.dot(mir) > 0 else 1 / max(math.hypot(a, b), 1e-3)
        u[l.index].uv = (.5 + .499 * a * f, .5 + .499 * b * f)
    extra.append((o, 1))
vs, fs = [], []
for sx in (1, -1):
    for i in range(6):
        fila, col = i % 2, i // 2
        ini = Vector((sx * (1.25 + .35 * col), 20.55 - .45 * col, 26.95 - .5 * fila))
        dirr = Vector((sx * 1.0, .10 - .32 * col, .16 - .20 * fila)).normalized(); L = 5.6 + .5 * col
        k0 = len(vs)
        for s_ in range(5):
            t = s_ / 4; c = ini + dirr * L * t + Vector((0, -.5 * t * t, -.9 * t * t)); rad = .035 * (1 - t) + .006
            for q in range(3):
                w = q * 2.094; vs.append(P(c.x, c.y + math.cos(w) * rad, c.z + math.sin(w) * rad))
        for s_ in range(4):
            for q in range(3):
                a, b = k0 + s_ * 3 + q, k0 + s_ * 3 + (q + 1) % 3; fs.append((a, b, b + 3, a + 3))
bmz = bpy.data.meshes.new("big"); bmz.from_pydata(vs, [], fs); bmz.uv_layers.new(name=me.uv_layers[0].name)
big = bpy.data.objects.new("big", bmz); esc.collection.objects.link(big); extra.append((big, 2))

# ---------------------------------------------------------------- esqueleto
H = {  # hueso: (padre, inicio, fin) en cm
 "raiz": (None, (0,-9.5,0), (0,-4.5,0)),
 "cadera": ("raiz", (0,-7.5,21), (0,-12.6,22)), "lomo": ("raiz", (0,-7.5,21), (0,0,21)),
 "pecho": ("lomo", (0,0,21), (0,8,21)), "cuello": ("pecho", (0,8,21.2), (0,13.2,26.2)),
 "cabeza": ("cuello", (0,13.2,26.6), (0,20.6,28.2)),
}
ant = "cadera"
for i, (a, b) in enumerate(zip(M.COLA[:-1], M.COLA[1:])):
    H[f"cola{i+1}"] = (ant, a[:3], b[:3]); ant = f"cola{i+1}"
for s_, x in (("D", 1), ("I", -1)):
    H.update({f"oreja_{s_}": ("cabeza", (x*2.75,15.5,31.2), (x*4.1,15.1,35)),
     f"escapula_{s_}": ("pecho", (x*2.1,6.2,24), (x*2.9,7,18.5)), f"brazo_{s_}": (f"escapula_{s_}", (x*2.9,7,18.5), (x*3.1,4.9,12.6)),
     f"antebrazo_{s_}": (f"brazo_{s_}", (x*3.1,4.9,12.6), (x*2.85,6.2,4.4)), f"mano_{s_}": (f"antebrazo_{s_}", (x*2.85,6.2,4.4), (x*2.85,9.2,.9)),
     f"muslo_{s_}": ("cadera", (x*2.8,-9.8,18.8), (x*3.5,-6.8,12.4)), f"pierna_{s_}": (f"muslo_{s_}", (x*3.5,-6.8,12.4), (x*3.2,-13.2,7.5)),
     f"pie_{s_}": (f"pierna_{s_}", (x*3.2,-13.2,7.5), (x*3.2,-10.9,1.5)), f"dedos_{s_}": (f"pie_{s_}", (x*3.2,-10.9,1.5), (x*3.2,-8,.8))})
arm = bpy.data.armatures.new("esqueleto"); esq = bpy.data.objects.new("esqueleto", arm); esc.collection.objects.link(esq)
bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = esq; esq.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
for n, (p, a, b) in H.items():
    e = arm.edit_bones.new(n); e.head, e.tail = P(*a), P(*b)
    if p: e.parent = arm.edit_bones[p]
arm.edit_bones["raiz"].use_deform = False
bpy.ops.object.mode_set(mode="OBJECT")
gato.select_set(True); bpy.context.view_layer.objects.active = esq
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
sin = [w.index for w in me.vertices if not w.groups]
print("vertices sin peso:", len(sin), "de", len(me.vertices))
nombres = {g_.index: g_.name for g_ in gato.vertex_groups}
# la cara es rigida: todo el craneo va con la cabeza
for w in me.vertices:
    y, z = -w.co.y * 100, w.co.z * 100
    if y > 16.5 and z > 23.8 or w.index in set(sin):
        for g_ in list(w.groups): gato.vertex_groups[g_.group].remove([w.index])
        gato.vertex_groups["cabeza"].add([w.index], 1, "REPLACE")
bpy.ops.object.select_all(action="DESELECT")
for o, mi in extra:
    for n in ("pelaje", "ojos", "bigotes"): o.data.materials.append(bpy.data.materials[n])
    for p in o.data.polygons: p.material_index = mi; p.use_smooth = True
    o.data.uv_layers[0].name = me.uv_layers[0].name
    o.vertex_groups.new(name="cabeza").add(range(len(o.data.vertices)), 1, "REPLACE"); o.select_set(True)
gato.select_set(True); bpy.context.view_layer.objects.active = gato; bpy.ops.object.join()
bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False)

# ---------------------------------------------------------------- animaciones
def RX(a): return np.array([[1,0,0],[0,math.cos(a),-math.sin(a)],[0,math.sin(a),math.cos(a)]])
def RY(a): return np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]])
def RZ(a): return np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]])
G = math.radians; TAU = math.tau
ini = {n: np.array(h[1], float) for n, h in H.items()}
GIRO = np.diag([-1., -1., 1.])

class Pose:
    """Rotaciones locales en grados (cabeceo, rolido, guiñada); patas por punto de apoyo."""
    def __init__(s): s.t = np.zeros(3); s.r = {}; s.D = {}; s.p = {}
    def rot(s, n, x=0, y=0, z=0): s.r[n] = RZ(G(z)) @ RY(G(y)) @ RX(G(x))
    def calc(s, n):
        if n in s.D: return
        pa = H[n][0]
        if pa is None: s.D[n] = s.r.get(n, np.eye(3)); s.p[n] = ini[n] + s.t; return
        s.calc(pa); s.p[n] = s.p[pa] + s.D[pa] @ (ini[n] - ini[pa]); s.D[n] = s.D[pa] @ s.r.get(n, np.eye(3))
    def pata(s, huesos, apoyo0, apoyo, fi, codo):
        a, b, c = huesos; s.calc(a); S = s.p[a][1:]
        L1, L2 = np.linalg.norm((ini[b]-ini[a])[1:]), np.linalg.norm((ini[c]-ini[b])[1:])
        for _ in range(40):
            T = np.array(apoyo) + (RX(G(fi)) @ (ini[c] - np.array(apoyo0)))[1:]; dd = np.linalg.norm(T - S)
            if dd < (L1 + L2) * .995: break
            fi -= 2
        dd = min(max(dd, abs(L1-L2)+.2), (L1+L2)*.998); u = (T - S) / np.linalg.norm(T - S)
        ca = (L1*L1 + dd*dd - L2*L2) / (2*L1*dd); h_ = math.sqrt(max(0, 1-ca*ca)) * L1
        J = S + u*ca*L1 + codo * h_ * np.array([-u[1], u[0]]); T = S + u*dd
        def ang(v1, v0): return math.atan2(v1[1], v1[0]) - math.atan2(v0[1], v0[0])
        W = {b: RX(ang(T-J, (ini[c]-ini[b])[1:])), a: RX(ang(J-S, (ini[b]-ini[a])[1:])), c: RX(G(fi))}
        for n in (a, b, c):
            pa = H[n][0]; s.calc(pa); s.r[n] = s.D[pa].T @ W[n]; s.D.pop(n, None); s.p.pop(n, None); s.calc(n)
        return fi
    def mundo(s, n, x=0, y=0, z=0, parte=1.0):
        """Mantiene un hueso orientado al mundo aunque el cuerpo se mueva."""
        pa = H[n][0]; s.calc(pa); q = Matrix(s.D[pa]).to_quaternion()
        s.r[n] = np.array(Quaternion().slerp(q.inverted(), parte).to_matrix()) @ (RZ(G(z)) @ RY(G(y)) @ RX(G(x)))

for b in esq.pose.bones: b.rotation_mode = "QUATERNION"
def graba(nombre, n, f, ciclo=True):
    act = bpy.data.actions.new(nombre); act.use_fake_user = True
    esq.animation_data_create(); esq.animation_data.action = act; prev = {}
    for k in range(n + 1):
        po = f((k % n if ciclo else k) / n)
        for b in esq.pose.bones:
            R0 = np.array(b.bone.matrix_local.to_3x3()); L = GIRO @ po.r.get(b.name, np.eye(3)) @ GIRO
            q = Matrix(R0.T @ L @ R0).to_quaternion()
            if b.name in prev and q.dot(prev[b.name]) < 0: q.negate()
            prev[b.name] = q.copy(); b.rotation_quaternion = q; b.keyframe_insert("rotation_quaternion", frame=k)
            if b.name == "raiz":
                b.location = Vector(R0.T @ (GIRO @ po.t * .01)); b.keyframe_insert("location", frame=k)
    return act

DEL = lambda s_: (f"brazo_{s_}", f"antebrazo_{s_}", f"mano_{s_}")
TRA = lambda s_: (f"muslo_{s_}", f"pierna_{s_}", f"pie_{s_}")
A_D, A_T = (2.85, 7.6, .6), (3.2, -10.4, 1.2)
def apoya(po, s_, del_=True, dy=0, dz=0, fi=0):
    x = 1 if s_ == "D" else -1; a0 = A_D if del_ else A_T; a0 = (x*a0[0], a0[1], a0[2])
    f = po.pata(DEL(s_) if del_ else TRA(s_), a0, (a0[1] + dy, a0[2] + dz), fi, -1 if del_ else 1)
    if not del_: po.rot(f"dedos_{s_}", -f * (.85 if dz < .3 else .4))
def cola(po, t, base=0, amp=6, lat=8, v=1):
    for i in range(1, 7): po.rot(f"cola{i}", base * (1.0 if i < 3 else .4) + amp * math.sin(TAU*(t*v) - i*.7) * .5, 0, lat * math.sin(TAU*(t*v) - i*.8) * (.4 + i*.15))

def quieto(t):
    po = Pose(); r = math.sin(TAU*t); po.t[2] = -.25 + .12*r
    po.rot("pecho", .8*r); po.rot("cuello", 1.2*math.sin(TAU*t+.6)); po.mundo("cabeza", 0, 0, 7*math.sin(TAU*t) , .8)
    po.rot("oreja_D", 0, 0, 14*max(0, math.sin(TAU*2*t))**8); po.rot("oreja_I", 0, 0, -12*max(0, math.sin(TAU*2*t+2))**8)
    for s_ in "DI": apoya(po, s_); apoya(po, s_, False)
    cola(po, t, 0, 4, 12); return po

def zancada(fase, amp, apoyo, alto, dobla):
    fase %= 1
    if fase < apoyo: return amp * (1 - 2*fase/apoyo), 0., -8*max(0, fase/apoyo - .6)/.4
    u = (fase - apoyo) / (1 - apoyo); e = u*u*(3-2*u)
    return amp * (2*e - 1), alto * math.sin(math.pi*u) ** .8, -8 - dobla * math.sin(math.pi*min(1, u*1.15)) * (1-u*.4) if u < .87 else -8*(1-u)/.13

def caminar(t):
    po = Pose(); po.t[2] = -.9 + .3*math.cos(TAU*2*t)
    po.rot("cadera", 0, 2.5*math.sin(TAU*t), 4*math.cos(TAU*t)); po.rot("pecho", 0, -2*math.sin(TAU*t+.8), -4*math.cos(TAU*t+.8))
    po.rot("cuello", -7 + 1.5*math.sin(TAU*2*t)); po.mundo("cabeza", 0, 0, 0, .9)
    for s_, ft, fd in (("I", 0, .25), ("D", .5, .75)):
        dy, dz, fi = zancada(t + fd, 5.6, .62, 2.3, 48); po.rot(f"escapula_{s_}", 2.4*dy); apoya(po, s_, True, dy, dz, fi)
        dy, dz, fi = zancada(t + ft, 5.6, .62, 1.9, 30); apoya(po, s_, False, dy, dz, fi)
    cola(po, t, 9, 3, 7); return po

def correr(t):
    po = Pose(); c = math.cos(TAU*t); po.t[2] = -1.3 + 1.0*math.sin(TAU*t*1 + 2.2)
    po.rot("raiz", 3*math.sin(TAU*t + .4)); po.rot("cadera", -13*c - 3); po.rot("lomo", 7*c - 2); po.rot("pecho", 9*c - 2)
    po.rot("cuello", -16 - 5*c); po.mundo("cabeza", 2, 0, 0, .9)
    for s_, ft, fd in (("I", 0, .52), ("D", .10, .64)):
        dy, dz, fi = zancada(t + fd, 9.5, .34, 4.2, 65); po.rot(f"escapula_{s_}", 2.1*dy); apoya(po, s_, True, dy + .8, dz, fi)
        dy, dz, fi = zancada(t + ft, 9.5, .34, 3.4, 42); apoya(po, s_, False, dy + 1.5, dz, fi)
    for o in "DI": po.rot(f"oreja_{o}", -14)
    cola(po, t, -14, 7, 3); return po

def curva(t, *kv):
    ks = kv[::2]; vs_ = kv[1::2]
    for i in range(len(ks) - 1):
        if t <= ks[i+1]: u = (t-ks[i])/(ks[i+1]-ks[i]); u = u*u*(3-2*u); return vs_[i] + (vs_[i+1]-vs_[i])*u
    return vs_[-1]

def saltar(t):
    """El desplazamiento lo pone el juego: aca solo cambia la postura."""
    po = Pose(); po.t[2] = curva(t, 0,-.25, .18,-5, .32,1.5, .6,.5, .82,-4, 1,-.25)
    po.rot("raiz", curva(t, 0,0, .18,-3, .34,20, .6,2, .75,-10, 1,0))
    po.rot("lomo", curva(t, 0,0, .18,-6, .34,5, .6,-8, 1,0)); po.rot("cuello", curva(t, 0,0, .18,-8, .34,-12, .75,6, 1,0)); po.mundo("cabeza", 0, 0, 0, .85)
    aire = curva(t, 0,0, .24,0, .38,1, .70,1, .80,0, 1,0); est = curva(t, 0,0, .22,0, .34,1, .55,.1, .8,0, 1,0)
    for s_ in "DI":
        apoya(po, s_, True, aire*3.5, aire*(5 + po.t[2]) , -aire*38); apoya(po, s_, False, -est*8 + aire*2.5*(1-est), aire*(3.2 + po.t[2])*(1-est*.7), -est*55 - aire*15)
    cola(po, t, curva(t, 0,0, .3,-20, .7,-6, 1,0), 0, 0); return po

def zarpazo(t):
    po = Pose(); g_ = curva(t, 0,0, .30,1, .72,.8, 1,0); golpe = curva(t, 0,0, .32,-1, .50,1, .7,.5, 1,0)
    po.t[:] = (-.9*g_, -1.0*g_, -1.0*g_); po.rot("lomo", 4*g_, 3*g_, 0); po.rot("pecho", 3*g_, -3*g_, 5*golpe*g_)
    po.rot("cuello", -2*g_, 0, 6*golpe*g_); po.mundo("cabeza", -9*g_, 0, 5*golpe*g_, .8)
    for s_ in "DI": apoya(po, s_, False)
    apoya(po, "I"); po.rot("escapula_D", 14*g_)
    apoya(po, "D", True, (4.6 + 2.6*golpe)*g_, (9.5 - 3.2*max(0, golpe))*g_, (18 + 42*golpe)*g_ if golpe > -2 else 0)
    cola(po, t, -6*g_, 5, 14, 2); return po

ACC = [("quieto", 90, quieto, True), ("caminar", 21, caminar, True), ("correr", 13, correr, True), ("saltar", 24, saltar, False), ("zarpazo", 21, zarpazo, False)]
for a in ACC: graba(*a)
esq.animation_data.action = bpy.data.actions["quieto"]
tris = sum(len(p.vertices) - 2 for p in gato.data.polygons)
json.dump({"triangulos": tris, "huesos": len(H), "animaciones": {n: round(k/30, 3) for n, k, *_ in ACC},
  "velocidad_cm_s": {"caminar": round(2*5.6/(.62*21/30), 1), "correr": round(2*9.5/(.34*13/30), 1)}}, open(os.path.join(SALIDA, "gato_info.json"), "w"), indent=2)
print("total triangulos", tris, "huesos", len(H))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(AQUI, "gato.blend"), compress=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(SALIDA, "gato.glb"), export_format="GLB", export_animation_mode="ACTIONS",
    export_image_format="JPEG", export_jpeg_quality=88, export_force_sampling=False, export_yup=True)
