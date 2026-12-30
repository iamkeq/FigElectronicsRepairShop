"""Style B: slim steel frames, raised panels and planed cushions. Shared by the shop and the furniture choices.
Run after kit.py."""
from mathutils import noise
P.update(main='1f63d8', acc='ffc22b', wall='f1f3f6', floor='f1f3f6', trim='c9d1dc')
BLUE, DEEP, LITE, NAVY, YEL, WHITE, STEEL = '1f63d8', '174fb4', '3b7cec', '222b40', 'ffc22b', 'f7f9fc', 'b9c3d1'
bell = lambda d, s: math.exp(-(d / s) ** 2)


# ------------------------------------------------------------------ sculpting helpers
def carve(fn, ratio, mats, pick=None, loc=(0, 0, 0), rot=(0, 0, 0), res=12, sym=True, seed=0, rough=.0016):
    """Shapes a dense block with fn (cube coordinates -1..1), then cuts it down to big uneven planes, as the faces are."""
    me = bpy.data.meshes.new('c'); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges, cuts=res, use_grid_fill=True)
    for v in bm.verts:
        p = Vector(fn(*v.co)); q = Vector((abs(p.x) if sym else p.x, p.y, p.z)) * 14 + Vector((seed * 3.1, 0, 0))
        v.co = p + noise.noise_vector(q) * rough
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new('c', me); col.objects.link(o)
    d = o.modifiers.new('d', 'DECIMATE'); d.ratio = ratio; d.use_symmetry = sym; d.symmetry_axis = 'X'
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o)
    for m in mats: me.materials.append(m)
    if pick:
        for p in me.polygons: p.material_index = pick(p.center, p.normal)
    return fin(me, loc, rot, None, smooth=False)


def pad(w, d, h, n=5, fn=None):
    """Rounded block mapping for carve(); fn may push the point further."""
    def f(x, y, z):
        r = (abs(x) ** n + abs(y) ** n + abs(z) ** n) ** (1 / n); x, y, z = x / r, y / r, z / r
        p = [x * w / 2, y * d / 2, z * h / 2]
        return fn(x, y, z, p) if fn else p
    return f


def stack(levels, loc=(0, 0, 0), rot=(0, 0, 0), back=None, turn=0.0):
    """A block built up in tiers: (height, width, depth, corner cut, colour of the band that starts here).
    With back set, the rear stays flat at y = back, for things that stand against a wall."""
    me = bpy.data.meshes.new('s'); bm = bmesh.new(); rings = []; mats = []
    for z, w, d, c, _ in levels:
        y1 = back if back is not None else d / 2; y0 = y1 - d if back is not None else -d / 2; cb = c if back is None else .001
        pts = [(-w / 2 + c, y0), (w / 2 - c, y0), (w / 2, y0 + c), (w / 2, y1 - cb), (w / 2 - cb, y1), (-w / 2 + cb, y1), (-w / 2, y1 - cb), (-w / 2, y0 + c)]
        rings.append([bm.verts.new((x, y, z)) for x, y in pts])
    idx = lambda m: mats.index(m) if m in mats else (mats.append(m) or len(mats) - 1)
    for k in range(len(rings) - 1):
        i = idx(levels[k][4])
        for j in range(8):
            a, b = rings[k], rings[k + 1]; f = bm.faces.new((a[j], a[(j + 1) % 8], b[(j + 1) % 8], b[j])); f.material_index = i
    bm.faces.new(rings[0][::-1]).material_index = 0; bm.faces.new(rings[-1]).material_index = idx(levels[-1][4])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(m)
    return fin(me, loc, rot, None, smooth=False)


def beam(a, b, r0, r1, mat, n=6, spin=0.5):
    """Tapered, faceted bar between two points."""
    a, b = Vector(a), Vector(b); d = b - a; me = bpy.data.meshes.new('b'); bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=r0, radius2=r1, depth=d.length, matrix=Matrix.Rotation(pi / n * 2 * spin, 4, 'Z')); bm.to_mesh(me); bm.free()
    e = d.to_track_quat('Z', 'Y').to_euler(); return fin(me, (a + b) / 2, [math.degrees(x) for x in e], mat, min(r0, r1) * .18, angle=30)


