"""Paso 2: de la malla al personaje del juego.

Simplifica, despliega UV, pinta las mascaras del pelaje, arma el esqueleto,
crea las animaciones y exporta gato.blend y gato.glb.
Todo se piensa en cm con el gato mirando a +y; `P` lo pasa a metros y a -Y de
Blender, que en glTF/Godot/Unity queda mirando a +Z.
"""
import json, math, os, sys
import bpy, bmesh
import numpy as np
from mathutils import Vector
from scipy import ndimage

AQUI = os.path.dirname(os.path.abspath(__file__))
JUEGO = os.path.join(AQUI, "..", "..", "juego")
SALIDA = os.path.join(JUEGO, "personajes", "gato")
sys.path.insert(0, AQUI); import animaciones; from pose import LADO_OJO, LENGUA_ADENTRO, M      # M: las medidas de 1_malla.py
GRIS = "--gris" in sys.argv      # solo la forma, sin pelaje: para revisar antes de pintar
if GRIS: SALIDA = os.path.join(AQUI, "forma_v2"); os.makedirs(SALIDA, exist_ok=True)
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
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.uv.smart_project(angle_limit=math.radians(70), island_margin=.004, scale_to_bounds=False)
bpy.ops.object.mode_set(mode="OBJECT")
me.shade_smooth()
def gradiente(p, h=.07):
    g_ = np.stack([M.cuerpo((p + h * e).astype(np.float32)) - M.cuerpo((p - h * e).astype(np.float32)) for e in np.eye(3)], -1)
    return g_ / np.maximum(np.linalg.norm(g_, axis=1, keepdims=True), 1e-6)
pv = np.array([w.co for w in me.vertices]) * [-100, -100, 100]
for _ in range(3):                              # cada vertice vuelve a la superficie original
    n_ = gradiente(pv); paso = np.clip(M.cuerpo(pv.astype(np.float32)), -.06, .06)[:, None] * n_; paso[np.abs(pv[:, 0]) < 1e-3, 0] = 0
    pv = pv - np.where(pv[:, 2:3] < .15, 0, paso)
me.vertices.foreach_set("co", (pv * [-.01, -.01, .01]).ravel()); me.update()
tri_ = np.array([t.vertices for t in me.polygons]); np.savez(os.path.join(AQUI, "_final.npz"), v=pv.astype(np.float32), f=tri_)
NORMALES = gradiente(pv); NORMALES[pv[:, 2] < .05] = [0, 0, -1]
print("triangulos cuerpo", len(me.polygons))

