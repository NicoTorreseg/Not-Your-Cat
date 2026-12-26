"""Escribe la escena del barrio: paredes que se chocan, lo que se trepa, luces, lugares y la camioneta. Lee barrio.json, que
sale de barrio.py. Uso: python arte/tokio/zona.py, y despues hornear la navegacion de `tokio`."""
import json, math, os, sys
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, AQUI)
from plano import LOTES, VUELTA
SALIDA = os.path.join(AQUI, "..", "..", "juego", "mundo", "zonas", "tokio.tscn"); D = json.load(open(os.path.join(AQUI, "barrio.json")))
recursos, nodos = {}, []
num = lambda v: f"{round(float(v), 4):g}"; vec = lambda v: "Vector3(" + ", ".join(map(num, v)) + ")"; lista = lambda v: "PackedFloat32Array(" + ", ".join(num(q) for t in v for q in t) + ")"


def ext(ruta, tipo="Script"): recursos.setdefault(ruta, (f"r{len(recursos) + 1}", tipo)); return f'ExtResource("{recursos[ruta][0]}")'
def lugar(x, y, z, giro=0.): c, s = math.cos(math.radians(giro)), math.sin(math.radians(giro)); return f"Transform3D({num(c)}, 0, {num(s)}, 0, 1, 0, {num(-s)}, 0, {num(c)}, {num(x)}, {num(y)}, {num(z)})"
def nodo(nombre, tipo, padre=".", caminos=(), grupo=None, /, **datos):
    extra = f' node_paths=PackedStringArray({", ".join(chr(34) + c + chr(34) for c in caminos)})' if caminos else ""; extra += f' groups=["{grupo}"]' if grupo else ""
    nodos.append(f'[node name="{nombre}" type="{tipo}"' + ("" if padre is None else f' parent="{padre}"') + extra + "]\n" + "".join(f"{k} = {v}\n" for k, v in datos.items()))
def marca(nombre, x, y, z, giro=0): nodo(nombre, "Marker3D", "Lugares", transform=lugar(x, y, z, giro))
def rincon(nombre, tipo, clave, medida, x, y, z, giro=0, metros=1.5): nodo(nombre, "Area3D", "Rincones", transform=lugar(x, y, z, giro), script=ext("res://contratos/rincon.gd"), tipo=tipo, nombre=f'&"{clave}"', metros=num(metros), medida=vec(medida))


