"""El juego de piezas con el que se arma cada fachada. Todas reciben la Obra ya parada frente a la pared."""
import math, random
from constructor import CARTEL, ENREDADERA, LUZ, MADERA, PAPEL, PARED, PERSIANA, REJA, TUBO, VIDRIO, tono
HIERRO, CHAPA, HORMIGON, BLANCO, NEGRO = "3b4046", "9aa3a8", "a39d94", "e8e4da", "24262a"
CALIDA, FRIA, NOCHE = "ffcf87", "e9f4ff", "1d2a3c"
azar = random.Random(11)


def muro(o, u0, u1, v0, v1, color, huecos=(), celda=1.1, zocalo=None):
    """Una pared cuadriculada, para que la luz de los faroles tenga donde caer. huecos: (u0, u1, v0, v1)."""
    us, vs = {u0, u1}, {v0, v1}
    for a, b, c, d in huecos: us |= {a, b}; vs |= {c, d}
    def llenar(q): q = sorted(q); r = [q[0]]; [r.extend([a + (b - a) * i / max(1, round((b - a) / celda)) for i in range(1, max(1, round((b - a) / celda)) + 1)]) for a, b in zip(q, q[1:])]; return r
    us, vs = llenar(us), llenar(vs)
    for a, b in zip(us, us[1:]):
        for c, d in zip(vs, vs[1:]):
            mu, mv = (a + b) / 2, (c + d) / 2
            if not any(h[0] < mu < h[1] and h[2] < mv < h[3] for h in huecos): o.panel(a, c, b, d, 0, zocalo if zocalo and mv < .5 else color)


def ventana(o, u, v, du, dv, luz=None, marco="5a5148", hojas=2, cortina=None):
    """v es el borde de abajo. luz: color de adentro, o nada si esta a oscuras."""
    if luz: o.panel(u - du / 2, v, u + du / 2, v + dv, .015, tono(luz, .72), LUZ, luz)
    else: o.panel(u - du / 2, v, u + du / 2, v + dv, .015, NOCHE, VIDRIO, "3a4a60")
    if cortina: o.panel(u - du / 2, v, u - du / 2 + du * .3, v + dv, .03, cortina, LUZ if luz else PARED); o.panel(u + du / 2 - du * .22, v, u + du / 2, v + dv, .03, cortina, LUZ if luz else PARED)
    for a, b, c, d in ((u, v - .03, du + .14, .07), (u, v + dv + .02, du + .14, .06)): o.caja(a, b, .05, c, d, .1, marco)
    for k in range(hojas + 1): o.caja(u - du / 2 + du * k / hojas, v + dv / 2, .025, .06, dv, .04, marco)


def puerta(o, u, du=.95, dv=2.1, color="6b4a33", luz=None): o.caja(u, dv / 2, .03, du, dv, .06, color, solido="chico"); o.caja(u, dv + .04, .05, du + .16, .08, .12, tono(color, .7)); (o.panel(u - du * .3, dv * .45, u + du * .3, dv * .9, .065, luz, LUZ) if luz else o.panel(u - du * .3, dv * .45, u + du * .3, dv * .9, .065, NOCHE, VIDRIO)); o.caja(u + du * .38, 1.0, .08, .04, .14, .05, CHAPA)


def vidriera(o, u0, u1, alto, dentro=FRIA, hondo=1.0, estantes=True, marco=BLANCO, colores=("c8442f", "2f7f4f", "2c6fb3", "e3a13a", "d86a8a", "f0ead8")):
    """Un local prendido: se ve un poco para adentro, con mercaderia. El vidrio se choca."""
    o.panel(u0, .1, u1, alto, -hondo, tono(dentro, .86), LUZ, dentro); o._cara([(u0, .1, 0), (u1, .1, 0), (u1, .1, -hondo), (u0, .1, -hondo)], tono(dentro, .62), LUZ); o._cara([(u0, alto, -hondo), (u1, alto, -hondo), (u1, alto, 0), (u0, alto, 0)], dentro, LUZ)
    for u, d in ((u0, 1), (u1, -1)): q = [(u, .1, 0), (u, .1, -hondo), (u, alto, -hondo), (u, alto, 0)]; o._cara(q if d > 0 else q[::-1], tono(dentro, .75), LUZ)
    if estantes:
        for v in (.35, .85, 1.35):
            o.caja((u0 + u1) / 2, v, -hondo + .2, u1 - u0 - .2, .04, .34, tono(dentro, .7), LUZ); u = u0 + .2
            while u < u1 - .25: a = azar.uniform(.10, .24); h = azar.uniform(.16, .36); o.caja(u + a / 2, v + .02 + h / 2, -hondo + .2, a * .9, h, .2, tono(azar.choice(colores), azar.uniform(.85, 1.2)), LUZ); u += a + .02
    n = max(1, round((u1 - u0) / 1.3))
    for k in range(n + 1): o.caja(u0 + (u1 - u0) * k / n, alto / 2, .0, .06, alto, .08, marco)
    o.caja((u0 + u1) / 2, .17, -.05, u1 - u0, .34, .16, tono(marco, .7)); o.choca((u0 + u1) / 2, alto / 2, -.03, u1 - u0, alto, .12, "vidrio"); o.foco((u0 + u1) / 2, 1.5, .5, .7, 4.5)


