"""Objetos sueltos del pueblo y accesorios del gato. Uso: python arte/pueblo/objetos.py"""
import math, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from taller import Figura, exportar, limpiar
JUEGO = os.path.join(AQUI, "..", "..", "juego"); COSAS = os.path.join(JUEGO, "mundo", "objetos", "modelos"); PUESTOS = os.path.join(JUEGO, "personajes", "accesorios")
Z = (0, 0, 1)


def balde(f):
    f.tubo([((0, 0, -.13), .10, .10, {}, Z), ((0, 0, .13), .13, .13, {}, Z), ((0, 0, .13), .115, .115, {}, Z), ((0, 0, -.09), .09, .09, {}, Z)], "b98350", 18)
    for z, r in ((-.07, .109), (.07, .125)): f.tubo([((0, 0, z - .012), r, r, {}, Z), ((0, 0, z + .012), r + .003, r + .003, {}, Z)], "5f676b", 18)
    f.tubo([((.125 * math.cos(t), 0, .12 + .13 * math.sin(t)), .009, .009, {}) for t in [math.pi * i / 10 for i in range(11)]], "5f676b", 6)
def pescado(f):       # largo en X: cruzado en la boca
    f.tubo([((-.13, 0, 0), .012, .008, {}), ((-.09, 0, 0), .034, .018, {}), ((-.02, 0, 0), .048, .024, {}), ((.05, 0, 0), .036, .018, {}), ((.10, 0, 0), .012, .008, {})], "6f9fc0", 12)
    f.tubo([((-.10, 0, -.012), .022, .014, {}), ((-.02, 0, -.018), .036, .021, {}), ((.06, 0, -.012), .02, .012, {})], "e8eef0", 10); f.tubo([((.09, 0, 0), .012, .006, {}, (1, 0, 0)), ((.15, 0, 0), .055, .004, {}, (1, 0, 0))], "4f7f9f", 10)
    for y in (1, -1): f.bola((-.10, y * .015, .010), .008, "1c1c22", None, 7, 5)
def taza(f):
    f.tubo([((0, 0, -.045), .028, .028, {}, Z), ((0, 0, -.02), .043, .043, {}, Z), ((0, 0, .045), .046, .046, {}, Z), ((0, 0, .045), .039, .039, {}, Z), ((0, 0, -.02), .034, .034, {}, Z)], "f3efe4", 16)
    f.tubo([((0, 0, .008), .0468, .0468, {}, Z), ((0, 0, .024), .0472, .0472, {}, Z)], "3f6fa5", 16)
def sandalia(f):
    f.tubo([((0, -.11, 0), .032, .010, {}, (0, 1, 0)), ((0, -.08, 0), .046, .012, {}, (0, 1, 0)), ((0, .02, 0), .040, .012, {}, (0, 1, 0)), ((0, .10, 0), .038, .012, {}, (0, 1, 0)), ((0, .12, 0), .024, .010, {}, (0, 1, 0))], "d8b56a", 14)
    for x in (1, -1): f.tubo([((0, -.065, .012), .007, .007, {}), ((x * .026, -.03, .035), .007, .007, {}), ((x * .040, .03, .008), .007, .007, {})], "a8322d", 6)
def redes(f):
    import random; r = random.Random(3)
    for i in range(26):
        a, b, h = r.uniform(.12, .5), r.uniform(.1, .36), r.uniform(.02, .12); c = (r.uniform(-.25, .25), r.uniform(-.2, .2)); d = r.uniform(0, 6)
        f.tubo([((c[0] + a * math.cos(d + t), c[1] + b * math.sin(d + t), h + .05 * math.sin(2 * t + i)), .007, .007, {}) for t in [math.tau * k / 14 for k in range(15)]], ("3f7f78", "4f938a", "356b66")[i % 3], 4)
    for i in range(7): t = math.tau * i / 7; f.bola((.55 * math.cos(t), .42 * math.sin(t), .05), .05, ("e2603f", "f1ead6")[i % 2], None, 10, 6)
def campana(f):
    f.tubo([((0, 0, .32), .03, .03, {}, Z), ((0, 0, .27), .15, .15, {}, Z), ((0, 0, .12), .20, .20, {}, Z), ((0, 0, -.22), .235, .235, {}, Z), ((0, 0, -.30), .27, .27, {}, Z), ((0, 0, -.30), .22, .22, {}, Z), ((0, 0, .1), .17, .17, {}, Z)], "5f7f6a", 22)
    for z, r_ in ((.10, .206), (-.12, .228)): f.tubo([((0, 0, z - .014), r_, r_, {}, Z), ((0, 0, z + .014), r_, r_, {}, Z)], "8fae8f", 22)
