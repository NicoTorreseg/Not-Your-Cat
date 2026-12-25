"""Arma la escena de la campina: que hay, donde, y con que se choca. Las alturas las pone solo.
Uso: python arte/campo/zona.py   (despues, hornear la navegacion: ver hornear_navegacion.gd)

Cuidado: escribe campina.tscn entera. Lo que se cambie a mano en el editor hay que pasarlo aca.
"""
import math, os, random, sys
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from valle import AGUA, CAMINOS, LAVANDA, MOLINO, PLANOS, TRIGO, a_un_camino, altura, dentro, rio
JUEGO = os.path.join(AQUI, "..", "..", "juego"); SALIDA = os.path.join(JUEGO, "mundo", "zonas", "campina.tscn"); MODELOS = "res://mundo/campo/modelos/"
MEDIO = (43.5, 35.5)                    # hasta donde se puede caminar
recursos, sueltos, nodos = {}, [], []
num = lambda v: f"{round(float(v), 4):g}"; vec = lambda v: "Vector3(" + ", ".join(num(q) for q in v) + ")"
piso = lambda x, z: float(altura(x, z))


def ext(ruta, tipo="PackedScene"):
    if ruta not in recursos: recursos[ruta] = (f"r{len(recursos) + 1}", tipo)
    return f'ExtResource("{recursos[ruta][0]}")'
def modelo(nombre): return ext(MODELOS + nombre + ".glb")
def guion(ruta): return ext("res://" + ruta, "Script")
def forma(tipo, nombre, **datos): sueltos.append(f'[sub_resource type="{tipo}" id="{nombre}"]\n' + "".join(f"{k} = {v}\n" for k, v in datos.items())); return f'SubResource("{nombre}")'
def lugar(x, y, z, giro=0., escala=1.):
    c, s = math.cos(math.radians(giro)) * escala, math.sin(math.radians(giro)) * escala; return f"Transform3D({num(c)}, 0, {num(s)}, 0, {num(escala)}, 0, {num(-s)}, 0, {num(c)}, {num(x)}, {num(y)}, {num(z)})"
def nodo(nombre, tipo, padre=".", caminos=(), /, suelo=None, **datos):
    """suelo: grupo con el que suenan las pisadas, "madera" o "blando". Sin eso, piedra."""
    extra = f' node_paths=PackedStringArray({", ".join(chr(34) + c + chr(34) for c in caminos)})' if caminos else ""
    if suelo: extra += f' groups=["{suelo}"]'
    nodos.append(f'[node name="{nombre}" type="{tipo}"' + ("" if padre is None else f' parent="{padre}"') + extra + "]\n" + "".join(f"{k} = {v}\n" for k, v in datos.items()))


# --- atajos ---------------------------------------------------------------------------------
def marca(nombre, x, z, giro=0, y=None): nodo(nombre, "Marker3D", "Lugares", transform=lugar(x, piso(x, z) if y is None else y, z, giro))
# como queda cada cosa respecto de los dientes del gato: inclinada hacia adelante, para no taparle la cara
EN_LA_BOCA = {"pan": "Transform3D(1, 0, 0, 0, 0.5, 0.866, 0, -0.866, 0.5, 0, -0.015, 0.018)", "boina": "Transform3D(0.86, 0, 0, 0, 0.7696, -0.4886, 0, 0.985, 0.3817, 0, -0.0507, 0.0459)"}
MACIZOS = ("barril", "fardo", "fardito", "tronco", "mochila", "fogon")      # sin huecos: se chocan por su contorno
SUENA = {"madera": ("barril", "banco", "caballete", "canasta", "cobertizo", "mesa", "muelle_rio", "puente", "tronco"), "blando": ("harina", "frazada", "mochila", "carpa", "fardo", "fardito", "baguettes")}
def adorno(nombre, cual, x, z, giro=0, y=None, escala=1., **datos):
    if cual in MACIZOS: datos["macizo"] = "true"
    nodo(nombre, "StaticBody3D", "Bloques", transform=lugar(x, piso(x, z) if y is None else y, z, giro, escala), script=guion("mundo/campo/adorno.gd"), modelo=modelo(cual), suelo=next((s for s, cuales in SUENA.items() if cual in cuales), None), **datos)
