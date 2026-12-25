"""La mesa de trabajo del barrio. Se piensa parado frente a una pared: u hacia la derecha, v hacia arriba y w hacia afuera,
en metros. Guarda a la vez lo que se ve, lo que se choca y lo que se trepa, para que nunca digan cosas distintas."""
import json, math, os
import bpy, bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
AQUI = os.path.dirname(os.path.abspath(__file__)); CARTELES = json.load(open(os.path.join(AQUI, "carteles.json")))
PARED, VIDRIO, LUZ, CARTEL, PAPEL, SUELO = range(6)      # pintado, brillante, prendido, cartel prendido, cartel sin luz
NOMBRES = ("pintado", "vidrio", "luz", "cartel", "papel", "suelo")
A_BLENDER = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
HUNDIDO = .06
MADERA, ENREDADERA, REJA, TUBO, PERSIANA = range(5)


def lineal(t): return tuple(((v / 12.92) if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in (int(t[i:i + 2], 16) / 255 for i in (0, 2, 4)))
def tono(t, k): c = [int(t[i:i + 2], 16) for i in (0, 2, 4)]; return "".join(f"{max(0, min(255, round(v * k if k <= 1 else v + (255 - v) * (k - 1)))):02x}" for v in c)

def hundir(y): return -HUNDIDO if abs(y) < .001 else y


class Obra:
    def __init__(s): s.trozos, s.m, s.trozo, s.solidos, s.rampas, s.trepables, s.focos, s.marcas = {}, Matrix.Identity(4), "calle", {}, [], [], [], {}
    # ---- donde estoy parado
    def en(s, trozo): s.trozo = trozo; return s
    def frente(s, x, z, mira=0, y=0): s.m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(mira), 4, "Y"); s.mira = mira; return s
    def mundo(s, u, v, w): return s.m @ Vector((u, v, w))
    def _bm(s):
        if s.trozo not in s.trozos: b = bmesh.new(); s.trozos[s.trozo] = (b, b.loops.layers.float_color.new("Color"), b.loops.layers.uv.new("UV"), b.faces.layers.int.new("mat"))
        return s.trozos[s.trozo]
    def _cara(s, puntos, color, mat, uv=None, crudo=False):
        b, col, tex, m = s._bm(); f = b.faces.new([b.verts.new(p if crudo else s.m @ Vector(p)) for p in puntos]); f[m] = mat; colores = color if isinstance(color, list) else [color] * len(puntos)
        for i, l in enumerate(f.loops): l[col] = (*lineal(colores[i]), 0.); l[tex].uv = uv[i] if uv else (0, 0)
        return f
    # ---- lo que se ve
    def panel(s, u0, v0, u1, v1, w, color, mat=PARED, arriba=None): s._cara([(u0, v0, w), (u1, v0, w), (u1, v1, w), (u0, v1, w)], [color, color, arriba or color, arriba or color], mat)
    def caja(s, u, v, w, du, dv, dw, color, mat=PARED, solido=None, atras=False, giro=None):
        """Centro y medida. solido: "tapa" si frena la camara, "chico" si solo se choca, "vidrio" o "calado" si ademas se ve a traves. giro: grados alrededor de w."""
        r = Matrix.Translation((u, v, w)) @ (Matrix.Rotation(math.radians(giro), 4, "Z") if giro else Matrix.Identity(4)); a, b, c = du / 2, dv / 2, dw / 2; P = lambda *q: tuple(r @ Vector(q))
        caras = [((-a, -b, c), (a, -b, c), (a, b, c), (-a, b, c)), ((a, -b, c), (a, -b, -c), (a, b, -c), (a, b, c)), ((-a, -b, -c), (-a, -b, c), (-a, b, c), (-a, b, -c)), ((-a, b, c), (a, b, c), (a, b, -c), (-a, b, -c)), ((-a, -b, -c), (a, -b, -c), (a, -b, c), (-a, -b, c))]
        if atras: caras.append(((a, -b, -c), (-a, -b, -c), (-a, b, -c), (a, b, -c)))
        for q in caras: s._cara([P(*x) for x in q], color, mat)
        if solido: s.choca(u, v, w, du, dv, dw, solido)
    def choca(s, u, v, w, du, dv, dw, tipo="tapa"):
        c = s.mundo(u, v, w); d = (du, dv, dw) if round(s.mira / 90) % 2 == 0 else (dw, dv, du); s.solidos.setdefault(tipo, []).append([round(q, 3) for q in (*c, *d)])
    def exacto(s, hacer):
        """Lo que dibuje `hacer` se choca con su forma justa, no con una caja: para la arena o un cono."""
        b, *_ = s._bm(); antes = len(b.faces); hacer(); b.faces.ensure_lookup_table(); nuevas = bmesh.ops.triangulate(b, faces=b.faces[antes:])["faces"]
        s.solidos.setdefault("exacto", []).extend([round(k, 3) for v in reversed(f.verts) for k in (v.co.x, hundir(v.co.y), v.co.z)] for f in nuevas)
    def blando(s, hacer):
        """Hojas y papel: se ven pero el gato los atraviesa. Van juntos en un modelo aparte."""
        antes, s.trozo = s.trozo, "blando"; hacer(); s.trozo = antes
    def cilindro(s, a, b, radio, color, lados=8, mat=PARED, radio2=None, tapas=True):
        a, b = Vector(a), Vector(b); d = (b - a).normalized(); x = d.orthogonal().normalized(); y = d.cross(x); r2 = radio if radio2 is None else radio2; A = [a + (x * math.cos(t) + y * math.sin(t)) * radio for t in (math.tau * i / lados for i in range(lados))]; B = [b + (x * math.cos(t) + y * math.sin(t)) * r2 for t in (math.tau * i / lados for i in range(lados))]
        for i in range(lados): j = (i + 1) % lados; s._cara([A[i], A[j], B[j], B[i]] if r2 > .001 else [A[i], A[j], b], color, mat)
        if tapas:
            if r2 > .001: s._cara(B, color, mat)
            s._cara(A[::-1], color, mat)
    def textura(s, u0, v0, u1, v1, w, clave, mat=CARTEL, color="ffffff"):
        x, y, a, h = CARTELES[clave]; s._cara([(u0, v0, w), (u1, v0, w), (u1, v1, w), (u0, v1, w)], color, mat, [(x, 1 - y - h), (x + a, 1 - y - h), (x + a, 1 - y), (x, 1 - y)])
    def tubo_libre(s, puntos, radio, color, lados=3):
        for a, b in zip(puntos, puntos[1:]): s.cilindro(a, b, radio, color, lados, tapas=False)
    def triangulo(s, a, b, c, color, mat=PARED): s._cara([a, b, c], color, mat)
    # ---- lo que se trepa y lo que alumbra
    def trepa(s, tipo, u, v, ancho, alto, color, w=0.): s.trepables.append(dict(tipo=tipo, lugar=[round(q, 3) for q in s.mundo(u, v, w)], mira=s.mira, ancho=round(ancho, 3), alto=round(alto, 3), color=color))
    def foco(s, u, v, w, fuerza=1., alcance=5.): s.focos.append((*s.mundo(u, v, w), fuerza, alcance))
    def rampa(s, a, b, ancho, grosor=.08):
        """Un plano inclinado de un punto a otro, para las escaleras: se sube corriendo."""
        a, b = s.mundo(*a), s.mundo(*b); d = b - a; plano = math.hypot(d.x, d.z); c = (a + b) / 2; n = Vector((-d.x * d.y / plano, plano, -d.z * d.y / plano)).normalized() if plano else Vector((0, 1, 0)); c -= n * grosor / 2
        s.rampas.append([round(q, 4) for q in (*c, ancho, grosor, d.length, -math.atan2(d.y, plano), math.atan2(d.x, d.z))])
    def marca(s, nombre, u, v, w, mira=0): s.marcas[nombre] = (*[round(q, 3) for q in s.mundo(u, v, w)], s.mira + mira)

    # ---- hornear la luz: sombra de rincon en el color y resplandor de los faroles en el canal alfa
    def hornear(s, rayos=14, cerca=1.3):
        V, F = [], []
        for b, *_ in s.trozos.values():
            n = len(V); b.verts.index_update(); V += [v.co.copy() for v in b.verts]; F += [[n + v.index for v in f.verts] for f in b.faces]
        arbol = BVHTree.FromPolygons(V, F); azar = np.random.default_rng(3).normal(size=(rayos, 3)); azar /= np.linalg.norm(azar, axis=1)[:, None]; azar = [Vector(q) for q in azar]; focos = [(Vector(f[:3]), f[3], f[4]) for f in s.focos]; ya = {}
        for b, col, _, mat in s.trozos.values():
            b.normal_update()
            for f in b.faces:
                if f[mat] in (LUZ, CARTEL, SUELO): continue
                n, medio = f.normal, f.calc_center_median()
                for l in f.loops:
                    p = l.vert.co; k = (round(p.x, 2), round(p.y, 2), round(p.z, 2), round(n.x, 1), round(n.y, 1), round(n.z, 1))
                    if k not in ya:
                        o = p + n * .03 + (medio - p).normalized() * .04; tapa = 0.
                        for q in azar:
                            h = arbol.ray_cast(o, q if q.dot(n) > 0 else -q, cerca)[3]
                            if h is not None: tapa += 1 - h / cerca
                        brillo = 0.
                        for c, fuerza, alcance in focos:
                            d = c - o; L = d.length
                            if L > alcance: continue
                            cae = max(d.dot(n) / max(L, .01), 0) * .8 + .2
                            if L > .35 and arbol.ray_cast(o, d / L, max(L - .30, .01))[0] is not None: cae *= .15
                            brillo += fuerza * cae * (1 - (L / alcance) ** 2) ** 2 / (1 + 1.2 * L)
                        ya[k] = (max(.42, 1 - .85 * tapa / rayos), min(brillo, 1.))
                    ao, luz = ya[k]; c = l[col]; l[col] = (c[0] * ao, c[1] * ao, c[2] * ao, luz)
        return len(F)

    def exportar(s, ruta):
        bpy.ops.wm.read_factory_settings(use_empty=True); mats = []; total = 0
        for i, n in enumerate(NOMBRES):
            m = bpy.data.materials.new(n); m.use_nodes = True; m.use_backface_culling = True; g = m.node_tree; c = g.nodes.new("ShaderNodeVertexColor"); c.layer_name = "Color"; g.links.new(c.outputs[0], g.nodes["Principled BSDF"].inputs["Base Color"]); mats.append(m)
        for nombre, (b, _, _, mat) in s.trozos.items():
            if nombre != "suelo":      # las paredes entran un poco en el piso: justo a ras se cuelan puntitos de cielo
                for v in b.verts: v.co.y = hundir(v.co.y)
            bmesh.ops.triangulate(b, faces=b.faces[:]); usa = sorted({f[mat] for f in b.faces}); me = bpy.data.meshes.new(nombre)
            for f in b.faces: f.material_index = usa.index(f[mat]); f.smooth = False
            total += len(b.faces); b.transform(A_BLENDER); b.to_mesh(me); [me.materials.append(mats[u]) for u in usa]; me.color_attributes.active_color_index = me.color_attributes.render_color_index = 0; o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o); print("  %-14s %6d" % (nombre, len(b.faces)))
        bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_animations=False, export_texcoords=True, export_image_format="NONE"); return total
