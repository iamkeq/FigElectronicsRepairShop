"""The harbor seen from the second shop. Run by places.py inside the 'street' part.
A boardwalk at y -3.8 to -7.2, a cobbled lane to y -11.4, then the quay and open water."""
rs = random.Random(9); wood = ['c79a66', 'bd8f5b', 'd1a672']; stone = M('cdbfa6'); navy = M(NAVY); white = M(WHITE); rope = M('d9bd8c')
box((60, 3.42, .1), (4, -5.5, -.09), M('6f5238'), bev=0)
for i in range(150): box((.385, 3.4, .05), (-26 + i * .4, -5.5, -.025), M(wood[rs.choice((0, 0, 1, 2))]), bev=.008)   # boards
box((60, .24, .2), (4, -7.3, -.09), M('9b8a72'), bev=.03)
box((60, 4.3, .1), (4, -9.4, -.19), M('8f8878'), bev=0)
for i in range(86):   # cobbles, in staggered rows
    for j in range(6): box((.66, .66, .05), (-26 + i * .7 + (j % 2) * .35, -7.8 - j * .7, -.135), M(['a8a08e', 'b5ad9a', '9a927f', 'aea58f'][rs.randrange(4)]), bev=.03)
for i in range(38): box((1.56, .62, .34), (-26 + i * 1.6, -11.75, -.1), M(['d9ccb4', 'cdbfa6', 'c4b59a'][rs.randrange(3)]), bev=.035)   # quay edge
box((60, .3, 2.2), (4, -12.0, -1.2), M('8d8069'), bev=0)
# Water: big uneven planes, so it catches the light like cut glass
def sea(x0, x1, y0, y1, nx, ny, z, mats, amp):
    me = bpy.data.meshes.new('sea'); vs = [(x0 + (x1 - x0) * i / nx + rs.uniform(-.3, .3) * (x1 - x0) / nx, y0 + (y1 - y0) * j / ny + rs.uniform(-.3, .3) * abs(y1 - y0) / ny, z + rs.uniform(-amp, amp)) for j in range(ny + 1) for i in range(nx + 1)]
    fs = []; ids = []
    for j in range(ny):
        for i in range(nx): a = j * (nx + 1) + i; b, c, d = a + 1, a + nx + 2, a + nx + 1; fs += [(a, d, b), (b, d, c)]; ids += [rs.choice((0, 0, 1, 2)), rs.choice((0, 1, 1, 2))]
    me.from_pydata(vs, [], fs); [me.materials.append(m) for m in mats]; me.polygons.foreach_set('material_index', ids); return fin(me, (0, 0, 0), (0, 0, 0), None)
sea(-70, 80, -11.9, -90, 60, 34, -1.0, [M('2f7fae', 'gloss'), M('3b90bf', 'gloss'), M('2670a0', 'gloss')], .1)
for k in range(60): x, y = rs.uniform(-40, 46), rs.uniform(-15, -60); box((rs.uniform(.5, 1.6), .06, .02), (x, y, -.86), M('d3ecf7'), bev=0)   # glints


def bollard(x):
    with grp((x, -11.75, .06)): stack([(0, .34, .34, .1, navy), (.06, .34, .34, .1, navy), (.08, .22, .22, .065, navy), (.36, .22, .22, .065, navy), (.4, .36, .36, .1, navy), (.5, .36, .36, .1, navy), (.55, .2, .2, .06, navy)]); [torus(.15, .028, (0, 0, .14 + k * .055), rope) for k in range(3)]