def lata(f):
    f.tubo([((0, 0, -.055), .034, .034, {}, Z), ((0, 0, -.048), .038, .038, {}, Z), ((0, 0, .048), .038, .038, {}, Z), ((0, 0, .055), .034, .034, {}, Z), ((0, 0, .055), .001, .001, {}, Z)], "c8d0d4", 14); f.tubo([((0, 0, -.036), .0392, .0392, {}, Z), ((0, 0, .036), .0392, .0392, {}, Z)], "d2452f", 14); f.tubo([((0, 0, -.008), .0398, .0398, {}, Z), ((0, 0, .010), .0398, .0398, {}, Z)], "f4ead2", 14)
def sonajero(f):      # el cascabel de regalo, con su cinta
    f.bola((0, 0, 0), .042, "f0c33c", None, 14, 10); f.caja((0, -.040, -.010), (.05, .012, .008), "6b4a12"); f.caja((0, 0, .044), (.02, .02, .016), "c89a2a")
    for s in (1, -1): f.bola((s * .030, 0, .058), .020, "c8382f", None, 8, 6)
def flor(f):
    f.tubo([((-.10, 0, 0), .005, .005, {}), ((.05, 0, .006), .005, .005, {})], "5f8f4a", 6); f.bola((-.03, .014, .004), .014, "6fa055", None, 6, 5)
    for k in range(6): a = math.tau * k / 6; f.bola((.066, .028 * math.cos(a), .008 + .028 * math.sin(a)), .017, "f7a6c0", None, 7, 5)
    f.bola((.075, 0, .008), .014, "f4c04a", None, 8, 6)
def fideos(f):        # la caja atada con un pano
    f.caja((0, 0, 0), (.17, .13, .09), "f3ead6"); f.caja((0, 0, .012), (.174, .134, .03), "c8382f"); f.caja((0, 0, .048), (.18, .14, .012), "e2d4b4"); f.tubo([((.0, .05 * math.cos(t), .055 + .05 * math.sin(t)), .006, .006, {}) for t in [math.pi * i / 8 for i in range(9)]], "c8382f", 6)
def pedazo(f):        # un pedazo de foto
    v = [(-.08, -.05, 0), (.02, -.065, .004), (.085, -.02, 0), (.06, .055, .006), (-.03, .06, 0), (-.075, .02, .004)]; f.malla([(0, 0, .008)] + v, [(0, i + 1, (i + 1) % 6 + 1) for i in range(6)], "f4ecd8"); w = [(x * .8, y * .78, z + .003) for x, y, z in v]; f.malla([(0, 0, .012)] + w, [(0, i + 1, (i + 1) % 6 + 1) for i in range(6)], "a8825a"); f.malla([(0, 0, .004)] + v, [(0, (i + 1) % 6 + 1, i + 1) for i in range(6)], "e6dcc4")
def pasto(f):
    import random; r = random.Random(5)
    for i in range(150):
        x, y, h, a = r.uniform(-.55, .55), r.uniform(-.55, .55), r.uniform(.24, .44), r.uniform(0, 6.3); d = r.uniform(.03, .13); w = .016; c, s_ = math.cos(a), math.sin(a)
        f.malla([(x - w * s_, y + w * c, 0), (x + w * s_, y - w * c, 0), (x + c * d * .4 + w * .6 * s_, y + s_ * d * .4 - w * .6 * c, h * .6), (x + c * d, y + s_ * d, h)], [(0, 1, 2), (0, 2, 3), (2, 1, 0), (3, 2, 0)], ("5f8f4a", "6fa055", "527f42", "86b062")[i % 4])
def sombrero(f):
    f.tubo([((0, 0, -.004), .155, .155, {}, Z), ((0, 0, .012), .10, .10, {}, Z), ((0, 0, .055), .062, .062, {}, Z), ((0, 0, .095), .016, .016, {}, Z)], "e0bd6b", 20); f.tubo([((0, 0, .018), .096, .096, {}, Z), ((0, 0, .034), .083, .083, {}, Z)], "c1443c", 20)
def gorro(f):         # de Navidad: el frente mira a -Y
    f.tubo([((.064 * math.cos(t), .064 * math.sin(t), .012), .017, .017, {}) for t in [math.tau * k / 20 for k in range(21)]], "f6f3ec", 8, False)
    f.tubo([((0, 0, .010), .064, .064, {}, Z), ((.002, .004, .050), .054, .054, {}, Z), ((.012, .014, .088), .038, .038, {}, Z), ((.034, .024, .112), .024, .024, {}, Z), ((.058, .030, .112), .012, .012, {}, Z)], "d2362e", 16); f.bola((.068, .032, .098), .021, "f6f3ec", None, 10, 8)
