"""La forma del valle: altura, colores y que crece en cada metro. Todo lo demas del campo se
apoya en esto. Uso: python arte/campo/valle.py  (hace los mapas que lee Terreno y Pradera)

Coordenadas de Godot: x al este, z al sur, y arriba. El norte, con las montanas, es -z.
"""
import os
import numpy as np
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "zonas", "campina")
ANCHO, LARGO = 96, 80                   # metros jugables, un punto de altura por metro
AGUA = -.55                             # donde se ve el agua
ALTURAS = (-4., 12.)                    # lo que entra en el mapa de alturas (ver terreno.gd)
PUNTOS_POR_METRO = 8                    # del mapa de colores

# Terreno emparejado para apoyar cosas: x, z, radio, altura, cuanto tarda en volver al campo
PLANOS = ((-13, 14, 9, .30, 6), (-26, -3, 10, .55, 6), (-15, -14, 5.5, .45, 4), (6.5, -6, 3, .15, 4),
          (25, 9, 6, .30, 5), (28, -14, 7, .45, 5), (8.5, 4, 2, .28, 3), (23.5, 4, 2, .28, 3))
MOLINO = (-32, -25)
CAMINOS = (((-7, 60), (-7, 17), (-6, 9), (0, 5), (9, 4), (23, 4), (27, 0), (27.5, -9)), ((-6, 9), (-10, 2), (-19, 1)),
           ((-20, 1), (-22, -11), (-26, -18), (-30, -21.5)), ((22, 4), (24, 8)))
TRIGO, LAVANDA, HUERTA = (-31, 24, 9, 7), (3, 27, 8, 6), (-15, -14, 4, 3.2)      # x, z, medio ancho, medio largo