def sailboat(x, y, turn, hull, stripe, s=1.0, sails=True):
    with grp((x, y, -.95), (0, 0, turn), s):
        me = bpy.data.meshes.new('h'); L = [(-2.3, .62), (-1.2, .82), (.4, .8), (1.7, .46), (2.6, .02)]; vs = []
        for px, w in L: up = .82 + max(0, px) * .1; vs += [(px, -w, up), (px, -w * .62, 0), (px, w * .62, 0), (px, w, up)]
        fs = [f for k in range(4) for f in ((k * 4, k * 4 + 1, k * 4 + 5, k * 4 + 4), (k * 4 + 1, k * 4 + 2, k * 4 + 6, k * 4 + 5), (k * 4 + 2, k * 4 + 3, k * 4 + 7, k * 4 + 6))] + [(0, 3, 2, 1), (16, 17, 18, 19)]
        me.from_pydata(vs, [], fs); bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), M(hull, 'gloss'))
        me = bpy.data.meshes.new('d'); me.from_pydata([(px, s_ * w * .96, .8 + max(0, px) * .1) for px, w in L for s_ in (-1, 1)], [], [(k * 2, k * 2 + 1, k * 2 + 3, k * 2 + 2)[::-1] for k in range(4)]); fin(me, (0, 0, 0), (0, 0, 0), M('d1a672'))
        for s_ in (-1, 1): pipe([Vector((px, s_ * (w + .012), .66 + max(0, px) * .1)) for px, w in L], .045, M(stripe), 5); pipe([Vector((px, s_ * w * .94, 1.12 + max(0, px) * .1)) for px, w in L], .014, M(CHROME, 'metal'), 5); [beam((px, s_ * w * .94, .8), (px, s_ * w * .94, 1.12 + max(0, px) * .1), .014, .012, M(CHROME, 'metal'), 5) for px, w in L[:4]]
        stack([(.78, 1.7, .95, .12, white), (1.18, 1.5, .8, .12, white), (1.2, 1.4, .7, .1, M(stripe))], (-.35, 0, 0)); [gem(.34, .17, .01, (-.75 + k * .42, s_ * .445, 1.0), M('5f8bb8', 'gloss'), rot=(0, 0, 0 if s_ < 0 else 180), cut=.05) for k in range(3) for s_ in (-1, 1)]
        beam((.55, 0, .8), (.55, 0, 7.2), .06, .035, white, 8); beam((.5, 0, 1.75), (-2.1, 0, 1.7), .04, .035, white, 6)
        [beam(a, (.55, 0, 7.1), .008, .008, M('8d949e', 'metal'), 4) for a in ((2.55, 0, 1.05), (-2.25, 0, .9), (.4, .78, .85), (.4, -.78, .85))]
        if sails:
            for pts, c in (([(.46, .03, 1.85), (-2.0, .03, 1.82), (-1.35, .16, 3.4), (.46, .03, 6.9)], WHITE), ([(2.45, 0, 1.2), (.66, .1, 1.5), (.62, 0, 6.2)], stripe)): quad(pts, M(c)); quad(pts, M(c), True)
            for z in (2.9, 4.0, 5.1): beam((.46, .05, z), (.46 - (6.9 - z) * .44, .1, z - .1), .012, .012, M(stripe), 4)
        else: stack([(1.72, 2.4, .22, .08, M(stripe)), (1.98, 2.3, .16, .06, M(stripe))], (-.8, 0, 0))


def trawler(x, y, turn):   # a fishing boat with a wheelhouse and nets
    with grp((x, y, -.95), (0, 0, turn)):
        for z, k, c in ((0, .8, 'b0382c'), (.45, 1.0, '2f6fb0')):
            slab_xz([(-3.1 * k, z), (2.6 * k, z), (3.5 * (k if z else .9), z + (.5 if not z else 1.15)), (-3.2, z + (.5 if not z else .65))], -1.15 * k, 1.15 * k, M(c, 'gloss'), .08)
        pipe([Vector(p) for p in ((-3.2, -1.17, 1.05), (1.2, -1.17, 1.2), (3.45, 0, 1.62), (1.2, 1.17, 1.2), (-3.2, 1.17, 1.05))], .06, white, 6); box((5.0, 2.1, .06), (-.6, 0, 1.0), M('bd8f5b'), bev=0)
        stack([(1.0, 1.6, 1.5, .1, white), (2.5, 1.5, 1.4, .1, white), (2.52, 1.9, 1.75, .12, M('e2574c')), (2.66, 1.9, 1.75, .12, M('e2574c'))], (.7, 0, 0)); [gem(.5, .5, .02, (.7 + a, s_ * .74, 2.0), M('6f9cc8', 'gloss'), rot=(0, 0, 0 if s_ < 0 else 180), cut=.05, rim=navy) for a in (-.36, .32) for s_ in (-1, 1)]; [gem(.5, .5, .02, (1.5, b, 2.0), M('6f9cc8', 'gloss'), rot=(0, 0, 90), cut=.05, rim=navy) for b in (-.34, .34)]
        cyl(.14, .7, (.3, 0, 3.0), navy, n=10); cyl(.15, .14, (.3, 0, 3.2), M(ACC), n=10); beam((-1.6, 0, 1.0), (-1.6, 0, 4.4), .07, .05, M(ACC), 8); beam((-1.6, 0, 3.9), (-3.4, 0, 3.1), .05, .04, M(ACC), 6); beam((-1.6, 0, 4.3), (.7, 0, 2.7), .01, .01, navy, 4); beam((-3.35, 0, 3.1), (-3.2, 0, 1.4), .01, .01, navy, 4)
        carve(pad(1.2, 1.3, .7, 2.6), .1, [M('3f8f78'), M('55a88f')], lambda c, n: int(n.z > .5), loc=(-2.4, 0, 1.3), res=7, seed=3, rough=.06); [torus(.19, .06, (-2.7 + k * .9, -1.24, .8), M(['ff8a3d', WHITE][k % 2]), rot=(90, 0, 0)) for k in range(6)]