def corona(f):
    f.tubo([((.060 * math.cos(t), .060 * math.sin(t), .010), .008, .008, {}) for t in [math.tau * k / 20 for k in range(21)]], "5f8f4a", 6, False)
    for k in range(9):
        t = math.tau * k / 9 - math.pi / 2; x, y = .062 * math.cos(t), .062 * math.sin(t); c = ("f7b6cc", "fff4e2", "f4c04a")[k % 3]
        for j in range(5): a = math.tau * j / 5; f.bola((x - .012 * math.sin(t) * math.cos(a), y + .012 * math.cos(t) * math.cos(a), .016 + .012 * math.sin(a)), .0085, c, None, 6, 5)
        f.bola((x * 1.10, y * 1.10, .016), .007, "f0a63c" if k % 3 != 2 else "8a5a2a", None, 6, 5)
def lentes(f):
    for s in (1, -1):
        f.tubo([((s * .034, -.008, 0), .029, .025, {}, (0, 1, 0)), ((s * .034, .000, 0), .029, .025, {}, (0, 1, 0))], "c8382f", 16); f.tubo([((s * .034, -.0095, 0), .024, .020, {}, (0, 1, 0)), ((s * .034, -.007, 0), .024, .020, {}, (0, 1, 0))], "1d2030", 16)
        f.caja((s * .064, .030, .004), (.005, .075, .008), "c8382f")
    f.caja((0, -.004, .006), (.014, .006, .007), "c8382f")
def pescadito(f):     # un pescado a cuestas, mirando para adelante
    f.tubo([((0, -.085, .034), .012, .012, {}), ((0, -.062, .040), .034, .036, {}), ((0, -.010, .042), .046, .046, {}), ((0, .045, .042), .030, .034, {}), ((0, .078, .044), .010, .013, {})], "f08a5a", 14)
    f.tubo([((0, -.055, .022), .024, .018, {}), ((0, -.010, .014), .036, .024, {}), ((0, .038, .024), .020, .018, {})], "fbe6d2", 12)
    f.tubo([((0, .072, .044), .006, .012, {}), ((0, .118, .052), .005, .046, {})], "e06a3e", 10); f.malla([(-.004, -.03, .080), (.004, -.03, .080), (0, .012, .116), (-.004, .034, .076), (.004, .034, .076)], [(0, 1, 2), (3, 2, 4), (0, 2, 3), (1, 4, 2)], "e06a3e")
    for s in (1, -1): f.bola((s * .030, -.056, .050), .012, "ffffff", None, 8, 6); f.bola((s * .037, -.061, .051), .007, "1c1c22", None, 7, 5)
def panuelo(f):
    f.tubo([((.060 * math.cos(t), .056 * math.sin(t), -.012 * math.sin(t)), .013, .015, {}) for t in [math.tau * k / 20 for k in range(21)]], "c8382f", 8, False)
    f.malla([(-.045, -.058, .0), (.045, -.058, .0), (0, -.078, -.075), (-.045, -.050, .0), (.045, -.050, .0), (0, -.066, -.072)], [(0, 1, 2), (5, 4, 3), (0, 2, 5, 3), (1, 4, 5, 2)], "c8382f"); f.bola((0, .062, .008), .017, "c8382f", None, 8, 6)
def cascabel(f):
    f.tubo([((.058 * math.cos(t), .054 * math.sin(t), -.012 * math.sin(t)), .007, .010, {}) for t in [math.tau * k / 20 for k in range(21)]], "2f6fae", 8, False); f.bola((0, -.066, -.016), .023, "f0c33c", None, 12, 8); f.caja((0, -.089, -.022), (.026, .006, .005), "6b4a12")


for carpeta, lista in ((COSAS, (balde, pescado, taza, sandalia, redes, campana, lata, sonajero, flor, fideos, pedazo, pasto)), (PUESTOS, (sombrero, panuelo, cascabel, gorro, corona, lentes, pescadito))):
    for fn in lista:
        limpiar(); f = Figura(); fn(f); k = .68 if fn is sombrero else 1; f.v = [(x * k, y * k, z * k) for x, y, z in f.v]; o = f.objeto(fn.__name__, 45); exportar(os.path.join(carpeta, fn.__name__ + ".glb")); print(fn.__name__, len(o.data.polygons), "caras")