# sombreado: usa la curvatura de la forma original y no la de los triangulos
real_ = np.array([w.normal for w in me.vertices]) * [-1, -1, 1]
NORMALES = np.where((np.sum(real_ * NORMALES, 1) > .35)[:, None], NORMALES, real_)
me.normals_split_custom_set_from_vertices((NORMALES * [-1, -1, 1]).tolist())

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
    c = M.a_cab(np.stack([ax, y, z], -1)).astype(np.float32); cy, cz, cx = c[:, 1], c[:, 2], c[:, 0]     # punto en medidas de la cabeza
    cab = suave(10.5, 14.5, y + (z - 24) * .5) * (z > 20)
    cola = suave(-15, -17, y) * suave(4.5, 6.5, z + .8 * (y < -20)) * (ax < 2.4) * (z > 4.8)
    pata = suave(13, 10.5, z) * (1 - cola); torso = np.clip(1 - cab - cola - pata, 0, 1)
    # --- pelo: hebras suaves en el sentido en que crece (dibujo animado, no foto)
    def hebra(q): return ruido(q) * .7 + ruido(q * 2.1 + 7) * .3
    h_t = hebra(np.stack([x * 4.5, y * .6, (z + .25 * y) * 4.5], -1)); h_p = hebra(np.stack([x * 4.5, y * 4.5, z * .6], -1))
    nz = p - M.de_cab((0, 18.6, 25.2)); r = np.linalg.norm(nz, axis=1) + 1e-3
    h_c = hebra(np.stack([nz[:, 0] / r * 22, nz[:, 2] / r * 22, r * .7], -1))
    pelo = np.clip((h_t * torso + h_p * (pata + cola) + h_c * cab - .5) * .9 + .5, 0, 1)
    ondas = ruido(p * .45, 3) - .5
    # --- rayas de atigrado (solo las usan los gatos atigrados)
    lomo = np.sin(y * 1.45 + ondas * 5 + ax * .25 + (z - 19) * .10)
    r_t = suave(.05, .75, lomo) * suave(13.5, 18, z) * (.55 + .45 * suave(17, 23, z))
    r_t = np.maximum(r_t, suave(1.15, .5, ax) * suave(21, 23.5, z) * (y < 10))
    r_p = suave(.25, .85, np.sin(z * 1.55 + ondas * 4)) * suave(1.8, 4, z); largo = -y + (22 - z) * .6
    r_c = np.maximum(suave(0, .6, np.sin(largo * 1.25 + ondas * 2)), suave(-27, -29, y))
    frente = suave(.15, .8, np.cos(cx * 2.75 + ondas * 1.2)) * suave(28.6, 29.8, cz) * (n[:, 1] > -.6)
    mejilla = suave(.35, .85, np.sin((cz - 26.5) * 2.1 + cx * .9 + ondas * 2)) * suave(3.4, 4.1, cx) * suave(28.8, 27.5, cz)
    rayas = np.clip(r_t * torso + r_p * pata + r_c * cola + np.maximum(frente, mejilla) * cab, 0, 1)
    # --- blanco, copiado del gato de la lamina: bigote, pecho que baja en punta, linea de panza y medias
    j = (pelo - .5) * .55 + ondas * .5
    bigote = suave(.16, -.06, M.elip(c, (.66, 17.75, 24.42), (.86, 1.25, .56)) + j * .12)
    ancho = np.interp(z, [10.8, 12.5, 14.5, 17, 19.5, 22, 23.4], [.5, 1.0, 1.7, 2.7, 3.2, 3.1, 2.6])
    pecho = suave(.25, -.25, ax - ancho + j) * suave(6.8, 8.4, y + j) * suave(10.4, 11.6, z) * suave(24.0, 23.3, cz + j * .5) * (n[:, 1] > -.35)
    panza = suave(-.35, -.7, n[:, 2] + j * .3) * suave(2.6, 1.9, ax + j) * (z > 10) * (z < 15) * (y < 6) * suave(-12, -10.5, y)
    media = np.where(y > -3, suave(3.1, 2.6, z + j), suave(5.9, 5.3, z + .25 * (y + 12) + j)) * (1 - cola)
    blanco = np.clip(np.max([bigote, pecho, panza, media], 0), 0, 1)
    # --- manchas (gata tricolor): ruido repartido parejo de 0 a 1
    m = ruido(p * .105 + 11.3, 3) + ruido(p * .27 + 3, 3) * .3 + (pelo - .5) * .05; manchas = np.argsort(np.argsort(m)) / len(m)
    # --- piel: nariz, interior de la oreja, almohadillas
    nariz = suave(.07, -.03, np.minimum(M.elip(c, (0, 18.62, 25.24), (.56, .50, .27)), M.elip(c, (0, 18.6, 24.98), (.27, .45, .22))))
    t, a, nn, medio, _ = M.oreja_plano(c)
    oreja = suave(.86, .66, np.abs(a) / np.maximum(medio, .05)) * suave(.10, .30, t) * suave(.97, .86, t) * (nn > 0) * (nn < .8) * (cz > 29)
    almoh = suave(-.8, -.95, n[:, 2]) * (z < .6)
    piel = np.clip(np.max([nariz, oreja * .9, almoh], 0), 0, 1)
    _, _, e, abre = M.ojo_plano(c); linea = suave(.17, .06, abre) * (e > .3) * (cy > 14.5)
    boca = suave(.075, .02, M.curva_boca(c)) * (cy > 16.3)
    # --- sombra propia, medida contra la forma original
    ao = np.zeros(len(p), np.float32)
    for hh, w in ((.7, .3), (1.8, .35), (4, .35)):
        for i in range(0, len(p), 200000):
            sl = slice(i, i + 200000); ao[sl] += w * np.clip(M.cuerpo((p[sl] + n[sl] * hh).astype(np.float32)) / hh, 0, 1)
    ao = .58 + .42 * ao; ao *= 1 - .85 * np.clip(np.maximum(linea, boca), 0, 1)
    # --- LUNA: copia de las fotos del gato de Nicolas. D es su lado derecho, I el izquierdo
    lx = np.where(x > 0, cx, -cx); q_ = np.stack([lx, cy, cz], -1).astype(np.float32); borde = (pelo - .5) * .10 + ondas * .10
    completa = M.elip(q_, (.74, 17.7, 24.46), (.92, 1.3, .58))                     # derecha: mancha completa
    media_m = M.elip(q_, (-.42, 18.0, 24.30), (.52, 1.1, .33))                     # izquierda: mas o menos la mitad
    bigote_l = suave(.10, -.04, np.minimum(completa, media_m) + borde)
    menton = (cy > 14.9) * (cz > 22.3) * (z > 21.5)                                # menton y mandibula negros
    ancho_l = np.interp(z, [10.6, 12.5, 14.5, 17, 19.5, 21.5, 23.4], [.7, 1.5, 2.4, 3.4, 4.0, 4.1, 3.7]); j_l = (pelo - .5) * .8 + ondas * .7
    pecho_l = suave(.3, -.3, ax - ancho_l + j_l) * suave(6.0, 7.8, y + j_l) * suave(10.2, 11.4, z) * suave(23.6, 22.9, cz + j_l * .4) * (n[:, 1] > -.5) * (1 - menton)
    # panza blanca que sube por el costado en un mechon redondeado, mas alto hacia la ingle
    alto_l = 11.9 + 2.3 * np.exp(-((y + 6.3) / 3.0) ** 2) + j_l * 1.1
    panza_l = suave(.35, -.35, z - alto_l) * (z > 10) * suave(2.6, .6, y + j_l) * suave(-10.8, -9.2, y + j_l) * (ax < 4.9) * suave(.55, .15, n[:, 2])
    media_l = np.where(y > -3, suave(2.9, 2.4, z + j_l * .6), suave(-9.35, -8.95, y + j_l * .25) * (z < 3)) * (1 - cola)   # atras, solo la punta de los dedos
    luna = np.clip(np.max([bigote_l, pecho_l, panza_l, media_l], 0), 0, 1)
    return np.stack([rayas, blanco, manchas, luna], -1), np.stack([pelo, piel, ao, nariz], -1)

