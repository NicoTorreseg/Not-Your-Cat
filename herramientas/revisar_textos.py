"""Controla los textos del juego: que esten en todos los idiomas, sean neutros y no queden sueltos.

Uso: python herramientas/revisar_textos.py
"""
import csv
import json
import re
import sys
from pathlib import Path

JUEGO = Path(__file__).resolve().parent.parent / "juego"
DATOS = JUEGO / "datos"
VALOR = re.compile(r"%[-+.0-9]*[sdf%]")
TEXTO = re.compile(r'"((?:\\.|[^"\\])*)"')

# Espanol neutro: tu, sin voseo y sin palabras de un solo pais.
# "subite" es voseo; "súbete" lleva tilde y no.
VOS = re.compile(r"[a-zñ]{2,}(?:[aei]te|[aei]telo|[aei]tela)")
SI_TERMINAN_EN_TE = set(
    "chocolate tomate felicite paquete siete bote este norte corte parte suerte fuerte gente puente frente fuente "
    "limite permite repite billete juguete golpete saltarte quedarte acostarte despertarte buscarte llevarte "
    "abrirte subirte esconderte combate rescate remate mate arete tapete casete ribete invite evite existe".split()
)
VOSEO = set(
    "vos sos tenes querés podés tenés sabés hacés venís decís vivís salís seguís sentís dormís perdés volvés corrés comés "
    "movés metés mirás tirás girás llevás ganás soñás andás buscás dejás encontrás saltás trepás agarrás usás tomás "
    "corré tocá mirá buscá hacé andá vení decí poné agarrá saltá trepá dejá llevá pará usá probá esperá caminá subí "
    "escapá apretá elegí abrí cerrá seguí".split()
)
LOCALES = {
    "acá": "aquí", "allá": "allí", "vereda": "acera", "bronca": "rencor", "nena": "niña", "nene": "niño",
    "manteca": "mantequilla", "heladera": "refrigerador", "canilla": "grifo", "remera": "camiseta", "pollera": "falda",
    "campera": "chaqueta", "valija": "maleta", "antiparras": "gafas", "pibe": "chico", "laburo": "trabajo",
    "che": "", "piola": "", "paredón": "muro", "cordón": "borde", "coger": "tomar", "vosotros": "ustedes",
    "coche": "auto", "ordenador": "computadora", "móvil": "celular", "zumo": "jugo", "vale": "bien",
}
NOMBRES_CON_TILDE = {"Capitán"}
# Lo que se le dice al jugador solo pasa por estas llamadas.
MUESTRA = re.compile(
    r'(?:Estilo\.(?:boton|texto)|avisar|\b_?agregar|mostrar_error|aviso\.emit|fallo\.emit|\.text =|_vaciar)\s*\(?\s*"((?:\\.|[^"\\])*)"'
)
DE_PROGRAMADOR = re.compile(r'push_error|push_warning|errores\.append|_falla\(|assert\(|print\(|return \["datos/')


def claves_de_datos() -> set:
    """Las claves que arman los datos: una travesura nueva necesita su nombre y su pista."""
    leer = lambda archivo: json.loads((DATOS / archivo).read_text(encoding="utf-8"))
    claves = {f"pelaje.{c}" for c in leer("pelajes.json")} | {f"accesorio.{c}" for c in leer("accesorios.json")}
    claves |= {f"calidad.{c}" for c in leer("calidad.json")}
    claves |= {f"travesura.{c}.{parte}" for c in leer("travesuras.json") for parte in ("nombre", "pista")}
    claves |= {f"vecino.{c}.{parte}" for c in leer("vecinos.json") for parte in ("nombre", "recuerdo")}
    claves |= {f"vida.{c}.{parte}" for c in leer("vidas.json") for parte in ("nombre", "comienzo", "comienzo.detalle")}
    for clave, sueno in leer("suenos.json").items():
        claves |= {f"sueno.{clave}.titulo"} | {f"sueno.{clave}.{i + 1}" for i in range(int(sueno["lineas"]))}
    for clave, dialogo in leer("dialogos.json").items():
        claves |= {f"dialogo.{clave}.{i + 1}" for i in range(len(dialogo["quienes"]))} | {f"quien.{q}" for q in dialogo["quienes"]}
    for clave, mision in leer("misiones.json").items():
        claves |= {f"mision.{clave}"} | {f"mision.{clave}.{p['clave']}" for p in mision["pasos"] if p["tipo"] != "hablar"}
        claves |= {f"historia.gano.{p['gana']}{fin}" for p in mision["pasos"] if "gana" in p for fin in ("", ".detalle")}
    return claves


