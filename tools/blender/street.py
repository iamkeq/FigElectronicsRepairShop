"""The street seen through the shop windows, in style B. Run by store.py inside the 'street' part.
The pavement outside the shop is at z 0, y -3.8 to -7.2; the road runs to y -14 and the shops across it stand at y -17."""


def letters(t, size, loc, mat, **k):
    """Text with only as many corners as its size on screen needs."""
    o = text(t, size, loc, mat, **k); o.data.resolution_u = 3 if size > .3 else 1
    if size < .15: o.data.extrude = 0
    return o


def quad(pts, m, flip=False):
    me = bpy.data.meshes.new('q'); me.from_pydata([tuple(p) for p in pts], [], [tuple(range(len(pts)))[::-1] if flip else tuple(range(len(pts)))]); return fin(me, (0, 0, 0), (0, 0, 0), m)


def slab_xz(pts, y0, y1, m, bev=.04):
    """Side outline (x, z) pushed from y0 to y1, with planed edges."""
    me = bpy.data.meshes.new('e'); bm = bmesh.new(); a = [bm.verts.new((x, y0, z)) for x, z in pts]; b = [bm.verts.new((x, y1, z)) for x, z in pts]; n = len(pts)
    bm.faces.new(a); bm.faces.new(b[::-1]); [bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n])) for k in range(n)]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); return fin(me, (0, 0, 0), (0, 0, 0), m, bev, angle=42)


def inset(c, f, m, out=.008, lift=None):
    """A pane set into the four-cornered face c (counter-clockwise from outside), shrunk by f metres."""
    c = [Vector(p) for p in c]; nrm = (c[1] - c[0]).cross(c[3] - c[0]).normalized(); mid = sum(c, Vector()) / 4; r = []
    for i in range(4):
        u = (c[(i + 1) % 4] - c[i]).normalized(); v = (c[(i - 1) % 4] - c[i]).normalized(); r.append(c[i] + (u + v) * f + nrm * out)
    return quad(r, m)


# ------------------------------------------------------------------ vehicles, nose along +x, wheels on z 0
def wheel(x, s, r=.33, w=.22):
    y = s * .77
    cyl(r, w, (x, y, r), M('1b1f29', 'rubber'), rot=(90, 0, 0), n=16, bev=.03); q = y + s * w * .5
    cyl(r * .68, .02, (x, q, r), M(STEEL, 'metal'), rot=(90, 0, 0), n=14, bev=.004); cyl(r * .5, .024, (x, q, r), M('5b6478', 'metal'), rot=(90, 0, 0), n=10, bev=0)
    for k in range(5): a = k * 1.2566; box((.07, .03, r * .56), (x + sin(a) * r * .33, q + s * .004, r + cos(a) * r * .33), M(CHROME, 'metal'), rot=(0, math.degrees(a), 0), bev=.006)
    cyl(r * .17, .036, (x, q + s * .006, r), M(CHROME, 'metal'), rot=(90, 0, 0), n=8, bev=.004)