def pipe(pts, rad, m, n=6):
    """One faceted tube through all the points, with shared rings so the joints stay closed."""
    me = bpy.data.meshes.new('p'); bm = bmesh.new(); rings = []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); u = d.cross(Vector((0, 1, .3))).normalized(); w = d.cross(u)
        rings.append([bm.verts.new(p + (u * cos(2 * pi * k / n) + w * sin(2 * pi * k / n)) * rad) for k in range(n)])
    for a, b in zip(rings, rings[1:]):
        for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    bm.faces.new(rings[0]); bm.faces.new(rings[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); return fin(me, (0, 0, 0), (0, 0, 0), m)


def gem(w, h, t, loc, m, rot=(0, 0, 0), cut=.02, rim=None):
    """Raised panel facing -y with cut corners and a sloped rim, like a planed drawer front."""
    lv = [(0, w, h, cut, rim or m), (t * .45, w, h, cut, rim or m), (t, w - t * 2.4, h - t * 2.4, cut * .8, m)]
    with grp(loc, rot):
        with grp((0, 0, 0), (90, 0, 0)): return stack(lv)


def light(w, loc, e=2.6, s=.016): return box((w, s, s * .7), loc, M('ffffff', 'emit', e), bev=0)


def tag(x, y, z, price, rot=-14):
    with grp((x, y, z), (rot, 0, 0)): gem(.105, .05, .008, (0, 0, 0), M(WHITE), cut=.008); text(price, .032, (0, -.0085, 0), M('174a9f'), rot=(90, 0, 0))


def bolt(size, loc, m, t=.02):
    """The shop's lightning bolt as a planed badge, facing -y."""
    pts = [(.12, .5), (-.3, -.06), (-.04, -.06), (-.14, -.5), (.3, .1), (.05, .1)]; me = bpy.data.meshes.new('z'); n = len(pts)
    vs = [(x * size, 0, y * size) for x, y in pts] + [(x * size * .8, -t, y * size * .84) for x, y in pts]
    me.from_pydata(vs, [], [tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)])
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    return fin(me, loc, (0, 0, 0), m)


def drawer(x, y, z, w, h, label=True, lock=True):
    """Drawer front facing -y: raised panel, finger rail, label holder and lock."""
    fr = M(STEEL, 'metal'); hw = min(.13, w * .3); zt = z + h / 2 - min(.05, h * .32)
    gem(w, h, .016, (x, y, z), M(LITE), cut=.012, rim=M(DEEP)); beam((x - hw, y - .04, zt), (x + hw, y - .04, zt), .008, .008, fr)
    for s in (-1, 1): beam((x + s * hw * .85, y - .012, zt), (x + s * hw * .85, y - .04, zt), .006, .006, fr)
    if label and h > .13: gem(min(.09, w * .3), .035, .006, (x - w / 2 + min(.08, w * .24), y - .014, z - h / 2 + .045), M(WHITE), cut=.004, rim=fr)
    if lock: cyl(.012, .012, (x + w / 2 - .04, y - .02, zt), fr, rot=(90, 0, 0), n=8); box((.003, .003, .012), (x + w / 2 - .04, y - .027, zt), M(NAVY), bev=0)


def bracket(x, z, back, front, m, drop=.073, t=.006):
    """Folded steel shelf bracket: deep at the wall, thin at the front."""
    me = bpy.data.meshes.new('k'); me.from_pydata([(x + s * t, y, q) for s in (-1, 1) for y, q in ((back, z), (front, z), (front, z - .014), (back, z - drop))], [], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]); return fin(me, (0, 0, 0), (0, 0, 0), m)


