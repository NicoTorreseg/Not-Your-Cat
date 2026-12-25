"""La camioneta gris de la perrera. Las ruedas, la puerta y las tres trabas son piezas aparte: el juego las mueve.
Uso: python arte/tokio/camioneta.py"""
import math, os, sys
import bpy
from mathutils import Matrix, Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from piezas import Pieza, exportar, materiales, triangulos
SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "vehiculos", "camioneta.glb")
CHAPA, OSCURO, GOMA, HIERRO, VIDRIO, CREMA = "8d9499", "4a4f54", "1d1e20", "6d7378", "20303a", "d9d4c5"


def cuerpo():
    p = Pieza("cuerpo"); p.caja((0, .36, 0), (1.34, .2, 3.3), OSCURO, .02)
    p.caja((0, 1.18, -.5), (1.5, 1.44, 2.4), CHAPA, .05, brillo=1)      # caja de carga: termina a 1.90
    for z in (-1.35, -.92, -.49, -.06, .37): [p.caja((l * .755, 1.2, z), (.02, 1.2, .05), "7d848a", .006) for l in (-1, 1)]      # nervios de la chapa
    p.caja((0, 1.895, -.5), (1.3, .02, 2.2), "7d848a"); [p.caja((l * .69, 1.905, -.5), (.04, .03, 2.3), HIERRO, .01) for l in (-1, 1)]      # canaletas del techo
    # cabina: frente corto y parabrisas inclinado
    p.prisma([(.42, .70), (.42, 1.70), (1.0, 1.70), (1.78, 1.50), (1.88, 1.36), (1.90, .70)], -.735, .735, CHAPA, .035, brillo=1)
    g = Matrix.Rotation(-math.atan2(.20, .78), 3, "X"); p.caja((0, 1.40, 1.612), (1.28, .68, .03), VIDRIO, .012, g, 1)
    for l in (-1, 1): p.prisma([(1.06, .84), (1.06, 1.56), (1.68, 1.40), (1.70, .84)], l * .745 - .01, l * .745 + .01, VIDRIO, .0, 1); p.caja((l * .75, .8, 1.18), (.02, .03, .14), OSCURO); p.caja((l * .86, 1.24, 1.56), (.12, .22, .06), OSCURO, .02)
    p.caja((0, .74, 1.705), (.7, .12, .03), OSCURO, .01); p.caja((0, .43, 1.71), (1.44, .16, .1), HIERRO, .03); p.caja((0, .58, 1.722), (.34, .11, .02), "e9e6da", .004)
    for l in (-1, 1): p.cilindro((l * .54, .76, 1.69), (l * .54, .76, 1.735), .105, "fff1c4", 14, brillo=2); p.caja((l * .56, .56, 1.712), (.18, .06, .02), "f0a040", .005, brillo=2); p.caja((l * .69, .62, -1.70), (.09, .22, .03), "c23a32", .008, brillo=2)
    for l in (-1, 1):      # la huella tachada, a los costados
        x = l * .764; c = Vector((x, 1.28, -.5)); p.cilindro(c - Vector((l * .006, 0, 0)), c + Vector((l * .004, 0, 0)), .30, CREMA, 24)
        for dy, dz, r in ((-.06, 0, .095), (.075, -.115, .042), (.12, -.04, .046), (.12, .04, .046), (.075, .115, .042)): p.cilindro(c + Vector((0, dy, dz)), c + Vector((l * .009, dy, dz)), r, OSCURO, 12)
        p.caja(c + Vector((l * .008, 0, 0)), (.012, .05, .58), "b3423a", 0, Matrix.Rotation(math.radians(45), 3, "X"))
    # atras: marco y piso de la jaula, abiertos para que se vea quien esta adentro
    p.caja((0, 1.16, -1.695), (1.2, 1.2, .02), "23272a"); p.caja((0, .46, -1.76), (1.3, .08, .14), HIERRO, .02)
    p.cilindro((.5, 1.72, .95), (.62, 2.35, .80), .008, GOMA, 6); p.bola((.62, 2.35, .80), .02, "b3423a", partes=6); return p


def rueda(n, x, z):
    p = Pieza(f"rueda_{n}", (x, .27, z)); l = 1 if x > 0 else -1; p.cilindro((x - .085, .27, z), (x + .085, .27, z), .27, GOMA, 20); p.cilindro((x + l * .07, .27, z), (x + l * .095, .27, z), .165, "b9bdc0", 16, brillo=1); p.cilindro((x + l * .09, .27, z), (x + l * .11, .27, z), .05, OSCURO, 10)
    for k in range(5): a = math.tau * k / 5; p.cilindro((x + l * .088, .27 + .1 * math.sin(a), z + .1 * math.cos(a)), (x + l * .1, .27 + .1 * math.sin(a), z + .1 * math.cos(a)), .025, OSCURO, 6)
    return p


def puerta():
    p = Pieza("puerta", (-.6, 1.16, -1.72)); [p.caja((x, 1.16, -1.735), (.05, 1.22, .04), HIERRO, .008) for x in (-.6, .6)]; [p.caja((0, y, -1.735), (1.24, .05, .04), HIERRO, .008) for y in (.56, 1.16, 1.76)]
    for i in range(1, 9): x = -.6 + i * 1.2 / 9; p.cilindro((x, .56, -1.735), (x, 1.76, -1.735), .011, "a7adb1", 6)
    return p


def traba(n, y): p = Pieza(f"traba_{n}", (.5, y, -1.765)); p.caja((.58, y, -1.765), (.2, .045, .03), "caa84a", .008, brillo=1); p.bola((.5, y, -1.79), .03, "caa84a", partes=8, brillo=1); return p


bpy.ops.wm.read_factory_settings(use_empty=True); m = materiales(); os.makedirs(os.path.dirname(SALIDA), exist_ok=True); cuerpo().objeto(m)
for i, (x, z) in enumerate(((.66, 1.12), (-.66, 1.12), (.66, -1.05), (-.66, -1.05))): rueda(i + 1, x, z).objeto(m)
puerta().objeto(m); [traba(i + 1, y).objeto(m) for i, y in enumerate((1.62, 1.16, .7))]
exportar(SALIDA); print("camioneta", triangulos(), "triangulos")