def toldo(o, u0, u1, v, hondo, a, b, franja=.5):
    """Se camina arriba. Las franjas son de verdad: cada una, su color."""
    n = max(1, round((u1 - u0) / franja))
    for k in range(n):
        c = a if k % 2 == 0 else b; x0, x1 = u0 + (u1 - u0) * k / n, u0 + (u1 - u0) * (k + 1) / n; o._cara([(x0, v + .03, 0), (x0, v - .03, hondo), (x1, v - .03, hondo), (x1, v + .03, 0)], c, PARED); o._cara([(x0, v - .02, 0), (x1, v - .02, 0), (x1, v - .08, hondo), (x0, v - .08, hondo)], tono(c, .55), PARED); o.panel(x0, v - .30, x1, v - .03, hondo, c)
    o.choca((u0 + u1) / 2, v - .04, hondo / 2, u1 - u0, .09, hondo, "chico"); [o.cilindro((x, v - .08, hondo - .06), (x, v - .75, .02), .015, HIERRO, 4, tapas=False) for x in (u0 + .1, u1 - .1)]


def balcon(o, u, v, du, hondo=1.0, color=BLANCO, baranda="chapa", costados=(True, True)):
    """v es el piso. Se entra saltando la baranda, o por el costado que quede abierto."""
    o.caja(u, v - .07, hondo / 2, du, .14, hondo, color, solido="chico"); alto = .82
    if baranda == "chapa": o.caja(u, v + alto / 2, hondo - .03, du, alto, .05, tono(color, .93), atras=True, solido="chico")
    else:
        for y in (.08, alto): o.caja(u, v + y, hondo - .03, du, .05, .05, HIERRO, atras=True)
        n = round(du / .16); [o.caja(u - du / 2 + du * (k + .5) / n, v + alto / 2, hondo - .03, .022, alto, .022, HIERRO, atras=True) for k in range(n)]; o.choca(u, v + alto / 2, hondo - .03, du, alto, .05, "calado")
    for lado, si in zip((-1, 1), costados):
        if si: o.caja(u + lado * (du / 2 - .025), v + alto / 2, hondo / 2, .05, alto, hondo, tono(color, .9), atras=True, solido="chico")


def ropa(o, u, v, du, w):
    """Un cable con ropa tendida."""
    o.tubo_libre([(u - du / 2, v, w), (u, v - .05, w), (u + du / 2, v, w)], .008, "d8d8d0"); x = u - du / 2 + .15
    while x < u + du / 2 - .35: a, h, c = azar.uniform(.28, .5), azar.uniform(.35, .7), azar.choice(("e9e4d4", "c25b4e", "5f86ad", "e3b15a", "7fa07a", "d9a3b0")); o._cara([(x, v - .04 - h, w + .03), (x + a, v - .04 - h, w - .02), (x + a, v - .04, w), (x, v - .04, w)], c, PARED); o._cara([(x + a, v - .04 - h, w - .02), (x, v - .04 - h, w + .03), (x, v - .04, w), (x + a, v - .04, w)], tono(c, .8), PARED); x += a + .08


def aire(o, u, v, w=0): o.caja(u, v + .3, w + .2, .82, .58, .32, "d9d7cd", solido="chico"); o.cilindro((u - .14, v + .3, w + .36), (u - .14, v + .3, w + .372), .21, "8d8f8c", 12); o.cilindro((u - .14, v + .3, w + .372), (u - .14, v + .3, w + .378), .05, HIERRO, 8); [o.caja(u + d, v - .02, w + .18, .05, .06, .36, HIERRO) for d in (-.3, .3)]
def medidores(o, u, v, n=3): [o.caja(u + i * .34, v, .07, .26, .36, .14, "b9bcb6", solido="chico") or o.caja(u + i * .34, v + .05, .145, .12, .12, .02, NOCHE) for i in range(n)]


def cartel_h(o, u, v, du, dv, clave, hondo=.14): o.caja(u, v, hondo / 2, du + .06, dv + .06, hondo, NEGRO, solido="chico"); o.textura(u - du / 2, v - dv / 2, u + du / 2, v + dv / 2, hondo + .004, clave); o.foco(u, v - dv * .7, .7, .55, 3.6)


