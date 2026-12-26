"""El barrio de Tokio: arma los edificios con el juego de piezas, hornea la luz y escribe el modelo y la escena.
Uso: python arte/tokio/barrio.py; despues piso.py, y hornear la navegacion de `tokio`."""
import json, math, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from constructor import ENREDADERA, LUZ, MADERA, Obra, PAPEL, PARED, PERSIANA, REJA, SUELO, TUBO, VIDRIO, tono
from plano import ALTO_VEREDA, CALLES, ESTE, LOTES, NORTE, OESTE, SUR, VEREDA_N, VEREDA_S
import piezas_calle as P
from piezas_calle import azar, BLANCO, CALIDA, CHAPA, FRIA, HIERRO, HORMIGON, NEGRO, NOCHE
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "barrio", "barrio.glb")
VERDE, HOJA = "4f7a3c", "5d8a45"
o = Obra()


def lados(lote):
    """Donde pararse para mirar cada cara de un lote."""
    x0, x1, z0, z1 = LOTES[lote]; return {"sur": (x0, z1, 0, x1 - x0), "norte": (x1, z0, 180, x1 - x0), "este": (x1, z1, 90, z1 - z0), "oeste": (x0, z0, -90, z1 - z0)}
def cara(lote, cual): x, z, mira, largo = lados(lote)[cual]; o.frente(x, z, mira); return largo


def volumen(lote, alto, color, frente, huecos=(), ciegas=(), techo="77736c", zocalo=None, bordes=("sur", "norte", "este", "oeste"), hondo=0., nichos={}):
    x0, x1, z0, z1 = LOTES[lote]; o.en(lote)
    for c in ("sur", "norte", "este", "oeste"):
        if c in ciegas: continue
        largo = cara(lote, c); P.muro(o, 0, largo, 0, alto, color if c == frente else tono(color, .92), huecos if c == frente else nichos.get(c, ()), 1.1 if c == frente else 2.2, zocalo)
        if c in bordes: P.parapeto(o, 0, largo, alto, color=tono(color, .85))
    o.frente(0, 0); nx, nz = round((x1 - x0) / 2.4), round((z1 - z0) / 2.4)
    for i in range(nx):
        for k in range(nz): a, b, c, d = x0 + (x1 - x0) * i / nx, x0 + (x1 - x0) * (i + 1) / nx, z0 + (z1 - z0) * k / nz, z0 + (z1 - z0) * (k + 1) / nz; o._cara([(a, alto, d), (b, alto, d), (b, alto, c), (a, alto, c)], techo, PARED)
    macizo(lote, alto, frente, huecos if hondo else (), hondo)


def macizo(lote, alto, frente, huecos, hondo):
    """Lo que se choca del edificio. Donde el frente esta abierto se puede entrar hasta `hondo`."""
    largo = cara(lote, frente); fondo = lados(lote)["este" if frente in ("sur", "norte") else "sur"][3]; o.choca(largo / 2, alto / 2, -(fondo + hondo) / 2, largo, alto, fondo - hondo)
    if not hondo: return
    cortes = sorted({0, largo, *(u for h in huecos for u in h[:2])})
    for a, b in zip(cortes, cortes[1:]):
        abierto = next((h for h in huecos if h[0] <= a and b <= h[1]), None); tramos = [(0, abierto[2]), (abierto[3], alto)] if abierto else [(0, alto)]
        for v0, v1 in tramos:
            if v1 - v0 > .01: o.choca((a + b) / 2, (v0 + v1) / 2, -hondo / 2, b - a, v1 - v0, hondo)


def fila_ventanas(us, v, du, dv, prendidas, **k): [P.ventana(o, u, v, du, dv, {1: CALIDA, 2: FRIA, 3: "ffb870"}.get(p), **k) for u, p in zip(us, prendidas)]
def azotea(lote, y): x0, x1, z0, z1 = LOTES[lote]; o.en(lote).frente((x0 + x1) / 2, (z0 + z1) / 2, 0, y)


# ------------------------------------------------------------ lado norte
def casa():
    """La casa del refugio: vieja, de madera, con techo de tejas y una ventana que nadie cierra."""
    volumen("casa", 8.3, "8a6a4c", "sur", zocalo="5b4636", techo="5a4a3e", bordes=(), huecos=[(4.6, 6.4, 5.95, 7.35)]); cara("casa", "sur")
    for v in (2.85, 5.55): o.caja(6, v, .06, 12, .16, .12, "4a3727", solido="chico")
    for u in (0, 3, 6, 9, 12): o.caja(max(.08, min(11.92, u)), 4.15, .05, .16, 8.3, .1, "4a3727", solido="chico")
    for k in range(26): o.caja(.35 + k * .17, 1.3, .02, .05, 2.3, .06, "5e4531")      # celosia de la planta baja
    o.panel(.2, .15, 4.7, 2.5, .02, "2b2018"); P.puerta(o, 6.2, 1.5, 2.2, "6d4e36", CALIDA); o.trepa(PERSIANA, 9.6, 0, 3.6, 2.5, "8e9a94"); fila_ventanas((1.6, 4.5, 7.5, 10.4), 3.4, 1.4, 1.3, (0, 1, 0, 0), marco="4a3727", hojas=3); fila_ventanas((2.0, 9.4, 11), 6.1, 1.2, 1.2, (0, 0, 0), marco="4a3727")
    P.balcon(o, 5.15, 5.6, 4.1, 1.3, "6d4e36", "barrotes", (False, True)); o.caja(4.6 - .06, 6.65, .04, .1, 1.5, .12, "4a3727"); o.caja(6.46, 6.65, .04, .1, 1.5, .12, "4a3727"); o.caja(5.5, 7.4, .05, 2.0, .1, .14, "4a3727"); o.caja(5.5, 5.92, .05, 2.0, .08, .14, "4a3727")
    o.panel(4.6, 5.95, 6.4, 7.35, -.02, tono(CALIDA, .8), LUZ, CALIDA); o.foco(5.5, 6.6, .6, 1., 5.); P.farol(o, 4.2, 5.0, .5, "farol_blanco"); P.columna(o, 2.6, 1.7, 5.6, ENREDADERA, VERDE, 1.28, "7a5d44"); o.caja(2.6, 7.03, .475, 1.3, 2.86, .95, "7a5d44", solido="tapa"); o.trepa(ENREDADERA, 2.6, 5.6, 1.2, 2.86, VERDE, .95); o.marca("VentanaRefugio", 5.5, 5.62, .5, 180)
    # techo a dos aguas, con las tejas marcadas
    x0, x1, z0, z1 = LOTES["casa"]; o.frente(0, 0); zm = (z0 + z1) / 2; al, cu = 8.3, 10.2
    for s, zb in ((1, z1 + .55), (-1, z0 - .55)):
        n = 12
        for k in range(n):
            za, zc = zb + (zm - zb) * k / n, zb + (zm - zb) * (k + 1) / n; ya, yc = al - .08 + (cu - al + .08) * k / n, al - .08 + (cu - al + .08) * (k + 1) / n; q = [(x0 - .3, ya + .06, za), (x1 + .3, ya + .06, za), (x1 + .3, yc, zc), (x0 - .3, yc, zc)]; o._cara(q if s > 0 else q[::-1], tono("4a5560", .92 + .16 * (k % 2)), PARED); b = [(x0 - .3, ya - .02, za), (x1 + .3, ya - .02, za), (x1 + .3, ya + .06, za), (x0 - .3, ya + .06, za)]; o._cara(b if s > 0 else b[::-1], "333c45", PARED)
        o.mira = 0; largo = math.hypot(zb - zm, cu - al); o.rampas.append([(x0 + x1) / 2, (al + cu) / 2 - .10, (zb + zm) / 2, x1 - x0 + .6, .16, largo, -math.atan2(cu - al, abs(zb - zm)), math.pi if s > 0 else 0.])
    for x, s in ((x0, -1), (x1, 1)): t = [(x, al, z1), (x, al, z0), (x, cu, zm)]; o._cara(t if s > 0 else t[::-1], "7d6046", PARED)
    o.caja((x0 + x1) / 2, cu + .04, zm, x1 - x0 + .7, .09, .34, "2f3740", atras=True, solido="chico")
    cara("casa", "norte"); fila_ventanas((2, 6, 10), 3.4, 1.2, 1.2, (0, 0, 1), marco="4a3727"); P.puerta(o, 3, color="5e4531"); P.columna(o, 8.2, 1.4, 4.4, MADERA, "8a6442", .5, "7a5d44"); o.trepa(MADERA, 8.2, 4.4, 1.3, 3.75, "8a6442"); P.aire(o, 5.2, 3.0)


