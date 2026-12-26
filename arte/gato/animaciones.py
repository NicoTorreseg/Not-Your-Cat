"""Animaciones del gato. Rehace todas sin tocar la malla, los pesos ni el pelaje.

Uso: python arte/gato/animaciones.py      abre gato.blend, las graba de nuevo y exporta gato.glb
`2_gato.py` tambien las graba, al final. Una animacion nueva es una funcion de t (0 a 1) que
devuelve una Pose, y su renglon en ACCIONES.
"""
import json, math, os, sys
import bpy
import numpy as np
from mathutils import Matrix, Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from pose import A_D, A_T, LENGUA_ADENTRO, TALON_AL_PISO, TAU, Pose, apoya, cola, cola_al_piso, curva, ini, leer_esqueleto, mano_en, mezcla

SALIDA = os.path.join(AQUI, "..", "..", "juego", "personajes", "gato")
CUADROS = 30      # por segundo


def quieto(t):
    po = Pose(); r = math.sin(TAU*t); po.t[2] = -.25 + .12*r
    po.rot("pecho", .8*r); po.rot("cuello", 1.2*math.sin(TAU*t+.6)); po.mundo("cabeza", 0, 0, 7*math.sin(TAU*t) , .8)
    po.rot("oreja_D", 0, 0, 14*max(0, math.sin(TAU*2*t))**8); po.rot("oreja_I", 0, 0, -12*max(0, math.sin(TAU*2*t+2))**8)
    for s_ in "DI": apoya(po, s_); apoya(po, s_, False)
    for s_ in "DI": po.parpado(s_, curva(t, 0,0, .60,0, .635,1, .66,1, .71,0, 1,0))      # pestaneo
    cola(po, t, 0, 4, 12); return po

def zancada(fase, amp, apoyo, alto, dobla):
    fase %= 1
    if fase < apoyo: return amp * (1 - 2*fase/apoyo), 0., -8*max(0, fase/apoyo - .6)/.4
    u = (fase - apoyo) / (1 - apoyo); e = u*u*(3-2*u)
    return amp * (2*e - 1), alto * math.sin(math.pi*u) ** .8, -8 - dobla * math.sin(math.pi*min(1, u*1.15)) * (1-u*.4) if u < .87 else -8*(1-u)/.13

def caminar(t):
    po = Pose(); po.t[2] = -.9 + .3*math.cos(TAU*2*t)
    po.rot("cadera", 0, 2.5*math.sin(TAU*t), 4*math.cos(TAU*t)); po.rot("pecho", 0, -2*math.sin(TAU*t+.8), -4*math.cos(TAU*t+.8))
    po.rot("cuello", -7 + 1.5*math.sin(TAU*2*t)); po.mundo("cabeza", 0, 0, 0, .9)
    for s_, ft, fd in (("I", 0, .25), ("D", .5, .75)):
        dy, dz, fi = zancada(t + fd, 5.6, .62, 2.3, 48); po.rot(f"escapula_{s_}", 2.4*dy); apoya(po, s_, True, dy, dz, fi)
        dy, dz, fi = zancada(t + ft, 5.6, .62, 1.9, 30); apoya(po, s_, False, dy, dz, fi)
    cola(po, t, 9, 3, 7); return po

def correr(t):
    """Galope: las traseras empujan, vuelo estirado, caen las delanteras, vuelo recogido."""
    po = Pose(); c = math.cos(TAU*t); po.t[2] = -1.2 + .8*math.sin(TAU*t + 2.4)
    po.rot("raiz", 2.5*math.sin(TAU*t + .4)); po.rot("cadera", -10*c - 2); po.rot("lomo", 5*c - 1); po.rot("pecho", 7*c - 1)
    po.rot("cuello", -10 - 4*c); po.mundo("cabeza", 1, 0, 0, .9)
    for s_, ft, fd in (("I", 0, .58), ("D", .11, .69)):
        dy, dz, fi = zancada(t + fd, 7.6, .36, 3.6, 62); po.rot(f"escapula_{s_}", 2.3*dy); apoya(po, s_, True, dy + 1.6, dz, fi)
        dy, dz, fi = zancada(t + ft, 7.6, .36, 2.6, 34); apoya(po, s_, False, dy - .4, dz, fi)
    for o in "DI": po.rot(f"oreja_{o}", -10)
    cola(po, t, -11, 6, 3); return po

