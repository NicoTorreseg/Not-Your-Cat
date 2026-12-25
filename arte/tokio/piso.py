"""El suelo del barrio, pintado entero en una imagen: asfalto, baldosas, lineas, tapas y manchas. Otra imagen chica guarda
donde cae la luz de los faroles y el reflejo de los locales. Uso: python arte/tokio/piso.py, despues de barrio.py."""
import json, math, os, random, sys
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from plano import CALLES, ESTE, LOTES, NORTE, OESTE, SUR, VEREDA_N, VEREDA_S
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "barrio"); ANCHO, ALTO = 2048, 1050; E = ANCHO / (ESTE - OESTE)
azar = np.random.default_rng(4); r = random.Random(4)
X = lambda x: (x - OESTE) * E
Z = lambda z: (z - NORTE) * E
rgb = lambda t: tuple(int(t[i:i + 2], 16) for i in (0, 2, 4))


def ruido(grano, fuerza):
    """Manchas suaves de ese tamano en metros."""
    a, h = max(2, int((ESTE - OESTE) / grano)), max(2, int((SUR - NORTE) / grano)); return cv2.resize(azar.normal(size=(h, a)).astype(np.float32), (ANCHO, ALTO), interpolation=cv2.INTER_CUBIC) * fuerza


im = Image.new("RGB", (ANCHO, ALTO), rgb("8b857b")); d = ImageDraw.Draw(im)
caja = lambda x0, x1, z0, z1, c, **k: d.rectangle((X(x0), Z(z0), X(x1), Z(z1)), fill=c if isinstance(c, tuple) else rgb(c), **k)
for n, (x0, x1, z0, z1) in CALLES.items(): caja(x0, x1, z0, z1, "5a5c62" if n not in ("callejon", "pasaje") else "77736d")
caja(*LOTES["placita"], "9a8568"); caja(*LOTES["obra"], "a08f72")


def baldosas(x0, x1, z0, z1, a, h, tonos, junta="8a8076"):
    caja(x0, x1, z0, z1, junta); f = 0
    while z0 + f * h < z1 - .01:
        x = x0 - (a / 2 if f % 2 else 0)
        while x < x1: p, q = max(x, x0), min(x + a, x1); k = r.uniform(.93, 1.05); c = tuple(min(255, int(v * k)) for v in rgb(r.choice(tonos))); (q > p) and d.rectangle((X(p) + 1, Z(z0 + f * h) + 1, X(q) - 1, min(Z(z0 + (f + 1) * h), Z(z1)) - 1), fill=c); x += a
        f += 1


for z0, z1 in (VEREDA_N, VEREDA_S): baldosas(OESTE, ESTE, z0, z1, .6, .3, ("b9ab98", "b3a492", "bfb29f", "ab9c8b"))
for z in (-3.3, 3.05):      # la guia amarilla para quien no ve
    x = OESTE
    while x < ESTE: d.rectangle((X(x) + 1, Z(z), X(x + .3) - 1, Z(z + .3)), fill=rgb("d9a93c")); [d.rectangle((X(x + .04 + i * .08), Z(z + .04), X(x + .07 + i * .08), Z(z + .26)), fill=rgb("e9bf57")) for i in range(3)]; x += .3
for x0, x1, z0, z1 in ((1.6, 4.4, 4.5, 19.5),): baldosas(x0, x1, z0, z1, .9, .6, ("b5afa3", "a8a297", "bdb7aa"), "8f7c61")
BLANCO = (224, 222, 214)
for z in (-2.45, 2.35): caja(OESTE, ESTE, z, z + .11, BLANCO)
for x in (-39.4, 39.2): caja(x, x + .1, -16.5, -4.5, BLANCO)
[caja(x0 + i * .9, x0 + i * .9 + .48, -2.2, 2.2, BLANCO) for x0 in (9.6, -28.2) for i in range(6)]      # cruces de peatones
for x0 in (8.9, -22.2): caja(x0, x0 + .22, -2.2 if x0 > 0 else -2.2, 0, BLANCO)
f = ImageFont.truetype(os.path.join(AQUI, "fuentes", "dela.woff"), int(1.1 * E))      # «despacio», escrito largo para leerse de lejos
for x, z, texto, giro in ((-1, -1.2, "徐行", 90), (-16, 1.2, "徐行", -90), (24, -1.2, "とまれ", 90)): t = Image.new("L", (int(f.getlength(texto)) + 8, int(1.4 * E)), 0); ImageDraw.Draw(t).text((4, 0), texto, font=f, fill=235); t = t.resize((int(t.width * .62), int(t.height * 2.4))).rotate(giro, expand=True); im.paste(BLANCO, (int(X(x)), int(Z(z) - t.height / 2)), t)