def aiko():
    volumen("aiko", 8.9, "b9a78d", "sur", zocalo="7b6a55"); cara("aiko", "sur"); P.ladrillos(o, 6, .6, 2.4, 11.9, "b9a78d"); P.cartel_h(o, 4.1, 3.05, 4.4, 1.05, "aiko"); o.trepa(PERSIANA, 3.6, 0, 4.6, 2.4, "97a09c"); P.puerta(o, 7.6, color="5e4a3a"); o.panel(8.5, .7, 10, 2.2, .02, "3a3026"); o.textura(8.7, .9, 9.35, 1.8, .03, "afiche_gato", PAPEL); o.textura(9.4, 1.0, 9.95, 1.75, .03, "afiche_fiesta", PAPEL)
    P.balcon(o, 6.2, 5.6, 7.6, 1.15, "cfc4ae", "barrotes", (True, False)); fila_ventanas((3.6, 6.2, 8.8), 5.75, 1.7, 1.9, (0, 1, 0), hojas=2, cortina="e6d3b0"); fila_ventanas((2.2, 5.0, 8.0), 3.75, 1.5, 1.15, (0, 0, 3)); P.ropa(o, 4.6, 7.75, 3.2, .75); [P.maceta(o, u, .85, 5.6, .14, .24, c, .25) for u, c in ((3.0, "5b8a45"), (3.5, "7a9a4a"), (8.8, "c25b7a"), (9.3, "5b8a45"))]
    P.columna(o, 10.85, 1.7, 5.6, ENREDADERA, VERDE, 1.15, "a8967c"); o.trepa(ENREDADERA, 10.85, 5.6, 1.6, 3.65, VERDE); P.medidores(o, 6.7, .9, 1); o.marca("BalconAiko", 6.2, 5.62, .55, 180); P.toldo(o, 1.0, 6.3, 2.62, .9, "8a9a6a", "e9e0c4")
    cara("aiko", "norte"); fila_ventanas((2, 6, 10), 3.6, 1.2, 1.2, (2, 0, 0)); fila_ventanas((2, 6, 10), 6.3, 1.2, 1.2, (0, 1, 0)); P.puerta(o, 9.6, color="5e4a3a"); P.columna(o, 4.0, 1.3, 4.6, MADERA, "8a6442"); o.trepa(TUBO, 4.0, 4.6, .14, 4.65, "7d858a"); P.aire(o, 7.2, 2.7); P.aire(o, 2.0, 2.7)
    azotea("aiko", 8.9); o.caja(3.4, .9, -3, 2.4, 1.8, 2.2, "a39680", solido="tapa"); o.panel(2.9, .05, 3.8, 1.75, -1.89, "5e4a3a"); [P.maceta(o, -4.6 + i * .5, 4.6, 0, .16, .26, azar.choice(("5b8a45", "7a9a4a", "86a65a"))) for i in range(4)]; P.ropa(o, -1.5, 1.9, 4.2, 1.5); [o.cilindro((x, 0, 1.5), (x, 1.95, 1.5), .03, HIERRO, 5) for x in (-3.6, .6)]


def antena():
    """La antena vieja donde terminan las carreras."""
    x, z = -2.2, -4.6; o.cilindro((x, 0, z), (x, 2.6, z), .04, HIERRO, 6); o.choca(x, 1.3, z, .1, 2.6, .1, "chico")
    for y, l in ((2.5, .7), (2.25, .9), (2.0, 1.1), (1.75, 1.3)): o.tubo_libre([(x - l / 2, y, z), (x + l / 2, y, z)], .014, "9aa3a8", 4)
    [o.tubo_libre([(x, 1.5, z), (x + a, .02, z + b)], .008, HIERRO, 3) for a, b in ((.8, .5), (-.8, .5), (0, -.9))]; o.marca("Antena", x, .02, z + 1.1, 180)


def kenji():
    """El puesto de fideos: abierto, con mostrador, cortina de tela y cinco faroles."""
    volumen("kenji", 8.4, "7c5a45", "sur", huecos=[(3.4, 8.8, 0, 2.45)], hondo=1.7, zocalo="4b3527"); cara("kenji", "sur"); P.cartel_h(o, 5.6, 3.3, 4.6, 1.15, "ramen")
    a, b, h = 3.4, 8.8, 2.45; d = "e8a75c"      # adentro
    o.panel(a, 0, b, h, -1.7, "a8683a", LUZ, "f0b468"); o._cara([(a, 0, 0), (b, 0, 0), (b, 0, -1.7), (a, 0, -1.7)], "6e4a30", LUZ); o._cara([(a, h, -1.7), (b, h, -1.7), (b, h, 0), (a, h, 0)], "8a5a38", LUZ); o._cara([(a, 0, 0), (a, 0, -1.7), (a, h, -1.7), (a, h, 0)], "b87842", LUZ); o._cara([(b, 0, -1.7), (b, 0, 0), (b, h, 0), (b, h, -1.7)], "b87842", LUZ)
    o.caja(6.1, .5, -.55, 5.3, 1.0, .5, "7a4a2c"); o.caja(6.1, 1.02, -.5, 5.4, .06, .62, "c98d52", LUZ); [o.cilindro((u, 0, .0), (u, .62, .0), .05, HIERRO, 6) or o.cilindro((u, .62, .0), (u, .70, .0), .17, "b3423a", 10) for u in (4.2, 5.2, 6.2, 7.2)]; o.choca(6.1, .5, -.55, 5.4, 1.0, .5, "chico"); o.choca(6.1, 1.02, -.5, 5.4, .06, .62, "chico"); [o.choca(u, .31, 0, .09, .62, .09, "chico") or o.choca(u, .66, 0, .28, .08, .28, "chico") for u in (4.2, 5.2, 6.2, 7.2)]
    for k, u in enumerate((4.4, 5.6, 6.9, 7.9)): o.cilindro((u, 1.06, -.5), (u, 1.16, -.5), .09, "f1ead8", 10, LUZ, .13)
    [o.caja(3.9 + k * .75, 1.75, -1.55, .55, .5, .1, azar.choice(("e9dcc0", "c25b4e", "f0d9a0")), LUZ) for k in range(6)]; o.cilindro((8.2, 1.05, -1.1), (8.2, 1.5, -1.1), .26, CHAPA, 12, LUZ)
    o.textura(a + .1, 1.62, b - .1, 2.32, .10, "noren", PAPEL); o.caja(6.1, 2.35, .1, 5.5, .05, .05, "4a3727"); P.toldo(o, 2.6, 9.8, 2.72, 1.25, "a8342b", "8f2a24", .6); [P.farol(o, u, 2.28, 1.02) for u in (3.1, 4.5, 5.9, 7.3, 9.2)]; o.foco(6.1, 1.6, .8, 1.1, 5.5)
    o.caja(9.5, .62, .55, .5, 1.05, .05, "a9794a", atras=True, solido="chico"); o.textura(9.28, .2, 9.72, 1.1, .58, "menu", PAPEL); P.maquina(o, 1.75, .38, "maquina_roja"); P.cajon(o, .55, .35, 0); P.cajon(o, .55, .35, .34, "5f86ad"); P.maceta(o, 2.65, .35, 0, .15, .3)
    o.marca("Fideos", 3.7, 1.16, -.5)
    # la subida a los saltos: maquina, toldo, y de aire en aire hasta el techo
    P.aire(o, 9.0, 3.28); P.aire(o, 7.9, 4.38); P.aire(o, 9.0, 5.46); P.aire(o, 7.9, 6.5); o.caja(9.0, 7.62, .18, 1.1, .1, .36, HORMIGON, solido="chico")
    fila_ventanas((1.8, 4.4, 6.2), 4.45, 1.3, 1.25, (3, 0, 1)); fila_ventanas((1.8, 4.4, 6.2), 6.55, 1.3, 1.25, (0, 1, 0)); P.cartel_v(o, .55, 3.7, .62, 2.6, "ramen_v"); P.cartel_v(o, 10.4, 3.4, .66, 2.9, "tsukimi")
    cara("kenji", "norte"); P.puerta(o, 3, color="4b3527", luz=CALIDA); fila_ventanas((2, 5.5, 9), 3.6, 1.1, 1.1, (1, 0, 0)); fila_ventanas((2, 5.5, 9), 6.0, 1.1, 1.1, (0, 0, 2)); P.columna(o, 7.3, 1.4, 4.2, REJA, HIERRO); o.trepa(REJA, 7.3, 4.2, 1.3, 4.55, HIERRO); P.aire(o, 1.2, 2.6); [P.cajon(o, 5 + i * .6, .3, 0, c) for i, c in enumerate(("5f86ad", "c79a4e"))]
    azotea("kenji", 8.4); antena(); [P.aire(o, u, .02, 2) for u in (-3, -1.9)]; o.cilindro((3, 0, -2), (3, 1.1, -2), .32, CHAPA, 10); o.cilindro((3, 1.1, -2), (3, 1.25, -2), .42, HIERRO, 10); o.choca(3, .6, -2, .6, 1.2, .6, "chico"); o.caja(-1, .5, -4, 1.6, 1.0, 1.2, "8b8378", solido="chico")