def en_aire(po, s_, f, ext, adel=True, atras=True):
    """Pose D de la lamina. f: 0 apoyado, 1 en el aire. ext: 1 estirado, 0 recogido para caer."""
    x = 1 if s_ == "D" else -1
    if adel: apoya(po, s_, True, f*(5.0 + .7*x + 3.4*ext), f*(5.2 + 3.6*ext + po.t[2] + .7*x), f*(-14 + 26*ext))
    if atras: apoya(po, s_, False, f*(-12.5*ext + 2.6*(1 - ext) - .8*x), f*(1.8 + po.t[2] + .5*x), f*(-62*ext - 24*(1 - ext)))
def cola_estirada(po, f):       # recta hacia atras y arriba
    for i_, a in enumerate((-60, -22, -4, 16, 28, 14)): po.rot(f"cola{i_+1}", a * f)

def _vuelo(u, onda=0):
    """Todo el salto. 0: empuja con las traseras; .5: lo mas alto, estirado; 1: nariz abajo y manos por tocar el piso."""
    po = Pose(); po.t[2] = curva(u, 0,2.4, .30,1.6, .50,1.0, 1,6.2); lento = lambda *kv: float(np.interp(u, kv[::2], kv[1::2]))
    po.rot("raiz", lento(0,25, .25,16, .5,2, .75,-13, 1,-23) + onda); po.rot("lomo", lento(0,5, .25,3, .5,-5, .8,-7, 1,-5)); po.rot("pecho", lento(0,3, .5,-1, 1,2))
    po.rot("cuello", lento(0,-10, .5,-3, 1,12)); po.mundo("cabeza", lento(0,8, .3,2, .6,-5, 1,-11), 0, 0, .9)
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.rot(f"escapula_{s_}", lento(0,2, .3,13, .6,13, 1,9) + onda*x)
        apoya(po, s_, True, lento(0,2, .22,8.4, .5,9.0, .78,7.0, 1,4.4) + .6*x, lento(0,9.5, .22,11.5, .5,8.0, .78,4.2, 1,.6) + .5*x, lento(0,-58, .22,6, .5,14, .8,6, 1,0) + onda*x)
        apoya(po, s_, False, lento(0,-5, .2,-12.5, .5,-11.5, .78,-6, 1,-1.5) - .8*x, lento(0,0, .2,3.6, .5,6.0, .75,8.5, 1,12.5) + .5*x, lento(0,-40, .2,-64, .5,-62, .78,-46, 1,-26) + onda*x)
        po.rot(f"oreja_{s_}", -9)
    cola_estirada(po, lento(0,.35, .3,.7, .6,.85, 1,1.25)); return po

def saltar(t):
    """Su momento lo marca la velocidad vertical: el juego sube y baja el cuerpo, aca solo cambia la postura."""
    return _vuelo(t)

def caer(t):
    """Cuando la caida es larga: sigue listo para tocar el piso, con la cola buscando el equilibrio. Va en bucle."""
    po = _vuelo(.94, 1.6*math.sin(TAU*t))
    for i in range(1, 7): po.rot(f"cola{i}", (-72, -26, -4, 18, 30, 16)[i-1], 0, 9*math.sin(TAU*t - i*.7))
    return po

def aterrizar(t):
    """Tocan primero las manos, despues mete las traseras abajo del cuerpo, se agacha y vuelve."""
    po = Pose(); frena = curva(t, 0,0, .30,.55, .52,1, 1,0); po.t[2] = curva(t, 0,6.2, .24,1.6, .52,-4.2, 1,-.25)
    po.rot("raiz", curva(t, 0,-23, .22,-17, .50,-1, 1,0)); po.rot("lomo", curva(t, 0,-5, .30,-11, .55,-7, 1,0)); po.rot("pecho", 2*(1 - t))
    po.rot("cuello", curva(t, 0,12, .30,13, .60,5, 1,0)); po.mundo("cabeza", -10*(1 - curva(t, 0,0, .7,1, 1,1)), 0, 0, .9); po.pliegue = 1 - .12*frena
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.rot(f"escapula_{s_}", 9*(1 - curva(t, 0,0, .5,1, 1,1)))
        apoya(po, s_, True, curva(t, 0,4.4 + .6*x, .55,3.4, 1,0), curva(t, 0,.6, .08,0, 1,0))
        apoya(po, s_, False, curva(t, 0,-1.5 - .8*x, .36,4.6 + .8*x, .58,4.4, 1,0), curva(t, 0,12.5, .20,8.0, .42,0, 1,0), curva(t, 0,-26, .22,-34, .42,0, 1,0))
        po.rot(f"oreja_{s_}", -9*(1 - t))
    cola_estirada(po, curva(t, 0,1.25, .35,1.0, 1,0)); return po