PESCADO = dict(mass=.3, nombre='&"pescado"', medida=vec((.2, .09, .09)), modelo=ext("res://mundo/objetos/modelos/pescado.glb", "PackedScene"), se_agarra="true", agarre="Transform3D(1, 0, 0, 0, 0.9135, -0.4067, 0, 0.4067, 0.9135, 0, -0.0138, 0.0311)")
M = {k: v for k, v in D["marcas"].items()}
nodo("Tokio", "Node3D", None, ("inicio", "guarida", "portada", "sol", "escape"), script=ext("res://mundo/zona.gd"), altura_agua="-3.0", plano=lista([(a, c, b, d) for n, (a, b, c, d) in LOTES.items() if n not in ("obra", "placita")]), contraluz="Color(0.52, 0.40, 0.50, 1)", inicio='NodePath("Lugares/Caja")', guarida='NodePath("Lugares/Refugio")', portada='NodePath("Lugares/Portada")', sol='NodePath("Sol")', escape='NodePath("Lugares/Caja")')
nodo("Ambiente", "WorldEnvironment", ".", ("sol",), environment='SubResource("ambiente")', script=ext("res://mundo/historia/cielo.gd"), sol='NodePath("../Sol")')
a, b = math.radians(-17), math.radians(-78); cx, sx, cy, sy = math.cos(a), math.sin(a), math.cos(b), math.sin(b)      # el sol bajo, por el lado de la obra
nodo("Sol", "DirectionalLight3D", transform="Transform3D(" + ", ".join(num(q) for q in (cy, sy * sx, sy * cx, 0, cx, -sx, -sy, cy * sx, cy * cx, 0, 12, 0)) + ")", light_color="Color(1, 0.70, 0.46, 1)", light_energy=1.25, shadow_enabled="true", directional_shadow_mode=0, directional_shadow_max_distance=26.0, shadow_blur=1.4)
nodo("Barrio", "Node3D", script=ext("res://mundo/barrio/barrio.gd"), modelo=ext("res://mundo/barrio/barrio.glb", "PackedScene"))
nodo("Bloques", "NavigationRegion3D", navigation_mesh=ext("res://mundo/zonas/tokio_navegacion.res", "NavigationMesh"))
for nombre, clase, capa in (("Piso", "piso", 5), ("Edificios", "tapa", 5), ("Detalles", "chico", 1), ("Vidrios", "vidrio", 1), ("Calados", "calado", 1)): nodo(nombre, "StaticBody3D", "Bloques", collision_layer=capa, script=ext("res://mundo/barrio/solido.gd"), cajas=lista(D["solidos"][clase]))
nodo("Formas", "StaticBody3D", "Bloques", collision_layer=1, script=ext("res://mundo/barrio/solido.gd"), caras=lista(D["solidos"]["exacto"]))
nodo("Rampas", "StaticBody3D", collision_layer=1, script=ext("res://mundo/barrio/solido.gd"), rampas=lista(D["rampas"]))      # afuera de Bloques: por aca no pasan los perros
nodo("Trepables", "Node3D")
for i, t in enumerate(D["trepables"]): c = t["color"]; nodo(f"Trepable{i + 1}", "StaticBody3D", "Trepables", transform=lugar(*t["lugar"], t["mira"]), script=ext("res://mundo/barrio/superficie.gd"), tipo=t["tipo"], ancho=num(t["ancho"]), alto=num(t["alto"]), color="Color(" + ", ".join(num(int(c[k:k + 2], 16) / 255) for k in (0, 2, 4)) + ", 1)")
nodo("Lugares", "Node3D"); [marca(k, *M[k]) for k in ("Caja", "BalconAiko", "Charco", "BomboDuerme", "PestilloDeposito", "SalidaDeposito", "Antena")]; marca("Refugio", -29.5, 5.64, -3.95, 0)
for nombre, *q in (("Faroles1", -20, .06, 3.4, 180), ("Faroles2", -4, .06, 1.8, 90), ("Faroles3", 12, .06, 3.4, 180), ("Faroles4", 30, .06, 3.2, -90), ("Mercado1", -14, .06, 3.0, 0), ("Placita1", 0, .02, 9, 180), ("Placita2", 6, .02, 14, 180), ("Callejon1", 12.8, .02, -9, 0), ("Atras1", -20, .02, -19, 90), ("Atras2", 18, .02, -19, -90), ("Oeste1", -36.5, .02, -10, 0), ("Kenji1", -4.9, .05, -3.2, 0), ("Kenji2", -10.2, .05, -3.3, 180), ("Kenji3", 11.6, .02, -6, 180), ("Aiko1", -15.6, .05, 3.0, 0), ("Aiko2", 1.8, .02, 8.5, -60), ("Aiko3", 14.8, .05, 3.2, 0)): marca(nombre, *q)
for nombre, *q in (("SalidaPasaje", -26, .02, 3.3, 180), ("Carrera", -25, .02, 1.6, 90), ("Encuentro", -31, .02, .2, 90), ("EncuentroTic", -33.2, .02, 2, 90), ("EncuentroTac", -33, .02, -1.8, 90), ("Callejon2", 12.4, .02, -5.6, 180), ("Corte1", 13.2, .02, 1.2, -120), ("Corte2", 11.2, .02, 2.2, 180), ("Corte3", 9.2, .02, 1.4, 120),
                   ("TechoEscalera", 7, 9.42, -9.5, -90), ("TechoKenji", -5, 8.42, -9.5, -90), ("TechoAiko", -17, 8.92, -9.5, -90), ("TechoCasa", -29.5, 10.3, -10.5, -90), ("HanaTecho", -28.45, 10.3, -10.5, -90), ("PeldanoEscalera", 10.4, 8.76, -10.7, -90), ("OrillaEscalera", 9.2, 9.42, -10.6, -90), ("PieParra", -32.4, 5.64, -3.55, 0), ("Portada", -8.2, 8.42, -6.2, 180), ("Borde1", .08, 9.77, -9.5, -90), ("Borde2", -11.08, 9.27, -9.5, -90), ("Borde3", -22.92, 9.27, -6.2, -90), ("AleroCasa", -24.2, 9.0, -6.2, -90), ("Parra", -32.2, 8.48, -3.75, 90), ("HanaEscalera", 11.3, 8.42, -10.4, 90), ("HanaBalcon", -28.7, 5.64, -3.8, -90), ("HanaTanque", 28.7, 13.02, -11.2, 90), ("Tanque", 29.7, 13.02, -11.5, -90),
                   ("InicioMellizos", -6.6, 2.74, -3.9, 0), ("TintaMellizos", -5.4, 2.74, -3.9, -90), ("FrenteMellizos", -13.4, .06, 2.9, 180), ("TicEnredado", -14.0, .02, 1.5, 0), ("TacEnredado", -12.9, .02, 1.5, 0),
                   ("InicioBombo", -26.2, .02, 5.4, 180), ("TintaBombo", -26.3, .02, 6.6, 180), ("InicioAiko", -5.0, .06, -3.0, 180), ("KenjiHabla", -5.0, .05, -4.1, 0), ("AikoVentana", -14.9, 5.62, -4.0, -90), ("OjitosAiko", -16.4, 5.64, -4.0, 90),
                   ("Aro1", 19.0, 6.24, -10.2, -90), ("Aro2", 12.5, 7.82, -14.3, -90), ("Aro3", 7.0, 9.42, -9.5, -90), ("Aro4", -4.4, 8.42, -9.5, -90), ("HanaAntena", -3.2, 8.42, -13.6, 90), ("TintaTanque", 29.9, 13.02, -12.4, 0),
                   ("InicioDuelo", -14.0, .02, -1.2, 0), ("CapitanEspera", -18.2, .02, 2.4, 110), ("CapitanVencido", -13.0, .02, .9, -90), ("LunaDuelo", -14.4, .02, .9, 90), ("Luces", -24.0, .01, -1.45, 90), ("ToldoPersecucion", -18.6, 2.64, -3.85, 0), ("EsquinaOeste", -37.3, .01, -12.0, 0), ("BomboEnLaCalle", -14.6, .02, -1.45, -90), ("TicEsquina", -20.5, .02, 1.2, 180), ("TacEsquina", -19.5, .02, 1.2, 180),
                   ("CamionetaQuieta", -37.3, .01, -4.45, 0), ("JaulaCamioneta", -37.3, .02, -6.85, 0), ("CapitanLibre", -36.1, .02, -7.2, 0), ("LunaLibre", -36.3, .02, -8.4, 0),
                   ("FinalLuna", 28.4, 9.62, -6.6, 90), ("FinalHana", 29.5, 9.62, -6.6, -90), ("FinalCapitan", 28.9, 9.62, -7.9, 0), ("FinalTic", 27.2, 9.62, -7.6, 40), ("FinalTac", 27.0, 9.62, -6.9, 60), ("FinalBombo", 30.9, 9.62, -7.8, -40), ("FinalTinta", 30.6, 9.62, -6.2, -90), ("NietaBalcon", -29.0, 5.62, -3.95, -90), ("CapitanBalcon", -30.6, 5.62, -3.95, 90),
                   ("PosteKenji", -8.5, 8.42, -13.1, 0), ("PosteEscalera", 7.5, 9.42, -14.4, 0), ("PosteTienda", 16.2, 6.22, -14.5, 0), ("PosteMercado", -22.6, 6.02, 11.6, 0), ("PostePescaderia", 12.5, 6.42, 16.1, 0)): marca(nombre, *q)