def escalera():
    volumen("escalera", 9.4, "8c8f92", "sur", zocalo="5f6265", bordes=("sur", "norte", "oeste")); cara("escalera", "sur"); P.cartel_v(o, 9.3, 3.6, .7, 3.0, "utagoe"); P.cartel_v(o, .8, 5.0, .6, 2.6, "hoshi"); o.trepa(PERSIANA, 2.05, 0, 1.9, 2.5, "7f8a92"); P.columna(o, 3.6, .95, 4.8, MADERA, "7b6a55"); o.trepa(TUBO, 3.8, 4.8, .14, 4.55, "7d858a"); o.trepa(PERSIANA, 6.9, 0, 3.2, 2.5, "a3a79f"); o.caja(5, 2.66, .16, 9.8, .24, .32, "6a6d70", solido="chico"); P.puerta(o, 9.35, .9, 2.1, "3f5560", FRIA)
    fila_ventanas((2.2, 5.0, 7.6), 3.6, 1.7, 1.35, (0, 2, 0), marco="6a6d70"); fila_ventanas((2.6, 5.0, 7.6), 6.0, 1.7, 1.35, (1, 0, 0), marco="6a6d70"); fila_ventanas((5.0, 7.6), 8.0, 1.7, .9, (0, 2), marco="6a6d70"); P.cajon(o, .55, .32, 0, "5b8a6a"); P.cajon(o, 1.0, .75, 0, "c79a4e"); P.bici(o, 5.05, .6, color="3f6fa8"); P.bici(o, 6.4, .6, color="b3423a")
    cara("escalera", "este"); P.ladrillos(o, 6, .5, 9.0, 11.9, "8c8f92")
    P.escalera(o, 1.5, 0, .85, 2.8, 4.0, .95); P.descanso(o, 6.05, 2.8, 1.1, 1.8, .02); P.escalera(o, 5.5, 2.8, .85, 2.8, 4.0, .05, -1); P.descanso(o, .95, 5.6, 1.1, 1.8, .02); P.escalera(o, 1.5, 5.6, .85, 2.8, 4.0, .95); P.descanso(o, 6.05, 8.4, 1.1, 1.8, .02); P.cajon(o, 6.2, .4, 8.4, "5f86ad")
    P.puerta(o, 9.4, color="4d6b5e"); P.medidores(o, 10.4, 1.2, 3); P.aire(o, 8.2, 2.9); P.aire(o, 8.2, 5.7); o.foco(7.2, 3.6, 1.0, .9, 5.); o.caja(7.2, 3.75, .14, .24, .14, .28, NEGRO); o.caja(7.2, 3.66, .2, .18, .04, .2, CALIDA, LUZ); fila_ventanas((3.4,), 3.3, 1.0, 1.0, (1,), marco="6a6d70"); [P.cajon(o, 8.0 + i * .56, .35, 0, c) for i, c in enumerate(("c79a4e", "5f86ad", "b3423a"))]; P.cajon(o, 8.3, .35, .34, "5b8a6a"); o.marca("CaeMaceta", 6.6, 5.6, 1.2)
    cara("escalera", "norte"); fila_ventanas((2, 5, 8), 3.6, 1.2, 1.2, (0, 2, 0)); fila_ventanas((2, 5, 8), 6.4, 1.2, 1.2, (0, 0, 1)); P.columna(o, 4.0, 1.3, 4.6, MADERA, "7b6a55"); o.trepa(MADERA, 4.0, 4.6, 1.2, 5.15, "7b6a55"); P.puerta(o, 8.4, color="4d6b5e")
    azotea("escalera", 9.4); o.caja(-2.6, 1.0, -2.5, 2.2, 2.0, 2.4, "7c7f82", solido="tapa"); P.aire(o, 1.6, .02, -3); P.aire(o, 2.7, .02, -3); [o.tubo_libre([(3.4, 0, z), (3.4, 2.4, z)], .03, HIERRO, 4) for z in (-1, 2)]; [o.tubo_libre([(3.4, y, -1), (3.4, y, 2)], .02, HIERRO, 3) for y in (1.6, 2.0, 2.4)]


def tienda():
    """Abierta las 24 horas: la luz blanca que siempre esta prendida."""
    volumen("tienda", 6.2, "d9dad3", "sur", bordes=("sur", "norte", "oeste"), huecos=[(.5, 9.5, 0, 2.6)], hondo=1.0, zocalo="8c918f"); cara("tienda", "sur"); P.cartel_h(o, 5, 3.15, 5.2, .95, "nyanmart"); [o.caja(5, v, .10, 9.8, .16, .2, c, LUZ) for v, c in ((2.72, "15a0a8"), (3.72, "f0863c"))]; P.vidriera(o, .5, 3.9, 2.6); P.vidriera(o, 6.1, 9.5, 2.6); P.vidriera(o, 3.9, 6.1, 2.6, "f2f8ff", 1.0, False, "c9ced0"); o.foco(5, 2.2, .8, 1.2, 7)
    fila_ventanas((2, 5, 8), 4.3, 1.6, 1.2, (0, 0, 2), marco="8c918f"); P.maquina(o, 9.35, .4, "maquina_azul"); [o.exacto(lambda: o.cilindro((u, 0, .3), (u, .85, .3), .19, c, 10) or o.cilindro((u, .85, .3), (u, .92, .3), .2, NEGRO, 10)) for u, c in ((.35, "4d8a5a"), (.8, "3f6fa8"))]
    cara("tienda", "oeste"); P.columna(o, 5.0, 1.3, 3.2, MADERA, "7b6a55"); o.trepa(TUBO, 5.0, 3.2, .14, 3.35, "7d858a"); P.aire(o, 8.0, 2.4); P.aire(o, 9.2, 2.4); P.puerta(o, 2.4, color="6d7378"); [P.cajon(o, 10.2, .3, i * .34, c) for i, c in enumerate(("c79a4e", "b3423a"))]; o.textura(6.4, .9, 7.1, 1.85, .012, "afiche_gato", PAPEL); o.textura(7.2, 1.0, 7.8, 1.8, .012, "afiche_fiesta", PAPEL)
    cara("tienda", "norte"); P.puerta(o, 2, color="6d7378", luz=FRIA); P.columna(o, 6.5, 1.3, 3.4, REJA, HIERRO); o.trepa(REJA, 6.5, 3.4, 1.2, 3.15, HIERRO); [P.aire(o, u, .02, .2) for u in (8, 8.95)]
    azotea("tienda", 6.2); [P.aire(o, u, .02, z) for u, z in ((-4, 2.6), (-3, 2.6), (3.6, 3))]; o.caja(2.5, .6, -3, 1.6, 1.2, 1.6, "a9ada8", solido="chico")