def tapa(x, z, radio=.33):
    """Una tapa de alcantarilla con una huella de gato."""
    c = (X(x), Z(z)); q = lambda k, t, dx=0, dz=0: d.ellipse((c[0] + dx * E - k * E, c[1] + dz * E - k * E, c[0] + dx * E + k * E, c[1] + dz * E + k * E), fill=rgb(t)); q(radio, "3e4044"); q(radio * .9, "6d6f72"); q(radio * .8, "515357"); q(radio * .27, "7d7f82", 0, .06); [q(radio * .13, "7d7f82", a, b) for a, b in ((-.13, -.05), (-.05, -.13), (.05, -.13), (.13, -.05))]


for x, z in ((-31, .4), (-18, -1), (-6.5, 1.1), (5.5, .2), (19, 1.2), (31, -.6), (-25, -19), (0, -18.6), (22, -19.4), (12.3, -9), (-26, 12)): tapa(x, z)
for x in range(-38, 40, 4): caja(x, x + .5, 2.42, 2.58, "3a3b3e"); [caja(x + .05 + i * .09, x + .09 + i * .09, 2.42, 2.58, "7c7e80") for i in range(5)]
for i in range(26):      # remiendos del asfalto
    x, z = r.uniform(-39, 37), r.choice((r.uniform(-2, 1.6), r.uniform(-21, -18))); caja(x, x + r.uniform(.6, 2.4), z, z + r.uniform(.4, .9), r.choice(("52545a", "62646a", "565860")))
for i in range(60):      # grietas
    x, z = r.uniform(-39, 39), r.choice((r.uniform(-2.3, 2.3), r.uniform(-21, -17), r.uniform(-16, -5) if False else r.uniform(-2.3, 2.3))); a = r.uniform(0, 6.28); p = [(X(x), Z(z))]
    for _ in range(r.randint(3, 8)): a += r.uniform(-.7, .7); x += math.cos(a) * .22; z += math.sin(a) * .22; p.append((X(x), Z(z)))
    d.line(p, fill=rgb("45474c"), width=1)
t = np.asarray(im).astype(np.float32); t *= (1 + ruido(2.2, .035) + ruido(.5, .03) + azar.normal(size=(ALTO, ANCHO)).astype(np.float32) * .03)[..., None]
# mugre contra las paredes: se oscurece todo lo que queda cerca de un solido
datos = json.load(open(os.path.join(AQUI, "barrio.json"))); m = np.zeros((ALTO, ANCHO), np.uint8)
for clase, tipo in datos["solidos"].items():
    if clase in ("piso", "exacto"): continue
    for x, y, z, a, h, b in tipo:
        if y - h / 2 < .5 and h > .3: cv2.rectangle(m, (int(X(x - a / 2)), int(Z(z - b / 2))), (int(X(x + a / 2)), int(Z(z + b / 2))), 255, -1)
lejos = cv2.distanceTransform(255 - m, cv2.DIST_L2, 5) / E; t *= (1 - .42 * np.exp(-lejos / .28))[..., None]
Image.fromarray(np.clip(t, 0, 255).astype(np.uint8)).save(os.path.join(SALIDA, "piso.jpg"), quality=88)

# ---- la luz: charcos calidos de cada farol, y el reflejo largo de los locales sobre el asfalto
A, H = ANCHO // 4, ALTO // 4; e = E / 4; gx, gz = np.meshgrid((np.arange(A) + .5) / e + OESTE, (np.arange(H) + .5) / e + NORTE); luz = np.zeros((H, A, 3), np.float32)
for x, y, z, fuerza, alcance in datos["focos"]:
    if y > 5: continue
    q = (gx - x) ** 2 + (gz - z) ** 2; c = np.array((1., .60, .28) if not (14 < x < 24 and z < 0) and not (10 < x < 19 and z > 3) else (.80, .92, 1.)); s = 1 if z < 0 else -1
    luz += (fuerza * np.clip(1 - q / alcance ** 2, 0, 1) ** 2 / (1 + .45 * q + .25 * y * y))[..., None] * c * .95
    if abs(z) < 5: luz += (fuerza * .22 * np.exp(-((gx - x) / .35) ** 2) * np.clip(1 - np.abs((gz - z) * s - 2.2) / 2.4, 0, 1))[..., None] * c
luz *= (1 - cv2.resize(m, (A, H), interpolation=cv2.INTER_AREA).astype(np.float32)[..., None] / 255)
Image.fromarray((np.clip(cv2.GaussianBlur(luz, (0, 0), 1.2), 0, 1) ** (1 / 2.2) * 255).astype(np.uint8)).save(os.path.join(SALIDA, "piso_luz.jpg"), quality=90); print("piso listo")
