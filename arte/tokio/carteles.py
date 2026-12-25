"""Dibuja todos los carteles del barrio en una sola imagen, a partir de marcas.json. Deja carteles.json con el lugar
de cada uno para barrio.py. Las letras son de licencia abierta (OFL). Uso: python arte/tokio/carteles.py"""
import json, os, random
from PIL import Image, ImageDraw, ImageFont
AQUI = os.path.dirname(os.path.abspath(__file__)); SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "barrio", "carteles.png")
LADO, DOBLE = 1024, 2
# forma: ancho y alto en la imagen final
TAMANO = {"h": (320, 80), "v": (64, 256), "f": (64, 96), "n": (256, 64), "m": (128, 224), "p": (96, 128)}
azar = random.Random(5)


def letra(nombre, alto): return ImageFont.truetype(os.path.join(AQUI, "fuentes", nombre + ".woff"), alto)
def rgb(t): return tuple(int(t[i:i + 2], 16) for i in (0, 2, 4))
def mezcla(a, b, k): return tuple(round(x + (y - x) * k) for x, y in zip(a, b))


def escribir(d, texto, caja, nombre, tinta, parado=False):
    """Agranda la letra hasta que el texto llena la caja, en un renglon o en una columna."""
    x0, y0, x1, y1 = caja; ancho, alto = x1 - x0, y1 - y0
    if parado:
        n = len(texto); cuerpo = int(min(ancho, alto / n)); f = letra(nombre, int(cuerpo * .94)); paso = min(alto / n, cuerpo * 1.12); y = y0 + (alto - paso * n) / 2 + paso / 2
        for c in texto:
            if c == "ー": m = (x0 + x1) / 2; g = cuerpo * .07; d.rounded_rectangle((m - g, y - cuerpo * .36, m + g, y + cuerpo * .36), g, fill=tinta)      # parado, el alargue tambien se escribe parado
            else: d.text(((x0 + x1) / 2, y), c, font=f, fill=tinta, anchor="mm")
            y += paso
        return
    cuerpo = alto
    while cuerpo > 8 and d.textlength(texto, font=letra(nombre, cuerpo)) > ancho: cuerpo -= 2
    d.text(((x0 + x1) / 2, (y0 + y1) / 2), texto, font=letra(nombre, cuerpo), fill=tinta, anchor="mm")