def tanque():
    volumen("tanque", 9.6, "a5806c", "sur", zocalo="6b5145", huecos=[(.9, 5.2, 0, 2.4), (6.9, 9.4, 0, 2.2)], hondo=.9); cara("tanque", "sur"); P.cartel_h(o, 3.2, 3.1, 4.4, 1.0, "awaawa"); P.cartel_h(o, 8.4, 3.1, 3.6, .9, "yuyake"); P.vidriera(o, .9, 5.2, 2.4, "dff1fa", .9, True, CHAPA, ("ffffff", "dfe9ee", "9fc6dd")); P.vidriera(o, 6.9, 9.4, 2.2, "f0b468", .9, True, "5e4531", ("6b3b2a", "c98d52", "f0d9a0")); P.puerta(o, 6.1, .9, 2.1, "5e4531", CALIDA)
    P.toldo(o, 6.6, 10.2, 2.45, 1.1, "6b3b2a", "e8c48a"); P.cartel_v(o, 10.6, 3.6, .66, 2.9, "pikopiko"); fila_ventanas((2, 5, 8), 4.6, 1.5, 1.3, (0, 1, 0)); fila_ventanas((2, 5, 8), 7.1, 1.5, 1.3, (2, 0, 1)); [P.aire(o, 9.6, v) for v in (3.5, 4.6, 5.7, 6.8, 7.9)]
    cara("tanque", "norte"); fila_ventanas((2, 5.5, 9), 3.6, 1.2, 1.2, (0, 1, 0)); fila_ventanas((2, 5.5, 9), 6.6, 1.2, 1.2, (0, 0, 0)); P.columna(o, 7.2, 1.3, 4.8, ENREDADERA, VERDE); o.trepa(ENREDADERA, 7.2, 4.8, 1.2, 5.15, VERDE); P.puerta(o, 3, color="5e4531")
    cara("tanque", "oeste"); o.trepa(MADERA, 6, 6.2, 1.2, 3.75, "8a6442")
    cara("tanque", "este"); fila_ventanas((3, 8), 4.6, 1.3, 1.2, (0, 0)); P.columna(o, 5.5, 1.3, 4.8, MADERA, "8a6442"); o.trepa(TUBO, 5.5, 4.8, .14, 5.15, "7d858a")
    azotea("tanque", 9.6); r, y0, y1 = 1.45, 1.35, 3.3
    for i in range(4): a = math.tau * (i + .5) / 4; q = (math.cos(a) * 1.1, 0, math.sin(a) * 1.1 - 1); o.cilindro(q, (q[0], y0, q[2]), .07, HIERRO, 6); o.choca(q[0], y0 / 2, q[2], .14, y0, .14, "chico")
    o.cilindro((0, y0, -1), (0, y1, -1), r, "8a6a50", 16); [o.cilindro((0, y, -1), (0, y + .07, -1), r + .025, HIERRO, 16, tapas=False) for y in (1.6, 2.2, 2.8)]; o.cilindro((0, y1, -1), (0, y1 + .10, -1), r + .1, "8d745c", 16); [o.choca(0, (y0 + y1 + .1) / 2, -1, a, y1 - y0 + .1, b, "tapa") for a, b in ((r * 1.85, r * 1.1), (r * 1.1, r * 1.85), (r * 1.5, r * 1.5))]
    o.caja(0, 1.7, .62, 1.0, 3.38, .1, "8a6a50", solido="chico"); o.trepa(REJA, 0, 0, 1.0, 3.38, HIERRO, .67); o.marca("Tanque", 0, 3.42, -1); P.aire(o, -3.6, .02, 2); o.caja(3.6, .9, -3.4, 2, 1.8, 2, "96735f", solido="tapa")


# ------------------------------------------------------------ lado sur
def deposito():
    """El cuarto del mercado que da al pasaje. La puerta se corre y es un mueble aparte (moviles.py)."""
    x0, x1, z0, z1 = LOTES["mercado"]; a, b, h, d = 8.4, 10.6, 2.35, 2.2; za, zb = z0 + a, z0 + b
    entero = next(s for s in o.solidos["tapa"] if s[3] == x1 - x0 and s[4] == 6.0); o.solidos["tapa"].remove(entero); fondo = entero[2] - entero[5] / 2; o.frente(0, 0)
    for xa, xb, z2, z3, y0, y1 in ((x0 + d, x1, fondo, z1, 0, 6.), (x0, x0 + d, fondo, za, 0, 6.), (x0, x0 + d, zb, z1, 0, 6.), (x0, x0 + d, za, zb, h, 6.)): o.choca((xa + xb) / 2, (y0 + y1) / 2, (z2 + z3) / 2, xb - xa, y1 - y0, z3 - z2)
    cara("mercado", "oeste"); o.panel(a, 0, b, h, -d, "8a6442", PARED, "6d5138"); o._cara([(a, .005, 0), (b, .005, 0), (b, .005, -d), (a, .005, -d)], "6e5338", PARED); o._cara([(a, h, -d), (b, h, -d), (b, h, 0), (a, h, 0)], "4a3727", PARED); o._cara([(a, 0, 0), (a, 0, -d), (a, h, -d), (a, h, 0)], "7a5636", PARED); o._cara([(b, 0, -d), (b, 0, 0), (b, h, 0), (b, h, -d)], "7a5636", PARED)
    for u, v, w, c in ((8.8, 0, -1.8, "c79a4e"), (9.4, 0, -1.85, "5f86ad"), (8.85, .34, -1.8, "b3423a"), (10.2, 0, -1.8, "5b8a6a")): P.cajon(o, u, w, v, c)
    for v in (1.35, 1.8): o.caja((a + b) / 2, v, -d + .2, b - a, .05, .36, "5c4030", solido="chico"); [o.caja(a + .3 + k * .32, v + .13, -d + .2, .2, .2, .2, azar.choice(("d8cdb4", "b98350", "8f9aa0", "c25b4e"))) for k in range(6)]
    o.foco((a + b) / 2, 1.9, -1.0, .9, 4.); o.caja((a + b) / 2, h - .08, -1.0, .2, .1, .2, CALIDA, LUZ, atras=True)
    for u in (a - .06, b + .06): o.caja(u, h / 2, .03, .12, h + .1, .1, "4a3727")
    o.caja((a + b) / 2, h + .1, .05, b - a + 1.9, .14, .14, "4a3727")      # el riel
    o.marca("Pedazo2", 9.0, .03, -1.0); o.marca("BomboDuerme", 9.6, .02, .75, 90); o.marca("PestilloDeposito", 7.85, .02, .55, 180); o.marca("SalidaDeposito", 5.2, .02, 1.6, 90)


def mercado():
    volumen("mercado", 6.0, "b08a5e", "norte", zocalo="6d5138", huecos=[(1.0, 6.2, 0, 2.7), (7.4, 12.6, 0, 2.7), (13.8, 19.0, 0, 2.7)], hondo=1.6, techo="6f7a74", nichos={"oeste": [(8.4, 10.6, 0, 2.35)]}); deposito(); cara("mercado", "norte"); P.cartel_h(o, 10, 4.35, 6.8, 1.5, "hinode", .22)
    for k, (a, b) in enumerate(((1.0, 6.2), (7.4, 12.6), (13.8, 19.0))):
        o.panel(a, 0, b, 2.7, -1.6, "9c6a3e", LUZ, "e2a45c"); o._cara([(a, 0, 0), (b, 0, 0), (b, 0, -1.6), (a, 0, -1.6)], "6e5338", LUZ); o._cara([(a, 2.7, -1.6), (b, 2.7, -1.6), (b, 2.7, 0), (a, 2.7, 0)], "7a5636", LUZ); o._cara([(a, 0, 0), (a, 0, -1.6), (a, 2.7, -1.6), (a, 2.7, 0)], "a87848", LUZ); o._cara([(b, 0, -1.6), (b, 0, 0), (b, 2.7, 0), (b, 2.7, -1.6)], "a87848", LUZ)
        for i in range(4):      # cajones inclinados con fruta
            u = a + .75 + i * 1.22; c = (("d8452f", "e9a23a", "7fae4a", "c9d25a"), ("e07a3a", "8a4a8f", "f0d05a", "6a9a4a"), ("d8452f", "f0e6d0", "a8c85a", "e9a23a"))[k][i]; o.caja(u, .335, .05, 1.1, .67, .75, "8a6442"); [o.caja(u - .42 + p * .21, .72, -.2 + q * .22, .17, .15, .17, tono(c, azar.uniform(.8, 1.2)), LUZ) for p in range(5) for q in range(3)]
        o.caja((a + b) / 2, .30, .03, b - a - .24, .60, .74, "5f442c"); o.choca((a + b) / 2, .4, .05, b - a - .24, .8, .75, "chico"); P.toldo(o, a - .2, b + .2, 2.82, 1.35, ("4f8a5a", "a8342b", "3f6fa8")[k], "f0e8d2"); [P.farol(o, u, 2.35, 1.1, "farol_blanco", .13, .34) for u in (a + .4, (a + b) / 2, b - .4)]; o.foco((a + b) / 2, 1.7, .9, 1., 5.)
    [o.caja(u, 1.4, .12, .5, 2.8, .24, "6d5138", solido="chico") for u in (.5, 6.8, 13.2, 19.5)]; fila_ventanas((2.6, 5, 15, 17.4), 4.1, 1.4, 1.0, (0, 1, 0, 0), marco="6d5138"); P.aire(o, .7, 3.4, .1); P.aire(o, 1.6, 4.4, .1); P.cajon(o, 6.8, .55, 0); P.cajon(o, 6.8, .55, .34, "5f86ad"); P.cajon(o, 13.2, .55, 0, "b3423a")
    cara("mercado", "oeste"); P.columna(o, 5, 1.4, 3.0, MADERA, "8a6442"); o.trepa(MADERA, 5, 3.0, 1.3, 3.35, "8a6442"); fila_ventanas((2, 12.5), 3.4, 1.3, 1.0, (0, 3), marco="6d5138"); [P.cajon(o, 7.4, .3, i * .34, c) for i, c in enumerate(("c79a4e", "5b8a6a"))]; o.foco(9.5, 2.6, .8, .8, 4.); o.caja(9.5, 2.62, .12, .2, .12, .24, CALIDA, LUZ); o.marca("PuertaDeposito", 9.5, .02, 1.0)
    cara("mercado", "este"); P.columna(o, 6, 1.4, 3.0, ENREDADERA, HOJA); o.trepa(ENREDADERA, 6, 3.0, 1.3, 3.35, HOJA); fila_ventanas((2, 10, 13), 3.4, 1.3, 1.0, (0, 1, 0), marco="6d5138")
    azotea("mercado", 6.0); [o.caja(x, .28, z, 3.4, .5, 1.5, "8d9a94", solido="chico") or o._cara([(x - 1.6, .54, z + .7), (x + 1.6, .54, z + .7), (x + 1.6, .54, z - .7), (x - 1.6, .54, z - .7)], "f3c98a", LUZ) for x in (-5.5, 0, 5.5) for z in (-2.5, 2.5)]


