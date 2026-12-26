"""Las piezas de la historia que se mueven: la puerta del deposito y las cuatro trampas del duelo. Cada una esta armada
alrededor de su propio origen, que es de donde gira o cae. Uso: python arte/tokio/moviles.py"""
import math, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from constructor import Obra, PARED, tono
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "historia", "moviles.glb")
o = Obra(); MADERA = "7a5434"
def cara(q, color): o._cara(q, color, PARED)


def puerta():         # corrediza: origen en el medio de abajo
    o.en("puerta").frente(0, 0); o.caja(0, 1.17, 0, 2.3, 2.34, .07, "5c4030", atras=True)
    for k in range(9): o.caja(-1.03 + k * .257, 1.17, .042, .02, 2.2, .02, "46301f")
    for v in (.35, 1.17, 2.0): o.caja(0, v, .05, 2.24, .12, .03, "46301f")
    for v in (.55, .95, 1.35): o.caja(-1.0, v, .07, .2, .07, .05, "8f979c", atras=True); o.caja(-.9, v, .09, .05, .14, .05, "c9a24a", atras=True)


def toldo():          # colgado enrollado; al caer se estira sobre la calle
    o.en("toldo").frente(0, 0); n = 8; L = 3.0; D = 2.6
    for i in range(n):
        for k in range(6):
            a, b = -L / 2 + L * i / n, -L / 2 + L * (i + 1) / n; w0, w1 = D * k / 6, D * (k + 1) / 6; y = lambda u, w: .55 - .16 * w + .05 * math.sin(u * 4 + w * 3)
            q = [(a, y(a, w1), w1), (b, y(b, w1), w1), (b, y(b, w0), w0), (a, y(a, w0), w0)]; c = tono(("a8342b", "f0e8d2")[i % 2], 1 - .05 * (k % 2)); cara(q, c); cara(q[::-1], tono(c, .7))


def red():
    o.en("red").frente(0, 0); R = 1.7; n = 9; y = lambda u, w: .75 * math.exp(-(u * u + w * w) * .7) + .05
    p = [[(-R + 2 * R * i / n, 0, -R + 2 * R * k / n) for k in range(n + 1)] for i in range(n + 1)]; q = lambda v: (v[0], y(v[0], v[2]), v[2])
    for i in range(n + 1):
        for k in range(n):
            o.cilindro(q(p[i][k]), q(p[i][k + 1]), .016, "3f6f7a", 3, tapas=False); o.cilindro(q(p[k][i]), q(p[k + 1][i]), .016, "3f6f7a", 3, tapas=False)
    for i in range(0, n + 1, 3):
        for u, w in ((p[i][0][0], -R), (p[i][0][0], R), (-R, p[0][i][2]), (R, p[0][i][2])): o.caja(u, .05, w, .1, .1, .1, "d8a03a", atras=True)


def tina():           # llena de agua; gira y la vuelca
    o.en("tina").frente(0, 0); n = 14
    for i in range(n):
        a, b = math.tau * i / n, math.tau * (i + 1) / n; f = lambda t, r, v: (math.cos(t) * r, v, math.sin(t) * r)
        cara([f(b, .52, 0), f(a, .52, 0), f(a, .60, .62), f(b, .60, .62)], tono("a9794a", 1 - .12 * (i % 2))); cara([f(a, .54, .1), f(b, .54, .1), f(b, .55, .62), f(a, .55, .62)], "6b4a2c"); cara([(0, .52, 0), f(b, .54, .52), f(a, .54, .52)], "8fc4e0"); cara([f(a, .60, .62), f(a, .54, .62), f(b, .54, .62), f(b, .60, .62)], "8a6442")
    for v in (.12, .46): o.cilindro((0, v, 0), (0, v + .05, 0), .565 + v * .1, "5f676b", 14, tapas=False)


def cajones():        # una pila alta y torcida
    o.en("cajones").frente(0, 0)
    for v, u, c, g in ((0, 0, "c79a4e", 0), (.42, .05, "5f86ad", 6), (.84, -.04, "b3423a", -5), (1.26, .06, "5b8a6a", 8), (1.68, 0, "d8a03a", -4)):
        o.caja(u, v + .2, 0, .72, .38, .56, c, atras=True, giro=g * .25)
        for k in (.1, .28): o.caja(u, v + k + .02, .283, .68, .05, .02, tono(c, .72)); o.caja(u, v + k + .02, -.283, .68, .05, .02, tono(c, .72), atras=True)


def soga():           # de donde se tira: la marca para el zarpazo
    o.en("soga").frente(0, 0); o.caja(0, .55, 0, .14, 1.1, .14, MADERA, atras=True); o.cilindro((0, .25, 0), (0, .62, 0), .10, "d8b878", 9); [o.cilindro((0, v, 0), (0, v + .03, 0), .108, "a9824a", 9, tapas=False) for v in (.31, .40, .49)]; o.caja(0, 1.14, 0, .2, .1, .2, "e6b93a", atras=True)


for f in (puerta, toldo, red, tina, cajones, soga): f()
if __name__ == "__main__": print("caras", o.hornear(rayos=8)); print("total", o.exportar(SALIDA), "triangulos")