def car(kind, c, c2=None):
    van = kind == 'van'; hatch = kind == 'hatch'; body = M(c, 'gloss'); dark = M(NAVY); L = 2.05 if not hatch else 1.8; wx = 1.3 if not hatch else 1.13; W = .84; gls = M('2c4568', 'gloss'); R = .4
    arch = lambda cx: [(cx + R * cos(a), .33 + R * sin(a)) for a in [pi * k / 6 for k in range(7)]]
    nose = [(L - .06, .28), (L, .42), (L, .68), (L - .1, .8), (L - .5, .9), (.95 if not hatch else .85, .97)]
    if van: nose = [(L - .04, .28), (L, .42), (L, .82), (L - .12, .98), (L - .42, 1.08), (1.1, 1.12)]
    tail = [(-L + (.45 if kind == 'car' else .02), .97 if not van else 1.12), (-L + .04, .92 if not van else 1.12), (-L, .8), (-L, .42), (-L + .06, .28)]
    low = [(-wx - R, .26)] + arch(-wx)[::-1] + [(-wx + R, .24), (wx - R, .24)] + arch(wx)[::-1] + [(wx + R, .26)]
    slab_xz(low + nose + tail, -W, W, body, .05)
    box((2 * wx - 2 * R - .04, 2 * W + .03, .09), (0, 0, .28), dark, bev=.02); box((2 * wx, 1.3, .3), (0, 0, .42), M('10141c'), bev=0)
    for x in (-wx, wx): box((.9, 1.36, .5), (x, 0, .45), M('10141c'), bev=0)
    # Cabin: painted shell with glass set into every face
    zb = .955 if not van else 1.1
    b0, b1, t0, t1, zt = {'car': (-1.4, 1.0, -.86, .28, 1.45), 'hatch': (-1.7, .9, -1.45, .2, 1.52), 'van': (-2.03, 1.22, -1.98, .72, 2.05)}[kind]; wt = .62 if not van else .74; wb = W - .03
    B0 = [Vector(p) for p in ((b0, -wb, zb), (b1, -wb, zb), (b1, wb, zb), (b0, wb, zb))]; T0 = [Vector(p) for p in ((t0, -wt, zt), (t1, -wt, zt), (t1, wt, zt), (t0, wt, zt))]
    me = bpy.data.meshes.new('cab'); me.from_pydata([tuple(v) for v in B0 + T0], [], [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]); fin(me, (0, 0, 0), (0, 0, 0), body, .045, angle=20)
    inset((B0[1], B0[2], T0[2], T0[1]), .06, gls, .006)
    if not van: inset((B0[3], B0[0], T0[0], T0[3]), .07, gls, .006)
    else: [inset((Vector((b0, s * .02 + (0 if s > 0 else -.68), 1.5)), Vector((b0, s * .02 + (.68 if s > 0 else 0), 1.5)), Vector((b0 + .03, s * .02 + (.64 if s > 0 else 0), 1.98)), Vector((b0 + .03, s * .02 + (0 if s > 0 else -.64), 1.98)))[::-1], .04, gls, .02) for s in (-1, 1)]
    for s in (-1, 1):
        lo = lambda f: B0[0 if s < 0 else 3].lerp(B0[1 if s < 0 else 2], f); hi = lambda f: T0[0 if s < 0 else 3].lerp(T0[1 if s < 0 else 2], f)
        cuts = {'car': ((.14, .1, .52, .47), (.55, .53, .9, .93)), 'hatch': ((.05, .04, .3, .27), (.33, .3, .62, .6), (.65, .64, .92, .93)), 'van': ((.7, .74, .93, .95),)}[kind]
        for a, a2, b, b2 in cuts: q = (lo(a), lo(b), hi(b2), hi(a2)); inset(q if s < 0 else (q[1], q[0], q[3], q[2]), .035, gls, .007)
        y = s * (W + .001)
        for x in ({'car': (.62, -.28, -.98), 'hatch': (.62, -.3, -.95), 'van': (.95, .1)}[kind]): box((.012, .012, .52 if not van else .7), (x, y, .66 if not van else .74), dark, bev=0)   # door gaps
        for x in ({'car': (-.12, -.82), 'hatch': (-.14,), 'van': (.24,)}[kind]): box((.16, .03, .03), (x, s * (W + .012), .82 if not van else .98), M(CHROME, 'metal'), bev=.008)
        stack([(0, .1, .09, .02, body), (.04, .13, .13, .03, body), (.13, .12, .12, .03, body)], (b1 - .26, s * (W + .07), zb + .02)); box((3.2 if not hatch else 2.9, .016, .035), (0, s * (W + .004), .55), M(c2 or DEEP) if c2 else dark, bev=.004)
        # lamps, front and back
        gx = L + .004
        with grp((gx, s * .58, .66 if not van else .7), (0, 0, 90)): gem(.36, .15, .02, (0, 0, 0), M('fff4d6', 'emit', .95), cut=.035, rim=M(CHROME, 'metal'))
        with grp((gx - .01, s * .66, .4), (0, 0, 90)): gem(.16, .06, .012, (0, 0, 0), M('ffb347', 'emit', .7), cut=.012, rim=dark)
        with grp((-gx, s * .62, .7 if not van else .85), (0, 0, -90)): gem(.26 if not van else .16, .15 if not van else .34, .02, (0, 0, 0), M('e0382f', 'emit', .75), cut=.03, rim=M('8c1f1a'))
        wheel(-wx, s); wheel(wx, s)
        for x in (-wx, wx): pts = arch(x); pipe([Vector((px + (px - x) * .02, s * (W + .004), pz)) for px, pz in pts], .02, dark, 5)
    with grp((L + .004, 0, .58), (0, 0, 90)): gem(.62, .15, .016, (0, 0, .06), M('10141c'), cut=.03, rim=M(CHROME, 'metal')); [box((.54, .01, .012), (0, -.018, .02 + k * .036), M('8d949e', 'metal'), bev=0) for k in range(3)]; gem(.34, .09, .01, (0, -.02, -.14), M(WHITE), cut=.01); letters('FIG 24', .062, (0, -.031, -.14), M('174a9f'), rot=(90, 0, 0))
    with grp((-L - .004, 0, .56), (0, 0, -90)): gem(.34, .09, .01, (0, -.02, 0), M(WHITE), cut=.01); letters('FIG 24', .062, (0, -.031, 0), M('174a9f'), rot=(90, 0, 0))
    for x, s in ((L - .03, 1), (-L + .03, -1)): box((.14, 2 * W + .03, .13), (x, 0, .37), dark, bev=.035)
    for y in (-.3, .12): beam((b1 - .02, y, zb + .02), (b1 - .16, y + .32, zb + .12), .009, .006, dark, 4)
    if kind == 'car' and c2: stack([(0, .5, .2, .03, M(NAVY)), (.02, .46, .17, .03, M('fff1c4', 'emit', .8)), (.13, .4, .12, .02, M('fff1c4', 'emit', .8))], (-.28, 0, zt), rot=(0, 0, 90)); [letters('TAXI', .1, (-.28 + s * .086, 0, zt + .068), M(NAVY), rot=(90 - 11, 0, s * 90)) for s in (-1, 1)]
    if kind == 'hatch': [pipe([Vector(p) for p in ((-1.25, s * .5, zt), (-1.2, s * .5, zt + .07), (-.1, s * .5, zt + .07), (0, s * .5, zt))], .014, M(CHROME, 'metal'), 5) for s in (-1, 1)]
    if van:
        for s in (-1, 1):   # delivery sign on the side
            with grp((-.72, s * (wb - .035), 1.56), (5.5 if s < 0 else 5.5, 0, 0 if s < 0 else 180)): gem(1.75, .52, .012, (0, 0, 0), M(c2 or BLUE), cut=.05, rim=M(ACC)); letters('FAST PARCEL', .2, (.1, -.016, .02), M(WHITE), rot=(90, 0, 0), ex=.004); bolt(.3, (-.72, -.014, 0), M(ACC), .012)
        [box((2.3, .04, .03), (-.75, y, zt + .01), M('c3cad4', 'metal'), bev=.006) for y in (-.45, 0, .45)]