def objeto(nombre, clave, cual, medida, x, y, z, giro=0, peso=.3, echado=None, **datos): nodo(nombre, "RigidBody3D", "Objetos", transform=acostado(*echado) if echado else lugar(x, y + medida[1] / 2 + .004, z, giro), mass=peso, script=guion("mundo/objetos/objeto.gd"), nombre=f'&"{clave}"', medida=vec(medida), modelo=modelo(cual), **datos)
def acostado(x, y, z, giro): c, s = math.cos(math.radians(giro)), math.sin(math.radians(giro)); return f"Transform3D({num(c)}, {num(s)}, 0, 0, 0, -1, {num(-s)}, {num(c)}, 0, {num(x)}, {num(y)}, {num(z)})"
def fijo(nombre, clave, cual, medida, x, y, z, giro=0): nodo(nombre, "StaticBody3D", "Golpeables", transform=lugar(x, y, z, giro), script=guion("mundo/objetos/fijo_golpeable.gd"), nombre=f'&"{clave}"', medida=vec(medida), modelo=modelo(cual))
def rincon(nombre, tipo, clave, medida, x, y, z, giro=0, metros=1.5): nodo(nombre, "Area3D", "Rincones", transform=lugar(x, y, z, giro), script=guion("contratos/rincon.gd"), tipo=tipo, nombre=f'&"{clave}"', metros=num(metros), medida=vec(medida))
def repetidos(nombre, cual, puestos, choque=None, alto=.5, alcance=0, sombra=True, **datos_):
    datos = dict(terreno='NodePath("../Terreno")', modelo=modelo(cual), lugares="PackedVector4Array(" + ", ".join(num(q) for p in puestos for q in p) + ")")
    if choque: datos |= dict(choque=choque, altura_choque=num(alto))
    if alcance: datos["alcance"] = num(alcance)
    if not sombra: datos["con_sombra"] = "false"
    datos |= datos_
    nodo(nombre, "StaticBody3D", "Bloques", ("terreno",), script=guion("mundo/campo/repetidos.gd"), **datos)
def pradera(nombre, cual, canal, **datos): nodo(nombre, "Node3D", ".", ("terreno",), script=guion("mundo/campo/pradera.gd"), terreno='NodePath("../Bloques/Terreno")', modelo=modelo(cual), mapa=ext("res://mundo/zonas/campina/siembra.png", "Texture2D"), canal=canal, **datos)


def fila(puntos, paso=2.):
    """Tramos de cerca siguiendo una linea: x, z, giro, tamano."""
    lista = []
    for (ax, az), (bx, bz) in zip(puntos, puntos[1:]):
        largo = math.hypot(bx - ax, bz - az); n = max(1, round(largo / paso)); g = -math.atan2(bz - az, bx - ax); lista += [(ax + (bx - ax) * (i + .5) / n, az + (bz - az) * (i + .5) / n, g, 1.) for i in range(n)]
    return lista


def al_azar(cuantos, semilla, donde=lambda x, z: True, lejos=3., aire=2.2, tamano=(.85, 1.25), planos=True):
    """Lugares sueltos que no tapan caminos, casas, cultivos ni el agua."""
    r = random.Random(semilla); lista = []
    for _ in range(9000):
        if len(lista) == cuantos: break
        x, z = r.uniform(-46, 46), r.uniform(-38, 38)
        if a_un_camino(np.array([x]), np.array([z]))[0] < aire or abs(x - float(rio(z))) < 5.8 or not donde(x, z) or math.hypot(x - MOLINO[0], z - MOLINO[1]) < 9: continue
        if any(float(dentro(c, x, z, 2.5)) > 0 for c in (TRIGO, LAVANDA)) or (planos and any(math.hypot(x - p[0], z - p[1]) < p[2] for p in PLANOS)) or any(math.hypot(x - a, z - b) < lejos for a, b, *_ in lista): continue
        lista.append((x, z, r.uniform(0, 6.28), r.uniform(*tamano)))
    return lista


