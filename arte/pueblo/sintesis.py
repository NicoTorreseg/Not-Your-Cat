"""Lo basico para fabricar un sonido y guardarlo. Lo usan sonidos.py y voces.py."""
import os, wave
import numpy as np
from scipy.signal import butter, sosfilt
R = 22050; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "sonidos")
t_ = lambda s: np.arange(int(R * s)) / R
def filtro(x, a, b=None, tipo="band"): return sosfilt(butter(2, (a, b) if b else a, tipo, fs=R, output="sos"), x)
def curva(s, *kv): return np.interp(np.linspace(0, 1, int(R * s)), kv[::2], kv[1::2])
def tono(f): return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(f, np.shape(f))) / R)
def guardar(n, x, pico=.8, suelta=.01):
    k = min(int(R * suelta), len(x) // 2); x = np.array(x, float); x[-k:] *= np.linspace(1, 0, k); x = x / (np.abs(x).max() + 1e-9) * pico
    with wave.open(os.path.join(OUT, n + ".wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