if not GRIS:
  pos, nor, hay = hornea(); A, B = pinta(pos[hay], nor[hay])
def pinta_todo():
    global masc, det
    idx = ndimage.distance_transform_edt(~hay, return_distances=False, return_indices=True)
    def llena(c):
        t = np.zeros((TEX, TEX, c.shape[1]), np.float32); t[hay] = c; return t[idx[0], idx[1]]
    masc, det = llena(A), llena(B)
    from PIL import Image
    def guarda(a, n):
        os.makedirs(SALIDA, exist_ok=True)
        Image.fromarray((np.clip(a[::-1], 0, 1) * 255).astype(np.uint8)).save(os.path.join(SALIDA, n))
    guarda(masc[..., :3], "gato_mascaras.png"); guarda(masc[..., [0, 3, 2]], "gato_mascaras_luna.png")
    guarda(np.concatenate([det[..., :3], 1 - .9 * det[..., 3:]], -1), "gato_detalle.png")       # alfa: nariz (1 = nada)
    print("texturas listas")

    GATOS = json.load(open(os.path.join(JUEGO, "datos", "pelajes.json"), encoding="utf8"))
    def lin(h): c = np.array([int(h[i:i+2], 16) for i in (1, 3, 5)]) / 255; return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    def albedo(k):
        c = GATOS[k]; m = lambda a, b, t: a + (b - a) * t[..., None]
        r = m(np.broadcast_to(lin(c["base"]), masc[..., :3].shape), lin(c["rayas"]), masc[..., 0] * c["fuerza_rayas"])
        r = m(r, lin(c["mancha_a"]), suave(c["umbral_a"] - .015, c["umbral_a"] + .015, masc[..., 2]))
        r = m(r, lin(c["mancha_b"]), suave(c["umbral_b"] - .015, c["umbral_b"] + .015, masc[..., 2]))
        r = m(r, lin(c["blanco"]), masc[..., 3 if "luna" in c.get("mascaras", "") else 1] * c["fuerza_blanco"])
        r = r * (.82 + .36 * det[..., :1]); r = m(m(r, lin(c["piel"]), det[..., 1]), lin(c.get("nariz", c["piel"])), det[..., 3]) * det[..., 2:3]
        return np.where(r <= .0031308, r * 12.92, 1.055 * np.clip(r, 0, 1) ** (1 / 2.4) - .055)
    RENDERS = os.path.join(AQUI, "renders"); os.makedirs(RENDERS, exist_ok=True)
    for k in GATOS: Image.fromarray((np.clip(albedo(k)[::-1], 0, 1) * 255).astype(np.uint8)).save(os.path.join("/tmp", f"albedo_{k}.png"))

    # ojo: R = iris, G = pupila, B = brillos. El iris llena toda la abertura
    yy, xx = np.mgrid[-1:1:512j, -1:1:512j]; xx, yy = xx / .72, yy / .72; rr = np.hypot(xx, yy)
    global iris, pup, bri
    iris = (.62 + .50 * suave(.55, -.75, yy)) * (1 - .55 * suave(.80, 1.0, rr))          # mas claro abajo: mirada humeda
    pup = suave(1.04, .96, np.hypot(xx / .55, (yy - .02) / .66))
    bri = np.maximum(suave(1.08, .92, np.hypot((xx + .27) / .22, (yy - .36) / .24)), .75 * suave(1.1, .9, np.hypot((xx - .27) / .11, (yy + .34) / .11)))
    Image.fromarray((np.stack([iris * (1 - pup) * .8, pup, bri], -1)[::-1].clip(0, 1) * 255).astype(np.uint8)).save(os.path.join(SALIDA, "gato_ojo.png"))
    def ojo_color(k):
        o = (iris * (1 - pup))[..., None] * lin(GATOS[k]["ojos"]) * 1.15 + .004; o = o + (1 - o) * bri[..., None]
        o = np.where(o <= .0031308, o * 12.92, 1.055 * np.clip(o, 0, 1) ** (1 / 2.4) - .055)
        Image.fromarray((o[::-1].clip(0, 1) * 255).astype(np.uint8)).save(f"/tmp/ojo_{k}.png")
    for k in GATOS: ojo_color(k)

