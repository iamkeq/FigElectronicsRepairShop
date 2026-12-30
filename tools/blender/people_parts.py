"""Builds parts.glb: heads, hair, hats, glasses, beards and extras for the customer creator (scripts/world/customer_creator.gd).
Everything for the head sits with the head bone at its origin, sized for the tallest model; chest pieces do the same with the chest bone.
blender --background --factory-startup --python tools/blender/people_parts.py -- <assets/people> <output folder>"""
import bpy, bmesh, math, sys, os, random
from math import sin, cos, pi, radians, sqrt, acos, degrees
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import head
from head import material
PEOPLE, OUT = sys.argv[sys.argv.index('--') + 1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(7)
# Colour names the creator repaints. Two tones each for hair and hats, so big shapes don't look flat.
SKIN, SHADE, LIP, IRIS, FRECKLE = 'cd9a27c', 'cb98863', 'cb8605c', 'c6b4a2f', 'cb97a55'
HAIR, HAIR2, HAT, HAT2, TRIM, FRAME, LENS, EXTRA, EXTRA2 = 'c4a3222', 'c3b281b', 'cc94f3f', 'c9a3c30', 'cf0ece2', 'c2a2a2e', 'c20242c', 'c3f7f8f', 'c2f6270'
LO, TOP, W, F, BACK, EZ, MZ, BZ, EX = .0334, .3204, .118, .110, .120, .1755, .0824, .1984, .0385
CZ, HH = (LO + TOP) / 2, (TOP - LO) / 2
BRIM = .222   # hats start here; hair under a hat stays below it or close to the skull
made = []


class Part:
    def __init__(s, name): s.name, s.v, s.f, s.m = name, [], [], []
    def verts(s, vs): n = len(s.v); s.v += [Vector(v) for v in vs]; return n
    def face(s, idx, m): s.f.append(list(idx)); s.m.append(m)
    def mesh(s, me, mats, mx=Matrix()):
        n = s.verts([mx @ v.co for v in me.vertices])
        for p in me.polygons: s.face([n + i for i in p.vertices], mats[p.material_index] if isinstance(mats, list) else mats)
    def ball(s, at, r, m, sub=1, scale=(1, 1, 1), turn=None):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1); me = bpy.data.meshes.new('b'); bm.to_mesh(me); bm.free()
        t = turn or (random.random() * 6, random.random() * 6, 0)
        s.mesh(me, m, Matrix.Translation(at) @ Matrix.Diagonal((r * scale[0], r * scale[1], r * scale[2], 1)) @ Matrix.Rotation(t[0], 4, 'X') @ Matrix.Rotation(t[1], 4, 'Z'))
    def box(s, size, at, m, rot=(0, 0, 0)):
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bmesh.ops.scale(bm, vec=size, verts=bm.verts)
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(size) * .22, segments=1, affect='EDGES'); me = bpy.data.meshes.new('b'); bm.to_mesh(me); bm.free()
        r = Matrix.Rotation(radians(rot[2]), 4, 'Z') @ Matrix.Rotation(radians(rot[1]), 4, 'Y') @ Matrix.Rotation(radians(rot[0]), 4, 'X')
        s.mesh(me, m, Matrix.Translation(at) @ r)
    def tube(s, pts, rad, m, sides=6, flat=1.0):
        """Rope through points; rad is a number or one per point."""
        pts = [Vector(p) for p in pts]; rs = rad if isinstance(rad, (list, tuple)) else [rad] * len(pts); last = None
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); a = d.cross(Vector((0, 1, 0)) if abs(d.y) < .9 else Vector((1, 0, 0))).normalized(); b = d.cross(a)
            n = s.verts([p + (a * cos(k * 2 * pi / sides) + b * sin(k * 2 * pi / sides) * flat) * rs[i] for k in range(sides)])
            if last is not None: [s.face((last + k, last + (k + 1) % sides, n + (k + 1) % sides, n + k), m) for k in range(sides)]
            else: s.face(range(n, n + sides), m)
            last = n
        s.face(range(last, last + sides), m)
    def grid(s, rows, m, loop=False):
        ns = [s.verts(r) for r in rows]; c = len(rows[0])
        for i in range(len(rows) - 1):
            for j in range(c if loop else c - 1):
                q = (ns[i] + j, ns[i] + (j + 1) % c, ns[i + 1] + (j + 1) % c, ns[i + 1] + j); s.face(q, m(i, j) if callable(m) else m)
    def done(s):
        me = bpy.data.meshes.new(s.name); me.from_pydata([tuple(v) for v in s.v], [], s.f); names = list(dict.fromkeys(s.m))
        for n in names: me.materials.append(material(n))
        me.polygons.foreach_set('material_index', [names.index(x) for x in s.m])
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0002); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=.0002)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        me.validate(); me.shade_flat(); o = bpy.data.objects.new(s.name, me); bpy.context.scene.collection.objects.link(o); made.append(o)


