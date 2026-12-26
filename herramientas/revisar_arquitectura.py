"""Controla las reglas de ARQUITECTURA.md que una maquina puede controlar.

Uso: python herramientas/revisar_arquitectura.py
"""
import re
import sys
from pathlib import Path

JUEGO = Path(__file__).resolve().parent.parent / "juego"
TODAS = {"nucleo", "contratos", "entrada", "actores", "vista", "interfaz", "sistema", "mundo", "relato", "partida", "pruebas", "herramientas"}
PUEDE_USAR = {
    "nucleo": set(),
    "contratos": {"nucleo"},
    "entrada": {"nucleo"},
    "vista": {"nucleo"},
    "interfaz": {"nucleo"},
    "sistema": {"nucleo"},
    "mundo": {"nucleo", "contratos"},
    "actores": {"nucleo", "entrada", "contratos"},
    "relato": TODAS - {"partida", "pruebas", "herramientas"},
    "partida": TODAS - {"pruebas", "herramientas"},
    "pruebas": TODAS,
    "herramientas": TODAS - {"pruebas"},
}
GLOBALES = {"Catalogo": "sistema", "CalidadGrafica": "sistema"}
MAX_LINEAS, MAX_FUNCION, MAX_PARAMETROS, MAX_CLASES = 200, 30, 4, 8
# Desde aca conviene separar una responsabilidad, antes de tener que apretar renglones.
AVISO_LINEAS = 180


def sin_textos_ni_comentarios(codigo: str) -> str:
    codigo = re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', '""', codigo)
    return re.sub(r"#.*", "", codigo)


def carpeta(archivo: Path) -> str:
    return archivo.relative_to(JUEGO).parts[0]


def funciones(codigo: str):
    """Nombre, parametros y cantidad de lineas de cada funcion."""
    for m in re.finditer(r"^(?:static )?func (\w+)\(([^)]*)\)[^\n]*:\n((?:[\t ]+[^\n]*\n|\n)*)", codigo, re.M):
        # Las comas dentro de Dictionary[A, B] no separan parametros.
        parametros = [p for p in re.sub(r"\[[^\]]*\]", "", m[2]).split(",") if p.strip()]
        yield m[1], parametros, len(m[3].rstrip().splitlines())


def revisar(archivo: Path, clases: dict) -> list:
    original = archivo.read_text(encoding="utf-8")
    codigo, capa, fallas = sin_textos_ni_comentarios(original), carpeta(archivo), []
    lineas = original.count("\n")
    if lineas > MAX_LINEAS and capa != "pruebas":
        fallas.append(f"{lineas} lineas (maximo {MAX_LINEAS})")
    for nombre, parametros, largo in funciones(codigo):
        if largo > MAX_FUNCION:
            fallas.append(f"{nombre}: {largo} lineas (maximo {MAX_FUNCION})")
        if len(parametros) > MAX_PARAMETROS:
            fallas.append(f"{nombre}: {len(parametros)} parametros (maximo {MAX_PARAMETROS})")
    for clase in sorted(set(re.findall(r"\b[A-Z]\w+", codigo)) & clases.keys()):
        otra = clases[clase]
        if otra != capa and otra not in PUEDE_USAR[capa]:
            fallas.append(f"usa {clase}, que es de '{otra}'; '{capa}' no puede")
    for ruta in re.findall(r'"res://([a-z]+)/[^"]*\.(?:gd|tscn)"', original):
        if ruta in TODAS and ruta != capa and ruta not in PUEDE_USAR[capa]:
            fallas.append(f"carga un archivo de '{ruta}'; '{capa}' no puede")
    for ajeno in re.findall(r"(\w+)\._[a-z]\w*", codigo):
        if ajeno not in ("self", "super", "nueva", "nuevo"):
            fallas.append(f"toca algo privado de '{ajeno}'")
    if re.search(r"\bget_parent\(|\bget_node\(\"\.\.", codigo):
        fallas.append("busca a su padre")
    if re.search(r"[áéíóúñüÁÉÍÓÚÑ]", codigo):
        fallas.append("nombre con tilde o ene")
    return [f"{archivo.relative_to(JUEGO)}: {f}" for f in fallas]


def main() -> int:
    archivos = sorted(a for a in JUEGO.rglob("*.gd") if ".godot" not in a.parts)
    clases, fallas = dict(GLOBALES), []
    for archivo in archivos:
        if carpeta(archivo) not in PUEDE_USAR:
            fallas.append(f"{archivo.relative_to(JUEGO)}: carpeta que no esta en ARQUITECTURA.md")
            continue
        for nombre in re.findall(r"^class_name (\w+)", archivo.read_text(encoding="utf-8"), re.M):
            clases[nombre] = carpeta(archivo)
    for archivo in archivos:
        if carpeta(archivo) in PUEDE_USAR:
            fallas += revisar(archivo, clases)
    for archivo in archivos:
        lineas = archivo.read_text(encoding="utf-8").count("\n")
        if AVISO_LINEAS <= lineas <= MAX_LINEAS and carpeta(archivo) != "pruebas":
            print(f"cerca del limite: {archivo.relative_to(JUEGO)}, {lineas} lineas")
    for conecta in ("partida", "relato"):      # las dos que conectan todo no pueden volverse un cajon de sastre
        tiene = sum(1 for c in clases.values() if c == conecta)
        if tiene > MAX_CLASES:
            fallas.append(f"{conecta}/ tiene {tiene} clases (maximo {MAX_CLASES})")
    print("\n".join(fallas) or f"arquitectura: bien ({len(archivos)} archivos)")
    return 1 if fallas else 0


if __name__ == "__main__":
    sys.exit(main())