def ambiente():
    ruido = ext("res://mundo/campo/ruido.png", "Texture2D"); forma("ShaderMaterial", "cielo", shader=ext("res://mundo/campo/cielo.gdshader", "Shader"), **{"shader_parameter/ruido": ruido}); forma("Sky", "sky", sky_material='SubResource("cielo")', radiance_size=0)
    amb = forma("Environment", "ambiente", background_mode=2, sky='SubResource("sky")', ambient_light_source=2, ambient_light_color="Color(0.74, 0.78, 0.9, 1)", ambient_light_energy=.55, reflected_light_source=1, tonemap_mode=2, tonemap_white=1.6, fog_enabled="true", fog_light_color="Color(0.95, 0.86, 0.72, 1)", fog_density=.0012, fog_sky_affect=0.)
    nodo("Ambiente", "WorldEnvironment", environment=amb); a, b = math.radians(-32), math.radians(-128); cx, sx, cy, sy = math.cos(a), math.sin(a), math.cos(b), math.sin(b)
    nodo("Sol", "DirectionalLight3D", transform="Transform3D(" + ", ".join(num(q) for q in (cy, sy * sx, sy * cx, 0, cx, -sx, -sy, cy * sx, cy * cx, 0, 12, 0)) + ")", light_color="Color(1, 0.86, 0.64, 1)", light_energy=1.55, shadow_enabled="true", directional_shadow_mode=0, directional_shadow_max_distance=18.)
    agua = forma("ShaderMaterial", "agua", shader=ext("res://mundo/campo/agua.gdshader", "Shader"), **{"shader_parameter/ruido": ruido}); nodo("Fondo", "Node3D", ".", script=guion("mundo/campo/paisaje.gd"), modelo=modelo("fondo")); nodo("Rio", "Node3D", ".", script=guion("mundo/campo/paisaje.gd"), modelo=modelo("rio"), material=agua)


def terreno():
    nodo("Bloques", "NavigationRegion3D", navigation_mesh=ext("res://mundo/zonas/campina_navegacion.res", "NavigationMesh"))
    agarre = lambda n, f: forma("PhysicsMaterial", n, friction=f); nodo("Terreno", "StaticBody3D", "Bloques", suelo="blando", physics_material_override=agarre("tierra", .55), script=guion("mundo/campo/terreno.gd"), alturas=ext("res://mundo/zonas/campina/altura.png", "Texture2D"), colores=ext("res://mundo/zonas/campina/color.png", "Texture2D"), ruido=ext("res://mundo/campo/ruido.png", "Texture2D"))
    nodo("Bordes", "StaticBody3D", "Bloques"); a, b = MEDIO      # paredes que no se ven
    for i, (x, z, m) in enumerate(((a + .5, 0, (1, 40, b * 2 + 2)), (-a - .5, 0, (1, 40, b * 2 + 2)), (0, b + .5, (a * 2 + 2, 40, 1)), (0, -b - .5, (a * 2 + 2, 40, 1)))): nodo(f"Borde{i + 1}", "CollisionShape3D", "Bloques/Bordes", transform=lugar(x, 15, z), shape=forma("BoxShape3D", f"borde{i + 1}", size=vec(m)))
    pradera("Pasto", "pasto", 0, por_metro=7., alcance=17.); pradera("Flores", "flor", 1, por_metro=1.6, alcance=19., tintes="PackedColorArray(0.86, 0.27, 0.2, 1, 0.97, 0.95, 0.88, 1, 0.96, 0.79, 0.33, 1, 0.62, 0.5, 0.82, 1, 0.97, 0.95, 0.88, 1)"); pradera("Trigo", "trigo", 2, por_metro=5., alcance=21., tamano="Vector2(0.9, 1.2)")