# ------------------------------------------------------------------ furniture, front along -y
def cabinet_B(w, h, boards, title, n=0):
    """Store fitting: slim metal frame with the parts a real one has."""
    B0 = .25; low = title is None; bh = boards[0]; fr = M(STEEL, 'metal'); hd = .24 if not low else .06; t = h - hd; gl = M(WHITE, 'glass')
    for x in (-1, 1):
        for y in (-.19, .19): cyl(.028, .018, (x * (w / 2 - .07), y, .009), M(NAVY), n=8); cyl(.012, .05, (x * (w / 2 - .07), y, .035), fr, n=6)
    stack([(.05, w - .01, .48, .02, M(NAVY)), (.085, w, .5, .025, M(NAVY)), (.09, w, .5, .025, M(BLUE)), (bh - .03, w, .5, .025, M(BLUE)), (bh - .03, w + .02, .51, .03, fr), (bh, w + .02, .51, .03, fr)], back=B0)
    k = max(2, round(w / .75)); rows = 2 if bh > .5 else 1; dh = (bh - .13) / rows
    for i in range(k):
        for q in range(rows): drawer((i - (k - 1) / 2) * (w - .05) / k, -.25, .095 + dh * (q + .5), (w - .05) / k - .02, dh - .02)
    for x in (-1, 1):
        for y in (-.225, .222):
            box((.032, .032, t - bh), (x * (w / 2 - .016), y, (t + bh) / 2), fr, bev=.007)
        for q in range(int((t - bh - .08) / .05)): box((.004, .009, .02), (x * (w / 2 - .034), .222, bh + .06 + q * .05), M(NAVY), bev=0)
        box((.006, .41, t - bh - .03), (x * (w / 2 - .016), 0, (t + bh) / 2), gl, bev=0)
    ns = int((t - bh) / .075)
    for i in range(ns):   # slatted back wall
        ph = (t - bh) / ns; z = bh + ph * (i + .5); box((w - .06, .014, ph), (0, .236, z), M('b8c4d4'), bev=0); gem(w - .06, ph - .013, .01, (0, .23, z), M('f4f7fb'), cut=.002)
    for z in boards[1:]:
        box((w - .075, .38, .012), (0, .02, z - .006), M('dff1fa', 'glass'), bev=0); box((w - .07, .02, .014), (0, -.172, z - .007), M('bfe3f2', 'gloss'), bev=.003); gem(w - .07, .04, .012, (0, -.182, z - .028), M(BLUE), cut=.004, rim=fr)
        for x in ((-1, 0, 1) if w > 1.4 else (-1, 1)): bracket(x * (w / 2 - .09), z - .012, .226, -.13, fr)
    for z in boards: light(w - .12, (0, -.14, (boards + [t])[boards.index(z) + 1] - (.05 if z != boards[-1] else .014)), s=.012)
    # Two sliding glass doors in tracks, with finger cups and a lock.
    for z in (bh + .012, t - .012): box((w - .06, .04, .02), (0, -.222, z), fr, bev=.004)
    for i, x in enumerate((-1, 1)):
        y = -.23 + i * .012; dw = w / 2 - .02; box((dw, .005, t - bh - .05), (x * dw / 2, y, (t + bh) / 2), gl, bev=0); box((.014, .012, t - bh - .05), (x * .008 - (0 if i else .02), y, (t + bh) / 2), fr, bev=.003); torus(.026, .006, (x * (dw - .09), y - .004, (t + bh) / 2 - .05), fr, rot=(90, 0, 0))
    box((.05, .025, .034), (0, -.25, bh + .06), fr, bev=.006); cyl(.008, .01, (0, -.266, bh + .06), M(YEL), rot=(90, 0, 0), n=8)
    if low: stack([(t, w + .02, .51, .03, fr), (t + .02, w + .02, .51, .03, fr), (t + .022, w + .05, .53, .035, M(WHITE)), (t + .052, w + .05, .53, .035, M(WHITE)), (t + .06, w + .035, .52, .03, M(WHITE))], back=B0)
    else:   # tilted light box on arms
        stack([(t, w, .5, .025, fr), (t + .03, w, .5, .025, fr)], back=B0)
        for x in (-1, 1): beam((x * (w / 2 - .1), -.05, t + .02), (x * (w / 2 - .1), -.2, t + .17), .012, .012, fr); beam((x * (w / 2 - .1), .16, t + .02), (x * (w / 2 - .1), -.14, t + .19), .009, .009, fr)
        with grp((0, -.24, t + .17), (10, 0, 0)):
            box((w + .02, .07, .24), (0, 0, 0), fr, bev=.012); gem(w - .03, .195, .012, (0, -.034, 0), M(BLUE), cut=.012, rim=M(WHITE)); text(title, .115, (.06, -.047, .005), M('ffffff', 'emit', 1.1), rot=(90, 0, 0), ex=.003); bolt(.14, (-w / 2 + .17, -.046, 0), M(YEL, 'emit', 1.0), .012); box((w - .06, .012, .012), (0, -.045, -.105), M(YEL), bev=.003)