if not GRIS: pinta_todo()

def material(nombre, img=None, rug=.75, color=None):
    m = bpy.data.materials.new(nombre); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rug
    if img:
        t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(img); t.image.pack(); t.name = "albedo"
        m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    if color: b.inputs["Base Color"].default_value = (*color, 1)
    return m
if GRIS:                          # iris neutro, pupila ovalada y grande, un brillo
    from PIL import Image
    yy, xx = np.mgrid[-1:1:256j, -1:1:256j]; rr = np.hypot(xx, yy)
    iris = .72 - .22 * suave(.2, .7, rr); iris = iris * (1 - .8 * suave(.70, .80, rr))
    iris = iris * (1 - suave(1.06, .94, np.hypot(xx / .30, yy / .44))) + .02
    iris = np.maximum(iris, suave(1.15, .85, np.hypot((xx + .24) / .13, (yy - .30) / .15)))
    Image.fromarray((np.repeat(iris[::-1, :, None], 3, 2).clip(0, 1) * 255).astype(np.uint8)).save("/tmp/ojo_gris_forma.png")
me.materials.append(material("pelaje", None if GRIS else "/tmp/albedo_blanco_y_negro.png", .8, (.40, .40, .41) if GRIS else None))
me.materials.append(material("ojos", "/tmp/ojo_gris_forma.png" if GRIS else "/tmp/ojo_blanco_y_negro.png", .12))
me.materials.append(material("bigotes", None, .5, (.85, .83, .8)))

# ojos y bigotes, unidos a la misma malla
extra = []
for sx in (1, -1):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, radius=M.R_GLOBO * .01, location=P(sx * M.GLOBO[0], M.GLOBO[1], M.GLOBO[2]))
    o = bpy.context.object; bpy.ops.object.transform_apply(location=True)
    mir = Vector((-sx * .15, -.985, .02)).normalized(); lado = Vector((0, 0, 1)).cross(mir).normalized(); alto = mir.cross(lado)
    c = P(sx * M.GLOBO[0], M.GLOBO[1], M.GLOBO[2]); u = o.data.uv_layers[0].data
    for l in o.data.loops:
        q = (o.data.vertices[l.vertex_index].co - c) / (M.R_GLOBO * .01)
        a, b = q.dot(lado), q.dot(alto); f = 1.0 if q.dot(mir) > 0 else 1 / max(math.hypot(a, b), 1e-3)
        u[l.index].uv = (.5 + .499 * a * f, .5 + .499 * b * f)
    bm = bmesh.new(); bm.from_mesh(o.data)       # la mitad de atras del ojo nunca se ve
    bmesh.ops.delete(bm, geom=[f_ for f_ in bm.faces if (f_.calc_center_median() - c).dot(mir) < -.15 * M.R_GLOBO * .01], context="FACES"); bm.to_mesh(o.data); bm.free()
    extra.append((o, 1, "cabeza"))