def cottage(x, y, w, h, c, roof, seed):   # gabled harbor house, facing the shop
    with grp((x, y, 0), (0, 0, 180)):
        wall_ = M(c); d = 5; box((w, d, h), (0, d / 2, h / 2), wall_, bev=.04); slab_xz([(-w / 2, h), (w / 2, h), (0, h + w * .5)], .01, d, wall_, 0)
        for s_ in (-1, 1): a, b = Vector((0, 0, h + w * .5 + .06)), Vector((s_ * (w / 2 + .3), 0, h - .28)); me = bpy.data.meshes.new('r'); me.from_pydata([(a.x, -.35, a.z), (b.x, -.35, b.z), (b.x, d + .2, b.z), (a.x, d + .2, a.z), (a.x, -.35, a.z + .2), (b.x, -.35, b.z + .16), (b.x, d + .2, b.z + .16), (a.x, d + .2, a.z + .2)], [], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3)] if s_ > 0 else [(3, 2, 1, 0), (4, 5, 6, 7), (1, 5, 4, 0), (2, 6, 5, 1), (3, 7, 6, 2)]); fin(me, (0, 0, 0), (0, 0, 0), M(roof))
        n = 3 if w > 5 else 2
        for f in range(int((h - .4) / 2.2)):
            for k in range(n):
                q = (k - (n - 1) / 2) * w / n
                if f == 0 and k == seed % n: gem(1.0, 2.0, .06, (q, 0, 1.05), M(['2f6fb0', 'e2574c', '2f7d6b'][seed % 3]), cut=.05, rim=white); continue
                gem(1.0, 1.2, .06, (q, 0, 1.45 + f * 2.2), M(['6f9cc8', '5f8bb8'][(seed + k + f) % 2], 'gloss'), cut=.03, rim=white); box((.05, .09, 1.1), (q, 0, 1.45 + f * 2.2), white, bev=0); box((1.0, .09, .05), (q, 0, 1.5 + f * 2.2), white, bev=0)
        cyl(.4, .06, (0, -.02, h + w * .17), M('6f9cc8', 'gloss'), rot=(90, 0, 0), n=10); torus(.42, .06, (0, -.05, h + w * .17), white, rot=(90, 0, 0)); stack([(h + w * .18, .5, .5, .03, M('b5654a')), (h + w * .56, .5, .5, .03, M('b5654a')), (h + w * .57, .62, .62, .04, white), (h + w * .61, .62, .62, .04, white)], (w * .27, 2.4, 0))


