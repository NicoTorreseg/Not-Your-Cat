"""La ciudad del fondo: una silueta que da toda la vuelta, con ventanas prendidas. El cielo la pinta sobre el horizonte.
rojo: que edificio (0 es cielo); verde: ventana prendida; azul: que tan lejos. Uso: python arte/tokio/ciudad.py"""
import os, random
from PIL import Image, ImageDraw
SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "mundo", "barrio", "ciudad.png"); r = random.Random(8); A, H = 2048, 256
im = Image.new("RGB", (A, H)); d = ImageDraw.Draw(im)
for capa, (bajo, alto, ancho, prende) in enumerate(((70, 190, (26, 62), .10), (45, 130, (30, 80), .16), (30, 84, (40, 100), .22))):
    x = 0
    while x < A:
        a = min(r.randint(*ancho), A - x); h = r.randint(bajo, alto); lejos = 220 - capa * 90; d.rectangle((x, H - h, x + a - 1, H), fill=(255, 0, lejos))
        if r.random() < .3: d.rectangle((x + a // 3, H - h - 10, x + a // 3 + a // 4, H - h), fill=(255, 0, lejos))
        if r.random() < .2: d.line((x + a // 2, H - h - 24, x + a // 2, H - h), fill=(255, 0, lejos), width=2)
        for vy in range(H - h + 6, H - 4, 7):
            for vx in range(x + 4, x + a - 6, 6):
                if r.random() < prende: d.rectangle((vx, vy, vx + 2, vy + 3), fill=(255, r.randint(120, 255), lejos))
        x += a
im.save(SALIDA); print("ciudad lista")