# ------------------------------------------------------------------ trees
def tree(x, y, h=2.5, r=1.0, seed=0, z=0.0):
    rng = random.Random(seed * 7 + 3); bark = M('7a5a44')
    with grp((x, y, z)):
        for s in (-1, 1): box((1.1, .06, .02), (0, s * .52, .01), M('5b6478', 'metal'), bev=.004); box((.06, 1.1, .02), (s * .52, 0, .01), M('5b6478', 'metal'), bev=.004)
        box((1.0, 1.0, .012), (0, 0, .004), M('4a3a30'), bev=0); [box((1.0, .022, .02), (0, -.44 + k * .11, .012), M('5b6478', 'metal'), bev=0) for k in range(9) if k != 4]
        lean = Vector((rng.uniform(-.1, .1), rng.uniform(-.1, .1), 0)); fork = lean + Vector((0, 0, h * .72))
        stack([(0, .34, .32, .09, bark), (.12, .24, .23, .06, bark), (h * .4, .18, .18, .05, bark), (h * .74, .16, .15, .045, bark)], (lean.x * .5, lean.y * .5, 0))
        blobs = [(0, 0, h + r * .42, r * 1.0)] + [(cos(a) * r * .62, sin(a) * r * .62, h + rng.uniform(-.12, .22) * r, r * rng.uniform(.6, .74)) for a in [k * 1.2566 + seed for k in range(5)]] + [(rng.uniform(-.2, .2), rng.uniform(-.2, .2), h + r * 1.05, r * .62)]
        for k in range(1, 5): bx, by, bz, _ = blobs[k]; beam(fork - Vector((0, 0, .12)), (bx * .8, by * .8, bz), .062, .03, bark, 5)
        for k, (bx, by, bz, br) in enumerate(blobs):
            def leafy(u, v, w, br=br, k=k):
                p = Vector((u, v, w)).normalized(); n = noise.noise(p * 2.1 + Vector((k * 5.3 + seed, 1, 2))) * .26 + noise.noise(p * 5 + Vector((k, seed, 9))) * .12
                p = p * br * (1 + n); p.z *= .84; return p
            carve(leafy, .16, [M('4c9a4e'), M('66b85f'), M('3b8246')], lambda c, n: 1 if n.z > .55 else 2 if n.z < -.35 else 0, loc=(bx, by, bz), res=8, sym=False, seed=k + seed, rough=.03)


# ------------------------------------------------------------------ shops across the road; built facing -y, then turned round
def window(x, z, w, h, wall, trim, kind=0):
    fr = M(trim); gls = M(['6f9cc8', '7fabd4', '5f8bb8'][kind % 3], 'gloss')
    box((w, .05, h), (x, .02, z), gls, bev=0); quad([(x - w * .32, -.012, z - h * .3), (x - w * .14, -.012, z - h * .3), (x + w * .16, -.012, z + h * .42), (x - w * .02, -.012, z + h * .42)], M('a9cdea', 'gloss'))
    if kind % 4 == 1: [quad([(x + s * w * .48, -.006, z + h / 2), (x + s * w * .16, -.006, z + h / 2), (x + s * w * .34, -.006, z - h * .1), (x + s * w * .42, -.006, z - h / 2), (x + s * w * .48, -.006, z - h / 2)], M('f3e2c4'), s > 0) for s in (-1, 1)]
    if kind % 4 == 2: box((w * .96, .012, h * .4), (x, -.008, z + h * .29), M('eef1f5'), bev=0); [box((w * .96, .016, .012), (x, -.01, z + h * .12 + k * .07), M('c3ccd9'), bev=0) for k in range(5)]
    for s in (-1, 1): box((.09, .13, h + .1), (x + s * (w / 2 + .03), -.03, z), fr, bev=.014)
    box((w + .02, .07, .05), (x, -.02, z + .02), fr, bev=.008); box((.045, .06, h), (x, -.015, z), fr, bev=.006)
    stack([(0, w + .3, .2, .02, fr), (.05, w + .34, .24, .025, fr), (.09, w + .26, .17, .02, fr)], (x, -.04, z - h / 2 - .1)); stack([(0, w + .2, .14, .015, fr), (.1, w + .24, .18, .02, fr), (.16, w + .36, .26, .03, fr), (.2, w + .3, .2, .02, fr)], (x, -.03, z + h / 2 + .03)); stack([(0, .1, .12, .01, M(wall)), (.26, .17, .14, .015, M(wall))], (x, -.1, z + h / 2 + .02))
    if kind % 5 == 3:   # flower box
        stack([(0, w * .8, .2, .03, M('8a5a3c')), (.16, w * .92, .26, .035, M('8a5a3c'))], (x, -.24, z - h / 2 - .02)); [ball(.085, (x - w * .36 + k * w * .12, -.24 + (k % 2) * .07, z - h / 2 + .19), M(['5fae5c', 'ff6f91', '5fae5c', 'ffd54a'][k % 4]), sub=1) for k in range(7)]
    if kind % 7 == 4:   # air conditioner
        with grp((x, -.02, z - h / 2 + .22)): block(w * .62, .42, .36, 'dfe4ea', (0, -.16, -.16)); [box((w * .5, .01, .02), (0, -.375, -.1 + k * .05), M('8f9bab'), bev=0) for k in range(5)]; [bracket(q, -.17, .05, -.34, M('5b6478', 'metal'), .2, .015) for q in (-.2, .2)]