def cartel_v(o, u, v, ancho, alto, clave, w=.22, grosor=.2):
    """Sale de la pared, asi se lee desde los dos lados de la calle. v es el borde de abajo. Arriba se puede apoyar un gato."""
    o.caja(u, v + alto / 2, w + ancho / 2, grosor, alto + .06, ancho + .06, NEGRO, atras=True, solido="chico"); m = o.m.copy(); mira = o.mira; from_ = o.m
    from mathutils import Matrix
    for g in (90, -90): o.m = from_ @ Matrix.Translation((u, v + alto / 2, w + ancho / 2)) @ Matrix.Rotation(math.radians(g), 4, "Y"); o.textura(-ancho / 2, -alto / 2, ancho / 2, alto / 2, grosor / 2 + .004, clave)
    o.m, o.mira = m, mira; [o.caja(u, v + y, w / 2, .05, .05, w, HIERRO) for y in (.2, alto - .2)]; o.foco(u + .5, v + alto * .3, w + ancho / 2, .4, 3.2); o.foco(u - .5, v + alto * .3, w + ancho / 2, .4, 3.2)


def farol(o, u, v, w, clave="farol_ramen", r=.17, alto=.46):
    """Un farol de papel. v es el centro."""
    o.blando(lambda: globo(o, u, v, w, clave, r, alto)); o.foco(u, v - alto * .3, w, .85, 4.2)


def globo(o, u, v, w, clave, r, alto):
    perfil = ((-.5, .55), (-.32, .93), (0, 1.), (.32, .93), (.5, .55)); n = 10; from constructor import CARTELES; x, y, a, h = CARTELES[clave]
    for (v0, r0), (v1, r1) in zip(perfil, perfil[1:]):
        for i in range(n):
            t0, t1 = math.tau * i / n, math.tau * (i + 1) / n; P = lambda t, q, k: (u + math.sin(t) * r * q, v + k * alto, w + math.cos(t) * r * q); U = lambda t: x + a * ((t / math.tau * 2 + .5) % 1.0001); V = lambda k: 1 - y - h * (.5 - k)
            ua, ub = U(t0), U(t1); ub = ub if ub > ua else x + a; o._cara([P(t0, r0, v0), P(t1, r0, v0), P(t1, r1, v1), P(t0, r1, v1)], "ffffff", CARTEL, [(ua, V(v0)), (ub, V(v0)), (ub, V(v1)), (ua, V(v1))])
    [o.cilindro((u, v + s * alto * .5, w), (u, v + s * alto * .57, w), r * .56, NEGRO, 8) for s in (-1, 1)]


def columna(o, u, du, alto, tipo, color, hondo=.5, pared=HORMIGON):
    """Un ducto pegado a la pared con el frente trepable. Arriba queda una repisa."""
    o.caja(u, alto / 2, hondo / 2, du, alto, hondo, pared, solido="tapa"); o.trepa(tipo, u, 0, du * .96, alto, color, hondo)


def ladrillos(o, u, v0, v1, du, color):
    """Unas hiladas marcadas, para que la pared no sea lisa."""
    v = v0
    while v < v1: o.caja(u, v, .006, du, .03, .012, tono(color, .8)); v += .6


def bici(o, u, w, giro=0, color="b3423a"):
    """Parada de costado a lo largo de u."""
    for c in (-.52, .52):
        n = 12; P = [(u + c + math.cos(math.tau * i / n) * .31, .32 + math.sin(math.tau * i / n) * .31, w) for i in range(n + 1)]; o.tubo_libre(P, .018, NEGRO, 3)
        for i in range(0, n, 3): o.tubo_libre([(u + c, .32, w), P[i]], .005, CHAPA, 3)
    A, B, C, D, E = (u - .52, .32, w), (u - .08, .30, w), (u - .22, .80, w), (u + .36, .78, w), (u + .52, .32, w); [o.tubo_libre(q, .018, color, 4) for q in ([A, B], [A, C], [B, C], [C, D], [B, D], [D, E])]; o.caja(u - .24, .87, w, .24, .05, .12, NEGRO); o.tubo_libre([(u + .36, .78, w), (u + .33, .98, w)], .015, CHAPA, 4); o.tubo_libre([(u + .24, 1.0, w - .22), (u + .33, .98, w), (u + .24, 1.0, w + .22)], .015, NEGRO, 4); o.caja(u + .58, .74, w, .26, .2, .3, "8a7a62"); o.choca(u, .45, w, 1.3, .9, .2, "calado")


def maquina(o, u, w, clave, luz=1.): o.caja(u, .92, w, 1.02, 1.84, .7, tono("c62f2f" if "roja" in clave else "2c6fb3", .8), solido="tapa"); o.textura(u - .5, .04, u + .5, 1.80, w + .354, clave); o.foco(u, 1.1, w + .9, luz, 4.)
def cajon(o, u, w, v=0, color="c79a4e", du=.52, dv=.34, dw=.38, giro=0): o.caja(u, v + dv / 2, w, du, dv, dw, color, atras=True, solido="chico"); [o.caja(u, v + dv * k, w, du + .015, .03, dw + .015, tono(color, .7), atras=True) for k in (.12, .5, .88)]