def trepar(t):
    """El juego sube el cuerpo; aca se para contra la pared, tira con las manos y pasa las traseras."""
    po = Pose(); par = curva(t, 0,0, .22,1, .50,.9, .82,0, 1,0); tira = curva(t, 0,0, .22,0, .60,1, 1,1); junta = curva(t, 0,0, .45,0, .72,1, 1,0)
    po.rot("raiz", 50*par - 9*junta); po.t[:] = (0, -2.5*par, 3.2*par - 1.4*junta - .25); po.rot("lomo", 4*par - 6*junta); po.rot("cuello", -14*par); po.mundo("cabeza", 8*par, 0, 0, .75)
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.rot(f"escapula_{s_}", 16*par*(1 - tira))
        apoya(po, s_, True, par*(3.2 + .8*x*(1 - tira)), par*(21 - 9*tira + 1.6*x*(1 - tira)), 42*par*(1 - .5*tira))
        apoya(po, s_, False, 5.5*junta + 1.5*par*x*tira, 3.6*junta + 2.6*par*tira*(.5 + .5*x), -30*par*tira - 16*junta)
    cola_estirada(po, .45*par + .2*junta); return po

PARED = 19.6      # cm del origen a la pared cuando esta agarrado: ahi van las manos

def _en_pared(po, sube=0, pega=0, arquea=0):
    """Panza contra la pared y cabeza arriba. sube: cm hacia arriba. pega: cm hacia la pared. arquea: junta la cadera."""
    po.pliegue = .62; po.rot("raiz", 79 - arquea); po.rot("cadera", -4 - .6*arquea); po.rot("lomo", 3 + arquea); po.rot("pecho", 5 + .6*arquea); po.rot("cuello", -8)
    po.asentar("muslo_D", 5.6 + pega, 9.2 + sube)

def _garra(po, s_, del_, z, y=PARED, fi=None):
    """Clava una mano o un pie en la pared a esa altura."""
    a0 = A_D if del_ else A_T; apoya(po, s_, del_, y - a0[1], z - a0[2], (88 if del_ else 74) if fi is None else fi)
    if not del_: po.rot(f"dedos_{s_}", 12)

def _cola_colgando(po, t, v=1, lat=10):
    for i in range(1, 7): po.rot(f"cola{i}", (-26, -10, 4, 14, 20, 18)[i-1] + 3*math.sin(TAU*t*v - i*.6), 0, lat*math.sin(TAU*t*v - i*.7)*(.4 + i*.12))

def escalar(t):
    """Sube a los saltitos: se estira con las manos, junta la cadera y empuja con las de atras."""
    po = Pose(); c = math.cos(TAU*t); _en_pared(po, .9*math.sin(TAU*t + .5), .5*math.sin(TAU*t), 7 + 9*c)
    po.mundo("cabeza", 36 + 4*c, 0, 0, .55)
    for s_, ft, fd in (("I", .50, 0), ("D", .60, .10)):
        for del_, f, alto, amp, saca in ((True, fd, 37.5, 7.4, 4.2), (False, ft, 5.4, 6.4, 3.2)):
            f = (t + f) % 1; ap = .46
            if f < ap: z, fuera = amp*(1 - 2*f/ap), 0
            else: u = (f - ap)/(1 - ap); z, fuera = amp*(2*(u*u*(3 - 2*u)) - 1), saca*math.sin(math.pi*u)
            if del_: po.rot(f"escapula_{s_}", 1.6*z)
            _garra(po, s_, del_, alto + z, PARED - fuera, (88 if del_ else 74) - 6*fuera)
    for o in "DI": po.rot(f"oreja_{o}", -12)
    _cola_colgando(po, t, 1, 5); return po