for i, (x, y, z, g) in enumerate(((-17.4, 2.65, -3.95, 0), (-3.2, 2.75, -3.9, 0), (32.4, 2.48, -3.95, 0))): marca(f"Apoyo{i + 1}", x, y, z, g)
nodo("Rincones", "Node3D"); rincon("CamaRefugio", 0, "guarida", (1.6, .8, .8), -29.5, 5.6, -4.0); x, y, z, _ = M["BomboDuerme"]; rincon("SiestaBombo", 0, "siesta_bombo", (2.2, .8, 2.4), x, y, z)
AGARRE = "Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.01, 0.03)"
def suelto(nodo_, clave, x, y, z, giro=0, medida=(.09, .11, .09), masa=.25, agarre=AGARRE, **k): nodo(nodo_, "RigidBody3D", "Objetos", transform=lugar(x, y, z, giro), script=ext("res://mundo/objetos/objeto.gd"), mass=masa, nombre=f'&"{clave}"', medida=vec(medida), modelo=ext(f"res://mundo/objetos/modelos/{clave}.glb", "PackedScene"), se_agarra="true", agarre=agarre, **k)
nodo("Objetos", "Node3D"); [nodo(f"Pescado{i + 1}", "RigidBody3D", "Objetos", transform=lugar(x, .98, 4.72, 20 * i), script=ext("res://mundo/objetos/objeto.gd"), **PESCADO) for i, x in enumerate((19.9, 18.5, 17.1))]; nodo("Balde", "RigidBody3D", "Objetos", transform=lugar(11.6, 5.8, -5.75), script=ext("res://mundo/objetos/objeto.gd"), mass=.6, nombre='&"balde"', medida=vec((.3, .3, .3)), modelo=ext("res://mundo/objetos/modelos/balde.glb", "PackedScene")); nodo("Golpeables", "Node3D")
# lo que pide el acto 2: latas para tirar, el pedido de Kenji, los regalos y los pedazos de la foto
for i, (x, y, z) in enumerate(((-7.9, 2.80, -4.0), (-4.3, 2.80, -4.1), (-3.4, 2.80, -3.8), (-2.5, 2.80, -4.1), (-10.8, .75, 4.1), (-4.2, .75, 4.1), (-16.5, 6.1, 5.4))): suelto(f"Lata{i + 1}", "lata", x, y, z, vuelve_en=6.0)
suelto("Fideos", "fideos", -6.3, .10, -3.5, 20, (.18, .10, .14), .4); F = M["Flor"]; suelto("Flor", "flor", F[0] + .5, .12, F[2], 0, (.19, .07, .07), .1); F = M["Altar"]; suelto("Sonajero", "sonajero", F[0], F[1] + .06, F[2], 0, (.09, .09, .09), .2); F = M["Pedazo2"]; suelto("Pedazo", "pedazo", F[0], .06, F[2], 30, (.17, .03, .13), .1)
# lo que viaja en el techo de la camioneta
for i, (clave, dx, dz) in enumerate((("lata", -.35, .5), ("pescado", .3, .1), ("lata", -.2, -.5), ("sandalia", .35, -.9))): suelto(f"Tirar{i + 1}", clave, 20 - dz, 1.98, -19 + dx, -90, (.2, .09, .09) if clave != "lata" else (.09, .11, .09), .3)
nodo("TechoCargado", "Node", ".", ("vehiculo", "cosas"), script=ext("res://mundo/vehiculos/techo_cargado.gd"), vehiculo='NodePath("../Camioneta")', cosas="[" + ", ".join(f'NodePath("../Objetos/Tirar{i + 1}")' for i in range(4)) + "]")
# lo que la historia mueve
nodo("Moviles", "Node3D")
def movil(nombre, parte, x, y, z, giro=0, **k): nodo(nombre, "AnimatableBody3D", "Moviles", transform=lugar(x, y, z, giro), script=ext("res://mundo/historia/movil.gd"), modelo=ext("res://mundo/historia/moviles.glb", "PackedScene"), parte=f'"{parte}"', **k)
movil("PuertaDeposito", "puerta", -24.09, .02, 14.0, -90, medida=vec((2.3, 2.34, .07)), movido=vec((2.2, 0, 0)), segundos=.9)
TRAMPAS = (("TrampaToldo", "toldo", (-21.4, 2.9, 3.1), 180, (0, -2.35, 0), (0, 0, 0), .5, (-22.9, .06, 3.1), (-21.4, .02, 1.8)), ("TrampaRed", "red", (-16.6, 4.6, 1.3), 0, (0, -4.55, 0), (0, 0, 0), .55, (-15.2, .06, 3.1), (-16.6, .02, 1.7)),
           ("TrampaTina", "tina", (-10.9, .02, 2.1), 0, (0, .5, -.4), (-78, 0, 0), .5, (-9.7, .06, 3.1), (-10.9, .02, 1.5)), ("TrampaCajones", "cajones", (-14.3, .06, -3.2), 0, (0, .3, .5), (84, 0, 0), .55, (-15.7, .06, -2.8), (-14.3, .02, -1.5)))
