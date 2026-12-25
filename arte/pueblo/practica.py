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
open(SALIDA, "w").write('[gd_scene format=3]\n\n[ext_resource type="PackedScene" path="res://mundo/zonas/plaza.tscn" id="plaza"]\n[ext_resource type="Script" path="res://mundo/bloque.gd" id="bloque"]\n[ext_resource type="Script" path="res://mundo/barrio/superficie.gd" id="superficie"]\n[ext_resource type="NavigationMesh" path="res://mundo/zonas/practica_navegacion.res" id="nav"]\n\n[node name="Practica" instance=ExtResource("plaza")]\n\n[node name="Bloques" parent="." index="4"]\nnavigation_mesh = ExtResource("nav")\n\n' + "\n".join(nodos))
print(len(nodos), "piezas")