def chair_B(row=2, step=.6):
    """Waiting-room row: padded cushions with seams on a steel beam."""
    fr = M(STEEL, 'metal')
    for i in range(row):
        with grp(((i - (row - 1) / 2) * .6, 0, 0)):
            seam = lambda x: bell(abs(x) - .4, .045)
            carve(pad(.5, .47, .11, 4.2, lambda x, y, z, p: (p[0], p[1], p[2] - (.012 * seam(x) + .02 * bell(x, .5) * bell(y - .1, .5)) * (z > 0) - .02 * max(0, -y - .5))), .1, [M(BLUE)], loc=(0, -.03, .435), res=16, rough=.003, seed=i)
            stack([(.355, .36, .34, .05, M(NAVY)), (.378, .47, .44, .07, M(NAVY)), (.397, .47, .44, .07, M(NAVY))], (0, -.03, 0))
            carve(pad(.49, .095, .46, 4.2, lambda x, y, z, p: (p[0] * (1 - .07 * max(0, z)), p[1] + (.012 * seam(x) + .012 * bell(z + .15, .05)) * (y < 0) - .03 * bell(z + .5, .35) * (y < 0) + .012 * x * x * (y < 0) * -1, p[2] - .02 * x * x * max(0, z))), .1, [M(BLUE), M(DEEP)], lambda c, n: 1 if n.y > .3 else 0, loc=(0, .215, .735), rot=(-13, 0, 0), res=16, rough=.0022, seed=i + 4)
            with grp((0, .247, .735), (-13, 0, 0)): gem(.4, .34, .012, (0, .025, 0), M(NAVY), rot=(0, 0, 180), cut=.04); gem(.13, .05, .006, (0, -.075, .165), M(YEL), cut=.012)
            for s in (-.14, .14): beam((s, .12, .37), (s, .27, .52), .014, .013, fr); beam((s, .27, .52), (s, .305, .8), .013, .011, fr); beam((s, -.17, .37), (s, .13, .37), .014, .014, fr, n=4)
    L = row * step
    box((L, .07, .05), (0, .03, .335), fr, bev=.012)
    for i in range(row + 1):   # arms
        x = (i - row / 2) * step
        beam((x, .1, .335), (x, .13, .6), .013, .013, fr); beam((x, -.09, .335), (x, -.14, .6), .013, .013, fr)
        carve(pad(.055, .36, .035, 4, lambda a, b, c, p: (p[0] * (1 - .15 * b), p[1], p[2] + .008 * b)), .1, [M(NAVY)], loc=(x, -.01, .615), res=9)
    for s in (-1, 1):   # feet
        x = s * (L / 2 - .3 + .0); beam((x, .03, .33), (x, .03, .07), .026, .03, fr, n=8); stack([(.0, .07, .5, .02, fr), (.02, .07, .5, .02, fr), (.05, .045, .3, .015, fr)], (x, 0, .012)); [cyl(.022, .014, (x, y, .007), M(NAVY), n=8) for y in (-.21, .21)]; [cyl(.007, .008, (x + a, y, .038), M(NAVY), n=6) for a in (0,) for y in (-.19, .19)]