def colgado(t):
    """Quieto en la pared, con las unas clavadas. Mira arriba, buscando por donde seguir."""
    po = Pose(); r = math.sin(TAU*t); _en_pared(po, .25*r, 0, 9 + 1.2*r); po.mundo("cabeza", 30 + 3*r, 0, 16*math.sin(TAU*t + .8), .6)
    for s_, x in (("D", 1), ("I", -1)): _garra(po, s_, True, 38 + 2.2*x); _garra(po, s_, False, 5.2 - 1.8*x)
    _cola_colgando(po, t, 1, 14); return po

def brinco(t):
    """Se encoge y se dispara hacia arriba sin despegarse mucho."""
    e = curva(t, 0,0, .16,-1, .42,1, .72,.75, 1,0); po = Pose(); vuela = max(0, e); _en_pared(po, 2.2*e, -2.6*vuela, 8 - 13*e); po.mundo("cabeza", 38, 0, 0, .6)
    for s_, x in (("D", 1), ("I", -1)):
        po.rot(f"escapula_{s_}", 12*vuela); _garra(po, s_, True, 37 + 7*e + x, PARED - 3.4*vuela, 88 - 12*vuela); _garra(po, s_, False, 5.6 - 5.5*e + 1.4*x*vuela, PARED - 4.6*vuela, 74 - 26*vuela); po.rot(f"oreja_{s_}", -14)
    _cola_colgando(po, 0, 0, 0); return po

def resbalar(t):
    """Se le acabaron las unas: baja rasgando, con las patas de atras buscando donde agarrarse."""
    po = Pose(); v = math.sin(TAU*3*t); _en_pared(po, .3*v, -.4, 5 + 2*v); po.mundo("cabeza", 30, 4*v, 0, .6); po.rot("mandibula", -12 - 3*v)
    for s_, x in (("D", 1), ("I", -1)):
        q = math.sin(TAU*(2*t + .25*(1 - x))); _garra(po, s_, True, 40.5 + .8*x + .4*v); _garra(po, s_, False, 6 + 3.4*q, PARED - 1.6*max(0, math.cos(TAU*(2*t + .25*(1 - x))))); po.rot(f"oreja_{s_}", -20, 18*x)
    _cola_colgando(po, t, 2, 9); return po

PARADO, ABAJO = np.array([-12, 18.35]), np.array([-10.6, 7.1])      # donde esta la cadera: (y, z)

def cuerpo_sentado(po, s, pasos=(1, 1), alza=(0, 0), erguido=0):
    """El cuerpo de un gato sentado: la cadera apoya, el lomo hace una curva y el pie de atras va entero al piso.
    s: cuanto bajo (0 a 1). pasos y alza: cuanto adelanto y levanta cada pata de atras. erguido: 1 se para sobre la cola."""
    po.pliegue = 1 - .42*s; po.rot("raiz", 34*s + 25*erguido); po.rot("cadera", 22*s - 6*erguido); po.rot("lomo", 3*s + 5*erguido); po.rot("pecho", -7*s - 3*erguido)
    y, z = PARADO + (ABAJO - PARADO)*s; po.asentar("muslo_D", y, z)
    for s_, paso, alto in zip("DI", pasos, alza):
        gira = TALON_AL_PISO*paso - 20*min(alto, 1); apoya(po, s_, False, 6.0*paso, alto + .4*paso, gira); po.rot(f"dedos_{s_}", -.95*gira)

def sentarse(t):
    """Mete una pata y despues la otra, baja la cadera, apoya los talones y se acomoda."""
    po = Pose(); s = curva(t, 0,0, .10,0, .68,1.04, .84,.985, 1,1); d1 = curva(t, 0,0, .08,0, .40,1, 1,1); d2 = curva(t, 0,0, .30,0, .62,1, 1,1); sube = lambda a, b: 2.0*math.sin(math.pi*min(max((t - a)/(b - a), 0), 1))
    cuerpo_sentado(po, s, (d1, d2), (sube(.08, .40), sube(.30, .62)))
    baja = curva(t, 0,0, .35,1, .75,.2, 1,0); po.rot("cuello", -10*s - 9*baja); po.mundo("cabeza", -9*baja, 0, 9*baja, .92)
    for s_ in "DI": apoya(po, s_); po.parpado(s_, curva(t, 0,0, .30,0, .42,.8, .55,.8, .70,0, 1,0))
    cola(po, 0, -9*curva(t, 0,0, .3,1, .8,0, 1,0), 4, 12); cola_al_piso(po, _doblez(0), punta=.5, parte=curva(t, 0,0, .30,0, .95,1, 1,1)); return po

