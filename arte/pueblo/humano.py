"""Personas estilizadas a partir de la malla base de MakeHuman (CC0, ver base_humana/LICENCIA.md).

La ropa se hace inflando el cuerpo y cortandola con planos; el pelo y la barba se afinan hasta
hundirse en la piel, asi el borde queda limpio. Metros, mirando a -Y.
"""
import gzip, json, math, os
import bmesh, bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
AQUI = os.path.dirname(os.path.abspath(__file__)); BASE = os.path.join(AQUI, "base_humana"); CUERPO = 13380
HUESOS_MH = {"raiz": ["pelvis", "Root"], "abdomen": ["spine_01"], "torso": ["spine_02", "spine_03"], "cuello": ["neck_01"], "cabeza": ["head"]}
for s, l in (("D", "l"), ("I", "r")):
    HUESOS_MH.update({f"hombro_{s}": [f"clavicle_{l}"], f"brazo_{s}": [f"upperarm_{l}"], f"antebrazo_{s}": [f"lowerarm_{l}"], f"muslo_{s}": [f"thigh_{l}"], f"pierna_{s}": [f"calf_{l}"], f"pie_{s}": [f"foot_{l}", f"ball_{l}"],
                      f"mano_{s}": [f"hand_{l}"] + [f"{d}_0{k}_{l}" for d in ("thumb", "index", "middle", "ring", "pinky") for k in (1, 2, 3)]})