def placita():
    """Un arbol viejo, un altar chico y dos bancos. El unico lugar sin luz de negocio."""
    x0, x1, z0, z1 = LOTES["placita"]; o.en("placita").frente((x0 + x1) / 2, (z0 + z1) / 2)
    for a, b in (((-7, -7.5), (-2.2, -7.5)), ((2.2, -7.5), (7, -7.5))): o.caja((a[0] + b[0]) / 2, .32, a[1], b[0] - a[0], .64, .3, "8f8a80", solido="chico", atras=True); o.caja((a[0] + b[0]) / 2, .68, a[1], b[0] - a[0] + .06, .1, .4, "a8a397", atras=True)
    t = (3.4, 0, 1.2); o.cilindro(t, (t[0] + .15, 1.5, t[2]), .42, "6b5240", 9, radio2=.30); o.cilindro((t[0] + .15, 1.5, t[2]), (t[0] - .1, 3.0, t[2] - .1), .30, "6b5240", 8, radio2=.2); o.choca(t[0], 1.4, t[2], .6, 2.8, .6, "chico"); o.trepa(MADERA, t[0], 0, .5, 2.75, "6b5240", 1.52)
    for i, (dx, dy, dz) in enumerate(((1.5, 3.4, .6), (-1.6, 3.6, -.3), (.2, 4.1, 1.4), (.1, 4.3, -1.5), (-.9, 4.6, .9), (1.0, 4.7, -.6))): o.tubo_libre([(t[0] - .1, 2.8, t[2] - .1), (t[0] + dx * .8, dy, t[2] + dz * .8)], .09, "6b5240", 5)
    def copa():
        for i in range(330):      # hojas: una nube de triangulos grandes, de color otono suave
            a, c = azar.uniform(0, math.tau), azar.uniform(-.55, 1); r = (1 - c * c) ** .5; R = azar.uniform(.75, 1.); q = (t[0] + math.cos(a) * r * 2.5 * R, 4.25 + c * 1.35 * R, t[2] + math.sin(a) * r * 2.5 * R); g = azar.uniform(0, math.tau); s = azar.uniform(.30, .48); col = tono(azar.choice(("c9763a", "d8973f", "b85a38", "9a8a3e")), azar.uniform(.85, 1.15) * (.8 + .25 * c)); u1 = (math.cos(g) * s, azar.uniform(-.2, .2) * s, math.sin(g) * s); u2 = (-math.sin(g) * s, azar.uniform(-.1, .5) * s, math.cos(g) * s); v = [tuple(q[k] + u1[k] for k in range(3)), tuple(q[k] + u2[k] for k in range(3)), tuple(q[k] - u1[k] for k in range(3)), tuple(q[k] - u2[k] * .4 for k in range(3))]; o._cara(v, col, PARED); o._cara(v[::-1], tono(col, .85), PARED)
    o.blando(copa)
    o.choca(t[0], 4.55, t[2], 3.4, .1, 3.4, "chico")
    # altar: base de piedra, casita y un torii rojo adelante
    ax, az = -3.6, 4.2; o.caja(ax, .3, az, 2.2, .6, 1.8, "9b968b", solido="chico", atras=True); o.caja(ax, 1.05, az, 1.3, .9, 1.0, "7a4a34", solido="tapa", atras=True); o.panel(ax - .4, .72, ax + .4, 1.4, az + .51, "3a2418"); [o._cara(q, "3f4a4a", PARED) for q in ([(ax - .95, 1.5, az + .8), (ax + .95, 1.5, az + .8), (ax + .85, 2.05, az), (ax - .85, 2.05, az)], [(ax + .95, 1.5, az - .8), (ax - .95, 1.5, az - .8), (ax - .85, 2.05, az), (ax + .85, 2.05, az)])]; o._cara([(ax - .95, 1.5, az - .8), (ax + .95, 1.5, az - .8), (ax + .95, 1.5, az + .8), (ax - .95, 1.5, az + .8)], "2c3434", PARED); o.choca(ax, 1.75, az, 1.7, .5, .7, "chico")
    for d in (-.85, .85): o.cilindro((ax + d, 0, az + 2.3), (ax + d * .94, 2.0, az + 2.3), .08, "c2412f", 8); o.choca(ax + d, 1., az + 2.3, .16, 2., .16, "chico")
    o.caja(ax, 1.62, az + 2.3, 1.9, .12, .11, "c2412f", atras=True); o.caja(ax, 2.06, az + 2.3, 2.5, .14, .18, "c2412f", atras=True); o.caja(ax, 2.16, az + 2.3, 2.6, .06, .24, "2a2422", atras=True, solido="chico"); [P.farol(o, ax + d, 1.2, az + 1.15, "farol_blanco", .12, .3) for d in (-.75, .75)]
    for bx, bz in ((-1, -5.6), (5.2, -4.8)): o.caja(bx, .42, bz, 1.7, .07, .45, "9a7048", atras=True, solido="chico"); [o.caja(bx + d, .2, bz, .08, .4, .4, HIERRO, atras=True, solido="chico") for d in (-.65, .65)]
    for fx, fz in ((-1.6, 1.6), (.4, 6.0)): o.caja(fx, .5, fz, .2, 1.0, .2, "9b968b", atras=True); o.caja(fx, 1.15, fz, .42, .32, .42, CALIDA, LUZ, atras=True); o.caja(fx, 1.38, fz, .56, .12, .56, "8a857a", atras=True); o.caja(fx, .97, fz, .46, .06, .46, "8a857a", atras=True); o.foco(fx, 1.1, fz, .9, 4.); o.choca(fx, .72, fz, .44, 1.44, .44, "chico")
    [P.maceta(o, x, -7.0, 0, .2, .3, c, .35) for x, c in ((-6.6, "5b8a45"), (-3, "c25b7a"), (3.0, "d8a03a"), (6.6, "5b8a45"))]; o.marca("Flor", -3, .05, -6.0); o.marca("Altar", ax, .62, az + .75)


