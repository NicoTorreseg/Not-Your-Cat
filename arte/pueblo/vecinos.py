"""Los tres vecinos: cuerpo, esqueleto y animaciones. Uso: python arte/pueblo/vecinos.py"""
import math, os, sys
import bpy
from mathutils import Euler, Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from taller import Figura, exportar, limpiar, rgb
SALIDA = os.path.join(AQUI, "..", "..", "juego", "personajes", "vecinos")
PIEL = "e8b48c"
HUESOS = {  # nombre: (padre, cabeza, cola)
    "raiz": (None, (0, 0, .62), (0, 0, .74)), "torso": ("raiz", (0, 0, .74), (0, 0, 1.06)), "cabeza": ("torso", (0, 0, 1.08), (0, 0, 1.5)),
    "ceja_D": ("cabeza", (.075, -.2, 1.365), (.075, -.26, 1.365)), "ceja_I": ("cabeza", (-.075, -.2, 1.365), (-.075, -.26, 1.365)), "boca": ("cabeza", (0, -.2, 1.2), (0, -.26, 1.2))}
for s, x in (("D", 1), ("I", -1)):
    HUESOS.update({f"brazo_{s}": ("torso", (x*.19, 0, 1.0), (x*.25, 0, .8)), f"antebrazo_{s}": (f"brazo_{s}", (x*.25, 0, .8), (x*.28, -.02, .58)),
                   f"muslo_{s}": ("raiz", (x*.09, 0, .6), (x*.09, 0, .33)), f"pierna_{s}": (f"muslo_{s}", (x*.09, 0, .33), (x*.09, 0, .06))})


def cuerpo(f, k):
    """k: colores y proporciones de cada vecino."""
    T, R, C = {"torso": 1.}, {"raiz": 1.}, {"cabeza": 1.}; m = {"torso": .5, "raiz": .5}; g = k["panza"]
    if k["tunica"]:
        f.tubo([((0, 0, .10), .245, .235, {"raiz": 1.}), ((0, 0, .32), .222, .20, {"raiz": 1.}), ((0, 0, .60), .185*g, .155*g, R), ((0, 0, .74), .18*g, .15*g, m)], k["falda"], 18)
    f.tubo([((0, 0, .56), .165*g, .14*g, R), ((0, -.012*g, .66), .19*g, .165*g, R), ((0, -.012*g, .78), .19*g, .165*g, m), ((0, 0, .92), .178, .14, T), ((0, 0, 1.03), .15, .115, T), ((0, 0, 1.09), .07, .065, T)], k["ropa"], 18)
    f.tubo([((0, -.012*g, .69), .197*g, .172*g, m, (0, 0, 1)), ((0, -.012*g, .74), .201*g, .176*g, m, (0, 0, 1)), ((0, -.012*g, .80), .197*g, .172*g, m, (0, 0, 1))], k["faja"], 18)
    for x in (1, -1):      # solapas cruzadas
        f.tubo([((x*.075, -.10, 1.05), .02, .018, T), ((x*.05, -.142, .95), .024, .016, T), ((-x*.01, -.162*max(1, g*.97), .81), .024, .014, m)], k["solapa"], 8)
    for s, x in (("D", 1), ("I", -1)):
        b, a, u, p = {f"brazo_{s}": 1.}, {f"antebrazo_{s}": 1.}, {f"muslo_{s}": 1.}, {f"pierna_{s}": 1.}; ba = {f"brazo_{s}": .5, f"antebrazo_{s}": .5}; up = {f"muslo_{s}": .5, f"pierna_{s}": .5}
        w = k["manga"]
        f.tubo([((x*.13, 0, 1.03), .06, .06, {"torso": 1.}), ((x*.19, 0, 1.0), .068, .072, b), ((x*.225, 0, .89), .06*w, .065*w, b), ((x*.25, 0, .8), .06*w, .066*w, ba), ((x*.265, -.01, .70), .068*w, .072*w, a)], k["ropa"], 12)
        f.tubo([((x*.262, -.01, .72), .038, .038, a), ((x*.275, -.015, .62), .034, .034, a)], PIEL, 10); f.bola((x*.281, -.022, .575), (.045, .05, .055), PIEL, f"antebrazo_{s}", 10, 6)
        f.tubo([((x*.09, 0, .62), .085, .09, u), ((x*.09, 0, .45), .078, .082, u), ((x*.09, 0, .33), .068, .072, up), ((x*.09, 0, .20), .06, .064, p), ((x*.09, 0, .08), .056, .06, p)], k["pantalon"], 12)
        f.bola((x*.09, -.035, .045), (.062, .105, .05), k["zapato"], f"pierna_{s}", 12, 6)
        if k["bota"]: f.tubo([((x*.09, 0, .05), .07, .074, p), ((x*.09, 0, .26), .076, .08, p)], k["zapato"], 12)
    # cabeza grande, cara simple: se lee de lejos en una pantalla chica
    f.tubo([((0, 0, 1.05), .06, .06, T), ((0, 0, 1.13), .06, .06, C)], PIEL, 10)
    f.bola((0, 0, 1.31), (.205, .195, .21), PIEL, "cabeza", 20, 14); f.bola((0, -.045, 1.235), (.165, .15, .125), PIEL, "cabeza", 18, 9)
    for s, x in (("D", 1), ("I", -1)):
        f.bola((x*.205, .01, 1.29), (.03, .045, .055), PIEL, "cabeza", 8, 6); f.bola((x*.075, -.184, 1.305), (.02, .016, .031), "2b211f", "cabeza", 10, 6); f.bola((x*.068, -.199, 1.316), .007, "ffffff", "cabeza", 6, 4)
        f.bola((x*.12, -.158, 1.245), (.032, .02, .02), "e2937a", "cabeza", 8, 5)
        f.tubo([((x*.045, -.193, 1.36), .009, .011, {f"ceja_{s}": 1.}), ((x*.078, -.192, 1.367), .012, .014, {f"ceja_{s}": 1.}), ((x*.112, -.176, 1.362), .008, .010, {f"ceja_{s}": 1.})], k["ceja"], 8)
    f.bola((0, -.205, 1.265), (.026, .026, .023), "dd9f78", "cabeza", 10, 6); f.bola((0, -.186, 1.198), (.036, .014, .011), "7a3b34", "boca", 10, 6)


