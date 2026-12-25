"""El pueblo pesquero con un baldio al lado para probar mecanicas: paredes que se trepan, techos y una calle que da
la vuelta a la manzana. Uso: python arte/pueblo/practica.py, y despues hornear la navegacion de `practica`."""
import math, os
SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "juego", "mundo", "zonas", "practica.tscn")
CEMENTO, CLARO, ASFALTO = "0.70, 0.69, 0.67", "0.80, 0.78, 0.74", "0.42, 0.43, 0.46"
MADERA, VERDE, HIERRO, ZINC = "0.62, 0.46, 0.30", "0.36, 0.55, 0.27", "0.33, 0.36, 0.38", "0.60, 0.64, 0.67"
nodos = []


def bloque(nombre, centro, medida, color, grupo=""):
    g = f' groups=["{grupo}"]' if grupo else ""
    nodos.append(f'[node name="{nombre}" type="StaticBody3D" parent="Bloques"{g}]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {centro[0]}, {centro[1]}, {centro[2]})\nscript = ExtResource("bloque")\nmedida = Vector3({medida[0]}, {medida[1]}, {medida[2]})\ncolor = Color({color}, 1)\n')


def edificio(nombre, x, z, ancho, hondo, alto, color): bloque(nombre, (x, alto / 2, z), (ancho, alto, hondo), color)


def superficie(nombre, tipo, lugar, mira, ancho, alto, color):
    """mira: grados hacia donde apunta el frente; 0 es +z, 90 es +x."""
    a = math.radians(mira); c, s = round(math.cos(a), 5), round(math.sin(a), 5)
    nodos.append(f'[node name="{nombre}" type="StaticBody3D" parent="Bloques"]\ntransform = Transform3D({c}, 0, {s}, 0, 1, 0, {-s}, 0, {c}, {lugar[0]}, {lugar[1]}, {lugar[2]})\nscript = ExtResource("superficie")\ntipo = {tipo}\nancho = {ancho}\nalto = {alto}\ncolor = Color({color}, 1)\n')


bloque("Baldio", (27, -.5, 0), (24, 1, 26), CEMENTO)
for i, (x, z, a, b) in enumerate(((27, -10, 20, 3.4), (27, 10, 20, 3.4), (18.7, 0, 3.4, 16.6), (35.3, 0, 3.4, 16.6))): bloque(f"Calle{i + 1}", (x, -.485, z), (a, 1, b), ASFALTO)
edificio("EdificioA", 24, 0, 5, 5, 6.0, CLARO); edificio("EdificioB", 30.1, 0, 4, 5, 5.2, CEMENTO); edificio("EdificioC", 26.5, 5.85, 5, 3.5, 4.4, CLARO)
superficie("Madera", 0, (21.5, 0, 0), -90, 2.0, 5.95, MADERA); superficie("Enredadera", 1, (24, 0, -2.5), 180, 2.4, 5.95, VERDE)
superficie("Reja", 2, (32.1, 0, 0), 90, 2.0, 5.15, HIERRO); superficie("Tubo", 3, (30.1, 0, -2.5), 180, .14, 5.15, ZINC)
superficie("Persiana", 4, (26.5, 0, 7.6), 0, 2.4, 2.6, ZINC); superficie("MaderaAlta", 0, (26.5, 2.6, 7.6), 0, 2.4, 1.75, MADERA)


# ---- la camioneta: da la vuelta a la manzana y tiene cuatro toldos desde donde subirse
def toldo(n, centro, medida, caseta, frente, mira):
    """Un techo bajo al que se llega trepando la caseta de al lado. frente: donde va la madera. mira: hacia la calle."""
    x, z = centro; a, b = medida; bloque(f"Toldo{n}", (x, 2.6, z), (a, .1, b), "0.80, 0.33, 0.27", "blando")
    for i, (p, q) in enumerate(((-1, -1), (-1, 1), (1, -1), (1, 1))): bloque(f"Toldo{n}Pata{i}", (round(x + p * (a / 2 - .08), 3), 1.275, round(z + q * (b / 2 - .08), 3)), (.07, 2.55, .07), HIERRO)
    bloque(f"Caseta{n}", (caseta[0], 1.3, caseta[1]), (caseta[2], 2.6, caseta[3]), CLARO); superficie(f"CasetaMadera{n}", 0, (frente[0], 0, frente[1]), frente[2], .85, 2.6, MADERA)
    g = math.radians(mira); c, s = round(math.cos(g), 5), round(math.sin(g), 5)
    nodos.append(f'[node name="Apoyo{n}" type="Marker3D" parent="Lugares"]\ntransform = Transform3D({c}, 0, {s}, 0, 1, 0, {-s}, 0, {c}, {x}, 2.7, {z})\n')