vs, fs = [], []
PELOS = [((1.15, 18.05, 24.62), (1, .16, .22), 4.6), ((1.25, 17.95, 24.38), (1, .10, .03), 5.0), ((1.2, 17.85, 24.15), (1, .06, -.18), 4.4),
         ((1.45, 17.45, 28.75), (.30, .55, 1), 2.6), ((1.95, 17.15, 28.6), (.60, .50, 1), 2.4)]        # tres de cada lado y dos cejas
for sx in () if GRIS else (1, -1):
    for ini_, dir_, L in PELOS:
        ini = Vector(M.de_cab((sx * ini_[0], ini_[1], ini_[2])).tolist()); dirr = Vector((sx * dir_[0], dir_[1], dir_[2])).normalized(); k0 = len(vs)
        for s_ in range(6):
            t = s_ / 5; c = ini + dirr * L * t + Vector((0, -.6 * t * t, -.5 * t * t)); rad = .042 * (1 - t) + .008
            for q in range(3):
                w = q * 2.094; vs.append(P(c.x + math.sin(w) * rad * abs(dirr.z), c.y + math.cos(w) * rad, c.z + math.sin(w) * rad * abs(dirr.x)))
        for s_ in range(5):
            for q in range(3):
                a, b = k0 + s_ * 3 + q, k0 + s_ * 3 + (q + 1) % 3; fs.append((a, b, b + 3, a + 3))
bmz = bpy.data.meshes.new("big"); bmz.from_pydata(vs, [], fs); bmz.uv_layers.new(name=me.uv_layers[0].name)
big = bpy.data.objects.new("big", bmz); esc.collection.objects.link(big); extra.append((big, 2, "cabeza"))

# parpados: casquetes que esperan escondidos detras de la frente y bajan girando
ALTO_OJO = np.cross(LADO_OJO, M.MIRA)
co_ = np.array([w.co for w in me.vertices]) * [-100, -100, 100]
uv_frente = {}
for s_, sg in (("D", 1), ("I", -1)):
    cerca = int(np.argmin(np.linalg.norm(co_ - M.de_cab((sg * .8, 17.6, 29.4)), axis=1)))
    uv_frente[s_] = next(tuple(me.uv_layers[0].data[l.index].uv) for l in me.loops if l.vertex_index == cerca)
    vs, fs = [], []; NA, NL = 10, 10
    for i in range(NA + 1):
        th = math.radians(48 + 88 * i / NA)
        for k in range(NL + 1):
            la = math.radians(-58 + 116 * k / NL); d_ = (LADO_OJO * math.sin(la) + (M.MIRA * math.cos(th) + ALTO_OJO * math.sin(th)) * math.cos(la)) * (M.R_GLOBO + .06)
            q = np.array(M.GLOBO) + d_; vs.append(P(sg * q[0], q[1], q[2]))
    for i in range(NA):
        for k in range(NL):
            a = i * (NL + 1) + k; f_ = (a, a + 1, a + NL + 2, a + NL + 1); fs.append(f_ if sg < 0 else f_[::-1])
    mp = bpy.data.meshes.new("parpado"); mp.from_pydata(vs, [], fs); u_ = mp.uv_layers.new(name=me.uv_layers[0].name)
    for l in u_.data: l.uv = uv_frente[s_]
    op = bpy.data.objects.new("parpado", mp); esc.collection.objects.link(op); extra.append((op, 0, f"parpado_{s_}"))
    vs, fs = [], []; NL = 14                    # borde del parpado: cerrado dibuja una sonrisita
    for k in range(NL + 1):
        la = math.radians(-46 + 92 * k / NL); g_ = .075 * math.cos(math.radians(-80 + 160 * k / NL)) + .012; th = math.radians(48)
        for q_ in range(4):
            an = q_ * math.pi / 2; rr_ = M.R_GLOBO + .08 + g_ * math.cos(an); t2 = th + g_ * math.sin(an) / M.R_GLOBO
            q = np.array(M.GLOBO) + (LADO_OJO * math.sin(la) + (M.MIRA * math.cos(t2) + ALTO_OJO * math.sin(t2)) * math.cos(la)) * rr_; vs.append(P(sg * q[0], q[1], q[2]))
    for k in range(NL):
        for q_ in range(4): a, b = k * 4 + q_, k * 4 + (q_ + 1) % 4; fs.append((a, b, b + 4, a + 4))
    mb = bpy.data.meshes.new("borde"); mb.from_pydata(vs, [], fs); mb.uv_layers.new(name=me.uv_layers[0].name)
    ob_ = bpy.data.objects.new("borde", mb); esc.collection.objects.link(ob_); extra.append((ob_, 2, f"parpado_{s_}"))