def _doblez(o): return [14, 9, 9, 12, 13 + 7*o, 15 + 14*o]

def sentado(t):
    po = Pose(); r = math.sin(TAU*t); cuerpo_sentado(po, 1); po.rot("pecho", -7 + .8*r)
    po.rot("cuello", -10); po.mundo("cabeza", 0, 0, 14*math.sin(TAU*t), .92)
    for s_ in "DI": apoya(po, s_); po.parpado(s_, curva(t, 0,0, .30,0, .335,1, .37,1, .42,0, 1,0))
    cola_al_piso(po, _doblez(math.sin(TAU*t)), punta=.5 + .4*math.sin(TAU*2*t)); return po

def _echado(po, g_):
    """Panza al piso, con las cuatro patas dobladas abajo del cuerpo."""
    po.pliegue = 1 - .50*g_; po.t[:] = (0, 0, -.25 - 10.4*g_)
    for s_ in "DI": apoya(po, s_, True, 3.0*g_); apoya(po, s_, False, 5.5*g_, 0, TALON_AL_PISO*g_)

def agazapado(t):
    """Bajito, con las unas clavadas y las orejas atras: aguanta la curva arriba de la camioneta."""
    po = Pose(); r = math.sin(TAU*t); po.pliegue = .62; po.t[:] = (.25*r, 0, -8.2 + .15*math.sin(TAU*2*t)); po.rot("raiz", -3); po.rot("pecho", 2); po.rot("cuello", -30); po.mundo("cabeza", -4, 0, 3*r, .92)
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.rot(f"escapula_{s_}", 12); apoya(po, s_, True, 3.6 + .6*x); apoya(po, s_, False, 1.6 - .8*x, 0, TALON_AL_PISO*.4); po.rot(f"oreja_{s_}", -24, 16*x); po.parpado(s_, .28)
    cola_al_piso(po, [6*math.sin(TAU*2*t - i*.8)*(.4 + i*.2) for i in range(6)], punta=.35); return po

def maullar(t):
    """Estira el cuello y levanta la cara para pedir algo."""
    po = Pose(); g_ = curva(t, 0,0, .25,1, .65,.9, 1,0); po.t[2] = -.25
    po.rot("raiz", 2*g_); po.rot("cuello", 9*g_); po.mundo("cabeza", 17*g_, 0, 0, .9)
    for s_ in "DI":
        apoya(po, s_); apoya(po, s_, False); po.parpado(s_, .55*g_); po.rot(f"oreja_{s_}", -9*g_)
    po.rot("mandibula", -19 * curva(t, 0,0, .16,0, .30,1, .55,.75, .72,0, 1,0)); cola(po, t, -26*g_, 3, 6); return po

def dormir(t):
    """Baja, apoya la cabeza en las manos y respira hondo."""
    po = Pose(); g_ = curva(t, 0,0, .13,1, .90,1, 1,0); d_ = curva(t, 0,0, .10,0, .20,1, .86,1, .93,0, 1,0); r = math.sin(TAU*3*t)*d_
    _echado(po, g_); po.rot("lomo", 1.4*r); po.rot("pecho", 1.6*r); po.rot("cuello", -30*d_); po.mundo("cabeza", -6*d_, 13*d_, 10*d_, .9)
    for s_ in "DI": po.parpado(s_, d_); po.rot(f"oreja_{s_}", -8*d_)
    cola(po, 0, 0, 0, 0)
    for i in range(1, 7): po.rot(f"cola{i}", 0)
    cola_al_piso(po, [38, 40, 40, 36, 28, 22], parte=g_)
    return po

def pedir(t):
    """Se sienta y, ya sentado, pide."""
    return sentarse(t/.22) if t < .22 else _suplica((t - .22)/.78)