def panaderia():
    y = piso(-13, 14); adorno("Panaderia", "panaderia", -15.6, 15, 90, y - .06); adorno("Horno", "horno", -15.6, 8.6, 90, y - .05)
    adorno("MesaAmasar", "mesa", -12.4, 8.0, 90, y, tapa_la_vista="false"); adorno("Harina", "harina", -12.4, 8.0, 90, y + .775, se_choca="false"); rincon("RinconHarina", 2, "harina", (.9, .6, 2.3), -12.4, y + 1.05, 8.0, metros=1.3)
    adorno("MesaPan", "mesa", -11.25, 13.2, 90, y, tapa_la_vista="false"); [objeto(f"Pan{i + 1}", "pan", "pan", (.17, .15, .035), 0, 0, 0, peso=.15, se_agarra="true", agarre=EN_LA_BOCA["pan"], radio_robo="7.0", echado=(-11.12 + .06 * (i % 2), y + .797, 12.5 + .22 * i, 78 + 14 * i)) for i in range(4)]; adorno("Baguettes", "baguettes", -11.3, 13.85, 80, y + .775, se_choca="false")
    adorno("Canasta", "canasta", -11.7, 17.2, 90, y, tapa_la_vista="false"); rincon("CamaCanasta", 0, "canasta", (.85, .5, .95), -11.7, y + .3, 17.2)
    adorno("FarditoPan", "fardito", -9.95, 10.5, 80, y); adorno("Barril1", "barril", -10.85, 10.55, 0, y); adorno("FardoPan", "fardo", -12.05, 10.75, 0, y); adorno("FarditoPan2", "fardito", -12.05, 10.75, 8, y + 1.22); adorno("Barril2", "barril", -12.3, 18.5, 0, y); marca("Horno", -14.0, 8.6, -90, y); marca("Mesa", -11.5, 8.0, -90, y); marca("Mostrador", -12.25, 13.4, 90, y)
def granja():
    y = piso(-26, -3); adorno("Granero", "granero", -30.2, -4, 90, y - .05); adorno("MesaTambo", "mesa", -24.6, -7.6, 0, y, tapa_la_vista="false"); [objeto(f"Lechera{i + 1}", "lechera", "lechera", (.25, .53, .25), -25.3 + .66 * i, y + .775, -7.42, 20 * i, 1.1) for i in range(3)]
    for i, (x, z, g, h) in enumerate(((-29.2, 1.8, 0, 0), (-31.2, 1.7, 5, 0), (-30.2, 1.75, 0, 1.22))): adorno(f"Fardo{i + 1}", "fardo", x, z, g + 90, y + h)
    adorno("Fardito1", "fardito", -28.3, 2.2, 70, y); adorno("Fardito2", "fardito", -27.0, -8.2, 10, y); adorno("Barril3", "barril", -26.0, -.2, 0, y); marca("Tambo", -24.6, -6.7, 180, y)
    y = piso(-15, -14); fijo("Espantapajaros", "espantapajaros", "espantapajaros", (.36, 1.7, .3), -15, y + .0, -14, 160); marca("Huerta", -13.6, -12.3, 220, y)
    repetidos("Repollos", "repollo", [(-18.5 + i * 1.0, -16.5 + j * 1.0, i * 1.7 + j, .9 + .25 * ((i * 3 + j) % 3) / 2) for i in range(8) for j in range(6) if (i, j) not in ((3, 2), (4, 2), (3, 3), (4, 3))], alcance=30, sombra=False)
    adorno("Lavadero", "lavadero", 8.85, -6, 0, .06); objeto("Queso", "queso", "queso", (.36, .14, .36), 10.31, .60, -5.75, 40, .9); marca("Lavadero", 8.5, -5.2, 160, .27)
    repetidos("Cercas", "cerca", fila(((-20.4, -17.6), (-20.4, -10.2), (-17.2, -10.2))) + fila(((-10, -10.2), (-10, -17.8), (-20.4, -17.8))) + fila(((-21.4, 16.4), (-21.4, 31.6), (-40.6, 31.6))) + fila(((-9.8, 22.5), (-9.8, 33))), forma("BoxShape3D", "cerca", size=vec((2.1, .95, .12))), .48, 45)
