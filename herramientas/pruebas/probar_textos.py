"""La prueba de la prueba: el revisor de textos tiene que encontrar errores puestos a proposito."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import revisar_textos as revisor

TITULO = ["clave", "en", "es"]
ERRORES = {
    "voseo": ["a.b", "Climb up", "Subite a algo"],
    "voseo con tilde": ["a.b", "Do you want?", "¿Querés?"],
    "palabra local": ["a.b", "On the sidewalk", "En la vereda"],
    "falta un idioma": ["a.b", "", "Hola"],
    "valores distintos": ["a.b", "Fame %d", "Fama %s"],
    "ingles sin traducir": ["a.b", "¡Corre!", "¡Corre!"],
}
BIEN = [["a.b", "Climb something", "Súbete a algo"], ["a.c", "Fame %d", "Fama %d"], ["a.d", "You", "Tú"]]

fallas = [f"no encontro: {nombre}" for nombre, fila in ERRORES.items() if not revisor.revisar_tabla([TITULO, fila])]
fallas += [f"se queja de algo que esta bien: {f}" for f in revisor.revisar_tabla([TITULO] + BIEN)]
if not revisor.revisar_tabla([TITULO, BIEN[0], BIEN[0]]):
    fallas.append("no encontro: clave repetida")
print("\n".join(fallas) or f"prueba del revisor de textos: bien ({len(ERRORES) + 1} errores encontrados)")
sys.exit(1 if fallas else 0)