def maceta(o, u, w, v=0, r=.17, alto=.28, verde="5b8a45", copa=.28, barro="b06a45"):
    o.cilindro((u, v, w), (u, v + alto, w), r * .75, barro, 8, radio2=r); o.choca(u, v + alto / 2, w, r * 1.6, alto, r * 1.6, "chico")
    o.blando(lambda: hojas(o, u, w, v + alto, verde, copa))


def hojas(o, u, w, v, verde, copa):
    for k in range(9): a = k * 2.4; e = azar.uniform(.5, 1.) * copa; p = (u + math.sin(a) * e * .5, v + .02, w + math.cos(a) * e * .5); q = (u + math.sin(a) * e, v + copa * azar.uniform(.6, 1.3), w + math.cos(a) * e); l = Vector3(math.cos(a), 0, -math.sin(a), .07); c = tono(verde, azar.uniform(.8, 1.2)); b1, b2 = tuple(p[i] + l[i] for i in range(3)), tuple(p[i] - l[i] for i in range(3)); o.triangulo(b1, b2, q, c); o.triangulo(b2, b1, q, tono(c, .85))
def Vector3(x, y, z, k): return (x * k, y * k, z * k)


def poste(o, u, w, alto=8.2, brazos=2, trafo=True):
    o.exacto(lambda: o.cilindro((u, 0, w), (u, alto, w), .15, "8b857b", 8, radio2=.10)); [o.caja(u, alto - .5 - i * .7, w, 1.5, .09, .09, HIERRO, atras=True) or [o.cilindro((u + d, alto - .46 - i * .7, w), (u + d, alto - .3 - i * .7, w), .035, "e6e3da", 6) for d in (-.65, -.25, .25, .65)] for i in range(brazos)]
    if trafo: o.cilindro((u + .34, alto - 2.6, w), (u + .34, alto - 1.8, w), .22, "a7aca9", 10)
    for v in (1.0, 1.6): o.cilindro((u, v, w), (u, v + .22, w), .155, "e6b93a" if v < 1.2 else NEGRO, 8, tapas=False)


def cable(o, a, b, cae=.45, radio=.013, n=8): o.tubo_libre([tuple(a[i] + (b[i] - a[i]) * k / n - (cae * 4 * (k / n) * (1 - k / n) if i == 1 else 0) for i in range(3)) for k in range(n + 1)], radio, "1c1d20", 3)
def parapeto(o, u0, u1, v, alto=.35, grosor=.16, color=HORMIGON): o.caja((u0 + u1) / 2, v + alto / 2, -grosor / 2, u1 - u0, alto, grosor, color, atras=True, solido="chico"); o.caja((u0 + u1) / 2, v + alto + .02, -grosor / 2, u1 - u0 + .04, .05, grosor + .06, tono(color, 1.15), atras=True)


def escalera(o, u, v, ancho, sube, largo, w0, hacia=1, color="5c4a3f"):
    """Un tramo de hierro pegado a la pared: sube a lo largo de u. Se ve con escalones y se camina como rampa."""
    n = round(sube / .2); w = w0 + ancho / 2
    for k in range(n): o.caja(u + hacia * largo * (k + .5) / n, v + sube * (k + 1) / n - .02, w, largo / n + .03, .035, ancho, color, atras=True)
    for lado in (w0 + .02, w0 + ancho - .02):
        o.tubo_libre([(u, v, lado), (u + hacia * largo, v + sube, lado)], .035, tono(color, .8), 4); o.tubo_libre([(u, v + .85, lado), (u + hacia * largo, v + sube + .85, lado)], .02, tono(color, .8), 4)
        for k in range(0, n + 1, 3): o.tubo_libre([(u + hacia * largo * k / n, v + sube * k / n, lado), (u + hacia * largo * k / n, v + sube * k / n + .85, lado)], .013, tono(color, .8), 3)
    o.rampa((u, v, w), (u + hacia * largo, v + sube, w), ancho)


def descanso(o, u, v, du, dw, w0, color="5c4a3f"): o.caja(u, v - .04, w0 + dw / 2, du, .08, dw, color, atras=True, solido="chico"); [o.tubo_libre([(u - du / 2, v + y, w0 + dw), (u + du / 2, v + y, w0 + dw)], .02, tono(color, .8), 4) for y in (.45, .85)]; [o.tubo_libre([(u + d * du / 2, v, w0 + dw), (u + d * du / 2, v + .85, w0 + dw)], .02, tono(color, .8), 4) for d in (-1, 1)]