def goods_window(kind, x, w, z, rng):
    """What each shop shows in its window, big enough to read from across the road."""
    for lv in (0, 1):
        zz = z + lv * .72; stack([(zz - .05, w - .06, .4, .02, M('b98a5c')), (zz, w - .06, .4, .02, M('b98a5c'))], (x, .3, 0)) if lv else None; n = max(2, int(w / .42))
        for k in range(n):
            q = (x - w / 2 + w * (k + .5) / n, .28, zz); j = k + lv
            if kind == 'BAKERY':
                if j % 3 == 0: carve(pad(.34, .2, .17, 2.6), .2, [M('d9974e')], loc=(q[0], q[1], zz + .09), res=6, seed=k); [box((.012, .16, .02), (q[0] - .08 + i * .08, q[1], zz + .175), M('f6d9a0'), rot=(0, 0, 30), bev=0) for i in range(3)]
                elif j % 3 == 1: stack([(0, .3, .3, .09, M(WHITE)), (.02, .24, .24, .07, M('f3c1d0')), (.16, .24, .24, .07, M('f3c1d0')), (.17, .17, .17, .05, M(WHITE)), (.28, .17, .17, .05, M(WHITE))], q); ball(.04, (q[0], q[1], zz + .31), M('e0382f'), sub=1)
                else: [cyl(.09, .06, (q[0] - .06 + (i % 2) * .12, q[1], zz + .03 + (i // 2) * .06), M('b8743a'), n=9) for i in range(4)]
            elif kind == 'BOOKS':
                xx = q[0] - .17
                for i in range(6): bw = rng.uniform(.04, .075); bh = rng.uniform(.3, .46); box((bw - .006, .24, bh), (xx + bw / 2, q[1], zz + bh / 2), M(['c9503f', '2f6fb0', 'e0a030', '3f8a5c', '7a4f9a', 'f1ead8'][(i + j * 2) % 6]), bev=.006, rot=(0, 0 if i < 5 else -9, 0)); xx += bw
            elif kind == 'FLOWERS':
                stack([(0, .16, .16, .045, M(['5b7fa6', 'c9705a', 'd8dde4'][j % 3], 'metal')), (.24, .22, .22, .06, M(['5b7fa6', 'c9705a', 'd8dde4'][j % 3], 'metal'))], q)
                for i in range(7): a = i * 2.4; e = Vector(q) + Vector((cos(a) * .12, sin(a) * .09, .42 + (i % 3) * .07)); beam(Vector(q) + Vector((0, 0, .2)), e, .008, .006, M('4c9a4e'), 4); ball(.06, e, M([['ff6f91', 'ffd54a', 'b98cff'][j % 3], WHITE][i % 4 == 3]), sub=1)
            elif kind == 'MUSIC':
                if j % 2 == 0: carve(pad(.3, .09, .36, 2.3, lambda a, b, c, p: (p[0] * (1 - .32 * bell(c - .15, .22)) * (1 - .18 * max(0, c)), p[1], p[2])), .25, [M(['c9702f', 'b03a2f', '2b3142'][k % 3], 'gloss')], loc=(q[0], q[1], zz + .19), res=7, seed=k); cyl(.05, .1, (q[0], q[1], zz + .2), M(INK), rot=(90, 0, 0), n=10); box((.05, .03, .34), (q[0], q[1] - .03, zz + .48), M('5a3a28'), bev=.004); box((.08, .03, .1), (q[0], q[1] - .03, zz + .68 if not lv else zz + .66), M(INK), bev=.008)
                else: stack([(0, .32, .32, .09, M(CHROME, 'metal')), (.02, .32, .32, .09, M('c9403a', 'gloss')), (.2, .32, .32, .09, M('c9403a', 'gloss')), (.21, .33, .33, .09, M(CHROME, 'metal')), (.23, .33, .33, .09, M(WHITE))], q)
            elif kind == 'TOYS':
                if j % 3 == 0: t = M('b98a5c'); carve(pad(.2, .16, .24, 2.2), .25, [t], loc=(q[0], q[1], zz + .13), res=6); ball(.1, (q[0], q[1] - .01, zz + .31), t, sub=2); [ball(.036, (q[0] + s * .075, q[1], zz + .39), t, sub=1) for s in (-1, 1)]; ball(.04, (q[0], q[1] - .09, zz + .29), M('f0d9b5'), sub=1); [ball(.012, (q[0] + s * .035, q[1] - .1, zz + .34), M(INK), sub=1) for s in (-1, 1)]
                elif j % 3 == 1: [block(.14, .14, .14, ['e0382f', '2f6fb0', 'ffc22b', '5ad08a'][(i + k) % 4], (q[0] + [-.08, .08, 0][i], q[1], zz + [0, 0, .14][i])) for i in range(3)]
                else: stack([(0, .12, .12, .03, M('d8dde4')), (.08, .16, .16, .045, M(WHITE)), (.26, .14, .14, .04, M('e0382f')), (.4, .02, .02, .005, M('e0382f'))], q); [box((.02, .09, .1), (q[0] + s * .09, q[1], zz + .07), M('2f6fb0'), bev=.004, rot=(0, s * -14, 0)) for s in (-1, 1)]
            elif kind == 'CAFE':
                if lv: stack([(0, .1, .1, .028, M(WHITE)), (.12, .14, .14, .04, M(WHITE))], q); torus(.035, .01, (q[0] + .08, q[1], zz + .07), M(WHITE), rot=(90, 0, 0))
                else: stack([(0, .2, .2, .05, M('8a5a3c')), (.3, .16, .16, .045, M('8a5a3c')), (.31, .18, .18, .05, M(CHROME, 'metal')), (.36, .18, .18, .05, M(CHROME, 'metal'))], q)
            else:   # clothes
                c = ['e2574c', '2f6fb0', 'f0c75a', '4fae8b'][(k + lv) % 4]; cyl(.012, .3, (q[0], q[1], zz + .15), M(CHROME, 'metal')) if not lv else None
                carve(pad(.3, .13, .4, 3, lambda a, b, cc, p: (p[0] * (1 - .2 * bell(cc, .4)), p[1], p[2])), .2, [M(c)], loc=(q[0], q[1], zz + (.42 if not lv else .26)), res=6, seed=k); [beam((q[0] + s * .12, q[1], zz + (.58 if not lv else .42)), (q[0] + s * .2, q[1], zz + (.34 if not lv else .18)), .04, .034, M(c), 6) for s in (-1, 1)]


def shopfront(x, w, h, wall, trim, name, awn, seed, y=-17.0):
    """One building: a shop with a window you can see into, flats above and a cornice."""
    rng = random.Random(seed); W_, T_ = M(wall), M(trim); shade = '%02x%02x%02x' % tuple(int(int(wall[i:i + 2], 16) * .86) for i in (0, 2, 4)); D_ = M(shade); frame = M(awn)
    with grp((x, y, 0), (0, 0, 180)):
        g0 = 3.0; box((w, 3.2, h - g0), (0, 2.4 - .8, (h + g0) / 2), W_, bev=0); box((w, 2.4, .3), (0, 1.2, g0 + .05), W_, bev=0)
        dw = 1.05; side = -1 if seed % 2 else 1; dx = side * (w / 2 - .28 - dw / 2); sw = w - .56 - dw - .16; sx = -side * (w / 2 - .28 - sw / 2)
        # Ground floor: pillars, stall riser, a lit room behind glass
        for s in (-1, 1): stack([(0, .34, .34, .03, T_), (.3, .34, .34, .03, T_), (.32, .26, .28, .025, T_), (2.42, .26, .28, .025, T_), (2.45, .36, .36, .03, T_), (2.62, .36, .36, .03, T_)], (s * (w / 2 - .15), -.06, 0)); [gem(.14, .84, .01, (s * (w / 2 - .15), -.2, .9 + k * .98), D_ if trim == wall else frame, cut=.02, rim=T_) for k in range(2)]
        box((w - .1, .06, 2.7), (0, 1.0, 1.35), M('f4dfb8', 'emit', .62), bev=0); box((w - .1, 1.0, .06), (0, .5, 2.62), M('fff3d6', 'emit', .8), bev=0); box((w - .1, 1.0, .04), (0, .5, .02), M('b58f68'), bev=0)
        for s in (-1, 1): box((.06, 1.0, 2.6), (s * (w / 2 - .05), .5, 1.3), M('dcc296'), bev=0)
        stack([(0, sw, .56, .02, frame), (.5, sw, .56, .02, frame), (.52, sw + .06, .64, .03, T_), (.58, sw + .06, .64, .03, T_)], (sx, .22, 0)); n = max(2, round(sw / .8)); [gem(sw / n - .1, .34, .02, (sx - sw / 2 + sw * (k + .5) / n, -.06, .27), frame, cut=.03, rim=T_) for k in range(n)]
        for k in range(n + 1): box((.055, .08, 1.86), (sx - sw / 2 + sw * k / n, -.05, 1.5), frame, bev=.012)
        box((sw, .08, .06), (sx, -.05, 2.42), frame, bev=.012); box((sw, .06, .05), (sx, -.05, 2.02), frame, bev=.01)
        for k in range(n): q = sx - sw / 2 + sw * (k + .3) / n; quad([(q, -.055, .75), (q + .1, -.055, .75), (q + .42, -.055, 1.9), (q + .32, -.055, 1.9)], M(WHITE, 'glass'))
        goods_window(name, sx, sw - .1, .58, rng)
        # Door, step, handle, open sign
        stack([(0, dw + .16, .5, .03, M('c3cad4')), (.09, dw + .1, .44, .03, M('c3cad4'))], (dx, -.12, 0))
        for s in (-1, 1): box((.08, .1, 2.35), (dx + s * dw / 2, -.02, 1.26), frame, bev=.014); box((.1, .05, 2.0), (dx + s * (dw / 2 - .1), .02, 1.1), T_, bev=.01)
        for z, q in ((.22, .24), (2.08, .1), (1.05, .09)): box((dw - .1, .05, q), (dx, .02, z), T_, bev=.01)
        box((dw, .08, .07), (dx, -.02, 2.4), frame, bev=.01); cyl(.018, .34, (dx - side * -.34, -.05, 1.2), M(CHROME, 'metal'), n=8)
        with grp((dx, -.03, 1.62), (0, 4, 0)): gem(.38, .19, .012, (0, 0, 0), M(['e0382f', BLUE][seed % 2]), cut=.02, rim=M(WHITE)); letters('OPEN', .1, (0, -.0135, 0), M(WHITE), rot=(90, 0, 0))
        # Sign board with planed letters and lamps
        stack([(2.62, w + .02, .36, .03, T_), (2.68, w + .08, .42, .04, T_), (2.7, w - .08, .3, .03, frame), (3.26, w - .08, .3, .03, frame), (3.28, w + .1, .46, .04, T_), (3.38, w + .16, .54, .05, T_), (3.42, w + .04, .4, .04, T_)], (0, -.02, 0))
        letters(name, .42, (0, -.175, 2.97), M(WHITE if awn != ACC else NAVY), rot=(90, 0, 0), ex=.02)
        for q in (-w * .3, 0, w * .3): pipe([Vector(p) for p in ((q, -.2, 3.33), (q, -.44, 3.42), (q, -.58, 3.3))], .012, M(NAVY), 5); stack([(0, .17, .17, .05, M(NAVY)), (.08, .07, .07, .02, M(NAVY))], (q, -.58, 3.2)); cyl(.055, .01, (q, -.58, 3.197), M('ffe7b0', 'emit', 1.2), n=8, bev=0)
        # Striped awning with a scalloped edge
        N = int(sw / .3); aw = sw + .1
        for k in range(N):
            a = sx - aw / 2 + aw * k / N; b = a + aw / N; m = frame if k % 2 == 0 else M(WHITE); top, bot = 2.6, 2.2; P0, P1 = -.16, -.95
            quad([(a, P0, top), (b, P0, top), (b, P1, bot), (a, P1, bot)], m, True); quad([(a, P0, top - .02), (b, P0, top - .02), (b, P1, bot - .02), (a, P1, bot - .02)], m)
            mid = (a + b) / 2; quad([(a, P1, bot), (a, P1 - .005, bot - .13), (a + (b - a) * .25, P1 - .005, bot - .19), (mid, P1 - .005, bot - .21), (a + (b - a) * .75, P1 - .005, bot - .19), (b, P1 - .005, bot - .13), (b, P1, bot)], m)
        for s in (-1, 1): beam((sx + s * aw / 2, -.12, 2.1), (sx + s * aw / 2, -.95, 2.19), .014, .014, M(CHROME, 'metal'), 6); quad([(sx + s * aw / 2, -.16, 2.6), (sx + s * aw / 2, -.95, 2.2), (sx + s * aw / 2, -.16, 2.2)], frame, s < 0)
        beam((sx - aw / 2, -.95, 2.19), (sx + aw / 2, -.95, 2.19), .016, .016, M(CHROME, 'metal'), 6)
        # Flats above
        fl = int((h - 3.9) / 1.95); per = 3 if w > 4.4 else 2
        for f in range(fl):
            for k in range(per): window((k - (per - 1) / 2) * (w - .7) / per, 4.65 + f * 1.95, .84, 1.22, shade, trim, seed + f * 3 + k * 5)
            if f: stack([(0, w + .02, .1, .02, T_), (.08, w + .08, .16, .03, T_), (.12, w + .04, .1, .02, T_)], (0, .0, 3.62 + f * 1.95))
        for s in (-1, 1):   # corner stones
            for k in range(int((h - 3.6) / .42)): box((.34 if k % 2 else .24, .06, .34), (s * (w / 2 - (.17 if k % 2 else .12)), -.02, 3.7 + k * .42), D_ if seed % 3 else T_, bev=.012)
        for k in range(26):   # a few loose bricks
            q = (rng.uniform(-w / 2 + .4, w / 2 - .4), 3.65 + rng.random() * (h - 4.2)); box((.24, .02, .085), (q[0], -.003, q[1]), D_, bev=.004)
        stack([(h - .5, w + .02, .2, .02, T_), (h - .44, w + .1, .28, .03, T_), (h - .4, w + .02, .2, .02, T_), (h - .12, w + .04, .24, .02, T_), (h - .02, w + .3, .6, .05, T_), (h + .1, w + .36, .66, .06, T_), (h + .16, w + .2, .5, .05, T_)], (0, .06, 0)); [stack([(0, .1, .12, .015, T_), (.2, .13, .3, .02, T_)], (-w / 2 + .3 + k * (w - .6) / 8, -.1, h - .31)) for k in range(9)]
        cyl(.045, h - .4, (side * (w / 2 - .07), -.1, h / 2), M('5b6478', 'metal'), n=8); [cyl(.06, .05, (side * (w / 2 - .07), -.1, z), M('5b6478', 'metal'), n=8) for z in (.4, 2.0, 3.6, 5.2) if z < h]
        if seed % 3 == 0: stack([(h, .7, .5, .03, D_), (h + .9, .7, .5, .03, D_), (h + .92, .82, .62, .04, T_), (h + 1.02, .82, .62, .04, T_)], (-w * .25, 1.2, 0)); [cyl(.1, .3, (-w * .25 + s * .18, 1.2, h + 1.15), M('b5654a'), n=8) for s in (-1, 1)]
        if seed % 3 == 1: [beam((w * .2 + a * .5, 1.4 + b * .5, h), (w * .2 + a * .42, 1.4 + b * .42, h + .8), .04, .04, M('5b6478', 'metal'), 6) for a in (-1, 1) for b in (-1, 1)]; cyl(.62, 1.1, (w * .2, 1.4, h + 1.35), M('a87a52'), n=12, bev=.02); cyl(.7, .5, (w * .2, 1.4, h + 2.15), M('7a5a44'), n=12, r2=.04, bev=0); [cyl(.635, .04, (w * .2, 1.4, h + z), M('5b6478', 'metal'), n=12, bev=0) for z in (1.0, 1.4, 1.75)]


# ------------------------------------------------------------------ pavement, road, street furniture
def lamp_post(x, y, face_=-1):
    with grp((x, y, 0), (0, 0, 0 if face_ < 0 else 180)):
        stack([(0, .34, .34, .1, M(NAVY)), (.08, .34, .34, .1, M(NAVY)), (.12, .22, .22, .065, M(NAVY)), (.6, .17, .17, .05, M(NAVY)), (.66, .2, .2, .06, M(ACC)), (.7, .2, .2, .06, M(ACC)), (.74, .13, .13, .038, M(NAVY)), (3.7, .09, .09, .026, M(NAVY))]); pipe([Vector(p) for p in ((0, 0, 3.6), (0, -.12, 4.0), (0, -.45, 4.22), (0, -.9, 4.24))], .035, M(NAVY), 6); stack([(0, .2, .5, .05, M(NAVY)), (.06, .26, .58, .06, M(NAVY)), (.12, .12, .4, .03, M(NAVY))], (0, -1.05, 4.18)); box((.17, .44, .012), (0, -1.05, 4.175), M('fff1cc', 'emit', 1.3), bev=0)
        for s in (-1, 1): beam((s * .05, 0, 2.9), (s * .5, 0, 2.9), .014, .012, M(NAVY), 6); quad([(s * .08, .0, 2.86), (s * .46, 0, 2.86), (s * .46, 0, 2.02), (s * .27, 0, 1.9), (s * .08, 0, 2.02)], M(BLUE if s < 0 else ACC)); quad([(s * .08, .003, 2.86), (s * .46, .003, 2.86), (s * .46, .003, 2.02), (s * .27, .003, 1.9), (s * .08, .003, 2.02)], M(BLUE if s < 0 else ACC), True)


# === the street
conc = 'd5dae1'
box((44, 3.42, .1), (0, -5.5, -.075), M('b4bcc8'), bev=0); box((44, 7.2, .1), (0, -10.7, -.17), M('59626f'), bev=0); box((44, 3.1, .1), (0, -15.5, -.075), M('b4bcc8'), bev=0)
rs = random.Random(5)
for i in range(29):   # paving slabs with real joints, near and far
    for j in range(3): box((1.48, 1.09, .05), (-21 + i * 1.5, -4.36 - j * 1.11, -.025), M([conc, 'dbe0e6', 'cfd5dd'][rs.choice((0, 0, 0, 1, 2))]), bev=.012)
    for j in range(2): box((1.48, 1.45, .05), (-21 + i * 1.5, -14.78 - j * 1.47, -.025), M([conc, 'dbe0e6', 'cfd5dd'][rs.choice((0, 0, 1, 2))]), bev=.012)
    for y in (-7.24, -14.02): box((1.485, .2, .19), (-21 + i * 1.5, y, -.093), M('e6eaef' if i % 6 else 'e6b93a'), bev=.03)
for y in (-7.52, -13.74): box((44, .34, .012), (0, y, -.115), M('6b7482'), bev=0); box((44, .07, .012), (0, y + (-.32 if y > -10 else .32), -.113), M('e9edf2'), bev=0)
for i in range(13): box((1.6, .12, .012), (-20 + i * 3.4, -10.63, -.114), M('f0c75a'), bev=0)
for k in range(8): box((2.4, .42, .013), (-2.5, -8.0 - k * .76, -.113), M('eef1f5'), bev=0)   # crossing straight out from the shop door
for x, y, s in ((3.4, -9.3, .9), (-7.6, -12.1, 1.3), (8.4, -11.6, 1.1), (.6, -12.6, .7)): box((s, .6, .008), (x, y, -.117), M('4e5764'), bev=0, rot=(0, 0, 6))   # tarmac patches
for x, y in ((1.2, -9.4), (-6.2, -11.8)): cyl(.34, .02, (x, y, -.115), M('454d59', 'metal'), n=16, bev=.004); cyl(.27, .024, (x, y, -.115), M('6b7482', 'metal'), n=16, bev=.004); [box((.4, .03, .006), (x, y - .12 + k * .08, -.102), M('454d59'), bev=0) for k in range(4)]
for x in (-.4, 6.6, -9.0): box((.7, .3, .02), (x, -7.5, -.113), M('3a414c'), bev=.004); [box((.03, .26, .012), (x - .3 + k * .075, -7.5, -.1), M('8d949e', 'metal'), bev=0) for k in range(9)]

ROW = [(4.9, 6.7, 'd98f70', 'f3ead9', 'TOYS', 'e2574c'), (4.6, 8.2, '86abd0', 'f4f6f9', 'BOOKS', '2b4f86'), (5.2, 6.9, 'efd79c', 'fbf6ea', 'BAKERY', 'c9703a'), (4.7, 8.6, 'c9806a', 'efe6d8', 'CAFE', '2f7d6b'), (5.0, 7.1, '9fc59b', 'f6f8f3', 'FLOWERS', 'd9608a'), (4.6, 8.9, 'b9a3cf', 'f5f1f8', 'MUSIC', '5b3f8c'), (5.1, 6.8, 'e8c0a0', 'fbf3ea', 'FASHION', '34507f'), (4.8, 8.4, '8fb8bd', 'f2f7f7', 'BOOKS', 'b0473c'), (5.0, 7.0, 'dba3b2', 'fbf2f4', 'BAKERY', '4a7a4e')]
bx = -22.0
for i, (w, h, c, t, n, a) in enumerate(ROW): shopfront(bx + w / 2, w - .04, h, c, t, n, a, i + 2); bx += w
for i in range(10): h = 11 + 5 * abs(sin(i * 1.7)); box((5.6, 4, h), (-27 + i * 6, -29, h / 2), M(['b9cbe0', 'c6d3e4', 'aebfd6'][i % 3]), bev=.05); [box((.7, .06, .9), (-27 + i * 6 + (a - 1.5) * 1.2, -26.97, 8 + b * 1.7), M('d9e6f2'), bev=0) for a in range(4) for b in range(int((h - 7.6) / 1.7))]   # hazy blocks behind

with grp((4.1, -8.5, -.12)): car('hatch', '2f6fd6')
with grp((-5.6, -8.5, -.12)): car('car', 'ffc22b', NAVY)
with grp((1.7, -12.75, -.12), (0, 0, 180)): car('van', 'f4f6f9', BLUE)
with grp((7.6, -12.75, -.12), (0, 0, 180)): car('car', 'c9503f')
with grp((-7.4, -12.75, -.12), (0, 0, 180)): car('hatch', '4fae8b')
with grp((10.4, -8.5, -.12)): car('car', '7a8698')
for k, (x, y, h, r) in enumerate(((-.9, -6.45, 2.5, .95), (6.3, -6.45, 2.6, 1.0), (-7.4, -6.45, 2.5, 1.0), (4.6, -14.75, 2.3, .9), (-4.4, -14.75, 2.4, .95), (-11.0, -14.75, 2.3, .95), (11.6, -14.75, 2.4, .95))): tree(x, y, h, r, k)
for x in (2.7, -10.2, 9.6): lamp_post(x, -6.85)
for x in (-.2, -8.0, 8.4): lamp_post(x, -14.4, 1)
with grp((-3.9, -6.75, 0)):   # fire hydrant
    red = M('e2473c'); stack([(0, .3, .3, .09, red), (.05, .3, .3, .09, red), (.06, .2, .2, .058, red), (.44, .18, .18, .052, red), (.46, .25, .25, .073, red), (.5, .25, .25, .073, red), (.58, .2, .2, .058, red), (.66, .08, .08, .023, red), (.67, .05, .05, .014, M(ACC)), (.72, .05, .05, .014, M(ACC))])
    for r in (0, 90, 180): 
        with grp((0, 0, .34), (0, 0, r)): cyl(.06, .1, (0, .13, 0), red, rot=(90, 0, 0), n=8); cyl(.05, .04, (0, .19, 0), M(ACC), rot=(90, 0, 0), n=6)
with grp((1.15, -6.7, 0)):   # bench
    for x in (-.62, .62): pipe([Vector(p) for p in ((x, .2, 0), (x, .2, .42), (x, -.2, .44), (x, -.32, .86))], .026, M(NAVY), 6); beam((x, -.2, .44), (x, -.26, 0), .026, .026, M(NAVY), 6)
    for k in range(4): block(1.6, .09, .04, 'b9804f', (0, .17 - k * .115, .44), cut=.01)
    for k in range(3): box((1.6, .035, .09), (0, -.225 - k * .04, .57 + k * .115), M('b9804f'), rot=(18, 0, 0), bev=.01)
with grp((.05, -6.8, 0)):   # litter bin
    stack([(0, .4, .4, .11, M(NAVY)), (.05, .42, .42, .12, M(NAVY)), (.06, .4, .4, .115, M('3f7d5c')), (.72, .44, .44, .125, M('3f7d5c')), (.74, .47, .47, .135, M(NAVY)), (.8, .47, .47, .135, M(NAVY)), (.98, .3, .3, .08, M(NAVY))]); [box((.03, .012, .58), (cos(a) * .205, sin(a) * .205, .4), M('5b9a78'), rot=(0, 0, math.degrees(a) + 90), bev=0) for a in [k * .7854 for k in range(8)]]
with grp((-6.0, -6.75, 0), (0, 0, 180)):   # letter box
    stack([(0, .4, .36, .04, M(NAVY)), (.12, .4, .36, .04, M(NAVY)), (.13, .5, .44, .05, M(BLUE)), (.95, .5, .44, .05, M(BLUE)), (1.1, .44, .34, .05, M(BLUE)), (1.16, .28, .16, .03, M(BLUE))]); box((.32, .03, .035), (0, -.222, .9), M(INK), bev=.004); gem(.32, .16, .008, (0, -.22, .7), M(WHITE), cut=.02); letters('POST', .1, (0, -.231, .7), M(BLUE), rot=(90, 0, 0))
for x in (3.6, 5.3, -5.0): cyl(.03, 1.05, (x, -7.05, .52), M('8d949e', 'metal'), n=8); stack([(1.02, .12, .09, .02, M(NAVY)), (1.06, .16, .12, .03, M(NAVY)), (1.26, .16, .12, .03, M(NAVY)), (1.34, .1, .08, .02, M(NAVY))], (x, -7.05, 0)); box((.09, .004, .06), (x, -6.988, 1.24), M('bfe6ff', 'emit', .7), bev=0)
for q in (-13.0, 14.0):   # planters
    stack([(0, 1.3, .5, .05, M('c3cad4')), (.42, 1.4, .56, .06, M('c3cad4')), (.46, 1.4, .56, .06, M('c3cad4'))], (q, -14.7, 0)); [ball(.2, (q - .5 + k * .25, -14.7, .56), M(['4c9a4e', 'ff6f91', '66b85f'][k % 3]), sub=1) for k in range(5)]
cafe = -22 + 4.9 + 4.6 + 5.2 + 2.3
for q in (-1.1, .35):   # cafe tables
    with grp((cafe + q, -15.7, 0)):
        cyl(.03, .7, (0, 0, .36), M(NAVY), n=8); cyl(.2, .03, (0, 0, .015), M(NAVY), n=10); cyl(.34, .035, (0, 0, .72), M(WHITE), n=12, bev=.008); stack([(0, .07, .07, .02, M('e2574c')), (.08, .09, .09, .026, M('e2574c'))], (.1, .05, .74))
        for s in (-1, 1): box((.36, .36, .035), (s * .52, 0, .44), M('2f7d6b'), bev=.012); box((.035, .34, .36), (s * .7, 0, .7), M('2f7d6b'), rot=(0, s * 8, 0), bev=.012); [beam((s * .52 + a * .14, b * .14, .43), (s * .52 + a * .17, b * .17, 0), .013, .013, M(NAVY), 5) for a in (-1, 1) for b in (-1, 1)]
with grp((9.0, -15.6, 0)):   # bicycle at a stand
    pipe([Vector(p) for p in ((-.4, .12, 0), (-.4, .12, .75), (.4, .12, .75), (.4, .12, 0))], .025, M(CHROME, 'metal'), 6); fr = M('e2574c')
    for x in (-.52, .52): torus(.32, .022, (x, 0, .34), M(INK), rot=(90, 0, 0)); cyl(.03, .08, (x, 0, .34), M(CHROME, 'metal'), rot=(90, 0, 0), n=8); [beam((x, 0, .34), (x + cos(a) * .31, 0, .34 + sin(a) * .31), .004, .004, M(CHROME, 'metal'), 4) for a in [k * .7854 for k in range(8)]]
    for a, b in (((-.52, .34), (-.1, .36)), ((-.52, .34), (-.18, .78)), ((-.1, .36), (-.2, .86)), ((-.1, .36), (.36, .76)), ((-.18, .78), (.36, .78)), ((.52, .34), (.34, .92))): beam((a[0], 0, a[1]), (b[0], 0, b[1]), .018, .018, fr, 6)
    block(.24, .12, .05, INK, (-.2, 0, .86)); beam((.32, -.24, .95), (.32, .24, .95), .014, .014, M(INK), 6)
