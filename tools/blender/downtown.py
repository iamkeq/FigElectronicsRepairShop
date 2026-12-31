"""Downtown, seen from the third shop. Run by places.py inside the 'street' part.
A granite pavement at y -3.8 to -7.2, a wide avenue with tram tracks to y -17, then a square with a fountain and towers."""
rs = random.Random(12); navy = M(NAVY); white = M(WHITE); st = steel()
box((70, 3.42, .1), (6, -5.5, -.08), M('9aa3b0'), bev=0); box((70, 10.2, .1), (6, -12.2, -.17), M('4b5360'), bev=0); box((70, 40, .1), (6, -37.2, -.08), M('c3cad4'), bev=0)
for i in range(47):
    for j in range(3): box((1.48, 1.09, .05), (-28 + i * 1.5, -4.36 - j * 1.11, -.025), M('8f98a6' if (i + j) % 5 == 0 else ['c9d0da', 'd3d9e1'][rs.randrange(2)]), bev=.012)
    for j in range(7): box((1.48, 1.48, .05), (-28 + i * 1.5, -18.1 - j * 1.5, -.025), M('e8d9bd' if (i // 2 + j // 2) % 2 else ['d9dee6', 'cfd5de'][rs.randrange(2)]), bev=.012)
    for y in (-7.24, -17.22): box((1.485, .22, .2), (-28 + i * 1.5, y, -.09), M('eef1f5'), bev=.03)
for y in (-9.6, -14.9): [box((1.8, .12, .012), (-28 + i * 3.6, y, -.114), white, bev=0) for i in range(20)]
box((70, 2.3, .012), (6, -12.25, -.115), M('6b7482'), bev=0); [box((70, .07, .02), (6, y, -.105), M('b9c2cd', 'metal'), bev=0) for y in (-11.65, -12.85)]
for k in range(12): box((2.6, .42, .013), (-2.5, -7.9 - k * .8, -.108), white, bev=0)   # crossing from the shop door


def tower(x, y, w, d, h, body, glass, seed, crown='flat'):
    """A glass tower with real fins and floors, facing the shop."""
    with grp((x, y, 0), (0, 0, 180)):
        b, g1, g2 = M(body), M(glass, 'gloss'), M(['7fa9cf', '8fb8dc', '6b96c0'][seed % 3], 'gloss'); r_ = random.Random(seed)
        box((w, d, h), (0, d / 2, h / 2), g1, bev=0); stack([(0, w + .5, .8, .05, M('2f3a52')), (.3, w + .5, .8, .05, b), (3.5, w + .5, .8, .05, b), (3.6, w + .8, 1.2, .08, st), (3.8, w + .8, 1.2, .08, st)], (0, .1, 0))
        n = max(3, round(w / 1.5)); fl = int((h - 4) / 1.55)
        for k in range(n): q = -w / 2 + w * (k + .5) / n; gem(w / n - .3, 2.6, .06, (q, -.3, 1.75), M('fff0cf', 'emit', .75) if (k + seed) % 3 else M('2c4568', 'gloss'), cut=.03, rim=st)   # lit lobby
        for f in range(fl):
            z = 4.0 + f * 1.55; box((w + .08, .14, .3), (0, -.03, z), b, bev=0)
            for k in range(n):
                if r_.random() < .42: box((w / n - .16, .05, 1.2), (-w / 2 + w * (k + .5) / n, -.012, z + .77), [g2, M('6f9cc8', 'gloss'), M('5f8bb8', 'gloss')][r_.randrange(3)], bev=0)
        for k in range(n + 1): box((.13, .26, h - 3.8), (-w / 2 + w * k / n, -.06, (h + 3.8) / 2), b, bev=0)
        stack([(h, w + .2, d + .1, .1, b), (h + .7, w + .2, d + .1, .1, b)], (0, d / 2, 0))
        if crown == 'spire': stack([(h + .7, w * .6, d * .6, .2, g1), (h + 3.2, w * .5, d * .5, .2, g1), (h + 3.3, .5, .5, .1, st), (h + 9, .1, .1, .02, st)], (0, d / 2, 0))
        if crown == 'slope': slab_xz([(-w / 2, h + .7), (w / 2, h + .7), (w / 2, h + 4.5)], .1, d - .1, b, .05)


for a in ((-23, -34, 9, 8, 26, 'dfe5ec', '4a78a8', 1, 'flat'), (-12.6, -40, 8, 8, 40, '35507a', '5a8dbd', 2, 'spire'), (-3.2, -44, 8.5, 8, 30, 'f1ead8', '4f86b5', 3, 'slope'), (6.6, -46, 9, 9, 46, 'c3ccd9', '3f6f9f', 4, 'spire'), (17.2, -42, 9, 8, 33, 'c9806a', '5a8dbd', 5, 'flat'), (27.6, -36, 9, 8, 38, 'e8edf3', '4a78a8', 6, 'slope'), (38, -34, 9, 8, 24, '35507a', '5a8dbd', 7, 'flat'), (-34, -36, 9, 8, 32, 'f1ead8', '4f86b5', 8, 'spire')): tower(*a)
for i in range(11): h = 34 + 18 * abs(sin(i * 2.1)); box((8, 6, h), (-46 + i * 10.4, -66, h / 2), M(['b3c7de', 'c0d1e5', 'a9bfd8'][i % 3]), bev=0)
with grp((12, -30.5, 0), (0, 0, 180)):   # big screen over a cinema
    stack([(0, 9.6, 5, .1, M('5b3f8c')), (4.4, 9.6, 5, .1, M('5b3f8c')), (4.42, 10, 5.4, .12, M(ACC)), (4.7, 10, 5.4, .12, M(ACC))], (0, 2.5, 0)); gem(9.2, 5.0, .2, (0, .1, 7.4), M('10182a'), cut=.1, rim=st); box((8.7, .02, 4.5), (0, -.13, 7.4), M('ff5fa2', 'emit', .9), bev=0); quad([(-4.35, -.145, 5.15), (4.35, -.145, 5.15), (4.35, -.145, 7.0), (-4.35, -.145, 8.7)], M('5a3fd0', 'emit', 1.0)); letters('PLAY MORE', 1.25, (0, -.16, 7.75), M(WHITE, 'emit', 1.2), rot=(90, 0, 0)); letters('FIG GAMES WEEK', .62, (0, -.16, 6.0), M(ACC, 'emit', 1.2), rot=(90, 0, 0))
    [gem(1.5, 2.8, .06, (-3.6 + k * 1.8, -.02, 1.5), M('fff0cf', 'emit', .8), cut=.04, rim=M(ACC)) for k in range(5)]; letters('CINEMA', .8, (0, -.14, 3.65), M('fff1c4', 'emit', 1.2), rot=(90, 0, 0)); [ball(.09, (-4.6 + k * .46, -.24, 4.56), M('fff1cc', 'emit', 1.4), sub=1) for k in range(21)]
with grp((-1.6, -23.6, 0)):   # fountain
    s_ = M('e6eaef'); w_ = M('58b4e0', 'gloss'); f_ = M('d8f1fb')
    cyl(3.1, .5, (0, 0, .25), s_, n=20, bev=.05); cyl(2.75, .06, (0, 0, .49), w_, n=20, bev=0); torus(2.95, .13, (0, 0, .52), s_); cyl(.4, 1.5, (0, 0, .9), s_, n=10, r2=.26); cyl(.5, .3, (0, 0, 1.75), s_, r2=1.4, n=16); cyl(1.28, .04, (0, 0, 1.9), w_, n=16, bev=0); cyl(.18, 1.0, (0, 0, 2.3), s_, n=8); cyl(.2, .2, (0, 0, 2.85), s_, r2=.65, n=12)
    for k in range(12): a = k * pi / 6; pipe([Vector((cos(a) * r, sin(a) * r, z)) for r, z in ((1.36, 1.9), (1.62, 1.86), (1.85, 1.4), (1.98, .5))], .05, f_, 5)
    for k in range(6): a = k * pi / 3 + .3; pipe([Vector((cos(a) * r, sin(a) * r, z)) for r, z in ((.1, 2.95), (.25, 3.5), (.5, 3.5), (.85, 2.6), (.95, 1.92))], .04, f_, 5)


def tram(x, y):
    with grp((x, y, -.1)):
        b, d = M(BLUE, 'gloss'), M(WHITE, 'gloss'); g = M('2c4568', 'gloss')
        for c in (-1, 1):
            with grp((c * 4.7, 0, 0)):
                stack([(.25, 8.8, 2.2, .2, navy), (.55, 9.0, 2.4, .25, navy), (.56, 9.0, 2.4, .25, b), (1.35, 9.0, 2.4, .25, b), (1.36, 9.0, 2.4, .25, M(ACC)), (1.46, 9.0, 2.4, .25, M(ACC)), (1.47, 9.0, 2.4, .25, d), (3.0, 8.9, 2.3, .3, d), (3.25, 8.4, 1.9, .3, st), (3.3, 8.4, 1.9, .3, st)])
                for s in (-1, 1):
                    for k in range(6):
                        door = k in (1, 4); gem(1.16, 2.3 if door else 1.1, .03, (-3.6 + k * 1.42, s * 1.2, 1.62 if door else 2.2), g if not door else M('6f9cc8', 'gloss'), rot=(0, 0, 0 if s < 0 else 180), cut=.08, rim=d if door else navy)
                        if door: box((.04, .08, 2.2), (-3.6 + k * 1.42, s * 1.21, 1.62), navy, bev=0)
                [cyl(.34, .2, (q, s * .85, .3), M(INK), rot=(90, 0, 0), n=12) for q in (-2.6, -1.7, 1.7, 2.6) for s in (-1, 1)]
                with grp((c * 4.5, 0, 0), (0, 0, 90 * c)): gem(1.9, 1.2, .04, (0, 0, 2.25), g, cut=.1, rim=navy); gem(1.5, .3, .03, (0, -.01, 3.0), M(INK), cut=.03); letters('4  SQUARE', .22, (0, -.05, 3.0), M('ffb347', 'emit', 1.2), rot=(90, 0, 0)); [gem(.3, .18, .03, (q, 0, .95), M('fff4d6', 'emit', .95), cut=.03, rim=st) for q in (-.75, .75)]
        for k in range(5): box((.12, 2.1, 2.5), (-.32 + k * .16, 0, 1.75), M('5b6478' if k % 2 else '46536f', 'rubber'), bev=.03)
        pipe([Vector(p) for p in ((3, 0, 3.3), (3.7, 0, 4.0), (3.1, 0, 4.7))], .04, navy, 5); beam((3.1, -.7, 4.7), (3.1, .7, 4.7), .03, .03, navy, 5)


tram(17.5, -12.25); box((70, .02, .02), (6, -12.25, 4.75), navy, bev=0)
for x in (-13, 6.2, 24): beam((x, -7.6, 0), (x, -7.6, 5.4), .07, .05, navy, 8); beam((x, -7.6, 5.2), (x, -12.3, 5.0), .035, .03, navy, 6)
with grp((-7.0, -8.45, -.12)): car('car', 'ffc22b', NAVY)
with grp((4.6, -8.45, -.12)): car('car', 'ffc22b', NAVY)
with grp((11.6, -8.45, -.12)): car('hatch', '8a63e8')
with grp((-1.2, -16.0, -.12), (0, 0, 180)): car('car', '2b3142')
with grp((-9.5, -16.0, -.12), (0, 0, 180)): car('van', WHITE, BLUE)
with grp((18.5, -8.45, -.12)): car('car', 'e2574c')
for k, x in enumerate((-9.9, -4.9, .3, 8.6, 14.9)):   # trees in square planters
    with grp((x, -6.4, 0)): stack([(0, 1.15, 1.15, .06, M('5b6478')), (.5, 1.25, 1.25, .08, M('5b6478')), (.52, 1.3, 1.3, .08, st), (.58, 1.3, 1.3, .08, st)])
    tree(x, -6.4, 2.5, .85, k + 11, .5)
for k, x in enumerate((-16, -9, 5.6, 21, 27)): tree(x, -20.2, 3.0, 1.2, k + 20)
for x in (-3.4, 6.6, 12.2, -12.4): lamp_post(x, -6.9)
for x in (-6, 2.6, 17): lamp_post(x, -17.9, 1)
with grp((10.4, -6.2, 0)):   # hot dog cart
    red = M('e2473c'); stack([(.42, 1.5, .8, .06, red), (1.0, 1.5, .8, .06, red), (1.02, 1.62, .92, .06, st), (1.08, 1.62, .92, .06, st)]); [cyl(.24, .07, (s * .5, q * .42, .26), M(INK), rot=(90, 0, 0), n=14) for s in (-1, 1) for q in (-1, 1)]
    [letters('HOT DOGS', .24, (0, s * .41, .7), white, rot=(90, 0, 0 if s < 0 else 180)) for s in (-1, 1)]; beam((0, 0, 1.0), (0, 0, 2.3), .025, .025, st, 6)
    for k in range(8):
        a, b_ = k * pi / 4, (k + 1) * pi / 4; m = red if k % 2 else M(ACC); t = [(0, 0, 2.55), (cos(a) * 1.15, sin(a) * 1.15, 2.12), (cos(b_) * 1.15, sin(b_) * 1.15, 2.12)]; quad(t, m); quad(t, m, True)
    [cyl(.045, .2, (.5 + k * .1, .2, 1.18), M(['e2473c', ACC, white.name and WHITE][k]), n=8, r2=.03) for k in range(3)]; carve(pad(.34, .13, .1, 2.4), .15, [M('d9974e')], loc=(-.35, -.1, 1.14), res=5); beam((-.52, -.1, 1.18), (-.18, -.1, 1.18), .03, .03, M('b0382c'), 6)
with grp((-7.6, -5.9, 0)):   # subway entrance
    [beam((x, y, 0), (x, y, 1.05), .035, .035, M('2f7d5c'), 6) for x in (-1.1, 1.1) for y in (-.7, 0, .7)]; [beam((x, -.7, z), (x, .7, z), .025, .025, M('2f7d5c'), 6) for x in (-1.1, 1.1) for z in (.55, 1.02)]; box((2.1, 1.4, .02), (0, 0, .01), M(INK), bev=0); [box((.26, 1.3, .1 * (6 - k) / 6 + .01), (-.9 + k * .3, 0, .02), M('5b6478'), bev=0) for k in range(6)]
    beam((1.1, -.7, 0), (1.1, -.7, 2.7), .04, .04, M('2f7d5c'), 8); gem(1.2, .42, .05, (1.1, -.72, 2.5), M(BLUE), cut=.04, rim=st); [letters('SUBWAY', .24, (1.1, -.775, 2.5), white, rot=(90, 0, 0))]; gem(1.2, .42, .05, (1.1, -.68, 2.5), M(BLUE), rot=(0, 0, 180), cut=.04, rim=st); letters('SUBWAY', .24, (1.1, -.625, 2.5), white, rot=(90, 0, 180))
for x in (2.2, 4.4):
    with grp((x, -6.6, 0)): block(1.8, .5, .1, '46536f', (0, 0, .4)); [stack([(0, .16, .44, .03, M('9aa3b0')), (.4, .16, .44, .03, M('9aa3b0'))], (s * .7, 0, 0)) for s in (-1, 1)]
for q in range(14):   # pigeons on the square
    x, y = rs.uniform(-7, 8), rs.uniform(-19.6, -18); 
    with grp((x, y, .12), (0, 0, rs.uniform(0, 360))): carve(pad(.26, .13, .13, 2.1), .2, [M('8d95a3')], res=4); ball(.045, (.13, 0, .1), M('5b6478'), sub=1)