def molino():
    x, z = MOLINO; y = piso(x, z); g = 35; s, c = math.sin(math.radians(g)), math.cos(math.radians(g)); adorno("Molino", "molino", x, z, g, y - .04)
    nodo("Aspas", "Node3D", ".", transform=lugar(x + 2.34 * s, y + 5.52, z + 2.34 * c, g), script=guion("mundo/campo/giratorio.gd")); nodo("Modelo", "Node3D", "Aspas", script=guion("mundo/campo/paisaje.gd"), modelo=modelo("aspas"))
    cx, cz = x + 4.0, z + .6; adorno("Cobertizo", "cobertizo", cx, cz, g, y, tapa_la_vista="false"); bx, bz = cx - .25 * s, cz - .25 * c; marca("Guarida", bx, bz, g, y + .46); rincon("CamaGuarida", 0, "guarida", (1.5, .8, 1.2), bx, y + .55, bz, g); adorno("Barril4", "barril", x + 1.0, z + 3.0, 0, y); adorno("Fardito3", "fardito", x + 5.6, z - .7, 50, y)
def campamento():
    y = piso(28, -14); adorno("Carpa", "carpa", 30.2, -16.6, -40, y, tapa_la_vista="false"); adorno("Fogon", "fogon", 27, -13, 0, y); adorno("Tronco1", "tronco", 27.2, -11.5, 8, y, tapa_la_vista="false"); adorno("Tronco2", "tronco", 25.4, -12.6, 80, y, tapa_la_vista="false"); adorno("Mochila1", "mochila", 28.7, -17.3, 30, y, tapa_la_vista="false"); adorno("Mochila2", "mochila", 26.0, -16.6, -50, y, tapa_la_vista="false")
    adorno("Frazada", "frazada", 24.4, -15.6, 20, y, se_choca="false"); adorno("Mapa", "mapa", 24.4, -15.6, 20, y + .02, se_choca="false"); rincon("RinconMapa", 2, "mapa", (1.5, .7, 1.2), 24.4, y + .3, -15.6, 20, 1.2); marca("Carpa", 28.6, -15.0, 140, y); marca("Fogon", 28.3, -12.6, -110, y); marca("Mapa", 25.3, -16.5, -45, y); marca("Fogon2", 26.6, -14.3, 20, y)
    xm = float(rio(-12)) + 3.6; ym = piso(xm + 1.95, -12) - .03; adorno("Muelle", "muelle_rio", xm, -12, 90, ym - .035, tapa_la_vista="false"); marca("Muelle", xm - .9, -12, -90, ym)
def pintora():
    y = piso(25, 9); adorno("Caballete", "caballete", 22.3, 9.6, 90, y, .72, tapa_la_vista="false"); fijo("Lienzo", "lienzo", "lienzo", (.95, 1.15, .10), 22.40, y + .86, 9.6, 90); marca("Caballete", 23.35, 9.6, -90, y)
    adorno("MesaPintora", "mesa", 23.6, 11.4, 10, y, .62, tapa_la_vista="false"); [objeto(f"Tarro{i + 1}", "tarro", "tarro", (.095, .13, .095), 23.2 + .3 * i, y + .775 * .62, 11.52 - .05 * i, 40 * i, .2) for i in range(3)]
    adorno("Banco", "banco", 26.8, 7.4, -70, y, tapa_la_vista="false"); objeto("Boina", "boina", "boina", (.26, .07, .24), 26.8, y + .455, 7.0, 15, .1, se_agarra="true", agarre=EN_LA_BOCA["boina"], radio_robo="4.5"); marca("Banco", 25.7, 7.8, 110, y); marca("Orilla", float(rio(14)) + 5.0, 14.2, -80)
def cruces():
    adorno("Puente", "puente", float(rio(4)), 4, 0, 0); marca("Puente", float(rio(4)) - .2, 4.6, 0, 1.25); c = float(rio(-24))
    [adorno(f"Piedra{i + 1}", "piedra_rio", c - 3.0 + 1.18 * i, -24 + .35 * math.sin(i * 2.4), 74 * i, AGUA + .24, tapa_la_vista="false") for i in range(6)]