def lata(d, x, y, a, h, color): d.rounded_rectangle((x, y, x + a, y + h), a // 4, fill=color); d.rectangle((x + a * .18, y + h * .35, x + a * .82, y + h * .62), fill=mezcla(color, (255, 255, 255), .75)); d.rectangle((x + a * .1, y, x + a * .9, y + h * .08), fill=(210, 212, 214))


def cartel(m):
    a, h = (v * DOBLE for v in TAMANO[m["forma"]]); im = Image.new("RGB", (a, h), rgb(m["fondo"])); d = ImageDraw.Draw(im); borde, tinta, fondo, f = rgb(m["borde"]), rgb(m["tinta"]), rgb(m["fondo"]), m["forma"]
    if f == "h": d.rectangle((0, 0, a - 1, h - 1), outline=borde, width=7); d.rectangle((14, h - 22, a - 14, h - 17), fill=borde); escribir(d, m["texto"], (26, 14, a - 26, h - 28), m["letra"], tinta)
    elif f == "v": d.rectangle((0, 0, a - 1, h - 1), outline=borde, width=7); escribir(d, m["texto"], (16, 16, a - 16, h - 16), m["letra"], tinta, True)
    elif f == "f":
        for y in range(0, h, 12): d.line((0, y, a, y), fill=mezcla(fondo, (0, 0, 0), .16), width=3)
        escribir(d, m["texto"], (a * .2, h * .14, a * .8, h * .86), m["letra"], tinta, len(m["texto"]) > 1)
    elif f == "n":
        paso = a / len(m["texto"])
        for i, c in enumerate(m["texto"]): d.text((paso * (i + .5), h * .5), c, font=letra(m["letra"], int(h * .72)), fill=tinta, anchor="mm")
        [d.line((paso * i, h * .12, paso * i, h), fill=mezcla(fondo, (0, 0, 0), .45), width=5) for i in range(1, len(m["texto"]))]
    elif f == "m":
        d.rectangle((0, 0, a - 1, h - 1), fill=mezcla(fondo, (0, 0, 0), .12)); d.rectangle((10, 10, a - 10, h * .60), fill=(244, 248, 250)); colores = ("c8442f", "2f7f4f", "2c6fb3", "e3a13a", "6b4a8f", "ececec", "3a3a3a", "d86a8a")
        for r in range(3):
            y = 18 + r * (h * .19); d.rectangle((14, y + h * .15, a - 14, y + h * .158), fill=(170, 176, 180))
            for k in range(6): lata(d, 20 + k * (a - 44) / 6, y + 4, (a - 44) / 6 * .74, h * .135, rgb(azar.choice(colores))); d.rectangle((24 + k * (a - 44) / 6, y + h * .163, 36 + k * (a - 44) / 6, y + h * .173), fill=(90, 200, 230))
        escribir(d, m["texto"], (16, h * .62, a - 16, h * .74), m["letra"], tinta); d.rounded_rectangle((a * .1, h * .80, a * .9, h * .93), 8, fill=(30, 32, 36)); d.rectangle((a * .72, h * .755, a * .88, h * .785), fill=(20, 20, 22))
    else:
        d.rectangle((0, 0, a - 1, h - 1), outline=borde, width=10)
        if "gato" in m["clave"]:      # se busca: un gato visto de frente
            cx, cy, r = a / 2, h * .46, a * .2; negro = (52, 50, 52); d.polygon([(cx - r, cy - r * .5), (cx - r * .85, cy - r * 1.6), (cx - r * .1, cy - r * .9)], fill=negro); d.polygon([(cx + r, cy - r * .5), (cx + r * .85, cy - r * 1.6), (cx + r * .1, cy - r * .9)], fill=negro); d.ellipse((cx - r * 1.1, cy - r, cx + r * 1.1, cy + r), fill=negro); d.ellipse((cx - r * .5, cy + r * .1, cx + r * .5, cy + r * .9), fill=(245, 243, 238)); [d.ellipse((cx + s * r * .5 - 7, cy - r * .25 - 8, cx + s * r * .5 + 7, cy - r * .25 + 8), fill=(196, 206, 90)) for s in (-1, 1)]; escribir(d, m["texto"], (16, h * .74, a - 16, h * .88), m["letra"], tinta)
        elif "fiesta" in m["clave"]: [d.pieslice((a * .5 - k, h * .62 - k, a * .5 + k, h * .62 + k), 0, 360, fill=mezcla(fondo, tinta, .25 if i % 2 else 0.)) for i, k in enumerate(range(150, 20, -26))]; escribir(d, m["texto"], (18, h * .08, a - 18, h * .34), m["letra"], tinta)
        else:
            escribir(d, m["texto"], (20, h * .07, a - 20, h * .24), m["letra"], tinta)
            for r in range(5): y = h * (.32 + r * .12); d.line((26, y, 26 + azar.randint(70, 110), y), fill=tinta, width=5); d.line((a - 56, y, a - 26, y), fill=rgb("f2b632"), width=5)
    return im.resize(TAMANO[f], Image.LANCZOS)


marcas = {k: dict(v, clave=k) for k, v in json.load(open(os.path.join(AQUI, "marcas.json"), encoding="utf-8")).items() if k != "_"}
hoja = Image.new("RGB", (LADO, LADO), (128, 128, 128)); lugares, x, y, fila = {}, 4, 4, 0
for clave, m in sorted(marcas.items(), key=lambda kv: -TAMANO[kv[1]["forma"]][1]):
    a, h = TAMANO[m["forma"]]
    if x + a + 4 > LADO: x, y, fila = 4, y + fila + 8, 0
    im = cartel(m); hoja.paste(im.resize((a + 4, h + 4)), (x - 2, y - 2)); hoja.paste(im, (x, y)); lugares[clave] = [x / LADO, y / LADO, a / LADO, h / LADO]; x += a + 8; fila = max(fila, h)
hoja.save(SALIDA); json.dump(lugares, open(os.path.join(AQUI, "carteles.json"), "w"), indent=1); print(len(lugares), "carteles, hasta", y + fila)