def pescaderia():
    volumen("pescaderia", 6.4, "a9bcc4", "norte", zocalo="5d7682", huecos=[(1.2, 8.6, 0, 2.6), (10.0, 13.2, 0, 2.4)], hondo=1.5); cara("pescaderia", "norte"); P.cartel_h(o, 4.9, 3.3, 4.8, 1.2, "uomaru"); a, b, h = 1.2, 8.6, 2.6
    o.panel(a, 0, b, h, -1.5, "7fb4cc", LUZ, "cfeaf4"); o._cara([(a, 0, 0), (b, 0, 0), (b, 0, -1.5), (a, 0, -1.5)], "6d8a96", LUZ); o._cara([(a, h, -1.5), (b, h, -1.5), (b, h, 0), (a, h, 0)], "9cc0cf", LUZ); o._cara([(a, 0, 0), (a, 0, -1.5), (a, h, -1.5), (a, h, 0)], "8fb9c9", LUZ); o._cara([(b, 0, -1.5), (b, 0, 0), (b, h, 0), (b, h, -1.5)], "8fb9c9", LUZ)
    for i in range(5):
        u = a + .85 + i * 1.42; o.caja(u, .45, -.1, 1.3, .7, .85, "d6e4ea"); o._cara([(u - .6, .82, .3), (u + .6, .82, .3), (u + .6, .98, -.45), (u - .6, .98, -.45)], "f2fbff", LUZ)
        for k in range(4): c = azar.choice(("8fa9b8", "d87a5a", "6d8796", "c9a24a")); x = u - .45 + k * .3; o.triangulo((x - .05, .86, .2), (x + .09, .92, -.05), (x - .05, .985, -.3), c, LUZ); o.triangulo((x - .05, .985, -.3), (x - .12, .92, -.05), (x - .05, .86, .2), tono(c, 1.2), LUZ)
    o.caja((a + b) / 2, .40, -.12, b - a - .3, .80, .84, "8fa6b0"); o.choca((a + b) / 2, .47, -.1, b - a, .94, .85, "chico"); o.textura(a + .1, 1.85, b - .1, 2.5, .1, "noren_uo", PAPEL); P.toldo(o, .9, 8.9, 2.78, 1.3, "2c5f9a", "eef4f6"); o.foco(4.9, 1.6, .9, 1.1, 5.5); [P.farol(o, u, 2.35, 1.05, "farol_sake", .15, .4) for u in (1.3, 8.5)]
    P.vidriera(o, 10.0, 13.2, 2.4, "ffe3c0", .9, True, "5f8f4e", ("d86a8a", "e9a23a", "8a5a9a", "f0ead8", "5b8a45")); P.cartel_h(o, 11.6, 3.0, 3.2, .8, "tsubomi"); [P.maceta(o, 9.6 + i * .42, .35 + .25 * (i % 2), 0, .13, .2, c, .22) for i, c in enumerate(("d86a8a", "5b8a45", "e9a23a", "c25b7a", "7a9a4a"))]; fila_ventanas((2.4, 5, 7.6, 11.4), 4.6, 1.5, 1.15, (0, 1, 0, 3), marco="5d7682"); P.cartel_v(o, 9.4, 3.6, .6, 2.2, "kusuri"); o.trepa(ENREDADERA, .5, 0, .8, 6.35, VERDE)
    cara("pescaderia", "este"); fila_ventanas((3, 8), 3.6, 1.2, 1.1, (0, 0)); cara("pescaderia", "oeste"); P.columna(o, 7.6, 1.4, 3.4, REJA, HIERRO); o.trepa(REJA, 7.6, 3.4, 1.3, 3.35, HIERRO); fila_ventanas((3, 12), 3.6, 1.2, 1.1, (0, 1)); P.puerta(o, 5.6, color="5d7682")
    azotea("pescaderia", 6.4); [P.aire(o, u, .02, -2) for u in (-4, -3)]; o.caja(3, .7, 2, 2, 1.4, 1.6, "8fa2aa", solido="tapa")


def departamentos():
    volumen("departamentos", 11.8, "c2a98f", "norte", zocalo="85705c", huecos=[(11.4, 14.8, 0, 2.4)], hondo=.9); cara("departamentos", "norte"); P.cartel_v(o, 15.4, 3.4, .64, 3.2, "nekonote"); P.cartel_v(o, .8, 3.4, .62, 2.8, "nobinobi"); P.vidriera(o, 11.4, 14.8, 2.4, "ffd9a0", .9, True, "5e4531", ("27594a", "a13a5b", "2c6fb3", "c79a4e", "efe6cf")); o.trepa(PERSIANA, 9.0, 0, 2.6, 2.5, "9aa3a0"); o.trepa(TUBO, 7.02, 0, .14, 5.75, "7d858a"); P.puerta(o, 5.4, 1.4, 2.2, "4a5a5e", CALIDA)
    for p in range(3):
        v = 2.95 + p * 2.8
        for q, u in enumerate((4.2, 11.0)): P.balcon(o, u, v, 5.36, 1.0, "ddd2c0", ("chapa", "barrotes")[(p + q) % 2]); fila_ventanas((u - 1.3, u + 1.3), v + .12, 1.7, 1.95, ((1, 0), (0, 0), (2, 0), (0, 3), (0, 1), (0, 0))[p * 2 + q], cortina="d9c3a0"); (P.ropa(o, u, v + 2.0, 4.2, .7) if (p + q) % 2 else [P.maceta(o, u - 2 + k * .5, .7, v, .13, .22, "5b8a45", .22) for k in range(3)])
        P.aire(o, 7.8, v + .4)
    P.columna(o, 2.0 - 1.35, .95, 2.9, MADERA, "8a6442", .55); P.toldo(o, 11.0, 15.0, 2.62, 1.0, "27594a", "e8dcc0")
    cara("departamentos", "oeste"); o.trepa(ENREDADERA, 4, 6.42, 1.3, 5.7, VERDE); fila_ventanas((9, 12), 7, 1.2, 1.2, (2, 0)); azotea("departamentos", 11.8); o.caja(0, 1, 2, 3, 2, 3, "a8927b", solido="tapa")


def casilla(x0, z0):
    """La oficina de la obra, detras de la pared de madera del pasaje. Alguien adorno el techo para Navidad y dejo un gorro."""
    a, b, w, h = 6.7, 11.75, 8.2, 2.9; m = (a + b) / 2
    o.caja(m, h / 2, w, b - a, h, 4.8, "e6e1d3", atras=True, solido="tapa"); o.caja(m, h + .02, w, b - a + .16, .1, 4.96, "4f86b0", atras=True, solido="chico")
    for k in range(13): o.caja(a + .2 + k * .386, h / 2, w - 2.41, .05, h - .3, .04, "cfc9b9")
    o.caja(m - 1.2, 1.7, w - 2.42, 1.3, .8, .04, CALIDA, LUZ); o.caja(m + 1.1, 1.05, w - 2.42, .9, 2.1, .05, "4f86b0"); [o.caja(u, .55, w - 2.8, .5, 1.1, .5, c, solido="chico") for u, c in ((a + .4, "d8622f"),)]
    # guirnalda de luces entre cuatro palos, y un arbolito
    palos = [(a + .2, w - 2.2), (b - .3, w - 2.2), (b - .3, w + 2.2), (a + .2, w + 2.2)]; t = h + .07
    for u, q in palos: o.cilindro((u, t, q), (u, t + 1.5, q), .03, "7a5434", 6); o.choca(u, t + .75, q, .06, 1.5, .06, "chico")
    for (u0, w0), (u1, w1) in zip(palos, palos[1:] + palos[:1]):
        n = 9; punto = lambda k: (u0 + (u1 - u0) * k / n, t + 1.45 - .32 * math.sin(math.pi * k / n), w0 + (w1 - w0) * k / n)
        o.tubo_libre([punto(k) for k in range(n + 1)], .008, "2f3a34", 3)
        for k in range(1, n): p = punto(k); o.caja(p[0], p[1] - .05, p[2], .07, .09, .07, ("ff5a4a", "ffd45a", "6fe08a", "6ab8ff")[k % 4], LUZ, atras=True)
    ar = (a + 1.1, w + 1.2); o.cilindro((ar[0], t, ar[1]), (ar[0], t + .25, ar[1]), .07, "6b4a2c", 7)
    def ramas():
        for v, r, al in ((.22, .52, .55), (.55, .42, .5), (.86, .3, .46)): o.cilindro((ar[0], t + v, ar[1]), (ar[0], t + v + al, ar[1]), r, "3f7a4a", 9, radio2=.02)
        for k in range(14): v = .3 + .07 * k; r = .50 - .034 * k; g = k * 2.4; o.caja(ar[0] + math.cos(g) * r, t + v, ar[1] + math.sin(g) * r, .06, .06, .06, ("ff5a4a", "ffd45a", "6ab8ff")[k % 3], LUZ, atras=True)
        o.caja(ar[0], t + 1.38, ar[1], .13, .13, .13, "ffe27a", LUZ, atras=True, giro=45)
    o.exacto(ramas)
    for u, q, c, d in ((a + 1.9, w + 1.5, "c8382f", .34), (a + 1.7, w + .8, "5f8fc0", .26)): o.caja(u, t + d / 2, q, d, d, d, c, atras=True, solido="chico"); o.caja(u, t + d / 2, q, d + .01, d + .01, .07, "f4e9c8", atras=True)
    o.foco(m, h + 1.4, w, 1.2, 5.); o.marca("Gorro", m + .9, t, w + .5)
    # del techo se vuelve al pasaje, y de abajo se sube por el costado: nadie queda encerrado
    o.frente(x0 + a, z0 + w - 1.2, -90); o.trepa(MADERA, 1.2, 0, 1.3, h + .06, "a9794a")
    for lv, largo in ((2.44, 9), (4.84, 7)): o.frente(x0 + .5 + largo, z0 + 4.6, 90, lv); o.trepa(MADERA, .6, 0, 1.1, 2.4, "b98a5a")
    o.frente(x0, z0, 0); o.marca("Lentes", 1.6, 7.24, 4)