# lengua: se modela afuera, apoyada sobre el menton, y se guarda dentro de la boca
def frente_cara(z_):
    ys = np.linspace(20, 14, 601, dtype=np.float32); d_ = M.cabeza(np.stack([np.zeros_like(ys), ys, np.full_like(ys, z_)], -1), False); return float(ys[np.argmax(d_ < 0)])
curso = [(frente_cara(24.12) - 1.1, 24.16), (frente_cara(24.12) - .1, 24.14)] + [(max(frente_cara(z_), 16.9) + g_, z_) for z_, g_ in ((24.0, .10), (23.84, .17), (23.66, .20), (23.48, .20), (23.33, .17))]
semi = [.44, .50, .55, .60, .59, .49, .24]; vs, fs = [], []; NS = 10
for i, ((y_, z_), w_) in enumerate(zip(curso, semi)):
    a, b = curso[max(i - 1, 0)], curso[min(i + 1, len(curso) - 1)]; tg = np.array([b[0] - a[0], b[1] - a[1]]); tg /= np.linalg.norm(tg); no_ = np.array([-tg[1], tg[0]])
    for k in range(NS):
        an = 2 * math.pi * k / NS; sx, sy = math.cos(an) * w_, math.sin(an) * (.11 if i < 6 else .06)
        surco = -.05 * math.exp(-(sx / .10) ** 2) * (math.sin(an) > 0) * (0 < i < 6)
        c_ = M.de_cab((sx, y_ + no_[0] * (sy + surco), z_ + no_[1] * (sy + surco))) + LENGUA_ADENTRO; vs.append(P(*[float(e) for e in c_]))
for i in range(len(curso) - 1):
    for k in range(NS): a, b = i * NS + k, i * NS + (k + 1) % NS; fs.append((a, b, b + NS, a + NS))
fs += [tuple(range(NS))[::-1], tuple(range((len(curso) - 1) * NS, len(curso) * NS))]
ml_ = bpy.data.meshes.new("lengua"); ml_.from_pydata(vs, [], fs); ml_.uv_layers.new(name=me.uv_layers[0].name)
bm = bmesh.new(); bm.from_mesh(ml_); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); bm.to_mesh(ml_); bm.free()
me.materials.append(material("lengua", None, .45, (.78, .22, .27)))
ol = bpy.data.objects.new("lengua", ml_); esc.collection.objects.link(ol); extra.append((ol, 3, "lengua"))
RAIZ_LENGUA = tuple(float(e) for e in M.de_cab((0, curso[1][0], curso[1][1])) + LENGUA_ADENTRO)

# ---------------------------------------------------------------- esqueleto
def lado(p, x): return (x * p[0], p[1], p[2])
H = {  # hueso: (padre, inicio, fin) en cm
 "raiz": (None, (0,-9.5,0), (0,-4.5,0)),
 "cadera": ("raiz", (0,-7.5,21.5), (0,-13.5,21)), "lomo": ("raiz", (0,-7.5,21.5), (0,0,21.5)),
 "pecho": ("lomo", (0,0,21.5), (0,7.5,20.5)), "cuello": ("pecho", (0,7.5,20.5), (0,11.4,25.2)),
 "cabeza": ("cuello", (0,11.4,25.6), (0,18.4,25.8)),
}
ant = "cadera"
for i, (a, b) in enumerate(zip(M.COLA[:-1], M.COLA[1:])):
    H[f"cola{i+1}"] = (ant, a[:3], b[:3]); ant = f"cola{i+1}"
for s_, x in (("D", 1), ("I", -1)):
    H.update({f"oreja_{s_}": ("cabeza", (x*2.95,14.0,30), (x*4.1,15.5,33.5)),
     f"escapula_{s_}": ("pecho", (x*2.3,6.2,23.4), lado(M.HOMBRO, x)), f"brazo_{s_}": (f"escapula_{s_}", lado(M.HOMBRO, x), lado(M.CODO, x)),
     f"antebrazo_{s_}": (f"brazo_{s_}", lado(M.CODO, x), lado(M.MUNECA, x)), f"mano_{s_}": (f"antebrazo_{s_}", lado(M.MUNECA, x), (x*2.6,10.2,.9)),
     f"muslo_{s_}": ("cadera", lado(M.CADERA, x), lado(M.RODILLA, x)), f"pierna_{s_}": (f"muslo_{s_}", lado(M.RODILLA, x), lado(M.TALON, x)),
     f"pie_{s_}": (f"pierna_{s_}", lado(M.TALON, x), lado(M.PIE, x)), f"dedos_{s_}": (f"pie_{s_}", lado(M.PIE, x), (x*3.0,-8.2,.8))})