# ------------------------------------------------------------------ heads
base = lambda **k: head.shape(LO, TOP, W, F, BACK, EZ, MZ, BZ, EX * k.pop('gap', 1), iris=IRIS, **k)
HEADS = {
    'plain': base(),
    'square': base(jaw=.13, chin=.017, chin_w=.040, brow=1.35, ridge=.013, nose_w=.016),
    'round': base(jaw=.24, full=.07, cheek=.016, nose=.030, nose_w=.017, chin=.008, brow=.9),
    'heart': base(jaw=.42, cheek=.016, chin=.012, chin_w=.018, nose=.028, nose_w=.012, tip_w=.007, eye=1.10, lip=1.25, brow=.8, tilt=.002, ridge=.006),
    'broad': base(jaw=.22, full=.03, nose=.030, nose_w=.021, tip=.017, tip_w=.011, lip=1.45, cheek=.013, gap=1.05),
    'beak': base(jaw=.34, nose=.050, nose_w=.0125, nose_len=.030, chin=.018, cheek=.013, brow=1.15, tilt=-.0025, gap=.95),
    'soft': base(jaw=.31, full=.03, nose=.024, nose_w=.013, tip=.009, eye=1.13, lip=1.1, brow=.75, chin=.009, ridge=.005, gap=1.03),
    'aged': base(jaw=.26, nose=.040, nose_w=.017, tip=.014, lines=.0075, cheek=.014, lip=.8, eye=.94, brow=1.3, tilt=-.003, ridge=.012),
}


def sphere(w, th):
    r = sqrt(max(0, 1 - w * w)); return Vector((sin(th) * r, -cos(th) * r, w))


FACE = {n: head.surface(s) for n, s in HEADS.items()}
for n, s in HEADS.items():
    for stubble in (False, True):
        p = Part('head_' + n + ('_stubble' if stubble else ''))
        for o in head.build(s, material(SKIN), material(SHADE), material(LIP), material(HAIR), stubble):
            p.mesh(o.data, [m.name for m in o.data.materials]); bpy.data.objects.remove(o)
        p.done()
    p = Part('freckles_' + n); f = FACE[n]
    for i in range(18):
        x = (-1 if i % 2 else 1) * (.018 + .052 * random.random()); z = EZ - .024 - .026 * random.random(); w = (z - CZ) / HH
        th = math.asin(max(-1, min(1, x / (W * sqrt(1 - w * w))))); c = f(sphere(w, th)); a = f(sphere(w + .02, th)) - c; b = f(sphere(w, th + .02)) - c
        nn = a.cross(b).normalized(); nn = nn if nn.y < 0 else -nn; a.normalize(); b.normalize(); q = p.verts([c + nn * .0022 + (a * u + b * v) * .0021 for u, v in ((1, 0), (0, 1), (-1, 0), (0, -1))]); p.face(range(q, q + 4), FRECKLE)
    p.done()


def table(rows):
    def look(d):
        d = abs(d)
        for (a, va), (b, vb) in zip(rows, rows[1:]):
            if d <= b: return va + (vb - va) * (d - a) / (b - a)
        return rows[-1][1]
    return look


# ------------------------------------------------------------------ beards, cut to fit each face
def facial(name, top, bottom, thick, ths, long=None, rows=5):
    for n, f in FACE.items():
        p = Part(name + '_' + n); out = []
        for i in range(-1, rows + 1):
            t = min(1, max(0, i / (rows - 1))); row = []
            for d in ths:
                a, b = top(d), bottom(d); z = a + (b - a) * t; w = max(-.985, (z - CZ) / HH); th = radians(d); c = f(sphere(w, th))
                e = Vector((sin(th), -cos(th), min(0, w) * .8)).normalized() * ((thick(d) if 0 <= i < rows else -.006) + (.004 if (i + int(d)) % 2 and 0 < i < rows - 1 else 0))
                q = c + e
                if long: q.z -= long(d) * t * t; q.y -= long(d) * .15 * t
                row.append(q)
            out.append(row)
        for r in out:   # close the two ends
            for k, j in ((0, 1), (-1, -2)): r[k] = r[k] + Vector((-.004 if r[k].x > 0 else .004, .004, 0))
        p.grid(out, lambda i, j: HAIR if (i + j) % 3 else HAIR2); p.done()


