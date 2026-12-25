"""Cajas, tubos y ruedas con color en los vertices, para armar objetos de pocas caras. Se piensa en metros con +y
arriba y +z adelante, como en Godot. Lo usan camioneta.py y barrio.py."""
import math
import bpy, bmesh
from mathutils import Matrix, Vector

A_BLENDER = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))      # (x, y, z) de Godot -> (x, -z, y) de Blender


def color(t): return tuple(((v / 12.92) if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in (int(t[i:i + 2], 16) / 255 for i in (0, 2, 4))) + (1.,)


class Pieza:
    """Va juntando formas en una sola malla. Al final la deja como un objeto con su propio origen."""
    def __init__(s, nombre, origen=(0, 0, 0)): s.nombre, s.o, s.bm = nombre, Vector(origen), bmesh.new(); s.capa = s.bm.loops.layers.float_color.new("Color"); s.mat = s.bm.faces.layers.int.new("mat")
    def _pintar(s, caras, tono, brillo=0):
        c = color(tono)
        for f in caras:
            f[s.mat] = brillo
            for l in f.loops: l[s.capa] = c
    def caja(s, centro, medida, tono, bisel=.0, giro=None, brillo=0):
        m = Matrix.Translation(Vector(centro) - s.o) @ (giro.to_4x4() if giro else Matrix.Identity(4)) @ Matrix.Diagonal((*medida, 1)); antes = set(s.bm.faces); r = bmesh.ops.create_cube(s.bm, size=1, matrix=m)
        if bisel: bmesh.ops.bevel(s.bm, geom=list({e for v in r["verts"] for e in v.link_edges}), offset=bisel, segments=2, affect="EDGES", profile=.6, clamp_overlap=True)
        s._pintar([f for f in s.bm.faces if f not in antes], tono, brillo); return s
    def prisma(s, perfil, x0, x1, tono, bisel=.0, brillo=0):
        """perfil: puntos (y, z) de una vista de costado; se estira de x0 a x1."""
        antes = set(s.bm.faces); lados = [[s.bm.verts.new(Vector((x, y, z)) - s.o) for y, z in perfil] for x in (x0, x1)]; n = len(perfil)
        for i in range(n): s.bm.faces.new((lados[0][i], lados[0][(i + 1) % n], lados[1][(i + 1) % n], lados[1][i]))
        s.bm.faces.new(lados[0][::-1]); s.bm.faces.new(lados[1]); nuevas = [f for f in s.bm.faces if f not in antes]
        if bisel: bmesh.ops.bevel(s.bm, geom=list({e for f in nuevas for e in f.edges}), offset=bisel, segments=2, affect="EDGES", profile=.6, clamp_overlap=True)
        nuevas = [f for f in s.bm.faces if f not in antes]; bmesh.ops.recalc_face_normals(s.bm, faces=nuevas); s._pintar(nuevas, tono, brillo); return s
    def cilindro(s, a, b, radio, tono, lados=12, radio2=None, brillo=0):
        a, b = Vector(a) - s.o, Vector(b) - s.o; d = b - a; m = Matrix.Translation((a + b) / 2) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(); antes = set(s.bm.faces)
        bmesh.ops.create_cone(s.bm, cap_ends=True, segments=lados, radius1=radio, radius2=radio if radio2 is None else radio2, depth=d.length, matrix=m); s._pintar([f for f in s.bm.faces if f not in antes], tono, brillo); return s
    def bola(s, centro, radio, tono, escala=(1, 1, 1), partes=10, brillo=0):
        antes = set(s.bm.faces); bmesh.ops.create_uvsphere(s.bm, u_segments=partes, v_segments=max(partes // 2, 4), radius=radio, matrix=Matrix.Translation(Vector(centro) - s.o) @ Matrix.Diagonal((*escala, 1))); s._pintar([f for f in s.bm.faces if f not in antes], tono, brillo); return s
    def objeto(s, materiales, padre=None, suave=35):
        me = bpy.data.meshes.new(s.nombre); usa = sorted({f[s.mat] for f in s.bm.faces})
        for f in s.bm.faces: f.material_index = usa.index(f[s.mat]); f.smooth = True
        s.bm.transform(A_BLENDER.to_4x4()); s.bm.to_mesh(me); s.bm.free()
        for u in usa: me.materials.append(materiales[u])
        o = bpy.data.objects.new(s.nombre, me); bpy.context.scene.collection.objects.link(o); o.location = A_BLENDER @ (s.o - (padre["origen"] if padre else Vector())); o.parent = padre["objeto"] if padre else None
        me.color_attributes.active_color_index = me.color_attributes.render_color_index = 0; me.set_sharp_from_angle(angle=math.radians(suave)); return o


def materiales():
    """0 mate, 1 brillante (vidrio y chapa), 2 prendido (luces y carteles)."""
    lista = []
    for nombre, aspero, luz in (("mate", .88, 0), ("brillo", .25, 0), ("luz", .6, 1)):
        m = bpy.data.materials.new(nombre); m.use_nodes = True; m.use_backface_culling = True; n = m.node_tree; p = n.nodes["Principled BSDF"]; c = n.nodes.new("ShaderNodeVertexColor"); c.layer_name = "Color"; n.links.new(c.outputs[0], p.inputs["Base Color"]); p.inputs["Roughness"].default_value = aspero
        if luz: b = n.nodes.new("ShaderNodeBackground"); n.links.new(c.outputs[0], b.inputs["Color"]); n.links.new(b.outputs[0], n.nodes["Material Output"].inputs["Surface"])      # asi sale sin sombras en el glb
        lista.append(m)
    return lista


def exportar(ruta): bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_animations=False, export_texcoords=False, export_apply=True)
def triangulos(): return sum(len(p.vertices) - 2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons)