def color(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def suave(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def ruido(x, z, semilla=0):
    """Ondulacion suave entre -1 y 1, siempre igual para la misma semilla."""
    x, z = np.asarray(x, float), np.asarray(z, float); i, j = np.floor(x), np.floor(z); u, v = suave(0, 1, x - i), suave(0, 1, z - j)
    def azar(a, b): h = np.sin(a * 127.1 + b * 311.7 + semilla * 74.7) * 43758.5453; return (h - np.floor(h)) * 2 - 1
    return (azar(i, j) * (1 - u) + azar(i + 1, j) * u) * (1 - v) + (azar(i, j + 1) * (1 - u) + azar(i + 1, j + 1) * u) * v


def rio(z): return 13 + 4 * np.sin((np.asarray(z, float) + 8) * .07)


def a_un_camino(x, z):
    """Metros hasta el camino mas cercano."""
    mejor = np.full(np.broadcast(x, z).shape, 1e9)
    for c in CAMINOS:
        for (ax, az), (bx, bz) in zip(c, c[1:]):
            dx, dz = bx - ax, bz - az; t = np.clip(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1); mejor = np.minimum(mejor, np.hypot(x - ax - t * dx, z - az - t * dz))
    return mejor + .35 * ruido(x / 2.2, z / 2.2, 9)


def dentro(campo, x, z, borde=.8):
    """1 adentro del rectangulo sembrado, 0 afuera."""
    cx, cz, a, l = campo; d = np.maximum(np.abs(x - cx) - a, np.abs(z - cz) - l); return suave(borde, 0, d)


def altura(x, z):
    x, z = np.asarray(x, float), np.asarray(z, float)
    h = .42 + .80 * ruido(x / 19, z / 19, 1) + .22 * ruido(x / 7, z / 7, 2)
    for cx, cz, r, alto, borde in PLANOS: w = suave(r + borde, r, np.hypot(x - cx, z - cz)); h = h * (1 - w) + alto * w
    d = np.hypot(x - MOLINO[0], z - MOLINO[1]); w = suave(8.5, 5.5, d); loma = 3.5 * suave(19, 5.5, d); h = (h + loma) * (1 - w) + 4.0 * w
    al_rio = np.abs(x - rio(z)); fuera = np.maximum(np.maximum(np.abs(x) - 42, np.abs(z) - 34), 0)
    h = h + suave(0, 46, fuera) * (8 + 5 * ruido(x / 37, z / 37, 3)) * suave(8, 34, al_rio)
    h = h - .06 * suave(1.6, .8, a_un_camino(x, z)); t = suave(5.3, 1.5, al_rio); return h * (1 - t) - 1.55 * t


def siembra(x, z):
    """Cuanto pasto, cuantas flores y cuanto trigo hay en cada lugar, de 0 a 1."""
    h = altura(x, z); libre = suave(1.1, 1.9, a_un_camino(x, z)) * suave(AGUA + .18, AGUA + .5, h)
    casas = ((-15, 15, 4.6, 4.8), (-28, -4, 5, 5.4), (MOLINO[0], MOLINO[1], 3.2, 3.2), (-10, 15, 1.4, 3.4), (30, -17, 2, 2), (27, -13, 1.5, 1.5), (24.5, -15.5, 1.2, 1), (8.4, -6, 2.6, 2.6))
    for c in casas: libre = libre * (1 - dentro(c, x, z, .6))
    trigo, lavanda, huerta = (dentro(c, x, z) for c in (TRIGO, LAVANDA, HUERTA)); pasto = libre * (1 - trigo) * (1 - .8 * lavanda) * (1 - huerta) * (.76 + .30 * ruido(x / 5, z / 5, 4))
    flores = pasto * suave(.12, .7, ruido(x / 6.5, z / 6.5, 5)); return np.clip(pasto, 0, 1), np.clip(flores, 0, 1), trigo * libre


def colores(x, z):
    mezcla = lambda a, b, t: a * (1 - t[..., None]) + b * t[..., None]; h = altura(x, z)
    c = mezcla(np.broadcast_to(color("7d9444"), (*np.shape(x), 3)), color("b9a652"), suave(-.5, .8, ruido(x / 11, z / 11, 6) + .35 * ruido(x / 2.7, z / 2.7, 7)))
    c = mezcla(c, color("5f7f3e"), .75 * suave(.1, .9, ruido(x / 8, z / 8, 8))); c = mezcla(c, color("c9a552"), dentro(TRIGO, x, z)); c = mezcla(c, color("9b875c"), .7 * dentro(LAVANDA, x, z))
    surcos = .5 + .5 * np.sin(x * 2 * np.pi / 1.0); c = mezcla(c, color("6f4d33") * (1 - .22 * surcos)[..., None], dentro(HUERTA, x, z, .5))
    orilla = suave(AGUA + .62, AGUA + .12, h); c = mezcla(c, color("cdb88c"), orilla); c = mezcla(c, color("6d6a4a"), suave(AGUA - .02, AGUA - .5, h))
    huella = suave(1.5, .7, a_un_camino(x, z)); c = mezcla(c, color("cbae80"), .92 * huella * (1 - orilla)); c = mezcla(c, color("a98c62"), .35 * huella * suave(.0, .8, ruido(x / .9, z / .9, 10)))
    patio = np.maximum(suave(6.5, 3.5, np.hypot(x + 10.5, z - 14.5)), suave(7, 4, np.hypot(x + 22.5, z + 3))); c = mezcla(c, color("cbb288"), .6 * patio * (1 - huella))
    e = .5; luz = 1 + .22 * np.clip((altura(x + e, z) - altura(x - e, z)) / (2 * e), -1, 1); grano = 1 + .07 * ruido(x / .35, z / .35, 11) + .05 * ruido(x / 1.3, z / 1.3, 12)
    return np.clip(c * (luz * grano)[..., None], 0, 1)


def hacer_mapas():
    os.makedirs(SALIDA, exist_ok=True); x, z = np.meshgrid(np.arange(ANCHO + 1) - ANCHO / 2, np.arange(LARGO + 1) - LARGO / 2)
    a, b = ALTURAS; h = np.round((np.clip(altura(x, z), a, b) - a) / (b - a) * 65535).astype(int); cero = np.zeros_like(h)
    Image.fromarray(np.dstack([h >> 8, h & 255, cero]).astype(np.uint8)).save(os.path.join(SALIDA, "altura.png"))
    Image.fromarray((np.dstack(siembra(x, z)) * 255).round().astype(np.uint8)).save(os.path.join(SALIDA, "siembra.png"))
    k = PUNTOS_POR_METRO; x, z = np.meshgrid((np.arange(ANCHO * k) + .5) / k - ANCHO / 2, (np.arange(LARGO * k) + .5) / k - LARGO / 2)
    Image.fromarray((colores(x, z) * 255).round().astype(np.uint8)).save(os.path.join(SALIDA, "color.png"))


def hacer_ruido(lado=256):
    """Manchas que se repiten sin costura: para el grano del suelo, el agua y las nubes."""
    r = np.random.default_rng(5); f = np.hypot(np.fft.fftfreq(lado)[:, None], np.fft.fftfreq(lado)[None]) * lado; f[0, 0] = 1
    n = np.fft.ifft2(np.fft.fft2(r.standard_normal((lado, lado))) * (f > 1.5) / f ** 1.55).real; n = np.argsort(np.argsort(n.ravel())).reshape(lado, lado) / lado ** 2      # reparte parejo de 0 a 1
    Image.fromarray((n * 255).round().astype(np.uint8)).save(os.path.join(SALIDA, "..", "..", "campo", "ruido.png"))


if __name__ == "__main__": hacer_mapas(); hacer_ruido(); print("mapas listos en", os.path.normpath(SALIDA))