# Far shore: green hills, colored houses, a lighthouse
for x, y, r, h, c in ((-46, -92, 26, 13, '7fae86'), (-14, -98, 30, 10, '8fbb93'), (24, -96, 28, 15, '7fae86'), (58, -90, 24, 11, '8fbb93')): carve(lambda u, v, w_, r=r, h=h: (lambda p: (p.x * r, p.y * 8, p.z * h))(Vector((u, v, w_)).normalized()), .04, [M(c), M('a3c9a2')], lambda q, n: int(n.z > .8), loc=(x, y, -1), res=8, sym=False, seed=int(x), rough=.6)
box((64, 9, 1.6), (-2, -58, -.6), M('cdbfa6'), bev=.1)
for i, (w, h, c, r) in enumerate(((5.6, 5.2, 'e8765f', '5b6478'), (4.8, 7.2, 'f2d27a', 'b5503f'), (5.8, 5.4, '7fb6d6', '4a5570'), (4.6, 7.0, 'f4f0e4', 'b5503f'), (5.4, 5.0, '8ecb9b', '5b6478'), (4.9, 7.4, 'f0a5a0', '4a5570'), (5.6, 5.2, 'f2d27a', '5b6478'), (4.7, 7.1, '6f9fc4', 'b5503f'), (5.5, 5.3, 'f4f0e4', '4a5570'), (4.9, 7.0, 'e8765f', '5b6478'))): cottage(-28 + i * 5.7, -55, w, h, c, r, i)
with grp((14.5, -33, -1.2)):   # lighthouse on its rocks
    carve(pad(8, 6, 3.4, 2.4), .05, [M('8d95a3'), M('a9b1bd')], lambda c, n: int(n.z > .6), loc=(0, 0, .3), res=8, seed=6, sym=False, rough=.35)
    for k in range(5): r0, r1 = 1.35 - k * .13, 1.22 - k * .13; cyl(r0, 1.5, (0, 0, 2.3 + k * 1.5), M('e2473c') if k % 2 else white, r2=r1, n=16, bev=0)
    cyl(1.05, .16, (0, 0, 9.15), navy, n=16); [beam((cos(a) * .98, sin(a) * .98, 9.2), (cos(a) * .98, sin(a) * .98, 9.75), .025, .025, white, 4) for a in [k * pi / 6 for k in range(12)]]; torus(.98, .035, (0, 0, 9.75), white)
    cyl(.52, 1.1, (0, 0, 9.8), M('fff1cc', 'emit', 1.3), n=10, bev=0); [beam((cos(a) * .56, sin(a) * .56, 9.2), (cos(a) * .56, sin(a) * .56, 10.4), .03, .03, navy, 4) for a in [k * pi / 4 for k in range(8)]]; cyl(.78, .7, (0, 0, 10.7), M('e2473c'), r2=.08, n=16, bev=0); ball(.12, (0, 0, 11.1), M(ACC), sub=1)
    gem(.6, 1.2, .05, (0, 1.32, 2.4), M(BLUE), rot=(0, 0, 180), cut=.1, rim=white)
with grp((-22, -40, -1)):   # container ship and a crane
    slab_xz([(-11, 0), (11, 0), (13.5, 3.2), (-12, 3.2)], -2.6, 2.6, M('b0382c', 'gloss'), .1); slab_xz([(-12, 3.2), (13.5, 3.2), (14, 4.2), (-12.2, 4.2)], -2.7, 2.7, M('2b3a5c', 'gloss'), .1)
    for i in range(6): [box((2.6, 2.4, 1.25), (-5.2 + i * 2.75, 1.3, 4.9 + k * 1.3), M(['e2574c', '2f8fae', ACC, '4fae8b', BLUE, 'f0f3f7'][(i * 2 + k * 3) % 6]), bev=.03) for k in range(2 + (i * 7) % 3)]
    stack([(4.2, 2.6, 4.6, .1, white), (9.4, 2.6, 4.6, .1, white), (9.5, 3.4, 5.4, .1, white), (9.7, 3.4, 5.4, .1, white)], (-9.6, 0, 0)); box((.1, 4.0, .6), (-8.26, 0, 8.6), M('5f8bb8', 'gloss'), bev=0); cyl(.5, 1.8, (-10.3, 0, 10.5), M(BLUE), n=12)

# The jetty and the boats beside it
for i in range(34): box((1.9, .3, .07), (5.4, -12.3 - i * .33, -.12), M(wood[rs.randrange(3)]), bev=.008)
for y in (-12.6, -15.4, -18.2, -21.0, -23.2):
    for s in (-1, 1): cyl(.11, 2.6, (5.4 + s * 1.0, y, -.5), M('6f5238'), n=8); torus(.12, .03, (5.4 + s * 1.0, y, .45), rope); cyl(.12, .05, (5.4 + s * 1.0, y, .82), white, n=8)
