"""Helpers shared by store.py and places.py."""
import sys, os
OUT = sys.argv[sys.argv.index('--') + 1]
HERE = os.path.dirname(os.path.abspath(__file__))
for f in ('kit.py', 'forms.py', 'goods.py', 'neon.py'): exec(open(os.path.join(HERE, f)).read())
# Game coordinates: x right, z to the street, y up. In Blender that is (x, -z, y), so things facing -y here face the street.
DARK, ACC, TRIM = 'dark', 'acc', 'trim'
tops = []


class part(grp):
    """A named model. Everything inside becomes one mesh."""
    def __init__(s, name, loc=(0, 0, 0), rot=(0, 0, 0)):
        super().__init__(loc, rot); s.e.name = name; tops.append(s.e)


def lit(e=1.0): return M(WHITE, 'emit', e)


def sign(t, size, loc, rot=(90, 0, 0), m=None): text(t, size, loc, m or lit(1.0), rot=rot, ex=.004)


def cutting_mat(w, d, z):
    rbox(w, d, .006, .03, (0, 0, z), M('24324f', 'rubber'), bev=.002)
    for i in range(1, int(w / .1) + 1):
        x = -w / 2 + i * w / (int(w / .1) + 1); box((.0016, d - .03, .0005), (x, 0, z + .006), M('4a639c'), bev=0)
    for i in range(1, int(d / .1) + 1):
        y = -d / 2 + i * d / (int(d / .1) + 1); box((w - .03, .0016, .0005), (0, y, z + .006), M('4a639c'), bev=0)


def steel(): return M(STEEL, 'metal')


def panel(w, h, loc, rot=(0, 0, 0), t=.05, c=BLUE, rim=.028):
    """Wall panel in a steel frame, facing -y, back at the given spot."""
    with grp(loc, rot):
        gem(w - .01, h - .01, t * .7, (0, 0, 0), M(c), cut=.008)
        for z in (-1, 1): box((w, t, rim), (0, -t / 2, z * (h - rim) / 2), steel(), bev=.006)
        for x in (-1, 1): box((rim, t, h - rim * 2), (x * (w - rim) / 2, -t / 2, 0), steel(), bev=.006)


def board(w, d, z, x=0, y=0, blue=True, brackets=2, n=0):
    """Wall shelf: white board, blue edge strip and folded steel brackets. Back edge at y."""
    stack([(z - .028, w - .01, d - .01, .012, M(WHITE)), (z - .022, w, d, .014, M(WHITE)), (z - .004, w, d, .014, M(WHITE)), (z, w - .01, d - .01, .012, M(WHITE))], (x, y - d / 2, 0))
    if blue: gem(w - .02, .034, .01, (x, y - d + .002, z - .018), M(BLUE), cut=.004, rim=steel())
    for k in range(brackets): q = x + (k - (brackets - 1) / 2) * (w - .2) / max(1, brackets - 1); bracket(q, z - .028, y, y - d * .82, steel(), .11, .008); box((.03, .008, .2), (q, y - .004, z - .1), steel(), bev=.003)


def foot(x, y, r=.026): cyl(r, .016, (x, y, .008), M(NAVY), n=8); cyl(r * .45, .05, (x, y, .035), steel(), n=6)



def pack(tops, name):
    """Turns each named group into one flat-shaded mesh with one surface per material."""
    bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); made = []; total = 0
    keep = []
    for t in tops:
        inv = t.matrix_world.inverted(); mats = {}; vs = []; fs = []; mi = []; em = []
        for o in t.children_recursive:
            if o.type not in ('MESH', 'CURVE', 'FONT'): continue
            ev = o.evaluated_get(dg); me = ev.to_mesh(); mw = inv @ ev.matrix_world; base = len(vs); flip = mw.determinant() < 0
            ms = [s.material for s in o.material_slots] or [None]
            vs += [tuple(mw @ v.co) for v in me.vertices]
            for p in me.polygons:
                idx = [base + i for i in p.vertices]; fs.append(idx[::-1] if flip else idx); m = ms[min(p.material_index, len(ms) - 1)]; mi.append(mats.setdefault(m, len(mats)))
            ev.to_mesh_clear()
        me = bpy.data.meshes.new(t.name + '_mesh'); me.from_pydata(vs, [], fs)
        for m in mats: me.materials.append(m)
        me.polygons.foreach_set('material_index', mi); me.update(); me.shade_flat()
        n = t.name; t.name = 'old'; o = bpy.data.objects.new(n, me); col.objects.link(o); o.matrix_world = t.matrix_world.copy(); made.append(o); total += len(me.polygons)
    bpy.ops.object.select_all(action='DESELECT')
    for o in made: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name), export_format='GLB', use_selection=True, export_yup=True, export_animations=False)
    print('PACKED', name, len(made), 'models', total, 'faces', [(o.name, len(o.data.polygons)) for o in made if len(o.data.polygons) > 9000])