def pescador(f):
    cuerpo(f, dict(panza=1.16, tunica=False, falda="", ropa="2f5f8f", faja="f0ead8", solapa="f0ead8", manga=1.05, pantalon="3a4350", zapato="2d3a34", bota=True, ceja="e9e6df"))
    C = {"cabeza": 1.}
    f.bola((0, .02, 1.36), (.212, .2, .185), "d9d6cf", "cabeza", 20, 9, (-.35, 1)); f.tubo([((0, -.0, 1.40), .213, .204, C, (0, 0, 1)), ((0, 0, 1.45), .200, .192, C, (0, 0, 1))], "f4f0e6", 22)
    f.bola((.17, .12, 1.44), (.045, .05, .04), "f4f0e6", "cabeza", 8, 6); f.bola((0, -.06, 1.185), (.168, .15, .105), "e9e6df", "cabeza", 18, 8, (-1, .35))
    for x in (1, -1): f.tubo([((x*.01, -.215, 1.226), .02, .016, C), ((x*.055, -.208, 1.214), .017, .014, C), ((x*.095, -.182, 1.196), .008, .008, C)], "e9e6df", 8)


def posadera(f):
    cuerpo(f, dict(panza=1.0, tunica=True, falda="c9667f", ropa="d9768e", faja="e9c35a", solapa="fbf3ea", manga=1.35, pantalon="fbf3ea", zapato="fbf3ea", bota=False, ceja="3a2a26"))
    f.bola((0, .03, 1.35), (.222, .205, .195), "33262a", "cabeza", 20, 10, (-.55, 1)); f.bola((0, .06, 1.56), (.095, .09, .08), "33262a", "cabeza", 14, 8)
    for x in (1, -1): f.bola((x*.13, -.13, 1.44), (.10, .075, .055), "33262a", "cabeza", 12, 6)
    f.bola((.13, .03, 1.52), (.035, .02, .035), "e9c35a", "cabeza", 8, 5); f.bola((-.10, .05, 1.57), (.03, .03, .03), "e2566c", "cabeza", 8, 5)
    f.tubo([((0, -.152, .70), .115, .035, {"raiz": 1.}, (0, 0, 1)), ((0, -.185, .45), .14, .035, {"raiz": 1.}, (0, 0, 1)), ((0, -.215, .24), .15, .03, {"raiz": 1.}, (0, 0, 1))], "fffaf0", 14)
    a = {"antebrazo_D": 1.}       # la escoba va en la mano
    f.tubo([((.283, .30, .60), .014, .014, a), ((.283, -.42, .56), .014, .014, a)], "a9764a", 8); f.tubo([((.283, -.42, .56), .03, .03, a), ((.283, -.56, .55), .05, .085, a), ((.283, -.72, .54), .05, .13, a)], "d9b25f", 10)