def obra():
    """Lo que cierra la calle del lado oeste: vallas, andamios y una montana de arena."""
    x0, x1, z0, z1 = LOTES["obra"]; o.en("obra").frente(0, 0)
    for i in range(6): o.frente(x1 - i * 2, z0, 180); o.caja(1, 1.1, .03, 1.94, 2.2, .06, ("e9ebe6", "4f86b0")[i % 2], atras=True); o.caja(1, 1.9, .065, 1.94, .22, .01, "e6b93a")
    o.frente(x1, z0, 180); o.caja(6, 1.1, .0, 12, 2.18, .08, "8f979c", atras=True); o.choca(6, 1.1, 0, 12, 2.2, .12); o.frente(x1, z1, 90); P.muro(o, 0, 15, 0, 3.2, "8f8a80", celda=2.5); o.choca(7.5, 1.6, -.1, 15, 3.2, .2); o.trepa(MADERA, 7, 0, 1.6, 3.2, "a9794a")
    o.frente(x0, z0, 0)
    for lv, largo in ((2.4, 11), (4.8, 9), (7.2, 7)):      # cada piso termina antes que el de abajo: por esa punta se sube
        o.caja(.5 + largo / 2, lv, 4, largo, .08, 1.2, "a9794a", atras=True, solido="chico"); [o.tubo_libre([(u, 0 if lv < 3 else lv - 2.4, w), (u, lv + 1.0, w)], .035, "9aa3a8", 5) for u in (.6, 3.3, 6, 8.7, 11.4) for w in (3.45, 4.55)]; o.tubo_libre([(.6, lv + .95, 3.45), (11.4, lv + .95, 3.45)], .03, "9aa3a8", 4)
    [o.tubo_libre([(u, 0, 3.45), (u + 2.7, 2.4, 3.45)], .025, "9aa3a8", 4) for u in (.6, 6)]; o._cara([(.4, .2, 5.0), (8.6, .2, 5.0), (8.6, 7.9, 5.0), (.4, 7.9, 5.0)][::-1], "3f7a66", PARED); o._cara([(.4, .2, 5.02), (8.6, .2, 5.02), (8.6, 7.9, 5.02), (.4, 7.9, 5.02)], "3f7a66", PARED); o.choca(4.5, 4.05, 5.01, 8.2, 7.7, .04, "chico")
    casilla(x0, z0)
    # la arena, donde frena la camioneta
    o.frente(-37.6, 1.6); n = 14
    def monton():
        for r0, h0, r1, h1 in ((1.9, 0, 1.25, .42), (1.25, .42, .55, .78), (.55, .78, 0, .9)):
            for i in range(n): t0, t1 = math.tau * i / n, math.tau * (i + 1) / n; g = lambda r, t: r * (1 + .12 * math.sin(t * 3 + r)); o._cara([(math.cos(t1) * g(r0, t1) * 1.1, h0, math.sin(t1) * g(r0, t1)), (math.cos(t0) * g(r0, t0) * 1.1, h0, math.sin(t0) * g(r0, t0)), (math.cos(t0) * g(r1, t0) * 1.1, h1, math.sin(t0) * g(r1, t0)), (math.cos(t1) * g(r1, t1) * 1.1, h1, math.sin(t1) * g(r1, t1))][:: 1] if r1 else [(math.cos(t1) * g(r0, t1) * 1.1, h0, math.sin(t1) * g(r0, t1)), (math.cos(t0) * g(r0, t0) * 1.1, h0, math.sin(t0) * g(r0, t0)), (0, h1, 0)], tono("d2b27a", 1 - .1 * (i % 2)), PARED)
        for u, w in ((2.6, -1.6), (2.7, .2), (2.5, 2.0)): o.cilindro((u, 0, w), (u, .05, w), .2, "d8622f", 8); o.cilindro((u, .05, w), (u, .6, w), .13, "d8622f", 10, radio2=.03); o.cilindro((u, .25, w), (u, .36, w), .10, "f4f0e6", 10, radio2=.075, tapas=False)
    o.exacto(monton)


# ------------------------------------------------------------ los bordes y lo que cuelga
def bordes():
    o.en("fondo_norte")
    for i, (a, b, h, c) in enumerate(((-40, -29, 5.5, "8d8378"), (-29, -17, 7.0, "a08d78"), (-17, -6, 4.8, "7f8a8c"), (-6, 8, 6.6, "9a8472"), (8, 21, 5.2, "8a8f86"), (21, 31, 7.4, "a4876f"), (31, 40, 5.6, "7d8488"))):
        o.frente(a, -21.5); P.muro(o, 0, b - a, 0, h, c, celda=2.4, zocalo=tono(c, .7)); o.choca((b - a) / 2, 4.5, -.25, b - a, 9, .5); P.parapeto(o, 0, b - a, h, .25, .3, tono(c, .8)); fila_ventanas([(b - a) * k / 3 for k in (.6, 1.5, 2.4)], 2.4 + .3 * (i % 2), 1.1, 1.1, [(i + k) % 4 for k in range(3)]); (P.aire(o, 1.2, 2.2) if i % 2 else P.medidores(o, 1.0, 1.0)); P.puerta(o, (b - a) * .35, color=azar.choice(("5e4a3a", "4d6b5e", "3f5560")))
    o.en("fondo_sur").frente(40, 19.5, 180)
    for a, b, h, c in ((26, 30, 5, "8a7f72"), (30, 44, 6.2, "8f8a80"), (52, 56, 4.4, "7f8a8c"), (64, 68, 5.2, "8a7f72")): P.muro(o, a, b, 0, h, c, celda=2.5, zocalo=tono(c, .7)); o.choca((a + b) / 2, 4.5, -.25, b - a, 9, .5); fila_ventanas([(a + b) / 2], 2.6, 1.3, 1.1, (1,))
    # oeste: la obra sigue; este: el puente del tren y su barrera
    o.en("obra").frente(-40, 4.5, 90)
    for i in range(12): o.caja(1 + i * 2.17, 1.2, .03, 2.1, 2.4, .06, ("4f86b0", "e9ebe6")[i % 2], atras=True)
    o.choca(13, 4.5, -.1, 26, 9, .3)
    o.en("puente").frente(40, -21.5, -90); o.choca(20.5, 5, -.2, 41, 10, .4); P.muro(o, 0, 41, 0, 4.6, "7a7670", celda=3.0); o.caja(20.5, 5.4, .1, 41, 1.5, 1.4, "5c6a64", atras=True); [o.caja(20.5, v, .82, 41, .12, .06, "4a5550") for v in (4.75, 6.05)]; [o.caja(1 + i * 2.6, 5.4, .84, .1, 1.3, .06, "4a5550") for i in range(16)]
    [o.caja(u, 2.35, .3, .9, 4.7, .9, "8f8a80", solido="tapa") for u in (4.5, 11, 23.5, 30)]; [o.panel(u - 1.6, 0, u + 1.6, 3.4, .02, "2c2a2a") for u in (7.7, 17.2, 27)]; o.caja(17.2, .95, .8, 5.6, .12, .08, "e6b93a", atras=True); [o.caja(14.7 + i * .7, .95, .845, .34, .125, .01, NEGRO) for i in range(8)]; [o.cilindro((u, 2.2, .95), (u, 2.2, 1.02), .13, "e8432f", 12, LUZ) for u in (14.1, 14.5)]; o.caja(14.3, 1.2, .8, .14, 2.4, .14, "e6b93a", atras=True, solido="chico"); o.foco(14.3, 2.2, 1.3, .6, 4)