SIDE = [-96, -86, -74, -60, -46, -34, -24, -14, 0, 14, 24, 34, 46, 60, 74, 86, 96]
under = lambda d: LO - .02
full_top = table([(0, MZ - .013), (14, MZ - .012), (24, MZ + .004), (34, MZ + .026), (60, MZ + .040), (80, EZ - .005), (96, EZ + .008)])
facial('beard_short', full_top, under, lambda d: .0075, SIDE)
facial('beard_full', full_top, under, lambda d: .015 - .006 * abs(d) / 96, SIDE, lambda d: .030 * max(0, cos(radians(d * 1.3))))
facial('beard_long', full_top, under, lambda d: .017 - .008 * abs(d) / 96, SIDE, lambda d: .085 * max(0, cos(radians(d * 1.6))) ** .7 if abs(d) < 56 else 0, 6)
facial('goatee', table([(0, MZ - .013), (14, MZ - .012), (20, MZ - .016), (30, MZ - .025)]), lambda d: LO - .02 + abs(d) * .0006, lambda d: .011, [-28, -20, -10, 0, 10, 20, 28], lambda d: .016 * cos(radians(d * 2)))
facial('chinstrap', table([(0, LO + .012), (30, LO + .022), (60, MZ + .010), (80, EZ - .020), (96, EZ + .008)]), lambda d: (LO - .02) if abs(d) < 60 else LO + .0009 * (abs(d) - 60), lambda d: .007, SIDE, None, 3)
MO = [-24, -16, -8, 0, 8, 16, 24]
facial('moustache', table([(0, MZ + .023), (10, MZ + .024), (24, MZ + .012)]), table([(0, MZ + .0095), (12, MZ + .008), (24, MZ + .003)]), lambda d: .010 - abs(d) * .0002, MO, None, 3)
facial('moustache_big', table([(0, MZ + .025), (12, MZ + .028), (24, MZ + .016), (34, MZ + .002)]), table([(0, MZ + .009), (14, MZ + .004), (24, MZ - .014), (34, MZ - .024)]), lambda d: .015 - abs(d) * .0002, [-34, -24, -14, -7, 0, 7, 14, 24, 34], None, 3)

# ------------------------------------------------------------------ hair
TH = [0, 14, 28, 40, 52, 62, 70, 78, 88, 98, 108, 120, 136, 156, 180]
TH = [-d for d in TH[1:-1][::-1]] + TH      # all the way round
HT = [24 * i for i in range(-7, 8)]         # the same for hats, in fewer and flatter facets


def skull(w_or_phi, th, off, hang=False):
    """Point over the skull: phi runs from the crown down; past the widest part hanging hair drops straight."""
    phi = w_or_phi
    w, r = (cos(phi), sin(phi)) if phi < pi / 2 else (-(phi - pi / 2), 1 if hang else sqrt(max(0, 1 - (phi - pi / 2) ** 2)))
    x, y = sin(th) * r, -cos(th) * r; b = BACK if y > 0 else F
    if w < 0 and not hang: x *= 1 - .30 * (-w) ** 1.5; y *= 1 + .3 * w if y > 0 else 1
    n = Vector((x / W, y / b, max(0, w) / HH)).normalized()
    return Vector((x * W, y * b, CZ + w * HH)) + n * off


def phi_at(z):
    w = (z - CZ) / HH; return acos(min(1, w)) if w > 0 else pi / 2 - w