def monje(f):
    cuerpo(f, dict(panza=1.03, tunica=True, falda="d9822b", ropa="e08f35", faja="7a4a2a", solapa="7a4a2a", manga=1.5, pantalon="d9822b", zapato="a9764a", bota=False, ceja="f1efe9"))
    f.tubo([((-.13, -.06, 1.06), .05, .035, {"torso": 1.}), ((0, -.165, .90), .055, .03, {"torso": 1.}), ((.15, -.10, .74), .05, .035, {"raiz": .5, "torso": .5})], "7a4a2a", 10)
    for i in range(15):
        t = math.pi * (i / 14); f.bola((.115 * math.cos(t), -.135 - .055 * math.sin(t), 1.03 - .15 * math.sin(t)), .017, "5b2f22", "torso", 7, 5)


def viajera(f):
    """La mujer de los suenos: capa, sombrero ancho y un farol. La cara queda en sombra."""
    cuerpo(f, dict(panza=1.0, tunica=True, falda="3c4a6b", ropa="46567c", faja="c98a4b", solapa="e9dfcb", manga=1.3, pantalon="2f3a55", zapato="5a4334", bota=True, ceja="5b4636"))
    C, T, a = {"cabeza": 1.}, {"torso": 1.}, {"antebrazo_D": 1.}; Z = (0, 0, 1)
    f.bola((0, .035, 1.31), (.225, .205, .225), "6b4a38", "cabeza", 20, 10, (-.9, 1)); f.tubo([((0, .13, 1.2), .07, .06, C), ((0, .17, 1.0), .06, .05, T), ((0, .175, .78), .03, .03, T)], "6b4a38", 10)
    f.tubo([((0, 0, 1.40), .40, .40, C, Z), ((0, 0, 1.425), .24, .24, C, Z), ((0, 0, 1.52), .16, .16, C, Z), ((0, 0, 1.60), .05, .05, C, Z)], "c9a66b", 24); f.tubo([((0, 0, 1.43), .235, .235, C, Z), ((0, 0, 1.465), .205, .205, C, Z)], "8f3f3a", 24)
    f.tubo([((0, .02, 1.07), .13, .12, T, Z), ((0, .035, .95), .225, .18, T, Z), ((0, .05, .72), .25, .21, {"torso": .5, "raiz": .5}, Z)], "2f3b5c", 18, False)
    f.tubo([((.28, -.03, .56), .010, .010, a), ((.28, -.05, .48), .010, .010, a)], "3a3030", 6); f.tubo([((.28, -.05, .48), .055, .055, a, Z), ((.28, -.05, .455), .062, .062, a, Z)], "3a3030", 12); f.tubo([((.28, -.05, .455), .05, .05, a, Z), ((.28, -.05, .35), .05, .05, a, Z)], "ffd98a", 12); f.tubo([((.28, -.05, .35), .062, .062, a, Z), ((.28, -.05, .33), .055, .055, a, Z)], "3a3030", 12)


G = math.radians; S = lambda t, k=1, d=0: math.sin(math.tau * (t * k + d))
def quieto(t): return {"torso": (1.5*S(t), 0, 0), "cabeza": (0, 0, 9*S(t)), "brazo_D": (2*S(t), 0, 0), "brazo_I": (2*S(t), 0, 0)}
PASO = 1.0      # las tunicas dan pasos cortos: si no, las piernas las atraviesan
def caminar(t, a=26, codo=18, incl=4):
    a, brazo = a * PASO, a; c = S(t); return {"torso": (incl, 0, 5*c), "raiz_z": -.012 + .014*S(t, 2, .1), "cabeza": (-incl*.6, 0, -4*c), "muslo_D": (-a*c, 0, 0), "muslo_I": (a*c, 0, 0),
        "pierna_D": (max(0, -S(t, 1, .16))*a*1.5, 0, 0), "pierna_I": (max(0, S(t, 1, .16))*a*1.5, 0, 0), "brazo_D": (brazo*.9*c, 0, 0), "brazo_I": (-brazo*.9*c, 0, 0), "antebrazo_D": (-codo, 0, 0), "antebrazo_I": (-codo, 0, 0)}
def correr(t):
    p = caminar(t, 46, 75, 16); p["raiz_z"] = -.02 + .05*abs(S(t)); p.update({"ceja_D": (0, -26, 0), "ceja_I": (0, 26, 0), "ceja_z": -.012, "boca_s": (1.1, 1, 2.6)}); return p