def suelo():
    """Solo el plano: el dibujo es una imagen que cubre todo el barrio. Los lotes con edificio no llevan piso."""
    o.en("suelo").frente(0, 0); U = lambda x, z: ((x - OESTE) / (ESTE - OESTE), 1 - (z - NORTE) / (SUR - NORTE))
    for x0, x1, z0, z1, y in [(*q, 0) for q in list(CALLES.values()) + [LOTES["placita"], LOTES["obra"]]] + [(OESTE, ESTE, *v, ALTO_VEREDA) for v in (VEREDA_N, VEREDA_S)]:
        n = max(1, round((x1 - x0) / 10))
        for i in range(n): a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n; q = [(a, z1), (b, z1), (b, z0), (a, z0)]; o._cara([(x, y, z) for x, z in q], "ffffff", SUELO, [U(*p) for p in q])
        if y: o.choca((x0 + x1) / 2, y / 2 - .1, (z0 + z1) / 2, x1 - x0, y + .2, z1 - z0, "piso")
    o.choca(0, -.5, -1, 82, 1, 43, "piso")


def charco():
    """Una canilla que pierde y el agua en el piso del pasaje: tapa cualquier olor."""
    u, w = 11.9, 3.25; n = 16; g = lambda t, r: (u + math.cos(t) * r * (1 + .16 * math.sin(3 * t + 1)) * 1.25, .022, w + math.sin(t) * r * (1 + .12 * math.sin(2 * t)) * .62)
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; o._cara([(u, .022, w), g(b, .85), g(a, .85)], "6f97b8", VIDRIO)
    o.cilindro((u + .2, 0, 3.95), (u + .2, .8, 3.95), .04, HIERRO, 6); o.cilindro((u + .2, .78, 3.95), (u + .2, .74, 3.72), .028, "c98d52", 6); o.choca(u + .2, .4, 3.95, .1, .8, .1, "chico"); o.marca("Charco", u, .02, w)


def calle():
    o.en("calle").frente(0, 0)
    for z0, z1 in ((-4.5, -2.6), (2.6, 4.5)):      # el cordon; el dibujo de la vereda va en piso.py
        s = 1 if z0 < 0 else -1; z = z1 if s > 0 else z0
        for i in range(40): a = -40 + i * 2.; q = [(a, 0, z), (a + 2, 0, z), (a + 2, ALTO_VEREDA, z), (a, ALTO_VEREDA, z)]; o._cara(q if s > 0 else q[::-1], "a9a49a", PARED)
    xs = (-21, -9.5, 1.5, 15.5, 29.5)
    for i, x in enumerate(xs): o.frente(x, -2.9, 0, ALTO_VEREDA); P.poste(o, 0, 0, trafo=i % 2 == 0)
    ys = (7.7, 7.0)
    o.frente(0, 0)
    for a, b in zip((-39.5, *xs), (*xs, 39.5)):
        for y in ys:
            for d in (-.6, .2, .62): P.cable(o, (a, y + .2, -2.9 + d * .02 - d * .3), (b, y + .2, -2.9 + d * .3), .35 + .1 * (d > 0))
    for (x, y, z), (x2, y2, z2) in (((-21, 7.4, -2.9), (-14, 5.2, 4.5)), ((-9.5, 7.2, -2.9), (-6, 5.4, 4.5)), ((1.5, 7.4, -2.9), (11.5, 6.0, 4.5)), ((15.5, 7.4, -2.9), (12, 6.0, 4.5)), ((15.5, 6.9, -2.9), (26, 7.8, 4.5)), ((29.5, 7.4, -2.9), (33, 8.4, 4.5)), ((-9.5, 7.5, -2.9), (-12, 7.8, -4.5)), ((1.5, 7.5, -2.9), (3, 8.6, -4.5))): P.cable(o, (x, y, z), (x2, y2, z2), .5)
    # el cable por donde cruza un gato: grueso y tirante, del techo de la tienda al de la pescaderia
    P.cable(o, (22, 6.62, -4.5), (22, 6.82, 4.5), .12, .035, 10); o.mira = 0; o.choca(22, 6.60, 0, .16, .06, 9.2, "chico")
    o.frente(-26, 4.7, 180, ALTO_VEREDA); o.frente(0, 3.2, 180, ALTO_VEREDA)
    P.bici(o, 1.6, 0, color="4f8a5a"); P.bici(o, 3.0, .1, color="d8a03a"); P.maquina(o, -11.0, -.95, "maquina_roja"); P.maquina(o, -12.1, -.95, "maquina_azul", .8)
    [o.cilindro((x, 0, 0), (x, .8, 0), .06, "e6b93a", 8) or o.cilindro((x, .5, 0), (x, .62, 0), .064, NEGRO, 8, tapas=False) or o.choca(x, .4, 0, .14, .8, .14, "chico") for x in (3.9, -9.8, -14.0, 24.0, 28.0)]
    o.en("pasaje").frente(-28, 19.5, 90); [P.cajon(o, u, .4, v, c) for u, v, c in ((2.0, 0, "c79a4e"), (2.6, 0, "c79a4e"), (2.3, .34, "b98a42"), (6.4, 0, "5f86ad"), (6.4, .34, "b3423a"))]; o.marca("Caja", 3.6, .02, 1.6, 90); charco(); o.foco(4.6, 2.4, .7, 1.1, 5.); o.caja(4.6, 2.55, .14, .24, .14, .28, NEGRO); o.caja(4.6, 2.46, .2, .18, .04, .2, CALIDA, LUZ); o.foco(9, 3.0, 1.0, .9, 5); o.caja(9, 3.1, .15, .24, .14, .3, NEGRO); o.caja(9, 3.01, .2, .18, .04, .2, CALIDA, LUZ); [o.cilindro((10.6 + i * .5, 0, .4), (10.6 + i * .5, .75, .4), .2, c, 10) or o.choca(10.6 + i * .5, .38, .4, .38, .75, .38, "chico") for i, c in enumerate(("4d8a5a", "6d7378"))]
    o.en("callejon").frente(14, -16.5, -90); o.caja(1.4, .5, .5, .5, 1.0, .5, "6d7378", atras=True, solido="chico"); o.caja(2.2, .45, .55, .9, .9, .7, "4d6b5e", atras=True, solido="chico"); [P.cajon(o, 7.0 + i * .56, .38, 0, c) for i, c in enumerate(("5f86ad", "c79a4e"))]


# ------------------------------------------------------------ lo que pide la historia
def historia():
    """Un tablon para cruzar el callejon por arriba y los cinco postes que se marcan con las unas."""
    o.en("calle").frente(0, 0); o.rampa((9.9, 9.42, -14.3), (15.1, 6.2, -14.3), .6, .07); d = math.hypot(5.2, 3.22); x, y = 12.5, 7.77; g = -math.degrees(math.atan2(3.22, 5.2))
    for k, c in ((-.15, "a9794a"), (.15, "9a6c40")): o.caja(x, y, -14.3 + k, d, .06, .29, c, atras=True, giro=g)
    for x, y, z in ((-8.5, 8.4, -13.5), (7.5, 9.4, -14.8), (16.2, 6.2, -14.9), (-22.6, 6.0, 12.0), (12.5, 6.4, 16.5)):
        o.caja(x, y + .34, z, .15, .68, .15, "b98a5a", solido="chico", atras=True); o.caja(x, y + .70, z, .22, .05, .22, "8a6442", atras=True); [o.caja(x, y + v, z, .165, .035, .165, "7a5434", atras=True) for v in (.16, .5)]
    o.caja(-.75, 8.65, -9.4, .6, .5, .6, "8b8378", solido="chico", atras=True)


for f in (historia, casa, aiko, kenji, escalera, tienda, tanque, mercado, placita, pescaderia, departamentos, obra, bordes, suelo, calle): f()
if __name__ == "__main__":
    print("caras", o.hornear()); json.dump({"solidos": o.solidos, "rampas": o.rampas, "trepables": o.trepables, "marcas": o.marcas, "focos": o.focos}, open(os.path.join(AQUI, "barrio.json"), "w")); print("total", o.exportar(SALIDA), "triangulos;", {k: len(v) for k, v in o.solidos.items()}, len(o.rampas), "rampas", len(o.trepables), "trepables", len(o.focos), "focos")
