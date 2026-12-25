"""Abre la boca del gato: corta la malla por la linea pintada, arma el fondo y agrega la mandibula.

Cerrada se ve igual que antes, porque los dos labios quedan en el mismo lugar y ni el dibujo ni
las texturas se tocan. Se aplica al terminar 2_gato.py. Sola, `python arte/gato/boca.py` la
agrega a gato.blend y vuelve a exportar.
"""
import os, sys
import bpy, bmesh
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pose import M

# media boca en coordenadas de la cabeza: del centro a la comisura (x, z). Sigue las dos ramas de M.BOCA
RAMA = np.array([(0, 24.28), (.26, 24.08), (.56, 24.02), (.86, 24.10), (1.12, 24.32), (1.24, 24.52)]); COMISURA = RAMA[-1, 0]
BISAGRA, MENTON = (0, 13.9, 24.7), (0, 17.6, 23.6)      # donde gira la mandibula y hasta donde llega
HONDO = 1.9                                              # cm hacia adentro del fondo de la boca
CM = np.array([-100., -100., 100.])                      # de Blender al gato mirando a +y


def en_cabeza(co): return M.a_cab(np.array(co, float) * CM)
def sobre_la_linea(c): return c[2] - np.interp(abs(c[0]), RAMA[:, 0], RAMA[:, 1])      # positivo: labio de arriba


def _cortar(bm):
    """Agrega vertices justo sobre la linea y separa los labios. Devuelve pares (arriba, abajo) de comisura a comisura."""
    nuevos = []
    for e in list(bm.edges):
        a, b = (en_cabeza(v.co) for v in e.verts)
        if min(a[1], b[1]) < 15.9 or max(abs(a[0]), abs(b[0])) > 1.9 or any(f.material_index for f in e.link_faces): continue
        sa, sb = sobre_la_linea(a), sobre_la_linea(b)
        if sa * sb >= 0: continue
        for _ in range(12):      # la linea es quebrada: se busca el cruce por mitades
            m = (a + b) / 2; sm = sobre_la_linea(m)
            if sm * sa > 0: a, sa = m, sm
            else: b, sb = m, sm
        if abs(m[0]) >= COMISURA: continue
        d = en_cabeza(e.verts[1].co) - en_cabeza(e.verts[0].co); t = float((m - en_cabeza(e.verts[0].co)) @ d / (d @ d)); nuevos.append(bmesh.utils.edge_split(e, e.verts[0], t)[1])
    juntos = set(nuevos); linea = [e for e in bmesh.ops.connect_verts(bm, verts=nuevos)["edges"] if juntos.issuperset(e.verts)]
    antes = set(bm.verts); bmesh.ops.split_edges(bm, edges=linea); pares = []
    lado = lambda v: np.mean([sobre_la_linea(en_cabeza(f.calc_center_median())) for f in v.link_faces])
    borde = [v for v in bm.verts if v in juntos or v not in antes]; sitios = {}
    for v in borde: sitios.setdefault(tuple(round(c, 7) for c in v.co), []).append(v)
    for q in sitios.values(): q.sort(key=lado, reverse=True); pares.append((q[0], q[-1]))
    return sorted(pares, key=lambda p: p[0].co.x)


def _fondo(bm, pares, material):
    """La parte de adentro: una bolsa que une los dos labios por atras."""
    dentro = [bm.verts.new(tuple((np.array(a.co) + np.array((0, HONDO / 100 * (1 - (abs(en_cabeza(a.co)[0]) / COMISURA) ** 4), 0))))) for a, _ in pares]; caras = []
    for i in range(len(pares) - 1):
        (a, b), (c, d) = pares[i], pares[i + 1]
        for q in ((a, c, dentro[i + 1], dentro[i]), (dentro[i], dentro[i + 1], d, b)):
            q = list(dict.fromkeys(q))
            if len(q) > 2: f = bm.faces.new(q); f.material_index = material; f.smooth = True; caras.append(f)
    return dentro, caras


def _mandar(bm, pares, dentro):
    """Cuanto sigue cada vertice a la mandibula: todo el menton, nada del labio de arriba, y la piel repartida en el medio."""
    bm.verts.index_update(); bm.verts.ensure_lookup_table(); n = len(bm.verts); c = np.array([en_cabeza(v.co) for v in bm.verts]); s = np.array([sobre_la_linea(q) for q in c]); x, y, z = np.abs(c[:, 0]), c[:, 1], c[:, 2]
    w = np.zeros(n); suelto = (y > 13.4) & (x < 3.0) & (z > 21.0) & (s < .35); pelaje = np.array([all(f.material_index == 0 for f in v.link_faces) for v in bm.verts]); nucleo = (y > 16.3) & (x < .75) & (s < -.12) & pelaje & (z > 22.6); w[nucleo] = 1
    fijo = ~suelto | nucleo | ((s > 0) & (x < COMISURA)) | ~pelaje
    for a, b in pares: k = 1 - (abs(en_cabeza(a.co)[0]) / COMISURA) ** 4; w[a.index], fijo[a.index] = 0, True; w[b.index], fijo[b.index] = (k if a is not b else 0), True
    vecinos = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]; libres = [i for i in range(n) if not fijo[i]]
    for _ in range(400):
        for i in libres: w[i] = sum(w[j] for j in vecinos[i]) / len(vecinos[i])
    for v, (a, b) in zip(dentro, pares): w[v.index] = .5 * w[b.index]
    return w


def abrir(gato, esq):
    me = gato.data; normales = {tuple(round(c, 5) for c in v.co): v.normal.copy() for v in me.vertices}
    bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = esq; esq.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    h = esq.data.edit_bones.new("mandibula"); h.head, h.tail = (tuple(np.array(M.de_cab(p), float) / CM) for p in (BISAGRA, MENTON)); h.parent = esq.data.edit_bones["cabeza"]; bpy.ops.object.mode_set(mode="OBJECT")
    grupo = {g.name: g.index for g in gato.vertex_groups}; grupo["mandibula"] = gato.vertex_groups.new(name="mandibula").index
    bm = bmesh.new(); bm.from_mesh(me); pares = _cortar(bm); dentro, caras = _fondo(bm, pares, [m.name for m in me.materials].index("lengua")); w = _mandar(bm, pares, dentro); capa = bm.verts.layers.deform.verify()
    for v in dentro: v[capa][grupo["cabeza"]] = 1.
    for v in bm.verts:
        k = float(w[v.index])
        if k < .004: continue
        for g in list(v[capa].keys()): v[capa][g] *= 1 - k
        v[capa][grupo["mandibula"]] = k
    bmesh.ops.recalc_face_normals(bm, faces=caras); bm.to_mesh(me); bm.free(); print("boca:", len(pares), "vertices por labio")
    bpy.ops.object.select_all(action="DESELECT"); gato.select_set(True); bpy.context.view_layer.objects.active = gato; bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False)


if __name__ == "__main__":
    import animaciones
    BLEND = os.path.join(animaciones.AQUI, "gato.blend"); bpy.ops.wm.open_mainfile(filepath=BLEND); gato, esq = bpy.data.objects["gato"], bpy.data.objects["esqueleto"]
    if "mandibula" not in esq.data.bones: abrir(gato, esq)
    animaciones.grabar_todo(esq); animaciones.exportar(gato, BLEND, os.path.join(animaciones.SALIDA, "gato.glb"))