def _suplica(t):
    """Se para sobre la cola, junta las manos bajo el menton, baja las orejas y mira para arriba."""
    po = Pose(); e = curva(t, 0,0, .19,1.05, .25,1, .84,1, 1,0); m = curva(t, 0,0, .05,0, .22,1, .86,1, 1,0); o = math.sin(TAU*4*t)*curva(t, 0,0, .22,0, .30,1, .76,1, .84,0, 1,0); ladea = 11*math.sin(TAU*1.25*(t - .22))*m
    cuerpo_sentado(po, 1, erguido=e); po.rot("cuello", -10 - 30*e + 1.5*o); po.mundo("cabeza", 11*m, ladea, 0, .92); po.calc("cabeza"); _, y, z = po.p["cabeza"]
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.calc(f"brazo_{s_}"); piso = np.array([ini[f"mano_{s_}"][1], ini[f"mano_{s_}"][2]]); arco = np.array([2.5, 0])*math.sin(math.pi*min(m, 1))
        lugar = piso + (np.array([y + 3.4, z - 5.6 + .8*o]) - piso)*m + arco; mano_en(po, s_, *lugar, 6*m + 12*o + 40*math.sin(math.pi*min(m, 1)), 10*m)
        po.rot(f"oreja_{s_}", -8*m, 40*x*m); po.parpado(s_, curva(t, 0,0, .50,0, .53,1, .555,1, .60,0, 1,0))
    cola_al_piso(po, _doblez(math.sin(TAU*2*t)*m), punta=.5); return po

def beso(t):
    """Estira el cuello, toca nariz con nariz con los ojos cerrados, frota la cara y se queda un ratito."""
    po = Pose(); g_ = curva(t, 0,0, .20,1, .82,1, 1,0); m = curva(t, 0,0, .24,0, .34,1, .74,1, .86,0, 1,0); o = math.sin(TAU*2*(t - .34))*m
    po.t[:] = (0, 4.0*g_, -.7*g_); po.rot("raiz", -2*g_); po.rot("cuello", -15*g_ + 2*o); po.mundo("cabeza", 9*g_ + 2*o, (12 + 5*o)*m, 5*o, .9)
    for s_ in "DI": apoya(po, s_); apoya(po, s_, False); po.parpado(s_, curva(t, 0,0, .20,.2, .30,1, .80,1, .92,0, 1,0)); po.rot(f"oreja_{s_}", -7*m)
    cola(po, t, -24*g_, 5, 12, 2); return po

def atrapado(t):
    """Colgado del cogote: patas flojas y cara de yo no fui."""
    po = Pose(); o = math.sin(TAU*t); po.t[2] = 9; po.rot("raiz", 58 + 3*o, 0, 4*o); po.rot("lomo", -5); po.rot("cuello", -30); po.mundo("cabeza", -6, 7*o, 0, .85)
    for s_ in "DI":
        x = 1 if s_ == "D" else -1; po.rot(f"brazo_{s_}", -48 + 6*o*x); po.rot(f"antebrazo_{s_}", 16); po.rot(f"mano_{s_}", -34)
        po.rot(f"muslo_{s_}", -34 + 7*o*x); po.rot(f"pierna_{s_}", 14); po.rot(f"pie_{s_}", -18); po.rot(f"oreja_{s_}", -16)
    po.rot("mandibula", -5 - 3*o); cola(po, t, -14, 5, 12); return po

def pose_d(t):
    """Copia de la vista D, para probar hombros, codos, caderas, rodillas y talones."""
    po = Pose(); po.t[2] = 5; po.rot("raiz", 9); po.rot("lomo", 2); po.rot("cuello", -4); po.mundo("cabeza", 0, 0, 0, .9)
    for s_ in "DI": po.rot(f"escapula_{s_}", 15); en_aire(po, s_, 1, 1)
    cola_estirada(po, 1); return po

def llevar(t):
    """Algo en la boca. El juego la suma a lo que este haciendo: cabeza en alto y cola parada, orgulloso."""
    po = Pose(); po.rot("mandibula", -15); po.rot("cuello", 7); po.rot("cabeza", 3)
    for i, a in enumerate((-20, -18, -10, 4, 8, 8)): po.rot(f"cola{i + 1}", a)
    return po

def tomar(t):
    """Baja la cara, muerde y vuelve a subir. Al soltar, el juego la usa tal cual."""
    po = Pose(); g_ = curva(t, 0,0, .36,1, .50,1, 1,0); po.t[:] = (0, .6*g_, -2.6*g_); po.rot("raiz", -5*g_); po.rot("pecho", -7*g_); po.rot("cuello", -34*g_); po.mundo("cabeza", -20*g_, 0, 0, .85)
    for s_ in "DI": apoya(po, s_); apoya(po, s_, False); po.rot(f"oreja_{s_}", 7*g_); po.parpado(s_, .3*g_)
    po.rot("mandibula", -26 * curva(t, 0,0, .30,1, .46,0, 1,0)); cola(po, t, -8*g_, 4, 8); return po