def trabajar(t): return {"torso": (17 + 4*S(t, 2), 0, 0), "cabeza": (6, 0, 0), "brazo_D": (-42 + 15*S(t, 2), 0, 0), "brazo_I": (-42 - 15*S(t, 2), 0, 0), "antebrazo_D": (-28, 0, 0), "antebrazo_I": (-28, 0, 0)}
def enojo(t):
    z = abs(S(t, 2)); return {"raiz_z": .028*z, "torso": (4 + 4*S(t, 4), 0, 0), "cabeza": (4, 6*S(t, 4), 0), "brazo_D": (-150 + 22*S(t, 4), 0, 0), "antebrazo_D": (-62, 0, 0), "brazo_I": (18, -28, 0), "antebrazo_I": (-70, 0, 0),
        "ceja_D": (0, -28, 0), "ceja_I": (0, 28, 0), "ceja_z": -.016, "boca_s": (1.15, 1, 3.4)}
def cansado(t):
    r = S(t, 2); return {"raiz_z": -.045, "torso": (36 + 5*r, 0, 0), "cabeza": (-14 + 4*r, 0, 0), "muslo_D": (-24, 0, 0), "muslo_I": (-24, 0, 0), "pierna_D": (40, 0, 0), "pierna_I": (40, 0, 0), "brazo_D": (-50, 0, 0), "brazo_I": (-50, 0, 0),
        "antebrazo_D": (6, 0, 0), "antebrazo_I": (6, 0, 0), "ceja_D": (0, 16, 0), "ceja_I": (0, -16, 0), "ceja_z": .01, "boca_s": (.9, 1, 2.4 + .8*r)}
def carino(t):
    return {"raiz_z": -.02, "torso": (9, 5*S(t, 1), 0), "cabeza": (5, 11*S(t, 1), 0), "brazo_D": (-58, 0, -14), "brazo_I": (-58, 0, 14), "antebrazo_D": (-88, 0, -30), "antebrazo_I": (-88, 0, 30), "ceja_D": (0, 10, 0), "ceja_I": (0, -10, 0), "ceja_z": .022, "boca_s": (1.45, 1, 1.7)}
ACC = [("quieto", 75, quieto), ("caminar", 30, caminar), ("correr", 17, correr), ("trabajar", 66, trabajar), ("enojo", 30, enojo), ("cansado", 60, cansado), ("carino", 60, carino)]


def esqueleto(o):
    ar = bpy.data.armatures.new("esqueleto"); e = bpy.data.objects.new("esqueleto", ar); bpy.context.scene.collection.objects.link(e)
    bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = e; e.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for n, (p, a, b) in HUESOS.items():
        h = ar.edit_bones.new(n); h.head, h.tail = a, b; h.parent = ar.edit_bones[p] if p else None
    bpy.ops.object.mode_set(mode="OBJECT"); o.parent = e; m = o.modifiers.new("esqueleto", "ARMATURE"); m.object = e; return e


def animar(e):
    for b in e.pose.bones: b.rotation_mode = "QUATERNION"
    for nombre, n, fn in ACC:
        ac = bpy.data.actions.new(nombre); ac.use_fake_user = True; e.animation_data_create(); e.animation_data.action = ac
        for k in range(0, n + 1):
            if k % 2 and k != n: continue
            po = fn((k % n) / n)
            for b in e.pose.bones:
                R = b.bone.matrix_local.to_3x3(); x, y, z = po.get(b.name, (0, 0, 0))
                giro = Euler((G(x), G(y), G(z))).to_matrix(); b.rotation_quaternion = (R.inverted() @ giro @ R).to_quaternion(); b.keyframe_insert("rotation_quaternion", frame=k)
                if b.name == "raiz": b.location = R.inverted() @ Vector((0, 0, po.get("raiz_z", 0))); b.keyframe_insert("location", frame=k)
                if b.name.startswith("ceja"): b.location = R.inverted() @ Vector((0, 0, po.get("ceja_z", 0))); b.keyframe_insert("location", frame=k)
                if b.name == "boca":
                    s = po.get("boca_s", (1, 1, 1)); b.scale = (s[0], s[1], s[2]); b.keyframe_insert("scale", frame=k)
    e.animation_data.action = bpy.data.actions["quieto"]


if __name__ == "__main__":
    for nombre, fn in (("pescador", pescador), ("posadera", posadera), ("monje", monje), ("viajera", viajera)):
        limpiar(); f = Figura(); PASO = 1.0 if nombre == "pescador" else .36; fn(f); o = f.objeto(nombre, 60); animar(esqueleto(o)); exportar(os.path.join(SALIDA, nombre + ".glb"), True)
        print(nombre, sum(len(p.vertices) - 2 for p in o.data.polygons), "triangulos"); bpy.ops.wm.save_as_mainfile(filepath=f"/tmp/{nombre}.blend")
