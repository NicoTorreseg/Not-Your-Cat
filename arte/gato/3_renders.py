"""Paso 3: imagenes de control. Uso: 3_renders.py [colores|anim|cara]"""
import bpy, os, sys, math
from mathutils import Vector
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(AQUI, "renders"); T = "/tmp/r_"
bpy.ops.wm.open_mainfile(filepath=os.path.join(AQUI, "gato.blend"))
s = bpy.context.scene; esq = bpy.data.objects["esqueleto"]
s.render.engine = "CYCLES"; s.cycles.device = "CPU"; s.cycles.use_denoising = True
s.view_settings.view_transform = "AgX"; s.view_settings.look = "AgX - Medium High Contrast"
w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.62, .68, .76, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .7
def luz(e, rot, col, ang):
    l = bpy.data.lights.new("l", "SUN"); l.energy = e; l.color = col; l.angle = ang; o = bpy.data.objects.new("l", l); o.rotation_euler = rot; s.collection.objects.link(o)
luz(3.6, (.75, .1, .55), (1, .93, .82), .15); luz(1.5, (1.0, 0, 3.6), (.8, .88, 1), .3)
bpy.ops.mesh.primitive_plane_add(size=400); pl = bpy.context.object; m = bpy.data.materials.new("piso"); m.use_nodes = True
m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (.55, .53, .5, 1); m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = .9; pl.data.materials.append(m)
c = bpy.data.cameras.new("c"); cam = bpy.data.objects.new("c", c); s.collection.objects.link(cam); s.camera = cam
def foto(n, pos, a, f, res, sm, modo="RGB"):
    cam.location = pos; c.lens = f; cam.rotation_euler = (Vector(a) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    s.render.resolution_x, s.render.resolution_y = res; s.cycles.samples = sm; s.render.filepath = T + n + ".png"; bpy.ops.render.render(write_still=True)
    return Image.open(T + n + ".png").convert(modo)
def color(k):
    for mat, pre in (("pelaje", "albedo"), ("ojos", "ojo")):
        bpy.data.materials[mat].node_tree.nodes["albedo"].image = bpy.data.images.load(f"/tmp/{pre}_{k}.png")
def pose(a, f): esq.animation_data.action = bpy.data.actions[a]; s.frame_set(f)
def hoja(ims, cols, n):
    W, H = ims[0].size; g = Image.new("RGB", (W * cols, H * math.ceil(len(ims) / cols)))
    for i, im in enumerate(ims): g.paste(im, ((i % cols) * W, (i // cols) * H))
    g.save(os.path.join(OUT, n), quality=90)
que = sys.argv[1:] or ["cara", "colores", "anim"]
if "cara" in que:
    pose("quieto", 0); color("blanco_y_negro"); a = foto("cara", (-.26, -1.0, .36), (0, -.13, .275), 88, (720, 640), 40)
    b = foto("cuerpo", (-.85, -.95, .42), (0, .03, .17), 62, (720, 640), 40); hoja([b, a, foto("frente", (0, -1.3, .30), (0, -.13, .27), 105, (720, 640), 40), foto("perfil", (1.6, -.02, .24), (0, .05, .17), 78, (720, 640), 40)], 2, "gato_detalle.jpg")
if "colores" in que:
    pose("quieto", 0); r = []
    for k in ("blanco_y_negro", "naranja", "tricolor", "gris"): color(k); r.append(foto(k, (-.80, -.95, .42), (0, .03, .175), 62, (720, 560), 32))
    hoja(r, 2, "gato_colores.jpg")
if "anim" in que:
    color("blanco_y_negro"); r = []
    for a, fs in (("caminar", (0, 5, 10, 16)), ("correr", (0, 3, 6, 10)), ("saltar", (0, 6, 14, 24)), ("zarpazo", (6, 10, 13, 17))):
        for f in fs: pose(a, f); r.append(foto("a", (-1.5, -.25, .30), (0, .03, .17), 62, (400, 300), 10))
    hoja(r, 4, "gato_animaciones.jpg")

if "luna" in que:
    pose("quieto", 0); color("luna"); P0 = (0, -.13, .27)
    r = [foto("l1", (0, -1.3, .30), P0, 150, (640, 600), 40), foto("l2", (-.80, -1.1, .34), (0, .02, .17), 62, (640, 600), 36), foto("l3", (1.0, .55, .32), (0, .04, .16), 66, (640, 600), 36)]
    pose("lengua", 24); r.append(foto("l5", (0, -1.3, .30), P0, 125, (640, 600), 40)); pose("lengua", 42); r.append(foto("l6", (0, -1.3, .30), P0, 125, (640, 600), 40)); pose("quieto", 58); r.append(foto("l7", (0, -1.3, .30), P0, 125, (640, 600), 40))
    hoja(r, 3, "luna.jpg")

if "icono" in que:      # icono de la app: fondo de color y la cara mirando de costado
    pl.hide_render = True; pose("quieto", 0); color("blanco_y_negro"); s.render.film_transparent = True; s.render.image_settings.color_mode = "RGBA"
    cara = foto("icono", (-.32, -1.0, .33), (0, -.125, .272), 150, (864, 864), 48, "RGBA"); JUEGO = os.path.join(AQUI, "..", "..", "juego")
    frente = Image.new("RGBA", (432, 432)); frente.paste(cara.resize((300, 300), Image.LANCZOS), (66, 66)); frente.save(os.path.join(JUEGO, "icono_frente.png"))
    fondo = Image.new("RGBA", (432, 432), (242, 179, 104, 255)); fondo.save(os.path.join(JUEGO, "icono_fondo.png"))
    fondo.alpha_composite(cara.resize((400, 400), Image.LANCZOS), (16, 26)); fondo.convert("RGB").resize((192, 192), Image.LANCZOS).save(os.path.join(JUEGO, "icono.png"))
