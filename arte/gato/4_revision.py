"""Laminas de revision en gris: vistas ortograficas, medidas, animaciones y pose D."""
import bpy, os, sys, math
from mathutils import Vector
from PIL import Image
AQUI = os.path.dirname(os.path.abspath(__file__)); que = sys.argv[1]; blend = sys.argv[2]; out = sys.argv[3]
bpy.ops.wm.open_mainfile(filepath=blend); s = bpy.context.scene; esq = bpy.data.objects["esqueleto"]
if "--gris" in sys.argv:
    b = bpy.data.materials["pelaje"].node_tree; p = b.nodes["Principled BSDF"].inputs["Base Color"]
    for l in list(p.links): b.links.remove(l)
    p.default_value = (.40, .40, .41, 1)
s.render.engine = "CYCLES"; s.cycles.samples = 20; s.cycles.use_denoising = True; s.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.83, .84, .86, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .42
cam = bpy.data.cameras.new("c"); co = bpy.data.objects.new("c", cam); s.collection.objects.link(co); s.camera = co
l = bpy.data.lights.new("l", "SUN"); l.energy = 2.9; l.angle = .25; lo = bpy.data.objects.new("l", l); s.collection.objects.link(lo)
def pose(a, f): esq.animation_data.action = bpy.data.actions[a]; s.frame_set(f)
def foto(pos, a, esc, luz, res, lente=0):
    co.location = pos; co.rotation_euler = (Vector(a) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    cam.type = "PERSP" if lente else "ORTHO"; cam.ortho_scale = esc; cam.lens = lente or 50; lo.rotation_euler = (-Vector(luz)).to_track_quat("-Z", "Y").to_euler()
    s.render.resolution_x, s.render.resolution_y = res; s.render.filepath = "/tmp/rv.png"; bpy.ops.render.render(write_still=True); return Image.open("/tmp/rv.png").convert("RGB")
def junta(f, cols):
    W, H = f[0].size; g = Image.new("RGB", (W * cols, H * math.ceil(len(f) / cols)))
    for i, x in enumerate(f): g.paste(x, ((i % cols) * W, (i // cols) * H))
    g.save(out)
R = (560, 480)
if que == "vistas":
    esq.data.pose_position = "REST"
    junta([foto((0, -2, .17), (0, 0, .17), .44, (.5, -1, 1.2), R), foto((2, .05, .17), (0, .05, .17), .56, (1, -.6, 1.2), R), foto((0, 2, .17), (0, 0, .17), .44, (-.5, 1, 1.2), R),
      foto((0, .06, 2), (0, .0601, 0), .56, (.6, -.4, 1), R), foto((0, -2, .275), (0, 0, .275), .17, (.9, -.8, 1.1), R), foto((-.8, -1.0, .45), (0, .03, .165), 0, (-.4, -1, 1.2), R, 88)], 3)
if que == "anim":
    r = []
    for a, fs in (("caminar", (0, 5, 10, 16)), ("correr", (0, 3, 6, 10)), ("saltar", (0, 6, 14, 24)), ("zarpazo", (6, 10, 13, 17))):
        for f in fs: pose(a, f); r.append(foto((-2, -.02, .21), (0, -.0, .17), .60, (-1, -.5, 1.2), (440, 340)))
    junta(r, 4)
if que == "aire":
    r = []
    for a, fs in (("trepar", (0, 3, 7, 12)), ("caer", (0, 6, 12, 18)), ("aterrizar", (0, 4, 8, 13))):
        for f in fs: pose(a, f); r.append(foto((-2, -.02, .21), (0, -.0, .17), .60, (-1, -.5, 1.2), (440, 340)))
    junta(r, 4)
if que == "quietas":
    r = []
    for a, fs in (("maullar", (0, 7, 12, 20)), ("sentarse", (5, 9, 14, 27)), ("sentado", (0, 30, 60, 90)), ("pedir", (24, 36, 60, 100)), ("dormir", (12, 24, 60, 100)), ("atrapado", (0, 7, 15, 22))):
        for k, f in enumerate(fs): pose(a, f); r.append(foto(((-2, -.02, .24), (-1.4, -1.5, .5))[k % 2], (0, 0, .19), .66, (-1, -.7, 1.2), (440, 340)))
    junta(r, 4)
if que == "posed":
    pose("pose_d", 1); junta([foto((-1.25, -1.5, .5), (0, .02, .23), 0, (-.3, -1, 1.2), (900, 505), 78)], 1)