def plantas():
    choque = lambda n, r, h: forma("CylinderShape3D", n, radius=r, height=h); oeste = lambda x, z: z > -28
    repetidos("Alamos", "alamo", [(-4.6 + .3 * math.sin(i), 13.5 + 4.4 * i, i * 1.3, .9 + .16 * (i % 3)) for i in range(5)] + [(float(rio(z)) + 7.4 + .5 * math.sin(z), z, z, 1. + .12 * math.sin(z * 3)) for z in (17, 21.5, 26, 30.5, 34.5)] + [(19.5, -24, 1, 1.1), (21, -28, 2, .95)], choque("tronco_alamo", .16, 3), 1.5)
    repetidos("Robles", "roble", [(30.5, 11.5, .4, 1.15), (34, -9.5, 2, 1.0), (22.5, -19.5, 4, .9), (-20.5, 7.5, 1, 1.05), (-36.5, 5.5, 3, 1.1), (3.5, 10.5, 5, .95)] + al_azar(9, 31, oeste, 8., 4.), choque("tronco_roble", .28, 3), 1.5)
    repetidos("Pinos", "pino", al_azar(16, 5, lambda x, z: z < -27 or (x > 35 and z < 0), 3.2), choque("tronco_pino", .2, 3), 1.5); repetidos("Arbustos", "arbusto", al_azar(30, 8, lejos=3., aire=1.8, tamano=(.7, 1.3)), choque("mata", .42, .7), .3, 55, tapa_la_vista="true")
    repetidos("Rocas", "roca", al_azar(18, 12, lejos=4., aire=1.8, tamano=(.8, 1.25)) + [(c, z, z, k) for z, k, c in ((-19, 1.1, float(rio(-19)) - 4.4), (-1, .9, float(rio(-1)) + 4.3), (16, 1.2, float(rio(16)) - 4.5), (24, 1., float(rio(24)) + 4.4))], None, alcance=60, tapa_la_vista="true", macizo="true", physics_material_override=forma("PhysicsMaterial", "roca", friction=.6))
    x, z, a, b = LAVANDA; repetidos("Lavandas", "lavanda", [(x - a + .7 + 1.45 * i, z - b + .6 + .62 * j, i * 2.1 + j * 1.7, .95 + .2 * ((i + 2 * j) % 3) / 2) for i in range(11) for j in range(18)], None, alcance=26, sombra=False)
    pasto = "res://mundo/objetos/modelos/pasto.glb"
    for i, (x, z) in enumerate(((-3.5, 1.0), (-18.5, -2.5), (4.5, -10.5), (22.5, -5.0), (29.5, 3.5), (-22.5, -23.0))):
        nodo(f"Mata{i + 1}", "StaticBody3D", "Bloques", transform=lugar(x, piso(x, z) - .02, z, 50 * i, 1.25), script=guion("mundo/campo/adorno.gd"), modelo=ext(pasto), se_choca="false"); rincon(f"Escondite{i + 1}", 1, "pasto", (1.3, .8, 1.3), x, piso(x, z) + .35, z)
    x, z, a, b = TRIGO; rincon("EsconditeTrigo", 1, "trigo", (a * 2 - .6, 2., b * 2 - .6), x, piso(x, z) + .5, z)


def escribir():
    nodo("Campina", "Node3D", None, ("inicio", "guarida", "sol", "escape"), script=guion("mundo/zona.gd"), altura_agua=num(AGUA), hondura=.16, vuelve_a_la_orilla="true", inicio='NodePath("Lugares/Inicio")', guarida='NodePath("Lugares/Guarida")', sol='NodePath("Sol")', escape='NodePath("Lugares/Escape")')
    ambiente(); terreno(); [nodo(n, "Node3D") for n in ("Lugares", "Objetos", "Golpeables", "Rincones")]; marca("Inicio", -7, 11, 180); marca("Escape", -6.6, 10.2, 172)
    panaderia(); granja(); molino(); campamento(); pintora(); cruces(); plantas()
    with open(SALIDA, "w", encoding="utf-8") as a: a.write("[gd_scene format=3]\n\n" + "".join(f'[ext_resource type="{t}" path="{r}" id="{i}"]\n' for r, (i, t) in recursos.items()) + "\n" + "\n".join(sueltos) + "\n" + "\n".join(nodos))
    print(len(nodos), "nodos")


if __name__ == "__main__": escribir()
