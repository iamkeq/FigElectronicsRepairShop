"""The devices that are opened up on the workbench (devices.glb), in the same style as the shop.
blender --background --factory-startup --python tools/blender/devices.py -- <output folder>
Game coordinates are (x, y up, z towards the player); here that is (x, -z, y). Every model keeps the size of the
clickable area in its script. The TINT materials are recolored in the game, see scripts/repair/models.gd."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__)); _src = open(os.path.join(HERE, 'store.py'), encoding='utf8').read()
for f in ('kit.py', 'forms.py'): exec(open(os.path.join(HERE, f), encoding='utf8').read())
OUT = sys.argv[sys.argv.index('--') + 1]; tops = []
TINT, TINT_DARK, TINT_LITE, TINT_GLOW = 'aa00a1', 'aa00a2', 'aa00a3', 'aa00a4'
INK, GOLD, SILVER, CHIP = '161a24', 'e0b050', 'cfd5de', '1c202b'


class part(grp):
    def __init__(s, name): super().__init__(); s.e.name = name; tops.append(s.e)


def label(t, size, loc, m, turn=0):   # flat print facing up
    o = text(t, size, loc, m, rot=(0, 0, turn), ex=0); o.data.resolution_u = 2; return o


def face_text(t, size, loc, m):   # print facing the player
    o = text(t, size, loc, m, rot=(90, 0, 0), ex=0); o.data.resolution_u = 2; return o


def ring_pts(w, d, r, n):
    r = max(r, .0004); return [(cx + r * cos(a), cy + r * sin(a)) for cx, cy, a0 in ((w / 2 - r, d / 2 - r, 0), (-w / 2 + r, d / 2 - r, 90), (-w / 2 + r, -d / 2 + r, 180), (w / 2 - r, -d / 2 + r, 270)) for a in [radians(a0 + 90 * i / n) for i in range(n + 1)]]


def loft(w, d, r, prof, loc=(0, 0, 0), n=3, rot=(0, 0, 0), caps=True):
    """Rounded rectangle pushed through (inset, height, material) steps, so a case, its rim and its inside are one piece."""
    me = bpy.data.meshes.new('l'); bm = bmesh.new(); rings = [[bm.verts.new((x, y, z)) for x, y in ring_pts(w - 2 * i, d - 2 * i, r - i, n)] for i, z, _ in prof]; mats = []
    def mi(m):
        if m not in mats: mats.append(m)
        return mats.index(m)
    k = len(rings[0])
    for q in range(len(rings) - 1):
        for j in range(k): bm.faces.new((rings[q][j], rings[q][(j + 1) % k], rings[q + 1][(j + 1) % k], rings[q + 1][j])).material_index = mi(prof[q][2])
    if caps: bm.faces.new(rings[0][::-1]).material_index = mi(prof[0][2]); bm.faces.new(rings[-1]).material_index = mi(prof[-1][2])
    bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(m)
    return fin(me, loc, rot, None, smooth=False)


def slab(w, d, h, r, loc, m, c=.0012, top=None, n=3):   # small block with a chamfered top, base at loc
    return loft(w, d, r, [(0, 0, m), (0, h - c, m), (c, h, top or m)], loc, n)


class Print:
    """Many flat shapes in one mesh: traces, pads, printed marks."""
    def __init__(s): s.v, s.f, s.m, s.mats = [], [], [], []
    def poly(s, pts, z, m):
        if m not in s.mats: s.mats.append(m)
        b = len(s.v); s.v += [(x, y, z) for x, y in pts]; s.f.append(tuple(range(b, b + len(pts)))); s.m.append(s.mats.index(m))
    def line(s, a, b, w, z, m, w2=None):
        a, b = Vector(a), Vector(b); d = b - a
        if d.length < 1e-6: return
        q = Vector((-d.y, d.x)).normalized(); e = d.normalized() * w * .3; w2 = w if w2 is None else w2
        s.poly([tuple(p) for p in (a - e - q * w / 2, b + e - q * w2 / 2, b + e + q * w2 / 2, a - e + q * w / 2)], z, m)
    def dot(s, x, y, r, z, m, n=8): s.poly([(x + r * cos(2 * pi * k / n), y + r * sin(2 * pi * k / n)) for k in range(n)], z, m)
    def rect(s, x, y, w, d, z, m): s.poly([(x - w / 2, y - d / 2), (x + w / 2, y - d / 2), (x + w / 2, y + d / 2), (x - w / 2, y + d / 2)], z, m)
    def done(s):
        me = bpy.data.meshes.new('p'); me.from_pydata(s.v, [], s.f)
        for m in s.mats: me.materials.append(m)
        me.polygons.foreach_set('material_index', s.m); return fin(me, (0, 0, 0), (0, 0, 0), None, smooth=False)


# ------------------------------------------------------------------ small electronics, standing on z
def chip(x, y, z, w, d, name='', h=.0045):
    leg = M(SILVER, 'metal'); n = max(3, int(w / .0036))
    for s in (-1, 1):
        for k in range(n): box((.0016, .004, .0012), (x + (k - (n - 1) / 2) * (w - .004) / (n - 1), y + s * d / 2, z + .0008), leg, bev=0)
    slab(w, d - .003, h, .0008, (x, y, z + .0004), M(CHIP), .0008, M('2a303f'), n=1); p = Print(); p.dot(x - w / 2 + .0035, y - d / 2 + .004, .001, z + h + .0006, M('8b93a6'), 6)
    if name: label(name, min(.0052, d * .32), (x + .001, y, z + h + .0007), M('a9b2c6'))
    else: p.rect(x, y + .001, w * .5, .0011, z + h + .0006, M('8b93a6')); p.rect(x - w * .07, y - .0018, w * .36, .0011, z + h + .0006, M('8b93a6'))
    p.done()


def can(x, y, z, r=.0055, h=.012, c='34405e', bad=False):
    cyl(r + .0007, .0012, (x, y, z + .0006), M(INK), n=12, bev=0); cyl(r, h, (x, y, z + h / 2), M(c, 'gloss'), n=12, bev=r * .16); cyl(r * .78, .0006, (x, y, z + h), M(SILVER, 'metal'), n=12, bev=0)
    p = Print(); [p.line((x + cos(a) * r * .6, y + sin(a) * r * .6), (x - cos(a) * r * .6, y - sin(a) * r * .6), .0005, z + h + .0005, M('8f97a5')) for a in (.4, .4 + pi / 2)]; p.done()
    box((r * .55, .0006, h * .78), (x, y - r * .97, z + h * .45), M('c8d0de'), bev=0)


def coil(x, y, z, s=.011): slab(s, s, .0062, .0014, (x, y, z), M('454c5c'), .001, M('565e70'), 1); cyl(s * .3, .0006, (x, y, z + .0064), M('b9793f', 'metal'), n=10, bev=0)


def header(x, y, z, n, m='ece4d2', turn=0):
    with grp((x, y, z), (0, 0, turn)):
        loft(n * .0046 + .003, .0085, .0008, [(0, 0, M(m)), (0, .006, M(m)), (.0012, .006, M(m)), (.0012, .002, M('b8ae98'))], n=1); [box((.0014, .0014, .006), ((k - (n - 1) / 2) * .0046, 0, .0035), M(GOLD, 'metal'), bev=0) for k in range(n)]


def smd(x, y, z, turn, c):
    with grp((x, y, z), (0, 0, turn)): box((.0066, .0034, .0024), (0, 0, .0012), M(SILVER, 'metal'), bev=0); box((.0040, .0036, .0027), (0, 0, .00135), M(c), bev=0)


def board(x0, x1, y0, y1, z, col, seed, keep=(), t=.003, dens=1.0, chips=True, r=.005, hole=.009, clear=False):
    """Circuit board whose top is at z: joined traces with neat bends, plated holes and parts, clear of every rectangle in keep."""
    rng = random.Random(seed); w, d = x1 - x0, y1 - y0; cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; slab(w, d, t, r, (cx, cy, z - t), M(col), .0006)
    c = lin(col); lite = '%02x%02x%02x' % tuple(min(255, int(int(col[i:i + 2], 16) * 1.0 + 26)) for i in (0, 2, 4)); lm = M(lite); au = M(GOLD, 'metal'); p = Print(); e = z + .0002
    for px in (x0 + hole, x1 - hole):
        for py in (y0 + hole, y1 - hole): p.dot(px, py, .0062, e, au, 12); cyl(.0042, .0022, (px, py, z + .001), M(SILVER, 'metal'), n=10); box((.005, .001, .0004), (px, py, z + .0023), M(INK), rot=(0, 0, 35), bev=0)
    taken = [(px - .008, px + .008, py - .008, py + .008) for px in (x0 + hole, x1 - hole) for py in (y0 + hole, y1 - hole)] + list(keep)
    free = lambda a, b, u, v: all(b < k[0] or a > k[1] or v < k[2] or u > k[3] for k in taken)
    ins = lambda q: x0 + .004 < q[0] < x1 - .004 and y0 + .004 < q[1] < y1 - .004
    for i in range(int(w * d * 900 * dens)):   # bundles of traces
        a = Vector((round(rng.uniform(x0, x1) / .006) * .006, round(rng.uniform(y0, y1) / .006) * .006)); u = Vector((1, 0)) if rng.random() < .6 else Vector((0, 1)); s = Vector((u.y, u.x)) * rng.choice((-1, 1)); L1, L2, L3 = rng.uniform(.012, .05), rng.uniform(.005, .018), rng.uniform(.01, .04)
        for n in range(rng.randint(2, 5)):
            o = a + s * .0032 * n - u * .0013 * n; pts = [o, o + u * L1, o + u * (L1 + L2) + s * L2, o + u * (L1 + L2 + L3) + s * L2]
            if not all(ins(q) for q in pts): continue
            if clear and any(min(q[0], r_[0]) < k[1] and max(q[0], r_[0]) > k[0] and min(q[1], r_[1]) < k[3] and max(q[1], r_[1]) > k[2] for q, r_ in zip(pts, pts[1:]) for k in keep): continue
            for q, r in zip(pts, pts[1:]): p.line(q, r, .0011, e, lm)
            for q in (pts[0], pts[-1]): p.dot(q[0], q[1], .0016, e + .0001, au, 8); p.dot(q[0], q[1], .0007, e + .0002, M(INK), 6)
    for i in range(int(w * d * 5200 * dens)):
        kind = rng.choice(('chip', 'chip2', 'can', 'coil', 'head', 'smd', 'smd', 'smd', 'smd')) if chips else rng.choice(('smd', 'smd', 'smd', 'chip2')); n = rng.choice((3, 4, 5))
        sw, sd = {'chip': (.026, .019), 'chip2': (.015, .012), 'can': (.013, .013), 'coil': (.012, .012), 'head': (n * .0046 + .003, .009), 'smd': (.0075, .0042 * 3)}[kind]
        x, y = rng.uniform(x0 + sw / 2 + .005, x1 - sw / 2 - .005), rng.uniform(y0 + sd / 2 + .005, y1 - sd / 2 - .005); m = .002
        if not free(x - sw / 2 - m, x + sw / 2 + m, y - sd / 2 - m, y + sd / 2 + m): continue
        taken.append((x - sw / 2 - m, x + sw / 2 + m, y - sd / 2 - m, y + sd / 2 + m))
        if kind == 'chip': chip(x, y, z, sw, sd, rng.choice(('FT-24', 'IC 07', 'AMP 3', 'M-88')))
        elif kind == 'chip2': chip(x, y, z, sw, sd)
        elif kind == 'can': can(x, y, z, .0055, rng.choice((.010, .013)), rng.choice(('34405e', '2f6fb0', '34405e')))
        elif kind == 'coil': coil(x, y, z)
        elif kind == 'head': header(x, y, z, n)
        else: [smd(x, y + k * .0044, z, 0, rng.choice(('c9a06a', '2c2d38', '8c6a4a', 'd8d2c2'))) for k in (-1, 0, 1)]
    p.done()


def swept_fan(r, z, n, hub, blade, m_hub, deep=.004, twist=.75):
    """Fan seen from above: curved blades that dip towards the back edge."""
    me = bpy.data.meshes.new('f'); vs, fs = [], []
    for k in range(n):
        a0 = 2 * pi * k / n; b = len(vs)
        for q in range(4):
            f = q / 3; rr = hub * .9 + (r - hub * .9) * f; a = a0 + twist * f * .7; wd = 2 * pi / n * (.72 - .1 * f)
            vs += [(rr * cos(a), rr * sin(a), z), (rr * cos(a + wd), rr * sin(a + wd), z - deep)]
        fs += [(b + 2 * q, b + 2 * q + 2, b + 2 * q + 3, b + 2 * q + 1) for q in range(3)]
    me.from_pydata(vs, [], [f[::-1] for f in fs]); bm = bmesh.new(); bm.from_mesh(me)
    for f in bm.faces:
        f.normal_update()
        if f.normal.z < 0: f.normal_flip()
    bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), blade, smooth=False); cyl(hub, deep + .001, (0, 0, z - deep / 2 + .0008), m_hub, n=14, bev=.0012)


def phillips(x, y, z, r=.004, turn=20):
    cyl(r, .0016, (x, y, z + .0008), M(SILVER, 'metal'), n=12, bev=.0004)
    for a in (0, 90): box((r * 1.3, r * .3, .0003), (x, y, z + .0017), M(INK), rot=(0, 0, turn + a), bev=0)


# ------------------------------------------------------------------ on every bench: screws, trays and the dish
with part('screw'):
    m = M('dfe3ea', 'metal'); cyl(.0165, .003, (0, 0, -.003), M('98a1b0', 'metal'), n=18, bev=.0008)
    loft(.026, .026, .013, [(.0004, -.002, m), (0, -.0005, m), (.0008, .0022, m), (.0036, .0042, m)], n=4)
    pts = [(.0085, .0019), (.0019, .0019), (.0019, .0085), (-.0019, .0085), (-.0019, .0019), (-.0085, .0019), (-.0085, -.0019), (-.0019, -.0019), (-.0019, -.0085), (.0019, -.0085), (.0019, -.0019), (.0085, -.0019)]; p = Print(); p.poly(pts, .0045, M('262b38')); p.done()
with part('dish'):
    m = M('aab3c1', 'metal'); loft(.172, .054, .012, [(.002, 0, m), (0, .003, m), (.001, .009, m), (.004, .009, m), (.008, .0035, M('2c3548')), (.009, .003, M('333d54'))], (-.24, -.2, 0)); p = Print()
    for k in range(4): p.dot(-.3 + k * .04, -.2, .012, .0033, M('3d4964'), 16); p.dot(-.3 + k * .04, -.2, .0105, .0034, M('333d54'), 16)
    p.done()
with part('tray'):   # centre of the clickable box is .025 above the bench
    with grp((0, 0, -.025)):
        b, w = M(BLUE), M(LITE); loft(.176, .176, .016, [(.004, 0, M(DEEP)), (0, .004, b), (0, .029, b), (.0025, .032, w), (.0075, .032, w), (.0105, .029, M(DEEP)), (.013, .0105, M('2a3a60')), (.016, .009, M('2b3b61'))])
        for k in range(6): box((.138, .0022, .0012), (0, -.062 + k * .0248, .0095), M('43588c'), bev=0)
        loft(.184, .03, .006, [(.001, .016, M('16243f')), (0, .018, M(YEL)), (0, .0215, M('16243f')), (0, .031, M('16243f')), (.0016, .0332, M('1b2c4e'))], (0, -.0855, 0), n=2)
        for x in (-1, 1): box((.003, .05, .012), (x * .0885, .01, .02), M(DEEP), bev=.001)

# ------------------------------------------------------------------ phone: case and insides, the screen on its own
PW, PD = .17, .342
with part('phone_body'):
    t, td, tl = M(TINT, 'gloss'), M(TINT_DARK), M(TINT_LITE, 'gloss'); dk = M('20283a'); au = M(GOLD, 'metal'); st = M(SILVER, 'metal'); cy = -.0105
    loft(PW, PD, .026, [(.006, 0, td), (.0012, .003, t), (0, .007, t), (0, .015, t), (.0012, .019, tl), (.003, .0212, tl), (.0062, .0212, td), (.0078, .0195, dk), (.0082, .0095, dk), (.009, .009, M('283249'))], (0, cy, 0), n=5)
    # Bottom edge with the two screws, a charging port and speaker holes
    slab(.146, .0225, .0115, .004, (0, -.1645, .0092), td, .0008); [cyl(.0135, .0012, (x, -.172, .0212), dk, n=16, bev=0) for x in (-.05, .05)]
    ye = cy - PD / 2; gem(.03, .0085, .0012, (0, ye - .0004, .0105), st, cut=.004); gem(.024, .005, .0004, (0, ye - .0016, .0105), M(INK), cut=.0024); box((.014, .0006, .0012), (0, ye - .0021, .0105), au, bev=0)
    for s in (-1, 1): [cyl(.0019, .0006, (s * (.028 + k * .0066), ye - .0002, .0105), M(INK), rot=(90, 0, 0), n=8, bev=0) for k in range(5)]
    for x, y, L in ((-PW / 2, .07, .024), (-PW / 2, .036, .024), (PW / 2, .055, .038)): box((.0032, L, .0075), (x, y, .0115), tl, bev=.0012); box((.0008, L + .004, .0098), (x * .9975, y, .0115), td, bev=0)
    for x in (-1, 1):   # aerial breaks in the metal frame
        for y in (.12, -.14): box((.0012, .0026, .015), (x * (PW / 2 - .0002), y, .011), M('dfe5ec'), bev=0)
    # Battery: a foil pouch with a printed wrapper
    z0 = .009; bx, by = -.022, -.032; loft(.092, .154, .006, [(.0004, z0, M('1b2130')), (0, .012, M('1b2130')), (0, .0205, M('2b3447')), (.0022, .0226, M('2b3447'))], (bx, by, 0), n=2); p = Print(); zt = .0228
    p.rect(bx, by + .0685, .084, .009, zt, M(YEL)); p.rect(bx, by - .02, .078, .0006, zt, M('6f7c98')); label('BATTERY', .0155, (bx, by + .036, zt + .0001), M('eef3fb')); label('3.8 V   4200 mAh', .0066, (bx, by + .017, zt + .0001), M('aeb9d2')); label('+', .014, (bx - .035, by + .0685, zt + .0002), M(INK)); label('-', .018, (bx + .035, by + .0685, zt + .0002), M(INK))
    bolt_at = (bx - .026, by - .001); [p.rect(bx - .012 + (k % 2) * .002, by - .032 - k * .006, .05 - (k % 3) * .012, .0016, zt, M('7f8ba6')) for k in range(4)]; p.rect(bx + .03, by - .042, .012, .018, zt, M('7f8ba6')); p.rect(bx + .03, by - .042, .0095, .0155, zt + .0001, M('2b3447')); [p.rect(bx + .0268 + k * .0022, by - .042, .001, .0125, zt + .0002, M('c6cee0')) for k in range(4)]
    p.rect(bx - .024, by - .068, .02, .012, zt, M('6fdc97')); p.done(); label('PULL', .006, (bx - .024, by - .068, zt + .0002), M('14523a'))
    # Logic board down the right side and across the top
    green = '1c6e58'; board(.0285, .0752, -.142, .143, .0125, green, 5, keep=[(.028, .076, -.058, .03), (.03, .076, .04, .1), (.03, .076, -.13, -.07)], dens=1.2, chips=False); board(-.0745, .0275, .055, .143, .0125, green, 8, keep=[(-.075, -.004, .06, .143), (0, .028, .06, .09)], dens=1.2, chips=False)
    def shield(x, y, w, d, name):   # stamped steel lid over the chips
        slab(w, d, .0052, .002, (x, y, .0125), st, .0012, M('dfe3ea', 'metal'), 2); q = Print(); [q.dot(x + a * (w / 2 - .005), y + b * (d / 2 - .005), .0011, .0179, M('7f8896'), 8) for a in (-1, 1) for b in (-1, 1)]; q.rect(x, y, w * .62, d * .5, .0179, M(CHIP)); q.done(); label(name, min(.0075, w * .15), (x, y, .0181), M('cfd7e6'))
    shield(.053, .07, .038, .05, 'FIG A9'); shield(.0525, -.1, .036, .046, '5G'); shield(.0135, .0755, .02, .022, 'WI-FI')
    # Cameras, flash and earpiece
    slab(.064, .046, .008, .009, (-.0395, .108, .0125), M(INK), .0015, M('252c3b'), 3)
    for x, r in ((-.055, .0125), (-.0255, .0105)):
        cyl(r, .004, (x, .11, .0215), st, n=20, bev=.0008); cyl(r * .82, .0044, (x, .11, .0216), M(INK), n=20, bev=0); cyl(r * .55, .0046, (x, .11, .0217), M('2f5fae', 'gloss'), n=16, bev=0); cyl(r * .28, .0048, (x, .11, .0218), M('111a30'), n=12, bev=0); q = Print(); q.dot(x - r * .3, .11 + r * .3, r * .15, .0243, M('dcebff'), 8); q.done()
    cyl(.0036, .001, (-.0395, .0935, .0208), M('fff2c0', 'emit', .7), n=12, bev=0); slab(.03, .0075, .006, .003, (.012, .137, .0125), M('3a4358'), .001, M(INK), 2)
    # Clip socket, its marks and the lower speaker and buzzer
    loft(.03, .024, .002, [(0, .0125, M(CHIP)), (0, .019, M(CHIP)), (.0025, .019, M(CHIP)), (.003, .0155, M(INK))], (.05, 0, 0), n=1); [box((.0013, .012, .0012), (.05 + (k - 2.5) * .0036, 0, .0165), au, bev=0) for k in range(6)]; q = Print(); [q.line(a, b, .001, .0128, M('f2f5fa')) for a, b in (((.033, .0155), (.067, .0155)), ((.033, -.0155), (.067, -.0155)))]; q.done()
    beam((.024, -.004, .0185), (.036, -.001, .0185), .0016, .0016, M('d8483f'), 6); beam((.024, .002, .0185), (.036, .002, .0185), .0016, .0016, M(INK), 6)
    slab(.03, .023, .009, .003, (.0545, -.137, .0125), au, .0012, M('eec46c', 'metal'), 2); q = Print(); [q.rect(.0545, -.1435 + k * .0032, .02, .0013, .0217, M(INK)) for k in range(5)]; q.done()
    slab(.064, .024, .0095, .003, (-.03, -.13, .0092), M('343d52'), .0012, M('424c64'), 2); [phillips(x, -.13, .0186, .0032) for x in (-.056, -.004)]; label('BUZZER', .0062, (-.03, -.13, .0189), M('c3ccde'))
    # Dock the ribbon clips into, behind the top edge
    loft(.056, .018, .002, [(0, .006, M(CHIP)), (0, .021, M(CHIP)), (.0028, .021, M(CHIP)), (.0032, .017, M(INK))], (.04, .186, 0), n=1); [box((.0016, .008, .001), (.04 + (k - 5.5) * .0038, .186, .0178), au, bev=0) for k in range(12)]


def flex(w, prof, m, line, n):   # ribbon bent along (y, z) points, with its copper tracks
    p = Print(); me = bpy.data.meshes.new('x'); vs = [(s * w / 2, y, z + h) for y, z in prof for s, h in ((-1, 0), (1, 0), (1, .0012), (-1, .0012))]; fs = []
    for i in range(len(prof) - 1): a, b = i * 4, i * 4 + 4; fs += [(a + j, a + (j + 1) % 4, b + (j + 1) % 4, b + j) for j in range(4)]
    fs += [(3, 2, 1, 0), tuple(len(prof) * 4 - 4 + j for j in range(4))]; me.from_pydata(vs, [], fs); bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), m, smooth=False)
    for i in range(len(prof) - 1):
        (y0, z0), (y1, z1) = prof[i], prof[i + 1]
        for k in range(n): x = (k - (n - 1) / 2) * w * .84 / (n - 1); me = bpy.data.meshes.new('t'); me.from_pydata([(x - .0006, y0, z0 + .0014), (x + .0006, y0, z0 + .0014), (x + .0006, y1, z1 + .0014), (x - .0006, y1, z1 + .0014)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), line, smooth=False)


with part('phone_ribbon'):   # the plug end is away from the player
    o = M('f08a2e', 'gloss'); flex(.042, [(-.026, 0), (-.012, .0012), (.002, .0034), (.013, .0016)], o, M('ffc46b'), 7); slab(.052, .0145, .0075, .002, (0, .0165, -.002), M('f4f6fa'), .0015, M(WHITE), 2); box((.036, .003, .0006), (0, .0165, .0056), M('f08a2e'), bev=0); [box((.005, .0035, .0065), (s * .0265, .0165, .0012), M('c9d1dc'), bev=.001) for s in (-1, 1)]
with part('phone_clip'):   # wires leave to the left
    cr = M('f7ecd0'); loft(.026, .02, .002, [(.0006, -.004, M('d9ccaa')), (0, -.003, cr), (0, .0025, cr), (.0014, .004, cr)], n=2); [box((.0145, .0016, .0008), (.003, y, .0042), M('cbbd98'), bev=0) for y in (-.005, 0, .005)]
    for y, c in ((-.004, 'e8483f'), (0, INK), (.004, 'e8483f')): pipe([Vector(q) for q in ((-.011, y, 0), (-.018, y, .0012), (-.026, y * 1.2, -.0012))], .0014, M(c), 6)

SW, SD = .16, .3
def glass_edge(): loft(SW, SD, .022, [(.0016, -.005, M('2a3142')), (0, -.0032, M('3a4358', 'metal')), (0, .0022, M('3a4358', 'metal')), (.0012, .0042, M('10141d', 'gloss')), (.0022, .005, M('10141d', 'gloss'))], n=5)
def notch(): slab(.044, .0125, .0012, .006, (0, .1235, .0058), M('0c0f16'), .0003, n=4); cyl(.0036, .0004, (.0135, .1235, .0072), M('2f4a7a'), n=12, bev=0); cyl(.0014, .0005, (.0127, .1243, .0073), M('a9c8ff'), n=8, bev=0); box((.017, .0022, .0003), (-.005, .1235, .0071), M('2a3142'), bev=0)
with part('phone_screen'):
    glass_edge(); E_ = lambda h, e=.75: M(h, 'emit', e); W2, D2, z = .146, .284, .0056; loft(W2, D2, .016, [(0, .0045, E_('1f63d8')), (0, z, E_('2f7cf0'))], n=5); p = Print()
    clip_ = lambda x: max(-W2 / 2 + .0015, min(W2 / 2 - .0015, x))
    for y0, y1, y2, c in ((-.008, .052, .02, '3f8df5'), (-.045, .006, -.03, '58a5fa'), (-.086, -.05, -.02, '7cc0ff')): p.poly([(-W2 / 2 + .0008, -.118), (W2 / 2 - .0008, -.118), (W2 / 2 - .0008, y2), (.02, (y1 + y2) / 2 - .012), (-.02, y1), (-W2 / 2 + .0008, y0)], z + .0002 + (.052 - y1) * .002, E_(c))
    p.dot(.035, .074, .013, z + .0002, E_('ffd45e'), 16)
    label('10:24', .034, (-.012, .083, z + .0009), E_(WHITE, .95)); label('Monday 6 May', .0088, (-.012, .0585, z + .0009), E_('dcebff', .9)); q = z + .0006
    ic = [('ff9a4a', 'o'), (WHITE, 'l'), ('4fd07c', 't'), ('ffc22b', 's'), ('e2574c', 'h'), ('8f62d8', 'o'), ('35c7d8', 'l'), ('f7f9fc', 's')]
    def icon(x, y, c, k, s=.024):
        loft(s, s, .0055, [(0, q - .0004, E_(c, .85)), (0, q + .0004, E_(c, .85))], (x, y, 0), n=3); d = E_(NAVY if c in (WHITE, 'ffc22b', 'f7f9fc') else WHITE, .9); e = q + .0006
        if k == 'o': p.dot(x, y, .0072, e, d, 14); p.dot(x, y, .0042, e + .0001, E_(c, .85), 12)
        elif k == 'l': [p.rect(x, y + (j - 1) * .005, .0135, .002, e, d) for j in range(3)]
        elif k == 't': p.poly([(x - .0045, y - .0065), (x + .007, y), (x - .0045, y + .0065)], e, d)
        elif k == 's': p.poly([(x + (.0082 if j % 2 == 0 else .0036) * sin(j * pi / 5), y + (.0082 if j % 2 == 0 else .0036) * cos(j * pi / 5)) for j in range(10)], e, d)
        else: p.poly([(x, y - .0075), (x + .0075, y + .0015), (x + .0042, y + .006), (x, y + .003), (x - .0042, y + .006), (x - .0075, y + .0015)], e, d)
    for i, (c, k) in enumerate(ic): icon((i % 4 - 1.5) * .033, .014 - (i // 4) * .036, c, k)
    loft(.136, .036, .011, [(0, q - .0005, E_('a9d3ff')), (0, q - .0002, E_('a9d3ff'))], (0, -.114, 0), n=4)
    for i, (c, k) in enumerate((('4fd07c', 'o'), ('1f63d8', 'l'), ('e2574c', 'h'), ('2a3142', 't'))): icon((i - 1.5) * .032, -.114, c, k)
    label('FIG', .0075, (-.052, .1235, q), E_(WHITE, .9)); p.rect(.05, .1235, .011, .0055, q, E_(WHITE, .9)); p.rect(.0475, .1235, .005, .0035, q + .0001, E_('4fd07c')); p.done(); notch()
with part('phone_screen_cracked'):
    glass_edge(); rng = random.Random(3); W2, D2 = .146, .284; loft(W2, D2, .016, [(0, .0045, M('252e42')), (0, .0053, M('2d3850', 'gloss'))], n=5); p = Print(); c0 = Vector((.018, .034)); R = 13; tones = [M(h, 'gloss') for h in ('2b364e', '35425e', '3f4e6d', '2f3b55', '4a5b7e')]
    ang = [2 * pi * (k + rng.uniform(-.28, .28)) / R for k in range(R)]; far = []
    for a in ang: d = Vector((cos(a), sin(a))); far.append(min(((W2 / 2 - .002) * (1 if d.x > 0 else -1) - c0.x) / (d.x or 1e-6), ((D2 / 2 - .005) * (1 if d.y > 0 else -1) - c0.y) / (d.y or 1e-6)))
    rad = [.006, .017, .034, .06]; pt = [[c0 + Vector((cos(a + rng.uniform(-.07, .07)), sin(a + rng.uniform(-.07, .07)))) * min(r * rng.uniform(.82, 1.2), far[k] * .96) for r in rad] + [c0 + Vector((cos(a), sin(a))) * far[k] * (1 if k % 3 else .74)] for k, a in enumerate(ang)]
    for k in range(R):
        n = (k + 1) % R; p.poly([c0, pt[k][0], pt[n][0]], .0056, tones[k % 5])
        for j in range(3): p.poly([pt[k][j], pt[k][j + 1], pt[n][j + 1], pt[n][j]], .0056 + .0001 * ((k + j) % 3), tones[(k * 2 + j * 3) % 5])
    ln = M('e6eef8'); l2 = M('a9bbd3')
    for k in range(R):
        n = (k + 1) % R; prev = c0
        for j, q in enumerate(pt[k]): p.line(prev, q, .0017 * (1 - j * .14), .0061, ln if j < 4 else l2, .0017 * (.86 - j * .2)); prev = q
        for j in range(4):
            if (k + j) % 5: p.line(pt[k][j], pt[n][j], .0011, .006, ln if j < 2 else l2)
    p.poly([c0 + Vector((cos(a), sin(a))) * rng.uniform(.003, .0062) for a in [k * pi / 4 for k in range(8)]], .0063, M('0c0f16'))
    p.done(); notch()
with part('fox_sticker'):   # stuck on the bottom edge
    p = Print(); f, w, k = M('ff8f3a'), M(WHITE), M('2a1d18'); p.dot(0, .001, .0172, .0002, w, 18); s = .0145
    for q in (-1, 1): p.poly([(q * s * .2, s * .5), (q * s * .95, s * 1.0), (q * s * .85, s * .1)][::q], .0004, f); p.poly([(q * s * .45, s * .52), (q * s * .82, s * .8), (q * s * .76, s * .28)][::q], .0005, k)
    p.poly([(0, -s * .85), (s * .85, s * .12), (s * .5, s * .56), (-s * .5, s * .56), (-s * .85, s * .12)], .00045, f)
    for q in (-1, 1): p.poly([(0, -s * .8), (q * s * .78, s * .08), (q * s * .2, s * -.02)][::q], .0006, w); p.dot(q * s * .33, s * .2, .0016, .0007, k, 8)
    p.dot(0, -s * .68, .0022, .0008, k, 8); p.done()

# ------------------------------------------------------------------ stereo
WOOD, WOOD2, WOOD3 = 'a9683d', '8f5430', 'c07d4c'
def planks(w, d, z, seed, up=True):   # long grain marks on a flat top
    rng = random.Random(seed); p = Print()
    for k in range(int(d / .011)):
        y = -d / 2 + .006 + k * .011; x = -w / 2 + rng.uniform(.004, .05)
        while x < w / 2 - .03: L = min(rng.uniform(.05, .19), w / 2 - .005 - x); p.poly([(x, y), (x + L * .5, y - .0011), (x + L, y + .0004), (x + L * .5, y + .0011)], z, M(rng.choice((WOOD2, WOOD2, WOOD3)))); x += L + rng.uniform(.02, .1)
    p.done()


def knob(x, z, y, r, h, body, cap, mark=None, n=18, teeth=True):   # turning axis towards the player
    with grp((x, y, z), (90, 0, 0)):
        cyl(r * 1.1, .003, (0, 0, .0015), M(INK), n=n, bev=0); cyl(r, h, (0, 0, h / 2), body, r2=r * .9, n=n, bev=.0012)
        if teeth: [box((r * .1, r * .1, h * .8), (cos(a) * r * .97, sin(a) * r * .97, h * .45), body, rot=(0, 0, math.degrees(a)), bev=0) for a in [2 * pi * k / n for k in range(n)]]
        cyl(r * .72, .0012, (0, 0, h + .0004), cap, n=n, bev=.0004); box((r * .12, r * .55, .0008), (0, r * .42, h + .0014), mark or M(WHITE), bev=0)


with part('stereo_body'):
    wd, w2, st, ch = M(WOOD), M(WOOD2), M('d9dfe8', 'metal'), M('aab3c1', 'metal')
    box((.5, .34, .016), (0, 0, .012), M('3a4256'), bev=.003); [cyl(.014, .008, (x * .22, y * .14, .003), M(INK), n=12) for x in (-1, 1) for y in (-1, 1)]
    for s in (-1, 1):   # wooden cheeks
        box((.026, .364, .116), (s * .249, 0, .062), wd, bev=.005); p = Print(); [p.rect(s * .249 + (k - 1) * .006, (k % 2) * .05 - .03, .0012, .2 - k * .03, .1203, w2) for k in range(3)]; p.done()
        for k in range(5): box((.0006, .1 + .04 * (k % 3), .0014), (s * .2622, (k % 2) * .06 - .03, .025 + k * .019), w2, bev=0)
        box((.004, .33, .09), (s * .2345, 0, .066), ch, bev=0)
    box((.476, .012, .112), (0, .172, .064), wd, bev=.002); box((.47, .003, .09), (0, .165, .066), ch, bev=0)
    for k in range(9): box((.028, .0016, .0035), ((k - 4) * .048, .163, .1), M('5b6478'), bev=0); box((.028, .0016, .0035), ((k - 4) * .048, .163, .092), M('5b6478'), bev=0)
    for x in (-.226, .226):   # posts the lid screws into
        for y in (-.15, .15): cyl(.008, .09, (x, y, .068), ch, n=10, bev=.0008); cyl(.0046, .0008, (x, y, .1134), M(GOLD, 'metal'), n=10, bev=0); cyl(.0026, .001, (x, y, .1136), M(INK), n=8, bev=0)
    # Brushed front with its dials; the clear glass strip shows the station
    fy = -.1735; box((.474, .02, .112), (0, -.1685, .064), st, bev=.003); p0 = fy - .0055
    for z in (.0165, .1115): box((.462, .0016, .0016), (0, p0 + .0004, z), M('8e98a8', 'metal'), bev=0)
    for k in range(12): box((.44 - (k % 3) * .06, .0004, .0004), (0, p0 + .0009, .024 + k * .0072), M('c8d0db', 'metal'), bev=0)
    for x, t in ((-.17, 'VOLUME'), (.17, 'TUNING')):
        with grp((x, p0, .062), (90, 0, 0)):
            cyl(.047, .003, (0, 0, .0005), M('c0c8d4', 'metal'), n=28, bev=.0008)
            for k in range(11): a = radians(-135 + k * 27); box((.0016, .005 if k % 5 else .0075, .0008), (sin(a) * .0415, cos(a) * .0415, .0024), M(INK), rot=(0, 0, -math.degrees(a)), bev=0)
        knob(x, .062, p0 - .001, .033, .013, M('3a3f4e'), M('ffb347', 'gloss'), M(WHITE), n=22)
    gem(.15, .046, .004, (0, p0 + .001, .084), M('10333a'), cut=.006, rim=M('5b6478', 'metal')); gem(.138, .034, .001, (0, p0 - .003, .084), M('4fd8c6', 'emit', .75), cut=.003); dg = p0 - .0045
    for k in range(23): box((.0009, .0004, .011 if k % 5 == 1 else .006), (-.0605 + k * .0055, dg, .0935 - (.0025 if k % 5 == 1 else 0)), M('0f4a48'), bev=0)
    for k, t in enumerate(('88', '94', '100', '106')): face_text(t, .0092, (-.05 + k * .033, dg, .0775), M('0f4a48'))
    box((.0018, .0012, .031), (.018, dg - .0008, .084), M('e8402f', 'emit', .8), bev=0)
    for x in (-.045, 0, .045): knob(x, .037, p0 + .001, .0125, .012, M('3a3f4e'), M('8892a4', 'metal'), n=14)
    for x, t in ((-.045, 'BASS'), (0, 'MID'), (.045, 'TREBLE')): face_text(t, .0062, (x, p0 - .0002, .0206), M('3b4456'))
    cyl(.0036, .002, (.088, p0, .037), M('5bf08a', 'emit', 1.0), rot=(90, 0, 0), n=12, bev=0); face_text('FIG', .012, (-.092, p0 - .0002, .037), M('174a9f'))
    # Insides
    pc = '1a5a4c'; keep = [(-.225, .22, -.11, .102)]; board(-.222, .222, -.15, .15, .027, pc, 7, keep=keep + [(-.03, .075, .108, .156), (.09, .21, .106, .156), (-.2, -.075, .106, .156)], dens=.75)
    p = Print(); z = .0274
    for i in range(5):   # printed lanes under the wires
        y = .085 - i * .042; p.rect(-.195, y, .058, .034, z, M('256b5b')); p.rect(.185, y, .074, .038, z, M('256b5b')); p.line((-.16, y), (.13, y), .0009, z, M('2f7f6c'))
    p.rect(.02, .132, .094, .036, z, M('256b5b')); p.done(); label('F1  FUSE', .008, (.02, .1085, z + .0002), M('dff2ea'))
    for x in (-.018, .058):   # spring clips for the fuse
        box((.012, .022, .003), (x - .0 , .132, .0285), M(GOLD, 'metal'), bev=0); [box((.011, .0016, .017), (x, .132 + s * .0118, .0375), M(GOLD, 'metal'), rot=(s * 6, 0, 0), bev=0) for s in (-1, 1)]
    with grp((.15, .131, .027)):   # transformer
        box((.07, .034, .008), (0, 0, .004), M('4b5468', 'metal'), bev=.001); [box((.052, .0022, .042), (0, -.0145 + k * .0032, .029), M('6b7488' if k % 2 else '566074', 'metal'), bev=0) for k in range(10)]; carve(pad(.036, .041, .034, 5), .3, [M('c9702f', 'gloss')], loc=(0, 0, .029), res=7); [box((.0372, .0418, .0014), (0, 0, .018 + k * .0052), M('a4551f'), bev=0) for k in range(5)]; [phillips(s * .03, 0, .008, .0036) for s in (-1, 1)]
    for x, r, h, c in ((-.18, .0125, .028, '2f6fb0'), (-.15, .0125, .028, '2f6fb0'), (-.12, .0105, .022, '34405e'), (-.095, .0085, .018, '34405e')): can(x, .131, .027, r, h, c)
    box((.034, .012, .004), (-.052, .136, .029), M('8b95a6', 'metal'), bev=0); [box((.0022, .022, .024), (-.066 + k * .0056, .132, .041), M('8b95a6', 'metal'), bev=0) for k in range(6)]
with part('stereo_lid'):
    wd = M(WOOD); loft(.526, .366, .012, [(.004, -.012, M(WOOD2)), (0, -.0085, wd), (0, .006, wd), (.0055, .012, wd)], n=2); planks(.5, .34, .0122, 4)
    for k in range(9):   # louvres pressed into a steel plate
        if k == 0: loft(.236, .152, .008, [(0, .0118, M('8e98a8', 'metal')), (0, .0132, M('8e98a8', 'metal')), (.0015, .0138, M('4a5468'))], (0, .03, 0), n=2)
        y = -.03 + k * .015; box((.2, .0055, .0012), (0, y, .0141), M('171b26'), bev=0); box((.2, .0055, .0014), (0, y + .0048, .0146), M('8e98a8', 'metal'), rot=(-14, 0, 0), bev=0)
    loft(.086, .024, .004, [(0, .0118, M(GOLD, 'metal')), (0, .013, M(GOLD, 'metal')), (.0014, .0136, M('23293a'))], (0, -.125, 0), n=2); label('FIG HI-FI', .0125, (0, -.125, .0138), M('f3d58f')); [cyl(.0185, .0006, (x, y, .0123), M(WOOD2), n=18, bev=0) for x in (-.23, .23) for y in (-.15, .15)]
with part('stereo_term'):   # where each wire starts; the letter goes on top at .012
    t, d = M(TINT), M(TINT_DARK); loft(.052, .0285, .004, [(0, -.0125, d), (0, -.004, d), (.0014, -.0035, t), (.0014, .0095, t), (.003, .0115, t)], n=2); box((.012, .014, .012), (.0285, 0, 0), d, bev=.002); cyl(.0068, .008, (.034, 0, 0), M('c9d1dc', 'metal'), rot=(0, 90, 0), n=12, bev=.001); [box((.0016, .029, .012), (x, 0, .0015), d, bev=0) for x in (-.021, .021)]
with part('stereo_jack'):   # open end to the left
    t, d = M(TINT), M(TINT_DARK); loft(.052, .034, .005, [(0, -.018, d), (0, -.008, d), (.0014, -.0075, t), (.0014, .0065, t), (.003, .0085, t)], (.0065, 0, 0), n=2); cyl(.0135, .008, (-.021, 0, -.003), d, rot=(0, 90, 0), n=16, bev=.0012); cyl(.0118, .0084, (-.0214, 0, -.003), M('dfe3ea', 'metal'), rot=(0, 90, 0), n=16, bev=0); cyl(.0085, .0088, (-.0218, 0, -.003), M(INK), rot=(0, 90, 0), n=14, bev=0); [phillips(.028, s * .0105, .0082, .0027) for s in (-1, 1)]
with part('stereo_plug'):   # metal end to the right
    t, d = M(TINT, 'gloss'), M(TINT_DARK); cyl(.0118, .022, (.001, 0, 0), t, rot=(0, 90, 0), n=12, bev=.002); [torus(.0112, .0014, (-.006 + k * .0052, 0, 0), d, rot=(0, 90, 0)) for k in range(3)]; cyl(.0092, .01, (-.0145, 0, 0), d, rot=(0, 90, 0), r2=.0098, n=10, bev=.001); cyl(.0085, .006, (.0148, 0, 0), M('dfe3ea', 'metal'), rot=(0, 90, 0), n=12, bev=.0006); cyl(.003, .012, (.021, 0, 0), M(GOLD, 'metal'), rot=(0, 90, 0), n=8, bev=.0008)
for bad in (0, 1):
    with part('fuse_burnt' if bad else 'fuse_new'):
        gl = M('2b2422') if bad else M('c4eefb', 'emit', .55); cyl(.0108, .046, (0, 0, 0), gl, rot=(0, 90, 0), n=14, bev=0)
        for s in (-1, 1): cyl(.0128, .015, (s * .0275, 0, 0), M('e3c27a', 'metal'), rot=(0, 90, 0), n=16, bev=.0014); cyl(.0132, .002, (s * .0225, 0, 0), M('b8924a', 'metal'), rot=(0, 90, 0), n=16, bev=0); cyl(.006, .001, (s * .0353, 0, 0), M('b8924a', 'metal'), rot=(0, 90, 0), n=12, bev=0)
        if bad: [carve(pad(.018, .012, .004, 2.2), .5, [M(c)], loc=(x, y, .0095), res=4, seed=k) for k, (x, y, c) in enumerate(((-.006, -.001, '0f0c0b'), (.009, .002, '3a302c')))]; pipe([Vector(q) for q in ((-.02, -.004, .0095), (-.012, -.005, .0118), (-.007, -.004, .0128))], .0009, M('ff8a3c', 'emit', .9), 5)
        else: pipe([Vector(q) for q in ((-.021, 0, .0112), (-.007, -.0014, .0116), (.007, .0014, .0116), (.021, 0, .0112))], .0011, M('4a5468'), 5); box((.03, .002, .0004), (0, -.0045, .0101), M(WHITE), rot=(24, 0, 0), bev=0)

# ------------------------------------------------------------------ PC
CW, CD = .42, .36
with part('pc_body'):
    t, td, tl, st = M(TINT), M(TINT_DARK), M(TINT_LITE), M(SILVER, 'metal'); gl = M(TINT_GLOW, 'emit', .8)
    loft(CW, CD, .024, [(.006, 0, td), (.001, .005, td), (0, .012, t), (0, .083, t), (.0014, .088, tl), (.004, .0905, tl), (.013, .0905, tl), (.015, .0885, td), (.0165, .0215, td), (.018, .0205, M('8a93a3', 'metal'))], n=4); [cyl(.015, .008, (x * .17, y * .14, .001), M(INK), n=12) for x in (-1, 1) for y in (-1, 1)]
    for x in (-.182, .182):
        for y in (-.146, .146): cyl(.0085, .066, (x, y, .053), td, n=10, bev=.0008); cyl(.0046, .0008, (x, y, .0864), M(GOLD, 'metal'), n=10, bev=0); cyl(.0026, .001, (x, y, .0867), M(INK), n=8, bev=0)
    # Front: air slots over a light strip, power button and sockets
    f = -CD / 2; gem(.292, .058, .003, (-.03, f + .0012, .0475), M('2a3346'), cut=.008, rim=td)
    for k in range(21):
        with grp((-.16 + k * .013, f - .0022, .0475), (0, 14, 0)): box((.0044, .0024, .046), (0, 0, 0), t, bev=.0008)
    box((.286, .003, .0045), (-.03, f - .0014, .0155), gl, bev=0)
    with grp((.17, f + .0005, .06), (90, 0, 0)): cyl(.0125, .003, (0, 0, .001), st, n=20, bev=.0008); cyl(.0095, .0036, (0, 0, .0012), t, n=18, bev=.0006); torus(.0062, .0009, (0, 0, .0031), M('7ff0c0', 'emit', 1.0), arc=290, rot=(0, 0, 125)); box((.0014, .005, .0006), (0, .006, .0032), M('7ff0c0', 'emit', 1.0), bev=0)
    for z in (.0405, .029): gem(.017, .0068, .001, (.17, f - .0002, z), st, cut=.0012); box((.013, .0006, .0036), (.17, f - .0014, z), M(INK), bev=0); box((.011, .0008, .0012), (.17, f - .0015, z + .0006), M('3f8ff0'), bev=0)
    for k in range(9): box((.0022, .0075, .046), (CW / 2 - .0002, -.09 + k * .0125, .05), M('2a3346'), bev=0)
    # Motherboard: ports, heatsinks and slots around the areas where parts go
    parts = [(-.1435, -.0565, .04, .13), (-.04, .01, .02, .15), (-.189, .039, -.07, 0), (.012, .058, 0, .042), (-.186, -.15, .012, .14), (-.145, -.055, .13, .147), (-.045, .035, -.122, -.078)]
    board(-.186, .056, -.128, .146, .027, '1d5a62', 13, keep=parts, dens=.95)
    for y, w_, c in ((.122, .026, '8a93a3'), (.094, .022, '3f8ff0'), (.07, .02, '8a93a3'), (.044, .03, '5ad08a')): box((.026, w_ - .003, .022), (-.17, y, .038), M('cfd5de', 'metal'), bev=.001); box((.002, w_ * .6, .009), (-.1562, y, .039), M(c), bev=0); box((.014, w_ * .5, .0006), (-.17, y, .0493), M('9aa4b4'), bev=0)
    [box((.076, .0022, .013), (-.1, .1315 + k * .0045, .0345), M('b9c3d1', 'metal'), bev=0) for k in range(4)]; box((.078, .016, .003), (-.1, .138, .0285), M('8892a4', 'metal'), bev=0)
    slab(.07, .034, .007, .005, (-.005, -.1, .027), M('3b4660', 'metal'), .0014, M('4a5778', 'metal'), 2); [box((.0016, .026, .0012), (-.033 + k * .0056, -.1, .0343), M('66759a'), bev=0) for k in range(4)]; label('FIG', .0125, (.009, -.1, .0344), M('dfe7f6'))
    cyl(.011, .0035, (-.13, -.1, .0288), st, n=18, bev=.0006); label('+', .009, (-.13, -.1, .0307), M('5b6478')); header(-.085, -.112, .027, 6); header(-.085, -.095, .027, 5, 'e8c04a')
    # Power socket the yellow lead goes into
    loft(.026, .034, .002, [(0, .027, M('f4e3a4')), (0, .046, M('f4e3a4')), (.003, .046, M('f4e3a4')), (.0035, .036, M('5a4a1c'))], (.028, .02, 0), n=1); [box((.0024, .0024, .008), (.028 + a * .0042, .02 + b * .0072, .04), M(GOLD, 'metal'), bev=0) for a in (-1, 1) for b in (-1, 0, 1)]
    # Right side: steel floor, drive tray, cables tied to the wall
    box((.115, .1, .002), (.12, -.085, .0214), M('9aa4b4', 'metal'), bev=0); [[cyl(.0035, .0006, (.08 + a * .013, -.12 + b * .013 + (a % 2) * .0065, .0227), M('5b6478'), n=6, bev=0) for a in range(7)] for b in range(4)]
    for k, c in enumerate(('d9493f', '20283a', YEL, '20283a', '3f8ff0')): pipe([Vector(q) for q in ((.179 + k * .0032, -.12, .026 + (k % 2) * .003), (.18 + k * .003, -.03, .03 + (k % 2) * .003), (.179 + k * .0032, .06, .031 + (k % 2) * .003), (.18 + k * .003, .13, .026))], .0021, M(c), 6)
    for y in (-.085, -.01, .075): box((.022, .004, .014), (.185, y, .031), M(WHITE), bev=.001)


def slot(name, w, d):
    with part('pc_slot_' + name):   # flat, so the printed name on top stays readable
        k, g = M('232a3a'), M(GOLD, 'metal')
        if name == 'cpu':
            loft(w, d, .004, [(0, 0, M('c3cad4', 'metal')), (0, .004, M('c3cad4', 'metal')), (.006, .0052, k), (.0065, .004, k)], n=2); p = Print(); [p.rect((a - 6) * .0046, (b - 6) * .0046, .0018, .0018, .0043, g) for a in range(13) for b in range(13) if abs(b - 6) > 2]; p.done(); slab(.072, .019, .0022, .002, (0, 0, .004), k, .0005, n=1); beam((w / 2 - .003, -d / 2 + .006, .0055), (w / 2 - .003, d / 2 - .012, .0055), .0011, .0011, M(SILVER, 'metal'))
        elif name == 'ram':
            for x in (-.009, .009): loft(.013, d, .002, [(0, 0, M('2f6fd6')), (0, .0055, M('2f6fd6')), (.004, .0055, M('2f6fd6')), (.0045, .002, k)], (x, 0, 0), n=1); [box((.014, .006, .0075), (x, s * (d / 2 - .003), .0035), M(WHITE), bev=.001) for s in (-1, 1)]
            box((.003, d, .003), (0, 0, .0015), k, bev=0)
        elif name == 'gpu':
            loft(w, d, .004, [(0, 0, k), (0, .002, k), (.0015, .003, M('2b3448'))], n=2); loft(.12, .012, .002, [(0, .003, M('3b7cec')), (0, .007, M('3b7cec')), (.0035, .007, M('3b7cec')), (.004, .0035, k)], (.01, -.019, 0), n=1); [box((.0016, .003, .001), (-.044 + i * .0052, -.019, .005), g, bev=0) for i in range(22)]
        else:
            loft(w, d, .005, [(0, 0, M('5b6478', 'metal')), (0, .0045, M('5b6478', 'metal')), (.004, .0045, M('5b6478', 'metal')), (.0045, .0025, k)], n=2); [phillips(a * (w / 2 - .009), b * (d / 2 - .009), .0025, .003) for a in (-1, 1) for b in (-1, 1)]


for n_, w_, d_ in (('cpu', .075, .075), ('ram', .036, .12), ('ssd', .09, .07), ('gpu', .22, .055), ('psu', .11, .1)): slot(n_, w_, d_)
with part('pc_cpu'):   # cooler: fins, square fan frame, swept blades
    st = M('cfd5de', 'metal'); [box((.07, .0016, .013), (0, -.033 + k * .0055, -.0045), st, bev=0) for k in range(13)]; box((.05, .05, .004), (0, 0, -.009), M('c9803f', 'metal'), bev=0); fr = M('2a3142')
    loft(.074, .074, .01, [(0, .002, fr), (0, .0165, fr), (.0012, .018, M('3a4358')), (.0055, .018, fr), (.0062, .004, M(INK))], n=3); [[cyl(.0036, .004, (a * .0305, b * .0305, .0172), st, n=10, bev=.0006)] for a in (-1, 1) for b in (-1, 1)]; torus(.0312, .0013, (0, 0, .0172), M('7ff0e0', 'emit', .9)); swept_fan(.0285, .0155, 9, .0105, M('9fdfe8'), M('f4f6fa'), .007); p = Print(); p.poly([(x * .011, y * .011) for x, y in ((.12, .5), (-.3, -.06), (-.04, -.06), (-.14, -.5), (.3, .1), (.05, .1))], .0172, M(BLUE)); p.done()
for bad in (0, 1):
    with part('pc_ram_burnt' if bad else 'pc_ram'):
        for i, x in enumerate((-.0085, .0085)):
            pcb_, sp = M('241d1b' if bad else '1f8a55'), M('3a302c' if bad else '43c274', 'metal'); box((.0024, .115, .029), (x, 0, 0), pcb_, bev=0); loft(.0105, .112, .002, [(0, -.0065, sp), (0, .0125, sp), (.0018, .015, sp)], (x, 0, 0), n=1)
            for k in range(6): box((.0112, .0085, .0125), (x, -.0425 + k * .017, .0015), M('1a1513' if bad else '23303a'), bev=.0008); box((.0114, .006, .0014), (x, -.0425 + k * .017, .004), M('4a3f39' if bad else 'dff5e6'), bev=0)
            [box((.0034, .0032, .005), (x, -.052 + k * .0052, -.0125), M('6b4a22' if bad else GOLD, 'metal'), bev=0) for k in range(21) if k != 12]; box((.0056, .088, .0008), (x, 0, .0152), M('17110f' if bad else 'eafff1'), bev=0)
        if bad:
            for k, (x, y, r, c) in enumerate(((-.0085, -.02, .008, '0c0a09'), (.0085, -.034, .0075, '0c0a09'), (.0, .012, .0065, '15110f'))): carve(pad(r * 2, r * 2.6, .005, 2.2), .4, [M(c)], loc=(x, y, .015), res=5, seed=k)
            for k, (x, y) in enumerate(((-.0085, -.019), (.0085, -.031), (.0085, -.04), (-.0085, -.027), (.0002, .011))): carve(pad(.0062, .009, .0034, 2.1), .5, [M('ff7a30', 'emit', 1.1)], loc=(x, y, .0172), res=3, seed=k)
        else: [box((.0114, .013, .0008), (x, .0, .0157), M(WHITE), bev=0) for x in (-.0085, .0085)]
with part('pc_ssd'):
    k = M('343c50', 'metal'); loft(.085, .062, .004, [(.0008, -.006, k), (0, -.005, k), (0, .0045, k), (.0016, .006, M('434d66', 'metal'))], n=2); slab(.06, .042, .0007, .003, (-.004, 0, .0059), M('ff9f3a'), .0002, n=2); label('SSD', .0165, (-.014, .007, .0067), M('2a1c0c')); label('1 TB  FAST', .0062, (-.0125, -.0095, .0067), M('5a3a14')); p = Print(); [p.rect(.0125 + (.0008 if j % 3 else 0) + j * .0017, 0, .0009, .028, .0067, M('2a1c0c')) for j in range(6)]; p.done(); [phillips(a * .0375, b * .0265, .0058, .0024) for a in (-1, 1) for b in (-1, 1)]; box((.006, .034, .0065), (.0425, 0, -.0005), M(INK), bev=.0008); box((.002, .026, .0016), (.0452, 0, -.0005), M(GOLD, 'metal'), bev=0)
with part('pc_psu'):
    m = M('69748a', 'metal'); loft(.105, .095, .005, [(.001, -.0275, m), (0, -.026, m), (0, .0255, m), (.0015, .0275, M('7a869e', 'metal'))], n=2); cyl(.0405, .0008, (0, 0, .0278), M('2a3142'), n=28, bev=0); cyl(.0375, .001, (0, 0, .0279), M('12151d'), n=28, bev=0); swept_fan(.035, .0292, 7, .011, M('3f4a62'), M('4a5778'), .0014)
    for r in (.0115, .0195, .0275, .0355): torus(r, .00085, (0, 0, .0312), M('d5dbe5', 'metal'))
    for k in range(4): a = k * pi / 4 + .39; beam((cos(a) * .038, sin(a) * .038, .0306), (-cos(a) * .038, -sin(a) * .038, .0306), .0009, .0009, M('d5dbe5', 'metal'), 5)
    [phillips(a * .0455, b * .0405, .0274, .0033) for a in (-1, 1) for b in (-1, 1)]; gem(.074, .03, .001, (0, -.0476, .001), M(YEL), cut=.003); face_text('650 W', .0155, (-.006, -.0489, .003), M(NAVY)); box((.05, .0004, .0016), (-.006, -.0489, -.0085), M(NAVY), bev=0); bolt(.018, (.028, -.0486, .001), M(NAVY), .0006); box((.0014, .06, .026), (-.053, 0, 0), M(INK), bev=0); [box((.002, .008, .006), (-.0535, -.022 + a * .0145, .006 - b * .011), M(['ece4d2', YEL][(a + b) % 3 == 0]), bev=0) for a in range(4) for b in range(2)]
for pro in (0, 1):
    with part('pc_gpu_pro' if pro else 'pc_gpu'):
        c, dk, lt = ('d2453b', '8f2a26', 'ec6a5c') if pro else ('6f80ad', '4b587c', '8b9bc6'); m = M(c); box((.214, .053, .0026), (0, 0, -.0145), M('173f48'), bev=0); [box((.0042, .0022, .003), (-.045 + k * .0068, -.027, -.0145), M(GOLD, 'metal'), bev=0) for k in range(14)]
        [box((.0018, .046, .012), (-.098 + k * .0062, 0, -.007), M('b9c3d1', 'metal'), bev=0) for k in range(33)]; loft(.214, .052, .009, [(0, -.002, M(dk)), (0, .0095, m), (.0025, .0145, M(lt)), (.0045, .015, m)], n=2)
        box((.003, .057, .036), (-.1085, 0, .001), M('cfd5de', 'metal'), bev=.0006); [box((.0034, .01, .005), (-.109, -.016 + k * .0155, .002), M(INK), bev=0) for k in range(3)]
        for x in ((-.07, 0, .07) if pro else (-.05,)):
            with grp((x, 0, 0)): cyl(.0238, .0012, (0, 0, .0152), M('ffc22b', 'emit', .9) if pro else M('cfd5de', 'metal'), n=24, bev=0); cyl(.0222, .0014, (0, 0, .0153), M('12151d'), n=24, bev=0); swept_fan(.0208, .0188, 9, .0068, M('46506a' if pro else 'b9c3d1'), M('f4f6fa'), .0026)
        if pro: [stack([(.0148, .014, .036, .004, M(dk)), (.0168, .011, .032, .004, M(dk))], (x, 0, 0)) for x in (-.035, .035)]; box((.196, .0014, .005), (0, -.0262, .005), M('ffc22b', 'emit', 1.1), bev=0)
        else:
            [box((.0026, .034, .0012), (-.012 + k * .0066, 0, .0151), M('2f3a57'), bev=0) for k in range(7)]; label('FIG GPU', .0125, (.071, .004, .0152), M('eef3fb')); box((.05, .0016, .0004), (.071, -.0075, .0152), M(YEL), bev=0)
        box((.022, .008, .009), (.085, .0245, .0165), M(INK), bev=.001); [box((.0028, .0084, .0028), (.0778 + k * .0048, .0245, .0185), M('4a5468'), bev=0) for k in range(4)]
with part('pc_cable'):   # yellow plug on the left, braided leads to the power supply
    y = M('f6c431'); loft(.032, .026, .003, [(.001, -.01, M('c99a1a')), (0, -.008, y), (0, .007, y), (.0018, .01, y)], n=2); box((.012, .012, .005), (-.004, 0, .0115), M('ffdc6a'), bev=.0014); [box((.0018, .0265, .012), (.004 + k * .0042, 0, 0), M('c99a1a'), bev=0) for k in range(3)]
    for k, c in enumerate(('e8483f', '20283a', 'e8483f', YEL)): v = (k - 1.5) * .0056; pipe([Vector(q) for q in ((.014, v, 0), (.024, v, .0045), (.036, v * 1.15, .005), (.049, v, .001), (.06, v, -.002))], .0025, M(c), 6)
    box((.004, .025, .007), (.036, 0, .005), M(WHITE), bev=.001)
with part('pc_dust'):
    for k, (x, y, z, r) in enumerate(((0, 0, 0, .0175), (.015, .008, -.002, .0125), (-.015, .005, -.001, .0135), (.004, -.0135, -.002, .0125), (-.008, .014, .001, .0105), (.012, -.006, .007, .0105), (-.006, -.004, .0105, .0105))):
        def puff(a, b, c, r=r, k=k): q = Vector((a, b, c)).normalized(); return q * r * (1 + .42 * noise.noise(q * 2.6 + Vector((k * 3.7, 0, 0))) + .22 * noise.noise(q * 6 + Vector((0, k, 0))))
        carve(puff, .4, [M(('bab4c0', 'a8a2b0', 'cbc6d0')[k % 3], 'fabric')], loc=(x, y, z), res=5, sym=False, seed=k, rough=.0008)
    for k in range(9): a = k * 2.3; pipe([Vector(q) for q in ((cos(a) * .012, sin(a) * .01, .004), (cos(a + .3) * .024, sin(a + .3) * .02, .006 + (k % 3) * .003), (cos(a + .8) * .029, sin(a + .8) * .023, .001))], .0006, M('d6d2da'), 4)
with part('pc_lid'):
    t, td, tl, st = M(TINT), M(TINT_DARK), M(TINT_LITE), M(SILVER, 'metal'); loft(.426, .366, .025, [(.004, -.009, td), (0, -.0065, t), (0, .004, t), (.002, .0075, tl), (.005, .009, t)], n=4)
    with grp((-.04, 0, 0)):   # tinted window with the lit fans behind it
        loft(.254, .214, .012, [(0, .0085, td), (0, .0115, M('3a4358', 'metal')), (.002, .0125, M('4a5570', 'metal')), (.007, .0125, M('2a3346')), (.0085, .0098, M('131a2a', 'gloss'))], n=3)
        for k, c in enumerate(('ff5fa2', '43c8ff', '5bf0a0')):
            with grp(((k - 1) * .068, .036, 0)): cyl(.0315, .0008, (0, 0, .0102), M('1f2940'), n=24, bev=0); torus(.0285, .0017, (0, 0, .0112), M(c, 'emit', 1.0)); swept_fan(.026, .0122, 7, .0085, M('34436a'), M(c, 'emit', .7), .0016)
        slab(.19, .05, .0022, .005, (0, -.05, .0098), M('e9edf3'), .0008, n=2); label('FIG', .02, (-.056, -.048, .0122), M('174a9f')); label('GRAPHICS', .0135, (.03, -.0485, .0122), M('4a5468')); box((.19, .005, .0012), (0, -.0735, .0104), M(YEL, 'emit', .8), bev=0)
        p = Print(); [p.poly([(x, -.098), (x + w_, -.098), (x + w_ + .07, .098), (x + .07, .098)], .0129, M(WHITE, 'glass')) for x, w_ in ((-.09, .022), (-.058, .008))]; p.done(); [cyl(.0042, .0016, (a * .1215, b * .1015, .0132), st, n=10, bev=.0004) for a in (-1, 1) for b in (-1, 1)]
    for a in range(5):   # honeycomb air holes
        for b in range(11): cyl(.0046, .0006, (.118 + a * .0112, -.056 + b * .0112 + (a % 2) * .0056, .0091), M('262f42'), n=6, bev=0)
    [cyl(.0185, .0006, (.185, y, .0092), td, n=18, bev=0) for y in (-.14, .14)]

for f in ('devices_more.py', 'devices_new.py'): exec(open(os.path.join(HERE, f), encoding='utf8').read())
exec(_src[_src.index('def pack('):_src.index('os.makedirs(OUT')]); os.makedirs(OUT, exist_ok=True); pack(tops, 'devices.glb')