def _golpe(t): return curva(t, 0,0, .30,1, .70,.9, 1,0), curva(t, 0,-.6, .32,-1, .50,1, .72,.35, 1,-.3)      # mano en alto, y de atras (-1) a adelante (1)

def zarpazo(t):
    po = Pose(); g_, golpe = _golpe(t)
    po.t[:] = (-.8*g_, -.6*g_, -1.5*g_); po.rot("lomo", 2*g_, 3*g_, 0); po.rot("pecho", 1.5*g_, -3*g_, 5*golpe*g_)
    po.rot("cuello", -2*g_, 0, 6*golpe*g_); po.mundo("cabeza", -7*g_, 0, 5*golpe*g_, .8)
    for s_ in "DI": apoya(po, s_, False)
    apoya(po, "I"); po.rot("escapula_D", 15*g_)
    # la pata sube adelantada y baja adelantada: el codo queda atras y abajo, como en un gato
    apoya(po, "D", True, (5.2 + 2.4*golpe) * g_**.7, (7.8 - 2.2*max(0, golpe)) * g_, (-4 + 40*golpe) * g_)
    cola(po, t, -6*g_, 5, 14, 2); return po

def lengua(t):
    """Ladea la cabeza, saca la lengua y guina un ojo."""
    po = quieto(0); po.r = {n: m_ for n, m_ in po.r.items() if not n.startswith(("cola", "oreja", "parpado"))}; po.D = {}; po.p = {}
    g_ = curva(t, 0,0, .16,1, .84,1, 1,0); fuera = curva(t, 0,0, .14,0, .26,1, .80,1, .90,0, 1,0); lame = math.sin(TAU * 3 * t) * curva(t, 0,0, .28,0, .36,1, .70,1, .80,0, 1,0)
    po.rot("pecho", 0, 2*g_, 0); po.rot("cuello", 3*g_, 5*g_, 0); po.mundo("cabeza", 3*g_ + 1.2*lame, 13*g_, -5*g_, .85)
    for s_ in "DI": apoya(po, s_); apoya(po, s_, False)
    po.loc["lengua"] = -LENGUA_ADENTRO * fuera; po.rot("lengua", -5*lame*fuera, 0, 3*lame*fuera)
    po.rot("oreja_D", 0, 0, 7*g_); po.rot("oreja_I", 0, 0, -7*g_)
    po.parpado("D", .16*g_); po.parpado("I", max(.16*g_, curva(t, 0,0, .44,0, .49,1, .60,1, .66,0, 1,0)))
    cola(po, t, -4*g_, 5, 14, 2); return po


# ---- los mismos gestos, para cuando ya esta sentado: el juego los elige solo por el nombre
def _sentado_con(gesto, huesos=("cuello", "cabeza", "mandibula", "lengua", "oreja", "parpado")):
    """Toma de un gesto parado solo lo que mueven esos huesos y lo suma al cuerpo sentado."""
    def f(t):
        po, g, quieta = sentado(0), gesto(t), gesto(0)
        for n in ini:
            if n.startswith(huesos): po.r[n] = po.r.get(n, np.eye(3)) @ quieta.r.get(n, np.eye(3)).T @ g.r.get(n, np.eye(3))
        po.loc = g.loc; return po
    return f

def zarpazo_sentado(t):
    po = Pose(); g_, golpe = _golpe(t); cuerpo_sentado(po, 1, erguido=.10*g_); po.rot("pecho", -7, 0, 5*golpe*g_); po.rot("cuello", -10, 0, 6*golpe*g_); po.mundo("cabeza", -7*g_, 0, 5*golpe*g_, .92)
    apoya(po, "I"); po.rot("escapula_D", 15*g_); apoya(po, "D", True, (5.2 + 2.4*golpe) * g_**.7, (8.8 - 2.2*max(0, golpe)) * g_, (-4 + 40*golpe) * g_)
    cola_al_piso(po, _doblez(math.sin(TAU*2*t)), punta=.5); return po