toldo(1, (20.6, 3.3), (1.5, 2.0), (21.0, 1.75, 1.0, .9), (20.5, 1.75, -90), -90); toldo(2, (30.0, 8.1), (2.0, 1.6), (28.45, 8.1, .9, 1.0), (28.45, 8.6, 0), 0)
toldo(3, (33.4, 2.2), (1.5, 2.0), (33.1, 3.75, 1.0, .9), (33.6, 3.75, 90), 90); toldo(4, (27, -7.9), (2.0, 1.7), (25.45, -7.6, .9, 1.0), (25.45, -7.1, 0), 180)
bloque("Cartel", (23, 2.36, 10), (.12, .46, 3.4), "0.25, 0.45, 0.62"); bloque("CartelPata1", (23, 1.3, 8.35), (.1, 2.6, .1), HIERRO); bloque("CartelPata2", (23, 1.3, 11.65), (.1, 2.6, .1), HIERRO)
bloque("Arena", (33.2, .12, -11.4), (3.2, .3, .9), "0.85, 0.74, 0.52", "blando")
nodos.append('[node name="Vuelta" type="Node3D" parent="."]\nscript = ExtResource("trayecto")\nesquinas = PackedVector3Array(18.7, 0.015, -10, 18.7, 0.015, 10, 35.3, 0.015, 10, 35.3, 0.015, -10)\n')
nodos.append('[node name="Camioneta" type="AnimatableBody3D" parent="." node_paths=PackedStringArray("trayecto")]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 18.7, 0.015, -5)\nscript = ExtResource("vehiculo")\ntrayecto = NodePath("../Vuelta")\n')
nodos.append('[node name="Conductor" type="Node" parent="." node_paths=PackedStringArray("vehiculo")]\nscript = ExtResource("conductor")\nvehiculo = NodePath("../Camioneta")\nparada = 52.0\ndescanso = 10.0\n')
cosas = (("Pescado", "pescado", "0.2, 0.09, 0.09", (-.3, -.2)), ("Sandalia", "sandalia", "0.12, 0.06, 0.26", (.35, -.3)), ("Pescado", "pescado", "0.2, 0.09, 0.09", (.2, -1.0)), ("Sandalia", "sandalia", "0.12, 0.06, 0.26", (-.4, -1.1)))
for i, (nombre, modelo, medida, (x, z)) in enumerate(cosas):
    nodos.append(f'[node name="Tirar{i + 1}" type="RigidBody3D" parent="Objetos"]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {18.7 + x}, 1.96, {-5 + z})\nmass = 0.3\nscript = ExtResource("objeto")\nnombre = &"{modelo}"\nmedida = Vector3({medida})\nmodelo = ExtResource("m_{modelo}")\nse_agarra = true\nagarre = AGARRE_{modelo}\n')
nodos.append('[node name="TechoCargado" type="Node" parent="." node_paths=PackedStringArray("vehiculo", "cosas")]\nscript = ExtResource("techo")\nvehiculo = NodePath("../Camioneta")\ncosas = [' + ", ".join(f'NodePath("../Objetos/Tirar{i + 1}")' for i in range(len(cosas))) + ']\n')
plaza = open(os.path.join(os.path.dirname(SALIDA), "plaza.tscn"), encoding="utf-8").read()
def agarre(modelo): i = plaza.index(f'ExtResource("m_{modelo}")\nse_agarra = true'); j = plaza.index("agarre = ", i); return plaza[j + 9:plaza.index("\n", j)]
open(SALIDA, "w").write('[gd_scene format=3]\n\n[ext_resource type="PackedScene" path="res://mundo/zonas/plaza.tscn" id="plaza"]\n[ext_resource type="Script" path="res://mundo/bloque.gd" id="bloque"]\n[ext_resource type="Script" path="res://mundo/barrio/superficie.gd" id="superficie"]\n[ext_resource type="Script" path="res://mundo/vehiculos/trayecto.gd" id="trayecto"]\n[ext_resource type="Script" path="res://mundo/vehiculos/vehiculo.gd" id="vehiculo"]\n[ext_resource type="Script" path="res://mundo/vehiculos/conductor.gd" id="conductor"]\n[ext_resource type="Script" path="res://mundo/vehiculos/techo_cargado.gd" id="techo"]\n[ext_resource type="Script" path="res://mundo/objetos/objeto.gd" id="objeto"]\n[ext_resource type="PackedScene" path="res://mundo/objetos/modelos/pescado.glb" id="m_pescado"]\n[ext_resource type="PackedScene" path="res://mundo/objetos/modelos/sandalia.glb" id="m_sandalia"]\n[ext_resource type="NavigationMesh" path="res://mundo/zonas/practica_navegacion.res" id="nav"]\n\n[node name="Practica" instance=ExtResource("plaza")]\n\n[node name="Bloques" parent="." index="4"]\nnavigation_mesh = ExtResource("nav")\n\n' + "\n".join(nodos).replace("AGARRE_pescado", agarre("pescado")).replace("AGARRE_sandalia", agarre("sandalia")))
print(len(nodos), "piezas")
