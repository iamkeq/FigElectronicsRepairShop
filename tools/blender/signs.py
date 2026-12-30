"""Five sign designs for the shop, each shown over the shopfront and on the wall behind the workbench.
blender --background --factory-startup --python tools/blender/signs.py -- <output folder> [draft]
Made for the store.py of commit "Rename the shop to Fig Tree Electronics Repair", before the neon sign went in, so run it with that version."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[sys.argv.index('--') + 1]; DRAFT = 'draft' in sys.argv
src = open(os.path.join(HERE, 'store.py'), encoding='utf8').read()
room = src[:src.index("with part('street'")]
# The room without its old signs.
room = '\n'.join(l for l in room.split('\n') if not l.startswith("    sign('FIG") and "text('FIG ELECTRONICS'" not in l)
a = room.index("with part('sign_wall'"); b = room.index("with part('low_case'"); room = room[:a] + room[b:]
room = room.replace("    with grp((.9, .066, 2.81), (0, 0, 180)):\n", '')
exec(room)
GREEN, LEAF, LIME, FIG, FIG2, RED, SKY, WOOD, GOLD = '2f9e5b', '3fb56b', '7fd06a', '7b3fa0', 'a565c9', 'ff5a4d', '35a7ff', '8a5a3a', 'e8b64c'


def T(t, size, x, z, m, y=0.0, ex=.012): return text(t, size, (x, y, z), m, rot=(90, 0, 0), ex=ex)


def plate(pts, t, m, y=0.0, bev=.008):
    """An outline in x and z, standing out from y towards the viewer."""
    me = bpy.data.meshes.new('e'); bm = bmesh.new(); a = [bm.verts.new((x, y, z)) for x, z in pts]; b = [bm.verts.new((x, y - t, z)) for x, z in pts]; n = len(pts)
    bm.faces.new(a); bm.faces.new(b[::-1]); [bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n])) for k in range(n)]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); return fin(me, (0, 0, 0), (0, 0, 0), m, bev, angle=42)


HALF = [(0, .5), (.1, .36), (.09, .2), (.3, .33), (.36, .16), (.2, .04), (.4, -.06), (.36, -.22), (.16, -.2), (.05, -.34)]
LOBES = HALF + [(-x, z) for x, z in HALF[:0:-1]]


def leaf(size, loc, m, turn=0, vein=None):
    """A five-lobed fig leaf with a planed ridge."""
    with grp(loc, (0, turn, 0)):
        me = bpy.data.meshes.new('l'); n = len(LOBES); vs = [(x * size, 0, z * size) for x, z in LOBES] + [(x * size * .96, -.03 * size, z * size * .96) for x, z in LOBES] + [(0, -.1 * size, 0)]
        me.from_pydata(vs, [], [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)])
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), m)
        if vein:
            for q in ((0, .42), (.29, .25), (-.29, .25), (.3, -.1), (-.3, -.1)): beam((0, -.1 * size, -.02 * size), (q[0] * size, -.045 * size, q[1] * size), .012 * size, .005 * size, vein, 5)
        beam((0, -.03 * size, -.2 * size), (0, -.03 * size, -.52 * size), .02 * size, .014 * size, vein or m, 5)


def fig(size, loc, turn=0, m=None, m2=None):
    """A plump fig hanging by its stalk."""
    with grp(loc, (0, turn, 0)):
        prof = [(.0, -.5), (.17, -.485), (.33, -.38), (.4, -.2), (.37, 0), (.26, .2), (.13, .36), (.075, .46), (.06, .5)]; N = 10; vs = []; fs = []; mi = []
        for r, z in prof: vs += [(r * size * cos(2 * pi * k / N), r * size * sin(2 * pi * k / N), z * size) for k in range(N)]
        for j in range(len(prof) - 1):
            for k in range(N): fs.append((j * N + k, j * N + (k + 1) % N, (j + 1) * N + (k + 1) % N, (j + 1) * N + k)); mi.append(1 if k % 2 == 0 and 1 < j < 7 else 0)
        me = bpy.data.meshes.new('f'); me.from_pydata(vs, [], fs); [me.materials.append(q) for q in (m or M(FIG, 'gloss'), m2 or M(FIG2, 'gloss'))]; me.polygons.foreach_set('material_index', mi); fin(me, (0, 0, 0), (0, 0, 0), None)
        beam((0, 0, .47 * size), (.05 * size, 0, .68 * size), .05 * size, .035 * size, M(GREEN), 6)


def tube(pts, r, m, n=6): return pipe([Vector((x, y, z)) for x, y, z in pts], r, m, n)


def neon_text(t, size, x, z, m, r):
    o = T(t, size, x, z, m, -.05, 0); o.data.fill_mode = 'NONE'; o.data.bevel_depth = r; o.data.bevel_resolution = 1; o.data.space_character = 1.08; return o


# Every design is drawn on the same area, 2.4 wide and 1 high, with its middle at the origin, facing -y.
def one():   # raised white letters on blue, with a round fruit badge
    panel(2.4, 1.0, (0, 0, 0), t=.08, c=NAVY, rim=.03)
    gem(2.3, .6, .03, (0, -.03, .15), M(BLUE), cut=.03, rim=M(LITE)); gem(2.3, .23, .03, (0, -.03, -.325), M(ACC), cut=.03)
    T('FIG TREE', .43, .33, .15, lit(1.05), -.09, .035); T('ELECTRONICS REPAIR', .162, .27, -.325, M(NAVY), -.068, .01)
    with grp((-.83, -.06, .02)):
        cyl(.35, .05, (0, 0, 0), steel(), rot=(90, 0, 0), n=28); cyl(.325, .06, (0, -.006, 0), M(WHITE), rot=(90, 0, 0), n=28)
        leaf(.36, (-.12, -.045, .09), M(LEAF), -38, M(GREEN)); leaf(.34, (.13, -.045, .1), M(GREEN), 40, M(LEAF)); fig(.36, (0, -.1, -.06))


def two():   # a real little fig tree, with the name on a hanging white board
    R = random.Random(3)
    with grp((-.8, -.12, 0)):
        beam((.0, 0, -.5), (.02, 0, -.12), .085, .06, M(WOOD), 8); [beam((.0, 0, -.44), (x, y, -.5), .05, .02, M(WOOD), 6) for x, y in ((-.13, 0), (.13, 0), (.02, -.1))]
        for q in ((-.22, .02, .14), (.22, 0, .16), (.02, -.04, .24), (-.06, .04, .1)): beam((.02, 0, -.15), q, .05, .024, M(WOOD), 7)
        for x, y, z, r, c in ((-.26, 0, .12, .17, GREEN), (.25, .02, .13, .17, GREEN), (-.12, -.02, .27, .2, LEAF), (.13, -.02, .28, .2, LEAF), (0, -.08, .16, .17, LIME), (0, .03, .39, .14, LIME)):
            ball(r, (x, y, z), M(c), scale=(1.05, .72, .85), rot=(R.random() * 90, 0, R.random() * 90), sub=1)
        for x, z, t in ((-.31, .2, -50), (.33, .2, 48), (-.17, .43, -20), (.18, .43, 22), (0, .2, 5), (-.13, .1, -150), (.15, .1, 150)): leaf(.2, (x, -.17, z), M([LIME, LEAF][int(x > 0)]), t, M(GREEN))
        for x, z in ((-.28, -.05), (-.1, -.03), (.13, -.05), (.3, -.03)): fig(.15, (x, -.13, z))
    stack([(0, 2.4, .2, .03, M(BLUE)), (.025, 2.4, .2, .03, M(BLUE)), (.03, 2.36, .17, .025, M(ACC)), (.045, 2.36, .17, .025, M(ACC))], (0, -.1, -.54))
    with grp((.38, -.06, .03)):
        gem(1.6, .76, .04, (0, .04, 0), M(WHITE), cut=.06, rim=M(BLUE)); T('FIG TREE', .335, 0, .2, M(GREEN), -.01, .03); T('ELECTRONICS', .205, 0, -.065, M(BLUE), -.005, .014); T('REPAIR', .205, 0, -.255, M(BLUE), -.005, .014)
        [box((.2, .012, .014), (s * .6, -.004, -.255), M(ACC), bev=.002) for s in (-1, 1)]


def curve(pts, closed=False, k=6):
    """A smooth line through the points."""
    n = len(pts); out = []; at = lambda i: Vector(pts[i % n] if closed else pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
        for j in range(k): t = j / k; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return out + [at(0) if closed else at(n - 1)]


def within(p, poly):
    r = False
    for a, b in zip(poly, poly[1:] + poly[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]: r = not r
    return r


def glow(pts, r, m, y=-.05, behind=()):
    """A neon tube that stops where a shape in front of it begins."""
    run = []
    for p in list(pts) + [None]:
        if p is not None and not any(within(p, q) for q in behind): run.append(p); continue
        if len(run) > 2: tube([(q[0], y, q[1]) for q in run], r, m, 8)
        run = []


# Fig leaf with its stalk at the origin, growing up: three big rounded lobes and two small ones.
SIDE = [(.0, .0), (.13, -.07), (.3, -.05), (.37, .07), (.3, .17), (.2, .2), (.33, .27), (.47, .4), (.45, .56), (.32, .6), (.2, .53), (.14, .47), (.17, .64), (.14, .84), (.0, 1.0)]
VEINS = [[(0, -.0), (0, .8)], [(0, .14), (.3, .46)], [(0, .14), (-.3, .46)]]


def neon_fig(gr, pu):
    """A plump fig with both leaves on the right of its stem, the front one overlapping the other."""
    def place(pts, s, turn, at):
        c, d = cos(radians(turn)), sin(radians(turn)); return [Vector((at[0] + (x * c + z * d) * s, at[1] + (z * c - x * d) * s)) for x, z in pts]
    outline = curve(SIDE + [(-x, z) for x, z in SIDE[-2:0:-1]], True, 4); c = -.9
    leaves = [(.35, 104, (c + .125, .07)), (.325, 48, (c + .1, .13))]; front, back = [place(outline, *q) for q in leaves]
    half = [(.028, .06), (.06, -.02), (.135, -.1), (.182, -.205), (.155, -.305), (.075, -.355)]
    body = [Vector((x + c, z)) for x, z in curve([(-x, z) for x, z in half] + [(0, -.365)] + half[::-1])]
    glow(front, .0085, gr, -.064); glow(back, .0085, gr, -.046, (front,)); glow(body, .012, pu, -.05, (front,))
    for q, y, hide in ((leaves[0], -.058, ()), (leaves[1], -.044, (front,))):
        for v in VEINS: glow(curve(place(v, *q), k=16), .0052, gr, y, hide)
        glow(curve([(c + .012, .1), q[2]], k=8), .0075, gr, y, hide)
    glow(curve([(c, .05), (c + .002, .14), (c - .04, .25)]), .013, gr)
    for x in (-.07, .0, .07): glow(curve([(c + x * .6, -.07 - abs(x) * .3), (c + x * 1.15, -.19), (c + x * .9, -.295)]), .006, pu, -.05, (front,))


def three():   # neon tubes on a dark board
    pk, cy, gr, pu, ye = [M(c, 'emit', e) for c, e in (('ff5fa8', 2.6), ('58dcff', 2.4), ('6dff9a', 2.0), ('b57bff', 2.6), ('ffd45a', 2.4))]
    gem(2.4, 1.0, .035, (0, 0, 0), M('141b2d'), cut=.09, rim=M('33405c', 'metal'))
    neon_text('FIG TREE', .4, .34, .16, pk, .011); neon_text('ELECTRONICS REPAIR', .152, .32, -.25, cy, .0062)
    tube([(-.36, -.05, -.08), (1.05, -.05, -.08)], .008, ye)
    neon_fig(gr, pu)
    rim = [(-1.12, -.36), (-1.06, -.42), (1.06, -.42), (1.12, -.36), (1.12, .36), (1.06, .42), (-1.06, .42), (-1.12, .36)]; tube([(x, -.045, z) for x, z in rim + rim[:1]], .008, M('3b7cec', 'emit', 2.0))
    for x in (-1.0, 0, 1.0): [cyl(.014, .03, (x, -.03, z), steel(), rot=(90, 0, 0), n=8) for z in (-.42, .42)]


def four():   # a circuit board whose gold tracks grow into a tree
    gd = M(GOLD, 'metal'); y = -.052
    gem(2.4, .94, .05, (0, 0, .03), M('12694a'), cut=.05, rim=M('0d4d37')); [box((.05, .056, .1), (-1.0 + k * .08, -.026, -.45), gd, bev=.002) for k in range(26)]
    for x in (-1.12, 1.12): [(cyl(.036, .006, (x, y, z), gd, rot=(90, 0, 0), n=16), cyl(.02, .01, (x, y, z), M('0a3a2a'), rot=(90, 0, 0), n=12)) for z in (-.33, .42)]
    def track(pts, w=.016): [beam((*(p[0], y, p[1]),), (q[0], y, q[1]), w / 2, w / 2, gd, 6) for p, q in zip(pts, pts[1:])]; [ball(w / 2, (p[0], y, p[1]), gd, sub=1) for p in pts[1:-1]]
    c = -.78
    for k, (h, dx, top) in enumerate(((-.2, -.3, .06), (-.13, -.24, .24), (-.02, -.12, .37), (.02, 0, .42), (-.02, .12, .37), (-.13, .24, .24), (-.2, .3, .06))):
        x = c + (k - 3) * .024; track([(x, -.4), (x, h), (c + dx, h + abs(dx - (k - 3) * .024)), (c + dx, top)]); tipx = c + dx
        if k % 2: leaf(.2, (tipx, y - .012, top + .01), M(LIME), (k - 3) * 16, M(LEAF))
        else: fig(.15, (tipx, y - .055, top - .02), 0, M('9a4fd0', 'emit', .85), M('c98bf0', 'emit', 1.0))
    for x, z, t in ((c - .2, -.02, -60), (c + .2, -.02, 60), (c - .05, .2, -12), (c + .06, .2, 14)): leaf(.16, (x, y - .008, z), M(LEAF), t, M(LIME))
    T('FIG TREE', .37, .37, .19, lit(1.0), y, .012); T('ELECTRONICS REPAIR', .138, .37, -.1, M('ffe08a', 'emit', .9), y, .006)
    for i, (x, w) in enumerate(((-.2, .2), (.12, .12), (.4, .24), (.74, .14), (.98, .12))):
        block_m = M(INK); box((w, .04, .09), (x, y - .016, -.29), block_m, bev=.006); n = int(w / .035)
        for k in range(n): [box((.012, .02, .02), (x + (k - (n - 1) / 2) * .035, y - .006, -.29 + s * .052), gd, bev=0) for s in (-1, 1)]
    track([(-.38, -.2), (1.0, -.2)], .008); track([(-.38, .41), (.98, .41)], .008); [cyl(.014, .02, (-.38, y, z), M(c2, 'emit', 1.8), rot=(90, 0, 0), n=10) for z, c2 in ((-.2, RED), (.41, '5ad08a'))]


def five():   # roadside arrow with bulbs, and slide-in letters
    o = [(-1.2, .5), (.62, .5), (.62, .5), (1.2, .06), (.98, -.02), (.98, -.5), (-1.2, -.5)]; o = [(-1.2, .5), (.8, .5), (1.2, .19), (.8, -.12), (.8, -.5), (-1.2, -.5)]
    plate(o, .1, M(RED), .0, .012); sh = lambda s, dx=0, dz=0: [(x * s + dx, z * (s - .05) + dz) for x, z in o]; plate(sh(.955, -.005), .02, M(BLUE), -.1, .004)
    n = 0
    for p, q in zip(o, o[1:] + o[:1]):
        L = math.dist(p, q); k = max(2, round(L / .125))
        for i in range(k):
            x = p[0] + (q[0] - p[0]) * i / k; z = p[1] + (q[1] - p[1]) * i / k; x = x * .966 - .003; z = z * .936
            cyl(.024, .014, (x, -.122, z), M(NAVY), rot=(90, 0, 0), n=10); ball(.019, (x, -.14, z), M('ffe9b0', 'emit', 2.6 if n % 2 else 1.7), sub=1); n += 1
    T('FIG TREE', .4, .12, .19, lit(1.1), -.13, .025)
    with grp((-.12, -.12, -.265)):
        gem(1.72, .27, .02, (0, 0, 0), M(WHITE, 'emit', .85), cut=.02, rim=steel()); [box((1.68, .012, .01), (0, -.022, z), steel(), bev=0) for z in (-.1, .1)]; T('ELECTRONICS REPAIR', .137, 0, 0, M(NAVY), -.022, .004)
    with grp((-.97, -.17, .2)): leaf(.27, (-.06, .02, .13), M(LEAF), -40, M(GREEN)); leaf(.25, (.09, .02, .13), M(LIME), 38, M(GREEN)); fig(.33, (0, -.04, -.03))


wall = M('wall', 'wall'); g = []
with part('outside', (0, FY, 0)):   # the shopfront above the window, and the pavement
    box((8.2, .14, 1.9), (0, .0, 3.95), wall, bev=0); [gem(1.35, 1.78, .012, (-3.42 + i * 1.368, -.07, 3.97), M(WHITE, 'wall'), cut=.006) for i in range(6)]; box((8.4, .3, .1), (0, -.04, 4.94), M(NAVY), bev=.02); box((8.4, .24, .03), (0, -.04, 4.875), M(ACC), bev=0)
    for s in (-1, 1): box((3, .2, 5), (s * 5.7, .1, 2.5), M('dfe3ea' if s < 0 else 'e9d9c6'), bev=0); box((.2, .3, 5), (s * 4.2, 0, 2.5), M(NAVY), bev=.02)
    for i in range(14):
        for j in range(4): box((.99, .99, .05), (-6.5 + i, -.6 - j, -.03), M('cfd6df' if (i + j) % 2 else 'c6ced9'), bev=.01)
    for x in (-3.4, 3.4): stack([(0, .5, .5, .05, M(NAVY)), (.45, .56, .56, .05, M(NAVY))], (x, -.6, 0)); [ball(.26, (x + dx, -.6, z), M(c), sub=1) for dx, z, c in ((-.1, .62, GREEN), (.1, .68, LEAF), (0, .86, LIME))]
    text('FIG TREE ELECTRONICS REPAIR', .2, (0, -.066, 2.81), lit(1.0), rot=(90, 0, 0), ex=.004)
for n, f in enumerate((one, two, three, four, five)):
    random.seed(4)
    with grp((0, FY - .1, 3.92), (0, 0, 0), 1.62) as e: f(); g.append((n, e))
    with grp((2.72, BY - .02, 1.99), (0, 0, 0), .8) as e: f(); g.append((n, e))


def lamp(loc, rot, sx, sy, power, c=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.shape = 'RECTANGLE'; l.size = sx; l.size_y = sy; l.energy = power; l.color = c
    o = bpy.data.objects.new('l', l); col.objects.link(o); o.location = loc; o.rotation_euler = [radians(a) for a in rot]; o.visible_camera = False


for x in (-2.5, 0, 2.5): [lamp((x, y, 2.9), (0, 0, 0), 1.2, .4, 26) for y in (2.0, -.45, -2.5)]
su = bpy.data.lights.new('sun', 'SUN'); su.energy = 2.6; su.angle = .03; su.color = (1, .94, .84); so = bpy.data.objects.new('sun', su); col.objects.link(so); so.rotation_euler = (radians(52), 0, radians(-28))
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (*lin('9fd0f5'), 1); bg.inputs[1].default_value = .75
sc.render.engine = 'CYCLES'; pr = bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices()
for d in pr.devices: d.use = d.type == 'OPTIX'
sc.cycles.device = 'GPU'; sc.cycles.samples = 20 if DRAFT else 96; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 5; sc.cycles.transparent_max_bounces = 24; sc.view_settings.view_transform = 'Standard'
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); col.objects.link(co); sc.camera = co; cam.clip_start = .02
sc.render.resolution_x, sc.render.resolution_y = (800, 500) if DRAFT else (1600, 1000)
for k in range(5):
    for n, e in g:
        for o in e.children_recursive: o.hide_render = n != k
    for name, at, to, lens in (('out', (-1.7, -12.6, 1.75), (0, FY, 2.62), 37), ('in', (1.75, .3, 1.62), (2.5, BY, 1.8), 30)):
        co.location = at; co.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler(); cam.lens = lens
        sc.render.filepath = os.path.join(OUT, '%s_%d.png' % (name, k + 1)); bpy.ops.render.render(write_still=True)