def dormir_sentado(t): return mezcla(sentado(0), dormir(t), curva(t, 0,0, .14,1, .89,1, 1,0))


# ---- grabar y exportar
ACCIONES = [      # nombre, cuadros, funcion, si va en bucle
    ("quieto", 90, quieto, True), ("caminar", 21, caminar, True), ("correr", 13, correr, True),
    ("saltar", 24, saltar, False), ("caer", 24, caer, True), ("aterrizar", 15, aterrizar, False), ("trepar", 15, trepar, False),
    ("escalar", 14, escalar, True), ("colgado", 75, colgado, True), ("brinco", 14, brinco, False), ("resbalar", 24, resbalar, True), ("agazapado", 40, agazapado, True),
    ("sentarse", 27, sentarse, False), ("sentado", 120, sentado, True), ("atrapado", 30, atrapado, True),
    ("zarpazo", 21, zarpazo, False), ("lengua", 78, lengua, False), ("maullar", 24, maullar, False), ("tomar", 13, tomar, False), ("llevar", 2, llevar, True), ("dormir", 180, dormir, False), ("pedir", 108, pedir, False), ("beso", 84, beso, False),
    ("zarpazo_sentado", 21, zarpazo_sentado, False), ("lengua_sentado", 78, _sentado_con(lengua), False), ("maullar_sentado", 24, _sentado_con(maullar), False), ("tomar_sentado", 13, _sentado_con(tomar), False),
    ("dormir_sentado", 180, dormir_sentado, False), ("pedir_sentado", 108, _suplica, False),
]
GIRO = np.diag([-1., -1., 1.])      # del gato mirando a +y a la escena de Blender


def grabar(esq, nombre, n, f, ciclo):
    ac = bpy.data.actions.new(nombre); ac.use_fake_user = True
    esq.animation_data_create(); esq.animation_data.action = ac; antes = {}
    for k in range(n + 1):
        po = f((k % n if ciclo else k) / n)
        for b in esq.pose.bones:
            reposo = np.array(b.bone.matrix_local.to_3x3()); local = GIRO @ po.r.get(b.name, np.eye(3)) @ GIRO
            q = Matrix(reposo.T @ local @ reposo).to_quaternion()
            if b.name in antes and q.dot(antes[b.name]) < 0: q.negate()
            antes[b.name] = q.copy(); b.rotation_quaternion = q; b.keyframe_insert("rotation_quaternion", frame=k)
            if b.name in ("raiz", "lengua"):      # los unicos que ademas se trasladan
                corre = po.t if b.name == "raiz" else po.loc.get(b.name, np.zeros(3))
                b.location = Vector(reposo.T @ (GIRO @ corre * .01)); b.keyframe_insert("location", frame=k)


def grabar_todo(esq, acciones=ACCIONES):
    leer_esqueleto(esq)
    for a in list(bpy.data.actions): bpy.data.actions.remove(a)
    for b in esq.pose.bones: b.rotation_mode = "QUATERNION"
    for a in acciones: grabar(esq, *a)
    esq.animation_data.action = bpy.data.actions["quieto"]


def exportar(gato, blend, glb):
    tris = sum(len(p.vertices) - 2 for p in gato.data.polygons); huesos = len(gato.parent.data.bones)
    json.dump({"triangulos": tris, "huesos": huesos, "animaciones": {n: round(k / CUADROS, 3) for n, k, *_ in ACCIONES},
        "velocidad_cm_s": {"caminar": round(2*5.6/(.62*21/CUADROS), 1), "correr": round(2*7.6/(.36*13/CUADROS), 1)}},
        open(os.path.join(os.path.dirname(glb), "gato_info.json"), "w"), indent=2)
    bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_animation_mode="ACTIONS",
        export_image_format="JPEG", export_jpeg_quality=88, export_force_sampling=False, export_yup=True)
    print("triangulos", tris, "huesos", huesos, "animaciones", len(ACCIONES))


if __name__ == "__main__":
    BLEND = os.path.join(AQUI, "gato.blend"); bpy.ops.wm.open_mainfile(filepath=BLEND)
    grabar_todo(bpy.data.objects["esqueleto"]); exportar(bpy.data.objects["gato"], BLEND, os.path.join(SALIDA, "gato.glb"))