NOMBRES = list(HUESOS_MH)
suave = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def color(t): return np.array([((v / 12.92) if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in (int(t[i:i + 2], 16) / 255 for i in (0, 2, 4))])
def abrir(n): return gzip.open(os.path.join(BASE, n), "rt")


class Persona:
    def __init__(self, genero, edad, musculo=0., peso=0., alto=1.6, cabeza=1.12, rasgos=None, curva_dedos=(13, 13), juntar_dedos=0., ojos=.26, juntar=4., origen="asian", piernas=1.):
        v, self.caras, self.grupo, g = [], [], [], ""
        with abrir("base.obj.gz") as f:
            for l in f:
                p = l.split()
                if not p: continue
                if p[0] == "v": v.append([float(x) for x in p[1:4]])
                elif p[0] == "g": g = p[1]
                elif p[0] == "f": self.caras.append([int(x.split("/")[0]) - 1 for x in p[1:]]); self.grupo.append(g)
        self.n = len(v); v = np.array(v); self.gestos = "cara-" if origen == "asian" else "carac-"
        for a, k in (("young", 1 - edad), ("old", edad)):
            if k <= 0: continue
            v += k * self.blanco(f"{origen}-{genero}-{a}")
            for mn, mk in (("averagemuscle", 1 - abs(musculo)), ("maxmuscle" if musculo > 0 else "minmuscle", abs(musculo))):
                for wn, wk in (("averageweight", 1 - abs(peso)), ("maxweight" if peso > 0 else "minweight", abs(peso))):
                    if mk * wk > 0: v += k * mk * wk * self.blanco(f"universal-{genero}-{a}-{mn}-{wn}")
        for t, k in (rasgos or {}).items():
            for lado in (("l-", "r-") if t.startswith("*") else ("",)): v += k * self.blanco(lado + t.lstrip("*").split("/")[-1])
        self.v = np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1) * .1; self._pesos(); self._medir()
        self._cerrar_dedos(juntar_dedos); self._dedos(curva_dedos); self._juntar(juntar); self._medir()
        if piernas != 1:      # piernas mas largas: silueta de dibujo animado
            c = self.j["joint-pelvis"][2]; k = np.clip(sum(self.peso(h + s) for h in ("muslo_", "pierna_", "pie_") for s in "DI"), 0, 1); self.v[:, 2] += (self.v[:, 2] - c) * (piernas - 1) * k * (self.v[:, 2] < c); self._medir()
        # ojos un poco mas grandes y abiertos
        for s in "DI":
            c, r = self.ojo[s]; d2 = ((self.v - c) ** 2 * np.array([1, .5, 1.25])).sum(1) / (r * 2.0) ** 2; k = ojos * np.exp(-d2 ** 1.5); self.v = c + (self.v - c) * (1 + np.stack([k, k * .55, k * 1.12], 1))
        # cabeza y manos apenas mas grandes: se leen mejor en una pantalla chica
        c = self.j["joint-neck"]; k = self.peso("cabeza") + .35 * self.peso("cuello"); self.v += (self.v - c) * (np.clip(k, 0, 1) * (cabeza - 1))[:, None]
        for s, l in (("D", "l"), ("I", "r")): self.v += (self.v - self.j[f"joint-{l}-hand"]) * (self.peso(f"mano_{s}") * .07)[:, None]
        self.escala = alto / np.ptp(self.v[:CUERPO, 2]); self.v *= self.escala; self.v[:, 2] -= self.v[:CUERPO, 2].min(); self._medir()
        self.cabeza = cabeza; self.partes = []; self.ancho_boca = 1.
        # donde se tocan los labios: el punto mas hundido del frente, cerca de la boca
        a = BVHTree.FromPolygons([Vector(x) for x in self.v], [c for c, g in zip(self.caras, self.grupo) if g == "body"]); m = self.j["joint-mouth"]; zs = np.linspace(m[2] - .058, m[2] - .028, 91) if origen == "asian" else self._altura_labios() + np.linspace(-.008, .008, 91); ys = np.array([a.ray_cast(Vector((.0015, -.6, z)), Vector((0, 1, 0)))[0][1] for z in zs]); fondo = ys - np.convolve(np.pad(ys, 12, "edge"), np.ones(25) / 25, "valid"); self.boca_z = zs[np.argmax(fondo)]; self._piel = a

    def _altura_labios(self):
        """Altura de la union de los labios, segun que vertices mueve cada labio."""
        zs = []
        for t in ("mouth-upperlip-height-incr", "mouth-lowerlip-height-incr"): d = np.linalg.norm(self.blanco(t)[:CUERPO], axis=1); zs.append((self.v[:CUERPO, 2] * d).sum() / d.sum())
        return sum(zs) / 2

    def suavizar_cara(self, veces=6, cuanto=.8):
        """Planos limpios de dibujo animado: borra pliegues sin tocar parpados, labios ni orejas."""
        c = [q for q in self.caras if max(q) < CUERPO]; v = self.v[:CUERPO]; q = alisar(v, c, veces); k = self.peso("cabeza")[:CUERPO].copy(); o = self.oreja()
        cerca = np.zeros(CUERPO); hondo = alisar(v, c, veces * 4)
        for s in "DI": e, r = self.ojo[s]; d = (v - e) / r; cerca = np.maximum(cerca, suave(3.4, 2.2, np.linalg.norm(d, axis=1)) * suave(.3, -.3, d[:, 2])); k *= suave(1.05, 1.6, np.linalg.norm(d * np.stack([np.full(CUERPO, .8), np.full(CUERPO, .5), np.where(d[:, 2] < 0, 1.65, 1.2)], 1), axis=1))
        m = np.array([0, self.j["joint-mouth"][1], self.boca_z]); k *= suave(.8, 1.5, np.linalg.norm((v - m) / (.042, .06, .030), axis=1)); ax = np.abs(v[:, 0]); k *= suave(.030, .042, np.hypot(v[:, 1] - o[1], v[:, 2] - o[2]) + .1 * (ax < .055)); ds = self.ojo["D"][0][2]; punta = np.array([0, v[ax < .01][:, 1].min(), ds - (ds - self.boca_z) * .55]); k *= suave(.012, .026, np.linalg.norm(v - punta, axis=1))
        q = q + (hondo - q) * cerca[:, None]; self.v[:CUERPO] += (q - v) * (cuanto * k)[:, None]; self._piel = BVHTree.FromPolygons([Vector(x) for x in self.v], c)

    def cerrar_boca(self, cuanto=.0034):
        """Junta los labios: en reposo la boca es una linea, no un hueco."""
        v = self.v[:CUERPO]; d = v[:, 2] - self.boca_z; frente = v[np.abs(v[:, 0]) < .006]; frente = frente[np.abs(frente[:, 2] - self.boca_z) < .012][:, 1].min()
        k = suave(.034, .018, np.abs(v[:, 0])) * suave(.016, .004, np.abs(d)) * suave(.030, .016, v[:, 1] - frente); v[:, 2] -= np.sign(d) * np.minimum(np.abs(d), cuanto) * k; self._piel = BVHTree.FromPolygons([Vector(x) for x in v], [c for c in self.caras if max(c) < CUERPO])

    def dientes(self):
        for g, tono, baja in (("helper-upper-teeth", "f4efe6", .0035), ("helper-tongue", "c96a66", 0)): v, f, _ = self.sacar((g,)); self.agregar(v * (.72, 1, 1) + (0, .012, -baja), f, tono, fijo="cabeza", ao=.1)

    def oreja(self):
        """Centro de la oreja derecha: lo mas saliente a la altura de los ojos."""
        q = self.v[:CUERPO]; c = self.ojo["D"][0]; q = q[(np.abs(q[:, 2] - c[2] + .02) < .05) & (q[:, 0] > 0)]; return q[q[:, 0] > q[:, 0].max() - .008].mean(0)

    def adentro(self, v):
        """1 para lo que esta dentro de la boca: mirando de frente queda tapado por la cara."""
        m = self.j["joint-mouth"]; r = np.zeros(len(v))
        for i, q in enumerate(v):
            if abs(q[0]) < .04 and abs(q[2] - self.boca_z) < .035 and q[1] < m[1] + .05:
                h = self._piel.ray_cast(Vector((q[0], -.6, q[2])), Vector((0, 1, 0)))[0]; r[i] = float(h is not None and q[1] - h[1] > .006)
        return r

    def blanco(self, nombre):
        d = np.zeros((self.n, 3))
        with abrir(nombre.split("/")[-1] + ".target.gz") as f:
            for l in f:
                if l[0] in "#\n": continue
                i, x, y, z = l.split(); d[int(i)] = float(x), float(y), float(z)
        return d

    def _pesos(self):
        with abrir("weights.json.gz") as f: w = json.load(f)["weights"]
        self.crudo = {k: self._denso(p) for k, p in w.items()}; self.w = np.stack([sum(self.crudo.get(h, 0) for h in hs) + np.zeros(self.n) for hs in HUESOS_MH.values()], 1); t = self.w.sum(1); falta = t < 1e-4; self.w[falta, 0] = 1; self.w /= self.w.sum(1)[:, None]
        # las piezas de ayuda sin peso copian el del cuerpo mas cercano
        self.sin_peso = np.where(falta)[0]
    def _denso(self, pares):
        d = np.zeros(self.n)
        for i, k in pares: d[int(i)] = k
        return d
    def peso(self, h): return self.w[:, NOMBRES.index(h)]
    def _medir(self):
        self.j = {}
        idx = {}
        for c, g in zip(self.caras, self.grupo):
            if g.startswith("joint-") or g.endswith("-eye"): idx.setdefault(g, set()).update(c)
        for g, i in idx.items(): self.j[g] = self.v[list(i)].mean(0)
        self.ojo = {s: (self.j[f"helper-{l}-eye"], np.ptp(self.v[list(idx[f"helper-{l}-eye"]), 0]) / 2) for s, l in (("D", "l"), ("I", "r"))}

    def _juntar(self, grados):
        """La malla nace con las piernas abiertas: se acercan girando en la cadera, con el pie derecho."""
        for s, l, x in (("D", "l", 1), ("I", "r", -1)):
            for hs, j, g in ((("muslo_", "pierna_", "pie_"), "upper-leg", grados), (("pie_",), "ankle", -grados)):
                t = math.radians(g * x); R = np.array([[math.cos(t), 0, math.sin(t)], [0, 1, 0], [-math.sin(t), 0, math.cos(t)]]); self._medir(); c = self.j[f"joint-{l}-{j}"]; w = np.clip(sum(self.peso(h + s) for h in hs), 0, 1); self.v += ((self.v - c) @ R.T + c - self.v) * w[:, None]

    def _cerrar_dedos(self, cuanto):
        """Acerca los dedos al del medio: una mano tranquila no los abre en abanico."""
        for l in "lr" if cuanto else "":
            q = lambda k, f: self.j[f"joint-{l}-finger-{k}-{f}"]
            n = np.cross(q(3, 4) - q(3, 1), q(5, 1) - q(2, 1)); n /= np.linalg.norm(n); medio = q(3, 4) - q(3, 1)
            for k, d in ((2, "index"), (4, "ring"), (5, "pinky"), (1, "thumb")):
                b = 1; a = q(k, b); u = q(k, 4) - a; t = cuanto * (.55 if k == 1 else 1) * math.atan2(np.cross(u, medio) @ n, u @ medio - (u @ n) * (medio @ n)); K = np.array([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]]); R = np.eye(3) + math.sin(t) * K + (1 - math.cos(t)) * K @ K
                w = sum(self.crudo[f"{d}_0{i}_{l}"] for i in range(b, 4)); self.v += ((self.v - a) @ R.T + a - self.v) * np.clip(w, 0, 1)[:, None]
        self._medir()

    def _dedos(self, curva):
        """Relaja las manos: cada falange gira un poco hacia la palma."""
        for s, l, giro, lado in (("D", "l", curva[0], 1), ("I", "r", curva[1], -1)):
            for k, d in ((2, "index"), (3, "middle"), (4, "ring"), (5, "pinky"), (1, "thumb")):
                for f in (3, 2, 1):
                    a, b = self.j[f"joint-{l}-finger-{k}-{f}"], self.j[f"joint-{l}-finger-{k}-{f+1}"]
                    ancho = self.j[f"joint-{l}-finger-5-1"] - self.j[f"joint-{l}-finger-2-1"]; eje = ancho / np.linalg.norm(ancho); dirr = b - a
                    if np.cross(eje, dirr)[0] * lado > 0: eje = -eje
                    t = math.radians(giro * (.55 if d == "thumb" else 1) * (.8 if f == 1 else 1)); K = np.array([[0, -eje[2], eje[1]], [eje[2], 0, -eje[0]], [-eje[1], eje[0], 0]]); R = np.eye(3) + math.sin(t) * K + (1 - math.cos(t)) * K @ K
                    w = sum(self.crudo[f"{d}_0{q}_{l}"] for q in range(f, 4)); self.v += ((self.v - a) @ R.T + a - self.v) * np.clip(w, 0, 1)[:, None]

    def _normales(self, v, caras=None):
        n = np.zeros_like(v)
        for c in caras or self.caras:
            p = v[c]; m = np.cross(p[1] - p[0], p[2] - p[0]) if len(c) == 3 else np.cross(p[2] - p[0], p[3] - p[1]); n[c] += m
        return n / (np.linalg.norm(n, axis=1)[:, None] + 1e-12)

    # ---- piezas -------------------------------------------------------------------------------
    def sacar(self, grupos, filtro=None):
        """Copia un pedazo de la malla: (vertices, caras, indices originales)."""
        cs = [c for c, g in zip(self.caras, self.grupo) if g in grupos and (filtro is None or filtro[c].all())]
        i = np.unique(np.concatenate(cs)); m = {k: q for q, k in enumerate(i)}; return self.v[i].copy(), [[m[k] for k in c] for c in cs], i

    def prenda(self, inflar, cortes, tono, suavizar=8, borde=.012, pliegues=None, minimo=.006, grupos=("helper-tights",)):
        """inflar(v, w) da el grosor; cortes: [(punto, normal hacia afuera, filtro(v, w)->bool)]."""
        v, caras, i = self.sacar(grupos); n = self._normales(v, caras); w = self.w[i]; p = v + n * inflar(v, w)[:, None]; p = alisar(p, caras, suavizar)
        d = ((p - v) * n).sum(1); p += n * np.maximum((minimo(v, w) if callable(minimo) else minimo) - d, 0)[:, None]
        if pliegues is not None: p += n * pliegues(v, w)[:, None]
        bm = bmesh.new(); lista = [bm.verts.new(q) for q in p]
        for c in caras: bm.faces.new([lista[k] for k in c])
        for punto, normal, filtro in cortes:
            punto, normal = Vector(punto), Vector(normal).normalized(); pasa = lambda c: filtro is None or filtro(np.array(c)[None], None)[0]
            fs = [f for f in bm.faces if pasa(f.calc_center_median())]; geo = set(fs)
            for f in fs: geo.update(f.edges); geo.update(f.verts)
            bmesh.ops.bisect_plane(bm, geom=list(geo), plane_co=punto, plane_no=normal, dist=1e-5)
            fuera = [f for f in bm.faces if pasa(f.calc_center_median()) and (f.calc_center_median() - punto).dot(normal) > 0]; bmesh.ops.delete(bm, geom=fuera, context="FACES")
        islas(bm)
        if borde:
            bm.normal_update(); orillas = [(e, e.link_loops[0]) for e in bm.edges if e.is_boundary]; par = {}
            for e, _ in orillas:
                for q in e.verts:
                    if q not in par: par[q] = q.co - q.normal * borde
            nuevos = {q: bm.verts.new(c) for q, c in par.items()}
            for e, l in orillas: a, b = l.vert, l.link_loop_next.vert; bm.faces.new((b, a, nuevos[a], nuevos[b]))
        bm.verts.index_update(); out = np.array([q.co for q in bm.verts]); cs = [[q.index for q in f.verts] for f in bm.faces]; bm.free(); return self.agregar(out, cs, tono, tela=True)

    def capa(self, filtro, grosor, tono, suavizar=4, relieve=None, nombre="capa"):
        """Pelo o barba: piel inflada cuyo grosor pasa por cero en el borde y se hunde."""
        v, caras, i = self.sacar(("body",), filtro); n = self._normales(v, caras); g = grosor(v); quedan = [c for c in caras if g[c].max() > -.0012]; p = alisar(v + n * np.maximum(g, 0)[:, None], caras, suavizar); p = p + n * np.minimum(g, 0)[:, None]
        if relieve is not None: p += n * (relieve(v) * np.clip(g / .008, 0, 1))[:, None]
        u = np.unique(np.concatenate(quedan)); m = {k: q for q, k in enumerate(u)}; return self.agregar(p[u], [[m[k] for k in c] for c in quedan], tono, cara=nombre != "pelo")

    def agregar(self, v, caras, tono, pesos=None, tela=False, cara=False, fijo=None, ao=1.):
        """pesos: matriz; fijo: un solo hueso. Sin ninguno se copian del cuerpo mas cercano."""
        v = np.array(v, float)
        if fijo is not None: pesos = np.zeros((len(v), len(NOMBRES))); pesos[:, NOMBRES.index(fijo)] = 1
        t = tono if callable(tono) else (lambda q, c=color(tono): np.tile(c, (len(q), 1)))
        self.partes.append(dict(v=v, f=[list(c) for c in caras], tono=t, w=pesos, tela=tela, cara=cara, ao=ao)); return v

    def tubo(self, puntos, radios, tono, n=12, cerrado=False, arriba=None, **k):
        """radios: (rx, ry) por punto. Seccion ovalada a lo largo de una curva."""
        P = np.array(puntos, float); m = len(P); T = np.roll(P, -1, 0) - np.roll(P, 1, 0) if cerrado else np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9; v, f = [], []
        for q in range(m):
            a = np.array(arriba[q] if arriba is not None and np.ndim(arriba) == 2 else (arriba if arriba is not None else ((0, 0, 1) if abs(T[q][2]) < .9 else (0, 1, 0))), float); y = a - T[q] * a.dot(T[q]); y /= np.linalg.norm(y) + 1e-9; x = np.cross(y, T[q]); rx, ry = radios[q] if np.ndim(radios) == 2 else radios
            for h in range(n): t = math.tau * h / n; v.append(P[q] + x * rx * math.cos(t) + y * ry * math.sin(t))
        for q in range(m if cerrado else m - 1):
            for h in range(n): a, b, c, d = q * n + h, q * n + (h + 1) % n, ((q + 1) % m) * n + (h + 1) % n, ((q + 1) % m) * n + h; f.append([a, b, c, d])
        if not cerrado: f += [list(range(n))[::-1], [(m - 1) * n + h for h in range(n)]]
        return self.agregar(v, f, tono, **k)

    def bola(self, c, r, tono, n=12, m=8, **k):
        r = (r, r, r) if np.isscalar(r) else r; an = [math.pi * (q / m - .5) for q in range(m + 1)]
        v = [(c[0] + r[0] * max(math.cos(a), .02) * math.cos(math.tau * h / n), c[1] + r[1] * max(math.cos(a), .02) * math.sin(math.tau * h / n), c[2] + r[2] * math.sin(a)) for a in an for h in range(n)]
        f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(m) for h in range(n)] + [list(range(n))[::-1], [m * n + h for h in range(n)]]; return self.agregar(v, f, tono, **k)

    # ---- medir sobre lo ya construido ---------------------------------------------------------
    def superficie(self, solo_tela=False):
        v, f = [], []
        if not solo_tela:
            a, b, _ = self.sacar(("body",)); v += list(a); f += b
        for q in self.partes: k = len(v); v += list(q["v"]); f += [[k + i for i in c] for c in q["f"]]
        return BVHTree.FromPolygons([Vector(x) for x in v], f)
    def contorno(self, z, n=32, afuera=.004, centro=(0, 0), tope=.24, arbol=None):
        """Radios de lo mas externo a una altura, sin contar los brazos."""
        arbol = arbol or self.superficie(); r = []
        for h in range(n):
            t = math.tau * h / n; d = Vector((math.cos(t), math.sin(t), 0)); o = Vector((centro[0], centro[1], z)); lejos = .02; q = o
            while True:
                hit = arbol.ray_cast(q, d, tope - lejos)
                if hit[0] is None: break
                lejos = (hit[0] - o).length + .001; q = o + d * lejos
            r.append(lejos)
        r = np.array(r)
        for _ in range(3): r = np.maximum(r, (np.roll(r, 1) + np.roll(r, -1)) / 2)
        return r + afuera
    def anillos(self, zs, radios, tono, pesos=None, centro=(0, 0), tapas=False, **k):
        n = len(radios[0]); v = [(centro[0] + r[h] * math.cos(math.tau * h / n), centro[1] + r[h] * math.sin(math.tau * h / n), z if np.isscalar(z) else z[h]) for z, r in zip(zs, radios) for h in range(n)]
        f = [[q * n + h, q * n + (h + 1) % n, (q + 1) * n + (h + 1) % n, (q + 1) * n + h] for q in range(len(zs) - 1) for h in range(n)]
        if zs[0] if np.isscalar(zs[0]) else zs[0][0] > (zs[-1] if np.isscalar(zs[-1]) else zs[-1][0]): f = [c[::-1] for c in f]
        w = None
        if pesos is not None: w = np.array([self.mezcla(pesos(np.array(q))) for q in v])
        return self.agregar(v, f, tono, pesos=w, tela=True, **k)
    def mezcla(self, d): w = np.zeros(len(NOMBRES)); [w.__setitem__(NOMBRES.index(h), k) for h, k in d.items()]; return w / w.sum()
    def pollera(self, zc, zr):
        """Pesos de una pollera: arriba sigue la cadera y abajo acompana a las dos piernas."""
        def fn(q):
            b = float(suave(zc, zr, q[2])) if zr < zc else 0.; b = float(suave(0, 1, np.clip((zc - q[2]) / (zc - zr), 0, 1))); s = float(suave(-.12, .12, q[0])); baja = float(suave(zr + .02, zr - .22, -q[2] * -1)) if False else float(np.clip((zr - q[2]) / .35, 0, 1)) * .55
            return {"raiz": 1 - .85 * b + 1e-4, "muslo_D": .85 * b * s * (1 - baja), "muslo_I": .85 * b * (1 - s) * (1 - baja), "pierna_D": .85 * b * s * baja, "pierna_I": .85 * b * (1 - s) * baja}
        return fn
    def frente(self, arbol, x, z, sale=.004, atras=False):
        d = Vector((0, -1 if atras else 1, 0)); h = arbol.ray_cast(Vector((x, .6 if atras else -.6, z)), d, 1.2); return np.array(h[0] - d * sale), np.array(h[1])


def alisar(v, caras, veces, k=.5):
    n = len(v); a = np.array([(c[q], c[(q + 1) % len(c)]) for c in caras for q in range(len(c))]); a = np.unique(np.sort(a, 1), axis=0); g = np.bincount(a.ravel(), minlength=n)[:, None].astype(float); v = v.copy()
    for _ in range(veces):
        s = np.zeros_like(v); np.add.at(s, a[:, 0], v[a[:, 1]]); np.add.at(s, a[:, 1], v[a[:, 0]]); v += k * (s / np.maximum(g, 1) - v)
    return v


def islas(bm):
    """Los cortes pueden dejar pedacitos sueltos: se quedan solo los grandes."""
    vistos, grupos = set(), []
    for f in bm.faces:
        if f in vistos: continue
        pila, g = [f], []; vistos.add(f)
        while pila:
            q = pila.pop(); g.append(q)
            for e in q.edges:
                for h in e.link_faces:
                    if h not in vistos: vistos.add(h); pila.append(h)
        grupos.append(g)
    tope = max(map(len, grupos)); bmesh.ops.delete(bm, geom=[f for g in grupos if len(g) < tope * .12 for f in g], context="FACES")
