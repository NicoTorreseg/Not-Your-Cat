"""Herramientas compartidas: figuras suaves con color por vertice y exportacion a glTF.

Todo en metros, mirando a -Y de Blender, que en Godot queda mirando a +Z.
"""
import math
import bpy
import numpy as np


def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30


def rgb(texto):
    c = [int(texto[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c] + [1.0]


class Figura:
    """Junta partes en una sola malla. Cada vertice guarda color y, si hay, huesos."""

    def __init__(self):
        self.v, self.c, self.f, self.p = [], [], [], []

    def malla(self, v, caras, color, pesos=None):
        base = len(self.v)
        self.v += [tuple(x) for x in v]
        self.c += [color if isinstance(color, list) else rgb(color)] * len(v)
        self.f += [tuple(base + i for i in c) for c in caras]
        self.p += pesos if isinstance(pesos, list) else [pesos or {}] * len(v)

    def tubo(self, anillos, color, n=14, tapas=True):
        """anillos: (centro, radio_x, radio_y, pesos[, eje]). Une secciones ovaladas."""
        v, caras, pesos = [], [], []
        cs = [np.array(a[0], float) for a in anillos]
        for i, a in enumerate(anillos):
            eje = np.array(a[4], float) if len(a) > 4 else cs[min(i + 1, len(cs) - 1)] - cs[max(i - 1, 0)]
            eje = eje / (np.linalg.norm(eje) + 1e-9)
            lado = np.array([1., 0, 0]) if abs(eje[0]) < .8 else np.array([0., 1, 0])
            y = np.cross(eje, lado); y /= np.linalg.norm(y); x = np.cross(y, eje)
            for k in range(n):
                t = math.tau * k / n
                v.append(cs[i] + x * a[1] * math.cos(t) + y * a[2] * math.sin(t)); pesos.append(a[3])
        for i in range(len(anillos) - 1):
            for k in range(n):
                a, b = i * n + k, i * n + (k + 1) % n
                caras.append((a, b, b + n, a + n))
        if tapas:
            caras += [tuple(range(n))[::-1], tuple((len(anillos) - 1) * n + k for k in range(n))]
        self.malla(v, caras, color, pesos)

    def bola(self, c, r, color, hueso=None, n=14, m=9, corte=None):
        """r: radio o (rx, ry, rz). corte: (desde, hasta) en vertical, de -1 a 1."""
        r = (r, r, r) if np.isscalar(r) else r; a, b = corte or (-1, 1); an = []
        for i in range(m + 1):
            t = math.asin(max(-1, min(1, a))) + (math.asin(max(-1, min(1, b))) - math.asin(max(-1, min(1, a)))) * i / m
            k = max(math.cos(t), .02)
            an.append(((c[0], c[1], c[2] + r[2] * math.sin(t)), r[0] * k, r[1] * k, {hueso: 1.} if hueso else {}, (0, 0, 1)))
        self.tubo(an, color, n)

    def caja(self, c, m, color, hueso=None, giro=0.):
        x, y, z = [k / 2 for k in m]; co, si = math.cos(giro), math.sin(giro)
        v = [(c[0] + (a * x) * co - (b * y) * si, c[1] + (a * x) * si + (b * y) * co, c[2] + d * z) for d in (-1, 1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        self.malla(v, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], color, {hueso: 1.} if hueso else {})

    def objeto(self, nombre, suave=35, enderezar=True):
        """enderezar: que Blender decida cual es el lado de afuera de cada cara."""
        me = bpy.data.meshes.new(nombre); me.from_pydata(self.v, [], self.f); me.validate()
        col = me.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
        for i, c in enumerate(self.c): col.data[i].color = c
        o = bpy.data.objects.new(nombre, me); bpy.context.scene.collection.objects.link(o)
        m = bpy.data.materials.get("pintura") or bpy.data.materials.new("pintura"); m.use_nodes = True
        nodo = m.node_tree.nodes.new("ShaderNodeVertexColor"); nodo.layer_name = "Color"
        m.node_tree.links.new(nodo.outputs[0], m.node_tree.nodes["Principled BSDF"].inputs["Base Color"])
        m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .85; me.materials.append(m)
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        if enderezar: bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(suave))
        for i, p in enumerate(self.p):
            for h, w in p.items():
                (o.vertex_groups.get(h) or o.vertex_groups.new(name=h)).add([i], w, "REPLACE")
        return o


def exportar(ruta, animado=False):
    bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False,
        export_animations=animado, export_animation_mode="ACTIONS", export_apply=not animado, export_materials="EXPORT", export_texcoords=False)