for s_, x in (("D", 1), ("I", -1)): H[f"parpado_{s_}"] = ("cabeza", lado(M.GLOBO, x), (x * (M.GLOBO[0] + M.MIRA[0]), M.GLOBO[1] + float(M.MIRA[1]), M.GLOBO[2]))
H["lengua"] = ("cabeza", RAIZ_LENGUA, (0, RAIZ_LENGUA[1] + 1, RAIZ_LENGUA[2]))
arm = bpy.data.armatures.new("esqueleto"); esq = bpy.data.objects.new("esqueleto", arm); esc.collection.objects.link(esq)
bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = esq; esq.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
for n, (p, a, b) in H.items():
    e = arm.edit_bones.new(n); e.head, e.tail = P(*a), P(*b)
    if p: e.parent = arm.edit_bones[p]
arm.edit_bones["raiz"].use_deform = False
bpy.ops.object.mode_set(mode="OBJECT")
gato.select_set(True); bpy.context.view_layer.objects.active = esq
bpy.ops.object.parent_set(type="ARMATURE_NAME")
from scipy import sparse
def pesos():
    """Peso de cada hueso segun a que parte del cuerpo pertenece el punto (las mismas formas de 1_malla.py)."""
    p = (np.array([w.co for w in me.vertices]) * [-100, -100, 100]).astype(np.float32); q = p.copy(); q[:, 0] = np.abs(q[:, 0]); x, y, z = p.T
    W = {n: np.zeros(len(p)) for n in H}
    tronco = np.minimum(M.seccion(p, M.TORSO, 1), M.elip(p, (0, 9.0, 18.5), (3.5, 3.55, 4.5)))
    del_ = np.minimum(M.cono(q, M.HOMBRO, M.CODO, 2.8, 2.3, .82), M.pata_delantera(q) + 50 * (z > 13))
    tra_ = np.min([M.cono(q, (2.9, -11.4, 15.5), M.RODILLA, 3.35, 2.1, .74), M.cono(q, (2.9, -12.8, 14.5), (3.05, -13.5, 9.2), 2.0, 1.3, .75), M.pata_trasera(q) + 50 * (z > 11)], 0)
    lF = suave(-.9, 1.5, tronco - del_) * suave(19.5, 14.0, z) * (y > 1) * (1 - suave(24, 26, z))
    lH = suave(-2.0, 2.2, tronco - tra_) * suave(22.0, 15.5, z) * (y < -4) * np.where(z < 10.5, 1, suave(-4.0, -7.5, y))
    # cola
    pc = np.array(M.COLA)[:, :3]; mejor = np.full(len(p), 1e9); u = np.zeros(len(p))
    for k, (a, b) in enumerate(zip(pc[:-1], pc[1:])):
        t = np.clip((p - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1); dd = np.linalg.norm(p - a - t[:, None] * (b - a), axis=1); m = dd < mejor; mejor[m] = dd[m]; u[m] = (k + t)[m]
    lC = suave(.25, 1.0, u) * (y < -14.5) * (mejor < 2.6) * (1 - lH * (u < 1.2))
    lF, lH = lF * (1 - lC), lH * (1 - lC)
    for k in range(6): W[f"cola{k+1}"] += lC * np.clip(1 - np.abs(np.clip(u, .5, 5.5) - k - .5), 0, 1)
    # patas: reparto en cada articulacion sobre su plano bisector
    def corta(A, J, B, anc):
        n = M.normal(M.normal(M.v(*J) - M.v(*A)) + M.normal(M.v(*B) - M.v(*J))); return suave(-anc, anc, (q - M.v(*J)) @ n)
    c1, c2 = corta(M.HOMBRO, M.CODO, M.MUNECA, 1.9), corta(M.CODO, M.MUNECA, M.MANO, 1.0)
    h1, h2, h3 = corta(M.CADERA, M.RODILLA, M.TALON, 2.0), corta(M.RODILLA, M.TALON, M.PIE, 1.1), suave(-10.9, -9.6, y) * (z < 3.2)
    h1 = np.where(z < 7.2, 1, h1); h2 = np.where(z > 9.5, 0, h2)
    for s_, sg in (("D", 1), ("I", -1)):
        l_ = np.where(x * sg > 0, 1, 0); f, t = lF * l_, lH * l_
        W[f"brazo_{s_}"] += f * (1 - c1); W[f"antebrazo_{s_}"] += f * c1 * (1 - c2); W[f"mano_{s_}"] += f * c1 * c2
        W[f"muslo_{s_}"] += t * (1 - h1); W[f"pierna_{s_}"] += t * h1 * (1 - h2); W[f"pie_{s_}"] += t * h1 * h2 * (1 - h3); W[f"dedos_{s_}"] += t * h1 * h2 * h3
    # tronco, cuello y cabeza
    r_ = np.clip(1 - lF - lH - lC, 0, 1); eje = M.v(0, 3.9, 4.7); t = ((p - M.v(0, 7.5, 20.5)) @ eje) / (eje @ eje)
    n1, n2 = suave(-.25, .5, t), suave(.72, 1.25, t); n2 = np.maximum(n2, (y > 14.3) * (z > 22.2)); n1 = np.maximum(n1, n2)
    b1, b2 = suave(-11, -4, y), suave(-3.5, 4.5, y)
    W["cabeza"] += r_ * n2; W["cuello"] += r_ * n1 * (1 - n2); base = r_ * (1 - n1)
    esc_ = suave(3.4, .6, np.hypot(y - 6.8, (z - 20) * .7)) * suave(1.2, 3.0, np.abs(x)) * .75 * base
    for s_, sg in (("D", 1), ("I", -1)): W[f"escapula_{s_}"] += esc_ * (x * sg > 0)
    base = base - esc_; W["cadera"] += base * (1 - b1); W["lomo"] += base * b1 * (1 - b2); W["pecho"] += base * b1 * b2
    for s_, sg in (("D", 1), ("I", -1)):
        to_, ao_, no_, mo_, _ = M.oreja_plano(M.a_cab(q)); o = suave(.10, .55, to_) * (np.abs(no_) < 1.0) * (np.abs(ao_) < mo_ + .4) * (x * sg > 0) * W["cabeza"]; W[f"oreja_{s_}"] += o; W["cabeza"] = W["cabeza"] - o
    nom = list(W); A = np.stack([W[n] for n in nom], 1)
    e = np.array([k.vertices for k in me.edges]); nv = len(p); ad = sparse.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (nv, nv)); ad = (ad + ad.T).tocsr()
    ad = sparse.diags(1 / np.asarray(ad.sum(1)).ravel()) @ ad; cuerpo_ = ((y < 14) | (z < 22))[:, None]
    cadera_ = ((z > 8.5) & (((y < -4)) | ((y > 2) & (y < 11) & (z < 20))))[:, None]      # hombro y cadera: transicion ancha
    for k in range(16): A = np.where(cuerpo_ if k < 4 else cadera_, .5 * A + .5 * (ad @ A), A)
    A /= A.sum(1, keepdims=True)
    for k, n in enumerate(nom):
        g_ = gato.vertex_groups[n] if n in gato.vertex_groups else gato.vertex_groups.new(name=n)
        for i_ in np.nonzero(A[:, k] > .008)[0]: g_.add([int(i_)], float(A[i_, k]), "REPLACE")
pesos()
bpy.ops.object.select_all(action="DESELECT")
for o, mi, hueso_ in extra:
    for n in ("pelaje", "ojos", "bigotes", "lengua"): o.data.materials.append(bpy.data.materials[n])
    for p in o.data.polygons: p.material_index = mi; p.use_smooth = True
    o.data.uv_layers[0].name = me.uv_layers[0].name
    o.vertex_groups.new(name=hueso_).add(range(len(o.data.vertices)), 1, "REPLACE"); o.select_set(True)
gato.select_set(True); bpy.context.view_layer.objects.active = gato; bpy.ops.object.join()
bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False)

# ---------------------------------------------------------------- boca que se abre
import boca
boca.abrir(gato, esq)

# ---------------------------------------------------------------- animaciones
# Viven en animaciones.py: se rehacen sin volver a armar el gato.
animaciones.grabar_todo(esq, animaciones.ACCIONES + ([("pose_d", 2, animaciones.pose_d, False)] if GRIS else []))
animaciones.exportar(gato, os.path.join(SALIDA if GRIS else AQUI, "gato_gris.blend" if GRIS else "gato.blend"),
    os.path.join(SALIDA, "gato_gris.glb" if GRIS else "gato.glb"))