sailboat(2.6, -15.4, 92, WHITE, BLUE); sailboat(8.3, -17.0, 88, '2b3a5c', 'e2574c', 1.05, False); sailboat(-5.5, -25, 168, 'e2574c', 'e2574c', 1.2); sailboat(17, -26, 12, WHITE, '2f8f7a', 1.1); sailboat(-15, -34, 176, WHITE, ACC, 1.2); trawler(-3.6, -14.0, 176); trawler(13.2, -14.1, 4)
for x in (-9.2, -6.6, -1.0, .9, 10.4, 16.2): bollard(x)
# Railing between the bollards, with life rings
for a, b in ((-24, -10), (-.4, .4), (7.2, 9.8), (17, 28)):
    n = max(1, round((b - a) / 1.6))
    for k in range(n + 1): cyl(.035, 1.0, (a + (b - a) * k / n, -11.55, .5), white, n=8); ball(.055, (a + (b - a) * k / n, -11.55, 1.03), M(ACC), sub=1)
    [beam((a, -11.55, z), (b, -11.55, z), .02, .02, white, 6) for z in (.42, .72, .98)]
for x in (8.4, 20):
    with grp((x, -11.45, .66), (0, 0, 180)): torus(.25, .07, (0, 0, 0), M('ff6a3d'), rot=(90, 0, 0)); [box((.13, .16, .13), (cos(a) * .25, 0, sin(a) * .25), white, rot=(0, -math.degrees(a), 0), bev=.01) for a in (.785, 2.356, 3.927, 5.498)]
# Fish stall on the lane
with grp((-7.6, -10.0, -.13), (0, 0, 180)):
    stack([(0, 2.5, .95, .04, M('2f6fb0')), (.8, 2.5, .95, .04, M('2f6fb0')), (.82, 2.64, 1.08, .05, white), (.88, 2.64, 1.08, .05, white)]); [gem(.72, .56, .02, (-.8 + k * .8, -.475, .42), white, cut=.03) for k in range(3)]; letters('FRESH FISH', .24, (0, -.5, .42), M(BLUE), rot=(90, 0, 0)); box((2.4, .8, .1), (0, -.05, .93), M('dff1fa'), rot=(10, 0, 0), bev=.02)
    for k in range(9): x = -1.0 + k * .25; carve(pad(.13, .42, .07, 2.2), .12, [M(['8fb4cf', 'f0907a', 'c9d6df'][k % 3], 'gloss')], loc=(x, -.05, 1.0), rot=(10, 0, 8), res=5); quad([(x + .02, .13, 1.05), (x + .1, .26, 1.07), (x - .06, .26, 1.07)], M(['8fb4cf', 'f0907a', 'c9d6df'][k % 3], 'gloss'))
    [beam((s * 1.22, y, .8), (s * 1.22, y, 2.3), .03, .03, white, 6) for s in (-1, 1) for y in (-.45, .45)]
    for k in range(9): a = -1.4 + k * .311; c = M(BLUE) if k % 2 == 0 else white; [quad([(a, -.95, 2.15), (a + .311, -.95, 2.15), (a + .311, 0, 2.62), (a, 0, 2.62)], c, f) for f in (0, 1)]; [quad([(a, .6, 2.3), (a + .311, .6, 2.3), (a + .311, 0, 2.62), (a, 0, 2.62)], c, f) for f in (0, 1)]; quad([(a, -.95, 2.15), (a, -.95, 1.97), (a + .155, -.95, 1.9), (a + .311, -.95, 1.97), (a + .311, -.95, 2.15)], c)
    [stack([(0, .5, .36, .03, M('d1a672')), (.26, .54, .4, .03, M('d1a672'))], (1.75 + (k % 2) * .1, -.1 + k * .02, k * .27)) for k in range(3)]
# Lobster pots, rope coils, a cart of crates, an anchor in front of the window
for x, y, z in ((-1.9, -10.9, -.13), (-1.35, -11.0, -.13), (-1.65, -10.95, .23), (12.0, -10.8, -.13), (12.6, -10.9, -.13)):
    with grp((x, y, z)): box((.5, .34, .03), (0, 0, .02), M('9b6d42'), bev=.004); [pipe([Vector((q, cos(a) * .165, .03 + sin(a) * .28)) for a in [pi * k / 6 for k in range(7)]], .013, M('9b6d42'), 5) for q in (-.24, -.08, .08, .24)]; [beam((-.24, cos(a) * .165, .03 + sin(a) * .28), (.24, cos(a) * .165, .03 + sin(a) * .28), .008, .008, M('3f8f78'), 4) for a in [pi * k / 7 for k in range(1, 7)]]
