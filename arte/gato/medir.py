"""Compara la silueta de perfil con la vista B. Escala: altura a la cruz = 25 cm."""
import importlib.util, os
import cv2, numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); K = 413 / 25; X0, SUELO = 590, 618
def carga():
    s = importlib.util.spec_from_file_location("malla", os.path.join(AQUI, "1_malla.py")); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
REF = cv2.imread(os.path.join(AQUI, "referencia", "silueta_b.png"), 0) > 127
# Las patas y la oreja del otro lado salen corridas por la perspectiva de la foto: no se miden.
LEJOS = np.zeros(REF.shape, np.uint8)
for pol in ([(400, 560), (442, 560), (432, 582), (412, 597), (400, 597)], [(700, 560), (745, 562), (772, 530), (778, 546), (752, 574), (722, 584), (714, 600), (700, 600)],
            [(349, 60), (372, 66), (396, 104), (366, 104), (349, 78)]):
    cv2.fillPoly(LEJOS, [np.array(pol)], 1)
REF = REF & ~(LEJOS > 0)
def silueta(vs, fs):
    p = np.stack([X0 - vs[:, 1] * K, SUELO - vs[:, 2] * K], -1); im = np.zeros(REF.shape, np.uint8)
    for t in np.round(p[fs] * 16).astype(np.int32): cv2.fillConvexPoly(im, t, 255, shift=4)
    return im > 127
def compara(vs, fs, salida=None):
    s = silueta(vs, fs); dif = (s ^ REF).sum() / REF.sum()
    if salida:
        o = cv2.imread(os.path.join(AQUI, "referencia", "vista_b.png")); o = cv2.addWeighted(o, .55, np.full_like(o, 255), .45, 0)
        o[s & ~REF] = (.45 * o[s & ~REF] + .55 * np.array([60, 60, 235])).astype(np.uint8); o[REF & ~s] = (.45 * o[REF & ~s] + .55 * np.array([235, 130, 30])).astype(np.uint8)
        c, _ = cv2.findContours(s.astype(np.uint8), cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE); cv2.drawContours(o, c, -1, (30, 30, 200), 2); cv2.imwrite(salida, o)
    return dif
if __name__ == "__main__":
    import sys
    f = "_final.npz" if os.path.exists(os.path.join(AQUI, "_final.npz")) else "_malla.npz"; f = sys.argv[1] if len(sys.argv) > 1 else f
    d = np.load(os.path.join(AQUI, f)); out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(AQUI, "forma_v2", "superposicion_b.png")
    print(f, "diferencia de silueta: %.1f%%" % (100 * compara(d["v"], d["f"], out)))