def cap(p, edge, off, rings=6, hang=False, hat=False, tone=None, cut=None, ths=None, m=(HAIR, HAIR2), snug=True):
    """Shell from crown to edge(degrees). With hat=True everything above the brim is left out and the rest stays thin."""
    ths = ths or TH; rows = []; ph0 = phi_at(cut or BRIM + .012) if hat else 0
    for i in range(rings + 1):
        t = i / rings; row = []
        for d in ths:
            pe = max(phi_at(edge(d)), ph0 + .01); ph = ph0 + (pe - ph0) * t; o = off(d, t if not hat else ph / pe)
            if hat and snug: o = min(o, .011 + .05 * max(0, ph - phi_at(BRIM - .02)))
            row.append(skull(ph, radians(d), o, hang))
        rows.append(row)
    rows.append([skull(max(phi_at(edge(d)), ph0 + .01), radians(d), -.004, hang) for d in ths])
    p.grid(rows, tone or (lambda i, j: m[1] if (j * 7) % 5 == 1 or (j + i // 3) % 9 == 4 else m[0]), loop=ths is TH or ths is HT)


line = lambda front=.268, temple=.235, burn=.165, ear=.196, nape=.075: table([(0, front), (28, front - .004), (52, temple), (62, temple - .02), (70, burn), (78, burn + .004), (88, ear), (108, ear - .004), (120, .135), (136, nape + .015), (180, nape)])
wob = lambda d, t, a: a * (.5 + .5 * sin(d * .31 + t * 9)) * (1 if t > .02 else 0)
hairs = {}


def hair(fn): hairs[fn.__name__] = fn; return fn


def curls(p, edge, r, step, off, hat, seed=3, dmin=0):
    rnd = random.Random(seed); ph = 0.0
    while ph < pi * .95:
        ring = max(1, round(2 * pi * max(.05, sin(min(ph, pi / 2))) * W / step))
        for k in range(ring):
            d = (360 * (k + rnd.random() * .4) / ring + ph * 40) % 360 - 180; z = CZ + (cos(ph) if ph < pi / 2 else -(ph - pi / 2)) * HH
            if z < edge(d) + r * .35 or abs(d) < dmin or (hat and z > BRIM - r * .55): continue
            p.ball(skull(ph, radians(d), off, True), r * (.88 + .24 * rnd.random()), HAIR if rnd.random() < .7 else HAIR2)
        ph += step / HH * .82


@hair
def buzz(p, hat): cap(p, line(.262, .238), lambda d, t: .0095, 5, hat=hat)
@hair
def crop(p, hat): cap(p, line(.258), lambda d, t: .015 - .006 * t + wob(d, t, .006), hat=hat)
@hair
def side_part(p, hat):
    cap(p, line(.262, .232), lambda d, t: (.020 + .014 * max(0, sin(radians(d + 20)))) * (1 - .45 * t) + (0 if abs(d + 34) > 9 or t < .2 else -.010), hat=hat)
    if not hat: p.tube([skull(phi_at(.285), radians(-34), .014), skull(phi_at(.268), radians(-8), .022), skull(phi_at(.258), radians(24), .020), skull(phi_at(.240), radians(52), .012)], [.010, .017, .015, .006], HAIR, 5, .8)
@hair
def quiff(p, hat):
    cap(p, line(.266, .24), lambda d, t: (.012 + .034 * max(0, cos(radians(d))) ** .5 * max(0, sin(min(1, t * 1.05) * pi)) ** .8 + .012 * (1 - t)) if abs(d) < 90 else .014 - .006 * t + .01 * (1 - t), hat=hat)
@hair
def flat_top(p, hat):
    def off(d, t):
        ph = 1.2 * t; return .050 * max(0, 1 - t * 1.5) + .010 + .020 * max(0, sin(t * pi)) * (1 if t < .62 else .3)
    cap(p, line(.264, .24), off, 7, hat=hat)
@hair
def undercut(p, hat):
    cap(p, line(.262, .238), lambda d, t: .0095, 5, hat=hat)
    if not hat: cap(p, table([(0, .262), (40, .262), (70, .258), (110, .256), (180, .230)]), lambda d, t: .024 + .020 * max(0, cos(radians(d - 25))) - .012 * t + wob(d, t, .004), 5)
@hair
def receding(p, hat): cap(p, table([(0, .318), (30, .316), (45, .285), (58, .245), (62, .215), (70, .165), (78, .168), (88, .196), (108, .192), (120, .135), (136, .09), (180, .075)]), lambda d, t: .002 + .010 * min(1, t * 1.4) if abs(d) > 40 else .003, 6, hat=hat)
@hair
def horseshoe(p, hat): cap(p, line(.21, .21), lambda d, t: .012 - .004 * t, 3, hat=True, cut=.232, ths=[d for d in range(62, 299, 12)], tone=None)
@hair
def pixie(p, hat):
    cap(p, table([(0, .232), (20, .222), (40, .214), (54, .205), (62, .19), (70, .150), (78, .150), (88, .175), (108, .172), (120, .125), (150, .07), (180, .06)]), lambda d, t: .022 - .010 * t + wob(d, t, .008), hat=hat)
@hair
def bob(p, hat):
    cap(p, table([(0, .262), (28, .254), (44, .225), (56, .165), (66, .075), (90, .055), (180, .050)]), lambda d, t: .022 + .010 * t - (.012 if abs(d) < 45 else 0) * t, 7, True, hat)
@hair
def bob_fringe(p, hat):
    cap(p, table([(0, .222), (28, .222), (44, .219), (52, .20), (60, .085), (66, .062), (90, .050), (180, .045)]), lambda d, t: .022 + .008 * t - (.006 if abs(d) < 50 else 0), 7, True, hat)
@hair
def long_straight(p, hat):
    cap(p, table([(0, .264), (28, .256), (44, .23), (56, .17), (66, .085), (84, .02), (104, -.06), (130, -.13), (180, -.15)]), lambda d, t: .020 + .006 * t - (.010 if abs(d) < 45 else 0) * t + max(0, t - .55) * .06 * (abs(d) > 110), 9, True, hat)
@hair
def long_wavy(p, hat):
    cap(p, table([(0, .262), (28, .25), (44, .22), (56, .15), (66, .06), (84, .0), (104, -.06), (130, -.115), (180, -.125)]), lambda d, t: .024 + .010 * t + .012 * sin(t * 17 + d * .05) * (t > .35) - (.012 if abs(d) < 45 else 0) * t + max(0, t - .55) * .05 * (abs(d) > 110), 11, True, hat)
def tied(p, hat, front=.266): cap(p, table([(0, front), (28, front - .006), (52, .236), (62, .218), (70, .185), (78, .182), (88, .196), (108, .192), (120, .14), (136, .105), (180, .095)]), lambda d, t: .011 - .003 * t, 6, hat=hat)
@hair
def ponytail(p, hat):
    tied(p, hat); z = .175 if hat else .225; y = BACK + .012 if hat else BACK * .93
    p.tube([(0, y - .01, z), (0, y + .022, z + .006)], .021, TRIM, 7); p.tube([(0, y + .015, z + .004), (0, y + .058, z - .015), (0, y + .062, z - .085), (0, y + .040, z - .175), (0, y + .028, z - .225)], [.018, .034, .036, .026, .006], HAIR, 7)
@hair
def top_knot(p, hat):
    tied(p, hat)
    if hat: p.ball((0, BACK + .018, .150), .034, HAIR, 1)
    else: p.tube([(0, .02, .322), (0, .025, .338)], .022, TRIM, 7); p.ball((0, .028, .358), .040, HAIR, 1, (1, 1, .8)); p.ball((.012, .024, .372), .026, HAIR2, 1)
@hair
def low_bun(p, hat): tied(p, hat); p.ball((0, BACK + .022, .118), .044, HAIR, 1, (1.1, .85, .95)); p.ball((.012, BACK + .036, .125), .032, HAIR2, 1)
@hair
def puffs(p, hat):
    tied(p, hat); z = .150 if hat else .275; x = .105 if hat else .092; y = .070 if hat else .035
    for s in (-1, 1):
        p.ball((s * x, y, z), .020, TRIM, 1)
        for k in range(8): a = k * .9; p.ball((s * (x + .034) + .020 * cos(a), y + .008 + .020 * sin(a), z + (.004 if hat else .024) + .018 * cos(a * 1.7)), .025, HAIR if k % 3 else HAIR2)
@hair
def braids(p, hat):
    tied(p, hat)
    for s in (-1, 1):
        pts = [(s * (.088 + .018 * sin(t * 1.4)), .085 + .012 * t, .135 - .030 * i) for i, t in ((i, i / 3) for i in range(9))]
        for i, q in enumerate(pts): p.ball(q, .0215 - .0007 * i, HAIR if i % 2 else HAIR2, 1, (1, .95, 1.05), (0, 0))
        p.ball((pts[-1][0], pts[-1][1], pts[-1][2] - .020), .013, TRIM); p.ball((pts[-1][0], pts[-1][1], pts[-1][2] - .038), .016, HAIR, 1, (.8, .8, 1.5))
@hair
def afro(p, hat):
    e = line(.258, .225, .155, .165, .085); cap(p, e, lambda d, t: .024, 5, hat=hat); curls(p, e, .040, .058, .030, hat)
@hair
def short_curls(p, hat):
    e = line(.258, .232, .170, .190, .085); cap(p, e, lambda d, t: .009, 5, hat=hat); curls(p, e, .023, .036, .011, hat, 5)
@hair
def long_curls(p, hat):
    e = table([(0, .256), (28, .246), (46, .215), (58, .14), (68, .04), (90, -.01), (180, -.03)]); cap(p, e, lambda d, t: .012, 7, True, hat); curls(p, e, .031, .046, .022, hat, 9)
@hair
def locs(p, hat):
    cap(p, line(.262, .236), lambda d, t: .011 + wob(d, t, .004), hat=hat)
    for r, (z0, ln) in enumerate(((.262, .20), (.215, .19), (.165, .16))):
        for k in range(15):
            d = 62 + (298 - 62) * (k + .5 * (r % 2)) / 14.5; dd = abs(d if d <= 180 else d - 360)
            if hat and z0 > BRIM: continue
            a = skull(phi_at(z0), radians(d), .010, True); b = skull(phi_at(z0 - .05), radians(d), .020, True); e = Vector((b.x * 1.02, b.y * 1.02, z0 - .05 - ln * (.45 if dd < 80 else .62 + .38 * (dd / 180)))); p.tube([a, b, e], [.0105, .0125, .008], HAIR if (k + r) % 3 else HAIR2, 5)
@hair
def cornrows(p, hat):
    cap(p, line(.264, .238), lambda d, t: .0095, 5, hat=hat, m=(HAIR2, HAIR2))
    for x in (-.075, -.05, -.025, 0, .025, .05, .075):
        pts = []
        for i in range(12):
            a = -1.05 + i * .235; y = sin(a); z = cos(a); r = sqrt(max(.05, 1 - (x / W) ** 2)); q = Vector((x * (1 - .35 * max(0, a - .6) / 1.5), y * r * (BACK if y > 0 else F), CZ + z * r * HH)); q += (q - Vector((0, 0, CZ))).normalized() * .007
            if not (hat and q.z > BRIM + .004): pts.append(q)
        if hat: pts = [q for q in pts if q.y > 0]
        if len(pts) > 1: p.tube(pts, [.0105 if i % 2 else .008 for i in range(len(pts))], HAIR, 5); e = pts[-1]; p.tube([e, e + Vector((0, .012, -.035)), e + Vector((0, .012, -.075))], [.009, .009, .004], HAIR, 5)
@hair
def mohawk(p, hat):
    cap(p, line(.262, .238), lambda d, t: .0095, 5, hat=hat, m=(HAIR2, HAIR2))
    if not hat:
        for i in range(8): a = -.85 + i * .27; c = Vector((0, sin(a) * (BACK if a > 0 else F), CZ + cos(a) * HH)); n = Vector((0, sin(a), cos(a))); p.tube([c - n * .01, c + n * .035, c + n * (.075 - .004 * abs(i - 3) ** 1.5)], [.024, .020, .004], HAIR, 5)
@hair
def shaggy(p, hat):
    cap(p, table([(0, .236), (20, .226), (40, .222), (52, .20), (62, .15), (70, .12), (90, .105), (120, .08), (180, .045)]), lambda d, t: .026 - .004 * t + wob(d, t, .013), 7, True, hat, tone=lambda i, j: HAIR if (i // 3 + j) % 3 else HAIR2)
for n, fn in hairs.items():
    for h in (False, True): p = Part('hair_' + n + ('_hat' if h else '')); fn(p, h); p.done()


# ------------------------------------------------------------------ hats
def brim(p, z, out, m, thick=.007, inner=.010, ths=None, drop=lambda d: 0):
    ths = ths or HT; a = lambda o, dz: [skull(phi_at(z), radians(d), o(d)) * 1 + Vector((0, 0, dz(d))) for d in ths]
    i, o = (lambda d: inner), out; r = [a(i, lambda d: thick / 2), a(o, lambda d: thick / 2 + drop(d)), a(o, lambda d: -thick / 2 + drop(d)), a(i, lambda d: -thick / 2)]
    for row, dz in zip(r, (thick / 2, thick / 2, -thick / 2, -thick / 2)):
        for q, d in zip(row, ths): q.z = z + dz + (drop(d) if row in (r[1], r[2]) else 0)
    p.grid(r + [r[0]], m, loop=ths is TH or ths is HT)


flat = lambda z: (lambda d: z)
crown = lambda p, z, off, rings=4, m=(HAT, HAT): cap(p, flat(z), lambda d, t: off(d, t) + .003, rings, m=m, ths=HT)
wrap = lambda p, z, off, cut, m: cap(p, flat(z), lambda d, t: off + .003, 1, cut=cut, hat=True, m=(m, m), ths=HT, snug=False)
FRONT = [-66, -56, -42, -28, -14, 0, 14, 28, 42, 56, 66]
bill = lambda d: .012 + .085 * max(0, cos(radians(d * 1.32))) ** .55
p = Part('hat_beanie'); crown(p, BRIM + .02, lambda d, t: .020 + .012 * (1 - t), m=(HAT, HAT)); wrap(p, BRIM, .027, .262, HAT2); p.done()
p = Part('hat_pompom'); crown(p, BRIM + .02, lambda d, t: .020 + .014 * (1 - t), m=(HAT, HAT)); wrap(p, BRIM, .027, .262, TRIM); [p.ball((.012 * cos(k * 1.6), .012 * sin(k * 1.6), .376 + .008 * (k % 2)), .026, TRIM) for k in range(4)]; p.done()
p = Part('hat_cap'); crown(p, BRIM, lambda d, t: .018 + .010 * (1 - t) + .008 * max(0, cos(radians(d))) * sin(t * pi)); brim(p, BRIM + .004, bill, HAT2, ths=FRONT, drop=lambda d: -.010 - .012 * (abs(d) / 66) ** 2); p.ball((0, .003, .352), .009, HAT2); p.done()
p = Part('hat_cap_back'); crown(p, BRIM, lambda d, t: .018 + .010 * (1 - t)); brim(p, BRIM - .008, lambda d: bill(abs(d) - 180), HAT2, ths=[180 + d for d in FRONT], drop=lambda d: -.020); p.ball((0, .003, .352), .009, HAT2); p.done()
p = Part('hat_bucket'); crown(p, BRIM + .012, lambda d, t: .022 + .020 * max(0, sin(t * pi)) + .006, m=(HAT, HAT)); brim(p, BRIM + .010, lambda d: .062, HAT2, drop=lambda d: -.026, inner=.014); p.done()
p = Part('hat_sun'); crown(p, BRIM + .004, lambda d, t: .020 + .016 * sin(t * pi)); wrap(p, BRIM, .030, .25, TRIM); brim(p, BRIM + .002, lambda d: .118 + .006 * sin(d * .12), HAT, drop=lambda d: -.010 + .004 * sin(d * .07)); p.done()
p = Part('hat_fedora'); crown(p, BRIM + .004, lambda d, t: .026 + .030 * sin(min(1, t * 1.1) * pi) - (.030 if t < .12 else 0)); wrap(p, BRIM, .034, .252, TRIM); brim(p, BRIM + .002, lambda d: .056, HAT, drop=lambda d: .010 * (abs(sin(radians(d))) ** 2) - .006); p.done()
p = Part('hat_beret'); crown(p, BRIM + .008, lambda d, t: .016 + (.034 + .022 * sin(radians(d))) * max(0, sin(t * pi)) ** .8); wrap(p, BRIM + .002, .019, .240, HAT2); p.box((.006, .006, .022), (0, 0, .348), HAT2); p.done()
p = Part('hat_headwrap'); cap(p, table([(0, .246), (40, .238), (80, .205), (110, .16), (140, .12), (180, .10)]), lambda d, t: .020 + .006 * sin(t * 22), 9, tone=lambda i, j: HAT if i % 3 else HAT2); p.ball((0, -.050, .322), .042, HAT, 1, (1.2, .8, .8)); p.ball((.022, -.060, .330), .028, HAT2); p.done()
p = Part('band_head'); cap(p, table([(0, .238), (60, .232), (100, .222), (180, .205)]), lambda d, t: .024, 1, hat=True, cut=.256, m=(HAT, HAT), snug=False); p.done()
p = Part('band_hair')   # a hair band over the top
p.tube([(x := W * 1.12 * cos(a), .010, .170 + (.176) * sin(a)) for a in [pi * i / 12 for i in range(13)]], .0085, HAT, 6, 1.5); p.done()
p = Part('phones_head')
p.tube([(W * 1.20 * cos(a), .008, .165 + .190 * sin(a)) for a in [pi * i / 12 for i in range(13)]], .010, HAT2, 6, 1.5)
for s in (-1, 1): p.tube([(s * .122, .010, .160), (s * .150, .010, .160)], [.040, .036], HAT, 9); p.tube([(s * .114, .010, .160), (s * .124, .010, .160)], .041, FRAME, 9)
p.done()


# ------------------------------------------------------------------ glasses
def glasses(name, outline, rim=.0045, lens=False, bridge=.004):
    p = Part('glasses_' + name); y = -.1345
    for s in (-1, 1):
        o = [(s * EX + s * x, y + .28 * max(0, abs(x + EX) - .045) ** 1.35, EZ - .001 + z) for x, z in outline]; i = [(s * EX + s * x * (1 - rim / .024), q[1], EZ - .001 + z * (1 - rim / .020)) for (x, z), q in zip(outline, o)]
        n = len(o); rows = [[(a, b + d, c) for a, b, c in r] for r, d in ((i, 0), (o, 0), (o, .006), (i, .006), (i, 0))]; p.grid(rows, FRAME, True)
        if lens: k = p.verts([(a, b + .003, c) for a, b, c in i]); p.face(range(k, k + n), LENS)
        ox = max(abs(a[0]) for a in o); p.box((.012, .006, .007), (s * (ox + .003), y + .012, EZ + .006), FRAME, (0, 0, s * 28)); p.tube([(s * (ox + .006), y + .014, EZ + .006), (s * .108, -.055, EZ + .004), (s * .1225, .012, EZ - .002)], .0032, FRAME, 4)
    p.tube([(-EX + .021, y + .002, EZ + .004), (0, y - .003, EZ + .009), (EX - .021, y + .002, EZ + .004)], bridge, FRAME, 5); p.done()


poly = lambda pts: pts
oval = lambda a, b, n=12, sq=1.0: [(a * math.copysign(abs(cos(t)) ** sq, cos(t)), b * math.copysign(abs(sin(t)) ** sq, sin(t))) for t in [2 * pi * i / n + pi / n for i in range(n)]]
glasses('round', oval(.0255, .0255)); glasses('square', oval(.0275, .0195, 12, .45)); glasses('big', oval(.029, .026, 12, .6), .0055)
cat = [(.030, .017), (.012, .017), (-.012, .014), (-.024, .009), (-.024, -.006), (-.014, -.018), (.010, -.019), (.023, -.009)]; glasses('cat', cat, .0055)
glasses('slim', oval(.0265, .0135, 10, .5), .0032); glasses('sun', oval(.028, .021, 12, .55), .005, True); avi = [(.026, .015), (-.018, .017), (-.025, .008), (-.019, -.016), (-.004, -.026), (.012, -.023), (.026, -.006)]; glasses('aviator', avi, .003, True)
p = Part('earrings'); [p.ball((s * .1215, .006, EZ - .050), .0075, TRIM) for s in (-1, 1)]; p.done()
p = Part('hoops'); [p.tube([(s * .1215, .006 + .015 * cos(a), EZ - .058 + .015 * sin(a)) for a in [2 * pi * i / 10 for i in range(11)]], .0026, TRIM, 4) for s in (-1, 1)]; p.done()

# ------------------------------------------------------------------ chest pieces, fitted to every outfit
CHEST = {}
MODELS = ['Customer_angler', 'Customer_dad', 'Customer_denim', 'Customer_grandma', 'Customer_grandpa', 'Customer_hoodie', 'Customer_office', 'Customer_runner', 'Customer_student', 'Customer_sundress', 'Worker_cashier_m', 'Worker_handyman_m', 'Worker_keeper_f', 'Worker_stocker_m']
for who in MODELS:
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(PEOPLE, who + '.glb')); new = [o for o in bpy.data.objects if o not in old]
    arm = next(o for o in new if o.type == 'ARMATURE'); c = arm.data.bones['chest'].head_local.copy(); hb = arm.data.bones['head'].head_local.copy(); body = next(o for o in new if o.name.startswith('person_body'))
    names = {g.index: g.name for g in body.vertex_groups}; arms = {v.index for v in body.data.vertices if any(names[g.group].split('.')[0] in ('upper_arm', 'forearm', 'lower_arm', 'hand') and g.weight > .6 for g in v.groups)}
    tree = BVHTree.FromPolygons([v.co - c for v in body.data.vertices], [p.vertices[:] for p in body.data.polygons if not arms & set(p.vertices)]); h = hb.z - c.z; k = h / .2536
    def front(x, z, off): q = tree.ray_cast(Vector((x, -1, z)), Vector((0, 1, 0)))[0]; return Vector((x, (q.y if q else -.05) - off, z))
    def rear(x, z, off): q = tree.ray_cast(Vector((x, 1, z)), Vector((0, -1, 0)))[0]; return Vector((x, (q.y if q else .05) + off, z))
    def above(x, y, off): q = tree.ray_cast(Vector((x, y, 1)), Vector((0, 0, -1)))[0]; return Vector((x, y, (q.z if q else h - .04) + off))
    short = who.replace('Customer_', '').replace('Worker_', '')
    # Scarf: a loose ring that clears the collar, with one tail lying on the chest.
    p = Part('scarf_' + short); ring = []
    for i in range(15): a = 2 * pi * i / 14; ring.append(Vector((sin(a) * .083 * k, -cos(a) * .080 * k + .006, h - .022 * k + .010 * cos(a * 2) + (.012 if cos(a) < 0 else -.006))))
    p.tube(ring, [.030 * k + .003 * (i % 2) for i in range(15)], EXTRA, 7)
    tail = [front(.030 + .004 * i, h - .055 * k - .036 * i, .017) for i in range(6)]; tail[0].y = min(tail[0].y, ring[0].y - .012)
    for i in range(1, 6): tail[i].y = min(tail[i].y, tail[i - 1].y + .01)
    for i in range(5): p.tube([tail[i], tail[i + 1]], [.026, .027], EXTRA if i % 2 else EXTRA2, 6, .42)
    p.done()
    # Headphones resting round the neck.
    p = Part('phones_' + short); z = h - .010 * k
    p.tube([(sin(a) * .092 * k, .022 - cos(a) * .080 * k, z + .010) for a in [radians(75 + 210 * i / 10) for i in range(11)]], .009, EXTRA2, 6)
    for s in (-1, 1): q = front(s * .062 * k, z - .045 * k, 0); y = min(q.y, -.062 * k); p.tube([(s * .062 * k, y - .002, z - .030), (s * .060 * k, y - .030, z - .024)], [.034, .030], EXTRA, 9); p.tube([(s * .0625 * k, y + .006, z - .031), (s * .062 * k, y - .002, z - .030)], .036, FRAME, 9); p.tube([(s * .089 * k, .001, z + .008), (s * .066 * k, y - .012, z - .018)], .008, EXTRA2, 5)
    p.done()
    if short not in ('student', 'office', 'keeper_f'):
        p = Part('backpack_' + short); y = max(rear(0, z0, 0).y for z0 in (.12, .05, -.03, -.09))
        p.box((.230 * k, .095, .30), (0, y + .048, .010), EXTRA); p.box((.165 * k, .045, .13), (0, y + .110, -.060), EXTRA2); p.box((.234 * k, .100, .022), (0, y + .048, .110), EXTRA2); p.box((.05, .012, .018), (0, y + .100, .112), TRIM); p.tube([(-.025, y + .04, .155), (0, y + .04, .180), (.025, y + .04, .155)], .006, EXTRA2, 5)
        for s in (-1, 1):
            x = s * .084 * k; pts = [front(x, zz, .008) for zz in (-.12, -.07, -.02, .03, .08, .12)] + [above(x, yy, .009) for yy in (-.045, -.01, .03)] + [rear(x, h - .10 * k, .004)]
            pts[0] = Vector((x * 1.25, pts[0].y + .035, -.125)); a = Vector((.016, 0, 0)); rows = [[q - a, q + a] for q in pts]; p.grid(rows, EXTRA2); p.grid([[r[0] + Vector((0, .006, -.002)), r[1] + Vector((0, .006, -.002))] for r in rows], EXTRA2)
        p.done()
    if short in ('dad', 'cashier_m', 'runner', 'hoodie', 'sundress'):
        star = [(cos(pi / 2 + i * pi / 5) * (1 if i % 2 == 0 else .45), sin(pi / 2 + i * pi / 5) * (1 if i % 2 == 0 else .45)) for i in range(10)]
        heart = [(0, .45), (.45, .85), (.95, .60), (.95, .15), (0, -.95), (-.95, .15), (-.95, .60), (-.45, .85)]; bolt = [(.25, 1), (-.65, -.12), (-.08, -.12), (-.28, -1), (.65, .2), (.08, .2)]
        ringp = [(cos(i * pi / 8), sin(i * pi / 8)) for i in range(16)]; hill = [(-1, -.6), (-.35, .55), (0, .05), (.4, .75), (1, -.6)]
        for n, pts in (('star', star), ('heart', heart), ('bolt', bolt), ('dot', ringp), ('hills', hill)):
            if short == 'sundress' and n in ('hills', 'bolt'): continue
            p = Part('print_%s_%s' % (n, short)); size = .042 if short != 'sundress' else .022; cx, zc = (0, .055) if short not in ('sundress',) else (0, .075)
            bm = bmesh.new(); vs = [bm.verts.new((a * size + cx, 0, b * size + zc)) for a, b in pts]; bm.faces.new(vs); bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=3, use_grid_fill=True); bmesh.ops.triangulate(bm, faces=bm.faces[:])
            for v in bm.verts: v.co = front(v.co.x, v.co.z, .0035)
            me = bpy.data.meshes.new('p'); bm.to_mesh(me); bm.free(); p.mesh(me, TRIM); p.done()
    for o in new: bpy.data.objects.remove(o)

for o in bpy.context.scene.objects: o.select_set(o in made)
os.makedirs(OUT, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'parts.glb'), export_format='GLB', use_selection=True, export_yup=True, export_animations=False)
print('PARTS', len(made), sum(len(o.data.polygons) for o in made), 'most', sorted(((len(o.data.polygons), o.name) for o in made), reverse=True)[:6])