for x, y in ((1.5, -11.1), (-6.0, -11.0)): [torus(.27 - k * .03, .045, (x, y, -.08 + k * .07), rope) for k in range(3)]
with grp((3.9, -6.5, 0), (0, 0, 24)):   # old anchor as a monument
    stack([(0, 1.3, .8, .08, stone), (.26, 1.2, .7, .08, stone), (.3, 1.05, .55, .06, stone), (.36, 1.05, .55, .06, stone)]); i_ = M('35507a', 'metal'); beam((0, 0, .5), (0, .04, 1.75), .06, .05, i_, 8); torus(.13, .03, (0, .05, 1.88), i_, rot=(90, 0, 0)); beam((-.4, .04, 1.52), (.4, .04, 1.52), .035, .035, i_, 6); pipe([Vector((sin(a) * .62, 0, 1.05 - cos(a) * .62)) for a in [radians(-75 + k * 15) for k in range(11)]], .06, i_, 8); [quad([(s * .72, 0, 1.08), (s * .44, 0, .98), (s * .62, 0, .68)], i_, f) for s in (-1, 1) for f in (0, 1)]
for x in (-4.6, 5.9, 11.8, -12, 17.5): lamp_post(x, -6.9)
for k, (x, y) in enumerate(((-6.2, -6.5), (8.6, -6.5), (-14, -6.5), (14.4, -6.5))): tree(x, y, 2.4, .9, k + 3)
with grp((10.9, -6.6, 0), (0, 0, 180)):   # bench looking at the water
    for x in (-.62, .62): pipe([Vector(p) for p in ((x, .2, 0), (x, .2, .42), (x, -.2, .44), (x, -.32, .86))], .026, navy, 6); beam((x, -.2, .44), (x, -.26, 0), .026, .026, navy, 6)
    for k in range(4): block(1.6, .09, .04, 'b9804f', (0, .17 - k * .115, .44), cut=.01)
    for k in range(3): box((1.6, .035, .09), (0, -.225 - k * .04, .57 + k * .115), M('b9804f'), rot=(18, 0, 0), bev=.01)
with grp((-9.6, -8.6, -.13)): car('van', '2f8fae', ACC)
with grp((13.5, -8.7, -.13), (0, 0, 180)): car('hatch', 'f2d27a')
def gull(x, y, z, a, s=1.0, fly=True):
    with grp((x, y, z), (0, 0, a), s):
        carve(pad(.42, .17, .17, 2.1), .2, [white], loc=(0, 0, 0), res=5); ball(.075, (.22, 0, .07), white, sub=2); beam((.27, 0, .06), (.37, 0, .04), .02, .006, M('ff9f2e'), 5); [ball(.012, (.26, q, .09), M(INK), sub=1) for q in (-.06, .06)]
        if fly: [[quad([(.1, s_ * .06, .03), (-.1, s_ * .06, .03), (-.12, s_ * .38, .2), (.06, s_ * .38, .22)], M('c3ccd9'), f), quad([(.06, s_ * .38, .22), (-.12, s_ * .38, .2), (-.16, s_ * .72, .1)], M('5b6478'), f)] for s_ in (-1, 1) for f in (0, 1)]
        else: [beam((0, q, -.07), (.01, q, -.2), .008, .008, M('ff9f2e'), 4) for q in (-.04, .04)]; [quad([(.1, s_ * .088, .05), (-.24, s_ * .05, .02), (-.05, s_ * .092, -.05)], M('c3ccd9'), f) for s_ in (-1, 1) for f in (0, 1)]
for a in ((1.8, -14, 3.0, 20), (-2.6, -17, 4.2, -30), (6.4, -20, 5.0, 160), (9.6, -15, 3.8, 200), (-8, -20, 4.6, 10)): gull(*a, 1.2)
gull(-1.0, -11.75, .8, 70, 1.0, False); gull(10.4, -11.75, .8, 120, 1.0, False); gull(6.4, -15.4, 1.05, 30, 1.0, False)