def revisar_espanol(clave: str, texto: str) -> list:
    fallas = []
    for palabra in re.findall(r"\w+", texto.lower()):
        if palabra in VOSEO or (VOS.fullmatch(palabra) and palabra not in SI_TERMINAN_EN_TE):
            fallas.append(f"{clave}: '{palabra}' parece voseo")
        elif palabra in LOCALES:
            fallas.append(f"{clave}: '{palabra}' es local; mejor '{LOCALES[palabra] or 'otra'}'")
    return fallas


def revisar_tabla(filas: list) -> list:
    fallas, vistas = [], set()
    idiomas = filas[0][1:]
    for fila in filas[1:]:
        clave = fila[0]
        if clave in vistas:
            fallas.append(f"{clave}: esta dos veces")
        vistas.add(clave)
        if len(fila) != len(idiomas) + 1 or not all(t.strip() for t in fila):
            fallas.append(f"{clave}: falta en algun idioma")
            continue
        textos = dict(zip(idiomas, fila[1:]))
        if len({tuple(VALOR.findall(t)) for t in textos.values()}) > 1:
            fallas.append(f"{clave}: los valores que se insertan no son iguales en todos los idiomas")
        fallas += revisar_espanol(clave, textos["es"])
        sin_nombres = re.sub("|".join(NOMBRES_CON_TILDE), "", textos["en"])
        if re.search(r"[áéíóúñ¿¡«»]", sin_nombres, re.I):
            fallas.append(f"{clave}: el ingles tiene letras o signos del espanol")
    return fallas


def revisar_codigo(claves: set) -> tuple:
    """Textos sueltos en el codigo, claves que no existen, y las claves que se usan."""
    fallas, usadas = [], set()
    familias = {c.split(".")[0] for c in claves}
    for archivo in sorted(JUEGO.rglob("*.gd")):
        capa = archivo.relative_to(JUEGO).parts[0]
        if capa in (".godot", "pruebas", "herramientas", "android"):
            continue
        for numero, linea in enumerate(archivo.read_text(encoding="utf-8").splitlines(), 1):
            codigo = re.sub(r"(^|\s)#.*", "", linea)
            donde = f"{archivo.relative_to(JUEGO)}:{numero}"
            for texto in TEXTO.findall(codigo):
                if texto in claves:
                    usadas.add(texto)
                elif re.fullmatch(r"[a-z_]+(\.[a-z0-9_]+)+", texto) and texto.split(".")[0] in familias and "%" not in codigo:
                    if not texto.endswith((".json", ".csv", ".cfg", ".detalle")):
                        fallas.append(f"{donde}: la clave '{texto}' no existe")
                elif not DE_PROGRAMADOR.search(codigo) and (
                    re.search(r"[áéíóúñ¿¡]", texto) or re.search(r"[A-Za-z]{3,} [a-z]{2,}", texto)
                ):
                    fallas.append(f"{donde}: texto suelto '{texto}'")
            for texto in MUESTRA.findall(codigo):
                if texto not in claves and re.search(r"[A-Za-z]", VALOR.sub("", texto)):
                    fallas.append(f"{donde}: se muestra '{texto}', que no es una clave")
    return fallas, usadas


def main() -> int:
    with open(DATOS / "textos.csv", newline="", encoding="utf-8") as archivo:
        filas = list(csv.reader(archivo))
    claves = {f[0] for f in filas[1:]}
    fallas = revisar_tabla(filas)
    sueltos, usadas = revisar_codigo(claves)
    de_datos = claves_de_datos()
    fallas += sueltos
    fallas += [f"{c}: la piden los datos y no esta" for c in sorted(de_datos - claves)]
    fallas += [f"{c}: nadie la usa" for c in sorted(claves - usadas - de_datos)]
    print("\n".join(fallas) or f"textos: bien ({len(claves)} en {len(filas[0]) - 1} idiomas)")
    return 1 if fallas else 0


if __name__ == "__main__":
    sys.exit(main())