CHOCA = {"tina": (1.11, .62, 1.11), "cajones": (.76, 2.06, .56)}      # el toldo y la red son tela: se atraviesan
for nombre, parte, (x, y, z), giro, movido, girado, seg, soga, bajo in TRAMPAS:
    movil(nombre, parte, x, y, z, giro, movido=vec(movido), girado=vec(girado), segundos=seg, se_cae="true", vuelve=5.0, medida=vec(CHOCA.get(parte, (0, 0, 0))), redondo="true" if parte == "tina" else "false"); movil("Soga" + nombre[6:], "soga", *soga, medida=vec((.2, 1.18, .2))); marca(nombre, *soga); marca("Bajo" + nombre, *bajo)
nodo("Hallazgos", "Node3D")
for clave, (x, y, z) in (("gorro", M["Gorro"][:3]), ("lentes", M["Lentes"][:3]), ("corona", (36.5, 11.82, 16.5)), ("pescadito", (38.6, .02, -20.2))): nodo(clave.capitalize(), "Node3D", "Hallazgos", transform=lugar(x, y, z), script=ext("res://mundo/hallazgos/hallazgo.gd"), prenda=f'&"{clave}"', modelo=ext(f"res://personajes/accesorios/{clave}.glb", "PackedScene"))
nodo("Vuelta", "Node3D", script=ext("res://mundo/vehiculos/trayecto.gd"), esquinas="PackedVector3Array(" + ", ".join(f"{num(x)}, 0.01, {num(z)}" for x, z in VUELTA) + ")")
nodo("Camioneta", "AnimatableBody3D", ".", ("trayecto",), transform=lugar(20, .01, -19, -90), script=ext("res://mundo/vehiculos/vehiculo.gd"), trayecto='NodePath("../Vuelta")')
nodo("Conductor", "Node", ".", ("vehiculo",), script=ext("res://mundo/vehiculos/conductor.gd"), vehiculo='NodePath("../Camioneta")', crucero="4.0", parada="0.0", descanso="10.0")
sueltos = '''[sub_resource type="ShaderMaterial" id="cielo"]
shader = %s
shader_parameter/ruido = %s
shader_parameter/ciudad = %s

[sub_resource type="Sky" id="sky"]
sky_material = SubResource("cielo")
radiance_size = 1

[sub_resource type="Environment" id="ambiente"]
background_mode = 2
sky = SubResource("sky")
ambient_light_source = 2
ambient_light_color = Color(0.70, 0.62, 0.78, 1)
ambient_light_energy = 0.62
reflected_light_source = 1
tonemap_mode = 2
tonemap_white = 1.5
fog_enabled = true
fog_light_color = Color(0.93, 0.68, 0.55, 1)
fog_density = 0.0045
fog_sky_affect = 0.0

''' % (ext("res://mundo/barrio/cielo_ciudad.gdshader", "Shader"), ext("res://mundo/campo/ruido.png", "Texture2D"), ext("res://mundo/barrio/ciudad.png", "Texture2D"))
open(SALIDA, "w").write("[gd_scene format=3]\n\n" + "".join(f'[ext_resource type="{t}" path="{r}" id="{i}"]\n' for r, (i, t) in recursos.items()) + "\n" + sueltos + "\n".join(nodos)); print(len(nodos), "nodos")
