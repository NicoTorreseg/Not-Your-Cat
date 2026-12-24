"""Iconos de animo sobre la cabeza de los vecinos. Uso: python arte/pueblo/iconos.py"""
import math, os
from PIL import Image, ImageDraw
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "vista", "pueblo", "iconos"); os.makedirs(OUT, exist_ok=True); N = 512
def globo(fondo): im = Image.new("RGBA", (N, N)); d = ImageDraw.Draw(im); d.polygon([(200, 420), (312, 420), (256, 505)], fill=fondo); d.ellipse((36, 16, 476, 456), fill=fondo, outline=(255, 255, 255), width=20); return im, d
def listo(im, n): im.resize((128, 128), Image.LANCZOS).save(os.path.join(OUT, n + ".png"))
def redonda(d, p, a, c):
    d.line(p, fill=c, width=a, joint="curve")
    for x, y in p: d.ellipse((x - a / 2, y - a / 2, x + a / 2, y + a / 2), fill=c)
B = (255, 255, 255)
im, d = globo((240, 178, 60)); redonda(d, [(256 + 72 * math.cos(t), 172 + 68 * math.sin(t)) for t in [math.pi + i * math.pi * 1.35 / 20 for i in range(21)]] + [(256, 292)], 46, B); d.ellipse((228, 336, 284, 392), fill=B); listo(im, "curioso")
im, d = globo((226, 70, 56)); d.polygon([(222, 92), (290, 92), (274, 300), (238, 300)], fill=B); d.ellipse((226, 326, 286, 386), fill=B); listo(im, "enojado")
im, d = globo((226, 70, 56))
for a in range(4):
    t = a * math.pi / 2; r = lambda x, y: (256 + x * math.cos(t) - y * math.sin(t), 236 + x * math.sin(t) + y * math.cos(t)); redonda(d, [r(34, 140), r(44, 74), r(74, 44), r(140, 34)], 36, B)
listo(im, "persiguiendo")
im, d = globo((92, 146, 196)); d.polygon([(256, 78), (176, 262), (336, 262)], fill=B); d.ellipse((168, 206, 344, 382), fill=B); listo(im, "cansado")
im, d = globo((232, 104, 142)); d.ellipse((134, 128, 268, 262), fill=B); d.ellipse((244, 128, 378, 262), fill=B); d.polygon([(142, 224), (370, 224), (256, 372)], fill=B); listo(im, "encarinado")
im, d = globo((74, 82, 140)); d.ellipse((140, 116, 372, 348), fill=B); d.ellipse((206, 84, 420, 298), fill=(74, 82, 140)); listo(im, "dormir")
