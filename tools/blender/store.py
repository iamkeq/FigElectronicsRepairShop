"""Builds the shop (store.glb) and everything placed or sold in it (props.glb).
blender --background --factory-startup --python tools/blender/store.py -- <output folder>"""
import sys, os
OUT = sys.argv[sys.argv.index('--') + 1]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'kit.py')).read())
# Game coordinates: x right, z to the street, y up. In Blender that is (x, -z, y), so things facing -y here face the street.
P.update(main='1f63d8', acc='ffc22b', wall='f1f3f6', floor='f1f3f6', trim='c9d1dc')
WHITE, BLUE, DARK, ACC, TRIM = 'ffffff', 'main', 'dark', 'acc', 'trim'
tops = []


class part(grp):
    """A named model. Everything inside becomes one mesh."""
    def __init__(s, name, loc=(0, 0, 0), rot=(0, 0, 0)):
        super().__init__(loc, rot); s.e.name = name; tops.append(s.e)


def lit(e=1.0): return M(WHITE, 'emit', e)


def sign(t, size, loc, rot=(90, 0, 0), m=None): text(t, size, loc, m or lit(1.0), rot=rot, ex=.004)


def goods(x, y, z, i, s=1.0):
    j = i % 6; c = [BLUE, ACC, 'ff5a4d', '5ad08a', 'a07aff'][(i * 2) % 5]
    if j == 0: headphones((x, y, z), (0, 0, 15), c, 1.25 * s)
    elif j == 1: speaker((x, y, z), DARK, 1.05 * s)
    elif j == 2: carton((x, y, z), .2 * s, .14 * s, .25 * s, c, DARK)
    elif j == 3:
        box((.15 * s, .11 * s, .02), (x, y, z + .01), M(WHITE))
        with grp((x, y + .02, z + .02), (72, 0, 0), 1.45 * s):
            rbox(.078, .16, .008, .012, (0, .08, 0), M(DARK))
            with grp((0, .08, .0085), (0, 0, 90)): picture(.148, .068, i, 1.0)
    elif j == 4: box((.17 * s, .13 * s, .03), (x, y, z + .015), M(WHITE)); controller((x, y - .02, z + .03), (35, 0, 0), c)
    else: handheld((x, y, z + .06 * s), (62, 0, 0))


def showcase(w, d, h, boards, items, head=None, seed=0, doors=True):
    """Lit glass cabinet, front along -y, floor at 0."""
    fr = M(TRIM, 'metal'); g = M(WHITE, 'glass'); base = boards[0] - .02
    box((w, d, base), (0, 0, base / 2), M(BLUE)); box((w + .012, d + .012, .06), (0, 0, .03), M(DARK))
    box((w, .02, h - base), (0, d / 2 - .01, (h + base) / 2), M(WHITE))
    if head: box((w + .01, d + .01, .17), (0, 0, h - .085), M(BLUE)); box((w + .014, .01, .022), (0, -d / 2 - .004, h - .165), M(ACC)); sign(head, .1, (0, -d / 2 - .008, h - .078))
    t = h - (.17 if head else .02)
    for x in (-1, 1):
        for y in (-1, 1): box((.026, .026, t - base), (x * (w / 2 - .013), y * (d / 2 - .013), (t + base) / 2), fr, bev=.004)
        box((.006, d - .05, t - base), (x * (w / 2 - .013), 0, (t + base) / 2), g, bev=0)
    if doors:
        box((w - .05, .006, t - base), (0, -d / 2 + .01, (t + base) / 2), g, bev=0)
        for x in (-.05, .05): box((.012, .014, .2), (x, -d / 2 - .004, (t + base) / 2), fr, bev=.003)
    n = 0
    for k, z in enumerate(boards):
        top = boards[k + 1] if k + 1 < len(boards) else t
        box((w - .05, d - .05, .014), (0, 0, z - .007), M('e9f0f8') if k == 0 or not doors else g, bev=0)
        box((w - .05, .016, .024), (0, -d / 2 + .02, z - .012), fr, bev=.003)
        box((w - .08, .02, .012), (0, -d / 2 + .05, top - .03), lit(2.2), bev=0)
        for i in range(items):
            n += 1; goods(-w / 2 + w * (i + .5) / items, .02, z, n * 5 + seed + k)


def cutting_mat(w, d, z):
    rbox(w, d, .006, .03, (0, 0, z), M('24324f', 'rubber'), bev=.002)
    for i in range(1, int(w / .1) + 1):
        x = -w / 2 + i * w / (int(w / .1) + 1); box((.0016, d - .03, .0005), (x, 0, z + .006), M('4a639c'), bev=0)
    for i in range(1, int(d / .1) + 1):
        y = -d / 2 + i * d / (int(d / .1) + 1); box((w - .03, .0016, .0005), (0, y, z + .006), M('4a639c'), bev=0)


# ------------------------------------------------------------------ the building
X0, X1, FY, BY = -4.0, 4.0, -3.7, 3.3
with part('shell'):
    box((8.2, 7.3, .1), (0, -.2, -.06), M('b9c2cd'), bev=0)
    T = .8
    for i in range(10):
        for j in range(9): box((T - .007, T - .007, .012), (X0 + T * (i + .5), FY + T * (j + .5) - .02, -.006), M('floor', 'floor'), bev=.0015)
    W = M('wall', 'wall')
    walls = [((0, BY), 8.0, 0), ((X0, -.2), 7.0, 90), ((X1, -.2), 7.0, -90)]
    for (x, y), w, r in walls:
        with grp((x, y, 0), (0, 0, r)):
            box((w + .2, .1, 3.02), (0, .05, 1.51), W, bev=0)
            box((w, .02, .12), (0, -.008, .06), M('8f9bab'), bev=.004)
            box((w, .03, .34), (0, -.01, 2.73), M(BLUE), bev=0); box((w, .036, .035), (0, -.012, 2.545), M(ACC), bev=0)
            for i in range(int(w / 1.3)):   # thin panel joints
                box((.006, .004, 2.4), (-w / 2 + (i + 1) * w / (int(w / 1.3) + 1), -.001, 1.3), M('d3dae3'), bev=0)
    box((8.2, 7.3, .1), (0, -.2, 3.05), M(WHITE, 'wall'), bev=0)
    for i in range(1, 8): box((.012, 7.2, .008), (X0 + i, -.2, 2.998), M('cfd6df'), bev=0)
    for i in range(1, 8): box((8, .012, .008), (0, FY + i - .1, 2.998), M('cfd6df'), bev=0)
    for x in (-2.5, 0, 2.5):
        for y in (2.0, -.45, -2.5): box((1.25, .36, .04), (x, y, 2.985), M(TRIM)); box((1.17, .28, .01), (x, y, 2.962), lit(1.7), bev=0)
with part('front', (0, FY, 0)):
    fr = M('3a4252', 'metal'); g = M(WHITE, 'glass')
    box((8.2, .12, .42), (0, 0, 2.81), M(BLUE), bev=0); box((8.2, .13, .035), (0, 0, 2.585), M(ACC), bev=0)
    with grp((.9, .066, 2.81), (0, 0, 180)): sign('FIG ELECTRONICS', .24, (0, 0, 0))
    sign('FIG ELECTRONICS', .3, (0, -.066, 2.81))
    for x in (-3.98, -3.07, -1.97, -.63, .71, 2.05, 3.39, 3.98): box((.07, .12, 2.6), (x, 0, 1.3), fr)
    for a, b in ((-3.98, -3.07), (-1.97, 3.98)):
        box((b - a, .1, .1), ((a + b) / 2, 0, .05), fr); box((b - a, .008, 2.5), ((a + b) / 2, 0, 1.3), g, bev=0)
        for k in range(int((b - a) / .16)): box((.07, .002, .07), (a + .1 + k * .16, .006, 1.12), M('dfe9f5'), bev=0, rot=(0, 0, 0))
    box((8.0, .1, .08), (0, 0, 2.54), fr); box((1.1, .1, .07), (-2.52, 0, 2.12), fr); box((1.04, .008, .4), (-2.52, 0, 2.34), g, bev=0)
    box((1.3, .8, .014), (-2.52, .62, .007), M('2a3142', 'rubber'), bev=.004); text('WELCOME', .17, (-2.52, .62, .0145), M('8f9bab'), rot=(0, 0, 180), ex=.0004)
with part('door'):   # hinge at x 0
    fr = M(BLUE, 'metal')
    for x in (.03, .95): box((.07, .05, 2.06), (x, 0, 1.045), fr)
    for z, h in ((.09, .15), (2.04, .08)): box((.9, .046, h), (.49, 0, z), fr)
    box((.86, .008, 1.9), (.49, 0, 1.07), M(WHITE, 'glass'), bev=0)
    for y in (-.06, .06): cyl(.015, .6, (.86, y, 1.1), M('e8ecf1', 'metal')); [cyl(.009, .06, (.86, y / 2, 1.1 + s * .24), M('e8ecf1', 'metal'), rot=(90, 0, 0)) for s in (-1, 1)]
with part('counter', (-1.65, .35, 0)):
    L = 4.7; fr = M(TRIM, 'metal'); g = M(WHITE, 'glass')
    box((L, .64, .3), (0, 0, .15), M(BLUE)); box((L + .014, .654, .06), (0, 0, .03), M(DARK)); box((L + .006, .646, .024), (0, 0, .285), M(ACC), bev=0)
    box((L - .04, .6, .02), (0, 0, .31), M(WHITE))
    for i in range(6):
        for y in (-.3, .3): box((.03, .03, .62), (-L / 2 + .015 + i * (L - .03) / 5, y, .61), fr, bev=.004)
    for y in (-.32, .32): box((L + .04, .035, .04), (0, y, .918), fr, bev=.006)
    for x in (-1, 1): box((.035, .66, .04), (x * (L / 2 + .003), 0, .918), fr, bev=.006); box((.006, .56, .58), (x * (L / 2 - .01), 0, .61), g, bev=0)
    box((L - .02, .006, .58), (0, -.305, .61), g, bev=0); box((L, .62, .012), (0, 0, .932), g, bev=0); box((L - .06, .36, .012), (0, .03, .62), g, bev=0)
    box((L - .1, .016, .016), (0, -.28, .888), lit(2.4), bev=0); box((L - .1, .016, .016), (0, .28, .888), lit(2.4), bev=0)
    for i in range(13):
        x = -2.2 + i * .366; goods(x, .0, .322, i * 5 + 1, .85)
        j = i % 3; c = [BLUE, ACC, 'ff5a4d', '5ad08a'][i % 4]
        if j == 0: controller((x, .05, .63), (0, 0, 180 * (i % 2)), c)
        elif j == 1:
            with grp((x, .03, .63), (0, 0, 180), 1.25): rbox(.078, .16, .008, .012, (0, 0, 0), M(DARK))
            with grp((x, .03, .6405), (0, 0, 90), 1.25): picture(.148, .068, i, .9)
        else: handheld((x, .05, .63), (0, 0, 180))
    with grp((1.05, 0, 0)): cutting_mat(.78, .5, .938)
    # Card reader, bell, cup, leaflet stand
    with grp((.55, -.18, .94), (0, 0, 200)):
        box((.075, .13, .03), (0, 0, .03), M(DARK), rot=(12, 0, 0)); box((.055, .045, .004), (0, .033, .053), M('35a7ff', 'emit', .7), bev=0, rot=(12, 0, 0))
        for a in range(3):
            for b in range(4): box((.013, .009, .004), (-.018 + a * .018, .002 - b * .014, .046 - b * .003), M('dfe5ec' if b < 3 else ['ff5a4d', ACC, '5ad08a'][a]), bev=0, rot=(12, 0, 0))
    cyl(.05, .014, (1.53, -.2, .947), M(DARK)); cyl(.044, .032, (1.53, -.2, .97), M(ACC, 'metal'), r2=.02); cyl(.008, .014, (1.53, -.2, .99), M(ACC, 'metal'))
    cyl(.034, .1, (1.58, .22, .99), M(WHITE), r2=.042); cyl(.043, .034, (1.58, .22, .99), M(BLUE), bev=0); cyl(.045, .012, (1.58, .22, 1.044), M(DARK))
    with grp((-.7, -.1, .94), (0, 0, 14)):
        box((.26, .09, .03), (0, 0, .015), M(BLUE)); box((.27, .014, .15), (0, 0, .1), M(WHITE), bev=.003)
        text('NO FIX, NO FEE', .03, (0, -.0085, .105), M('main2'), rot=(90, 0, 0)); text('NO FIX, NO FEE', .03, (0, .0085, .105), M('main2'), rot=(90, 0, 180))
    # Receipt printer
    box((.13, .17, .11), (-.32, .0, .995), M(DARK)); box((.09, .004, .07), (-.32, .05, 1.07), M(WHITE), bev=0, rot=(-10, 0, 0))
with part('till'):   # tablet on a stand, faces +y (the player)
    box((.2, .16, .02), (0, 0, .01), M(WHITE)); box((.045, .03, .2), (0, -.03, .11), M(TRIM, 'metal'))
    with grp((0, 0, .27), (0, 0, 180)):
        with grp((0, 0, 0), (75, 0, 0)):
            rbox(.4, .27, .018, .016, (0, 0, -.018), M(DARK)); rbox(.37, .24, .001, .008, (0, 0, .0), M('12284f', 'emit', .7), bev=0)
            rbox(.34, .05, .001, .008, (0, .085, .001), M(BLUE, 'emit', .8), bev=0)
            for i in range(4): rbox(.075, .035, .001, .006, (-.127 + i * .085, -.085, .001), M([BLUE, '5ad08a', ACC, 'ff5a4d'][i], 'emit', .8), bev=0)
with part('computer'):   # faces -y in Blender (+z in the game)
    box((.24, .18, .016), (0, .03, .008), M(DARK)); box((.05, .03, .16), (0, .06, .09), M(DARK))
    with grp((0, .02, .3), (90, 0, 0)): rbox(.5, .34, .03, .014, (0, 0, -.018), M(DARK)); rbox(.47, .31, .001, .006, (0, 0, .0125), M('0c1526', 'gloss'), bev=0)
    rbox(.36, .13, .014, .012, (-.03, -.2, 0), M('dfe5ec'))
    for r in range(4):
        for i in range(12 if r < 3 else 7): box((.0225 if r < 3 else .036, .022, .007), (-.03 + (i - (5.5 if r < 3 else 3)) * (.0275 if r < 3 else .045), -.16 - r * .0272, .016), M(WHITE if (i + r) % 7 else BLUE), bev=.0015)
    rbox(.055, .09, .022, .024, (.21, -.2, 0), M('dfe5ec')); box((.004, .03, .003), (.21, -.18, .0225), M(BLUE), bev=0)
with part('workbench', (-.2, 2.86, 0)):   # faces the player, who stands at smaller y
    L = 3.4; box((L + .06, .8, .05), (0, 0, .875), M(WHITE, 'gloss')); box((L + .064, .804, .012), (0, 0, .855), M(ACC), bev=0)
    box((L - .04, .7, .1), (0, .02, .05), M(DARK))
    for i in range(5):
        x = -L / 2 + L * (i + .5) / 5
        if i in (0, 4, 2):
            box((L / 5 - .02, .72, .76), (x, .02, .47), M(BLUE))
            for k, (z, h) in enumerate(((.74, .17), (.53, .2), (.26, .29))):
                box((L / 5 - .06, .02, h), (x, -.345, z), M('2f74ea')); box((.22, .016, .018), (x, -.363, z + h / 2 - .045), M('e8ecf1', 'metal'))
        else:
            box((L / 5 - .02, .02, .76), (x, .37, .47), M('2a3142')); box((L / 5 - .02, .66, .02), (x, .04, .45), M(TRIM))
            carton((x - .12, .1, .1), .28, .24, .24, 'c99b66', 'a87a48'); carton((x + .16, .08, .1), .2, .22, .17, 'c99b66', 'a87a48'); speaker((x - .17, .08, .46), DARK, .9); goods(x + .1, .05, .46, 4 + i, 1)
    with grp((.03, -.01, 0)): cutting_mat(1.04, .64, .896)
    # Shelf over the bench for waiting jobs, lit from below
    box((3.06, .42, .035), (0, .22, 1.507), M(WHITE)); box((3.064, .02, .05), (0, .005, 1.503), M(BLUE)); box((2.8, .03, .014), (0, .1, 1.483), lit(2.2), bev=0)
    for x in (-1.3, 0, 1.3): box((.03, .34, .03), (x, .25, 1.47), M(DARK)); box((.03, .03, .2), (x, .41, 1.38), M(DARK))
with part('pegboard', (-.2, 3.29, 2.12)):
    box((3.16, .03, .8), (0, 0, 0), M(BLUE)); box((3.08, .034, .72), (0, -.002, 0), M('dfe6ef'), bev=.003)
    for i in range(46):
        for j in range(10): box((.011, .002, .011), (-1.5 + i * .0667, -.0195, -.32 + j * .071), M('9aa7b8'), bev=0)
    y = -.045
    for i, c in enumerate(('ff5a4d', ACC, BLUE, '5ad08a', DARK)):
        with grp((-1.35 + i * .115, y, .16), (0, 90, 0)): screwdriver((0, 0, 0), (0, 0, 0), c)
    for i in range(4):
        x = -.68 + i * .11; h = .3 - i * .04; box((.024, .012, h), (x, y, .02 + i * .015), M('c3cad4', 'metal'))
        for s in (-1, 1): torus(.02, .009, (x, y, .02 + i * .015 + s * h / 2), M('c3cad4', 'metal'), rot=(90, 0, 0), arc=290)
    for i, c in enumerate(('ff5a4d', BLUE)):
        with grp((-.13 + i * .19, y, .02)):
            for s in (-1, 1): box((.02, .016, .16), (s * .028, 0, -.08), M(c), rot=(0, s * -10, 0)); box((.016, .012, .09), (s * .008, 0, .055), M('8d949e', 'metal'), rot=(0, s * 5, 0))
            cyl(.016, .02, (0, 0, .01), M('8d949e', 'metal'), rot=(90, 0, 0))
    box((.03, .025, .3), (.3, y, -.04), M('e0a860')); box((.13, .04, .045), (.3, y, .13), M(DARK))
    for i, c in enumerate(('ff5a4d', BLUE, DARK, ACC)): torus(.055, .018, (.5 + (i % 2) * .16, y, .13 - (i // 2) * .19), M(c), rot=(90, 0, 0))
    box((.62, .1, .66), (1.15, -.06, 0), M(DARK))
    for i in range(4):
        for j in range(5): box((.13, .03, .1), (.92 + i * .153, -.115, .245 - j * .122), M('cfe0f5')); box((.05, .01, .02), (.92 + i * .153, -.135, .225 - j * .122), M([BLUE, 'ff5a4d', ACC, '5ad08a'][(i + j) % 4]), bev=0)
with part('bench_tools', (0, 0, .9)):
    with grp((-1.5, 3.0, 0)):   # lamp
        cyl(.08, .025, (0, 0, .013), M(DARK)); wire([(0, 0, .02), (-.03, .02, .2), (.02, .0, .38), (.12, -.04, .42)], .009, M(TRIM, 'metal'))
        cyl(.07, .09, (.14, -.05, .395), M(BLUE), rot=(0, 24, 0), r2=.03); cyl(.055, .01, (.158, -.05, .352), lit(2.5), rot=(0, 24, 0), bev=0)
    with grp((1.16, 3.0, 0), (0, 0, -8)):   # soldering station
        box((.17, .15, .12), (0, 0, .06), M(DARK)); box((.09, .004, .04), (-.025, -.077, .08), M('0c1526')); text('350', .032, (-.025, -.08, .08), M('ff7a3c', 'emit', 1.6), rot=(90, 0, 0)); cyl(.014, .02, (.055, -.08, .075), M(ACC), rot=(90, 0, 0))
        torus(.03, .004, (.15, -.02, .06), M('8d949e', 'metal'), rot=(60, 0, 0)); torus(.026, .004, (.15, -.0, .045), M('8d949e', 'metal'), rot=(60, 0, 0)); cyl(.012, .14, (.15, -.05, .09), M(BLUE), rot=(60, 0, 0)); wire([(.08, 0, .03), (.12, .05, .02), (.17, .05, .06), (.15, .01, .12)], .004, M('15171b'))
    with grp((-1.62, 2.66, 0), (0, 0, 20)): box((.2, .13, .03), (0, 0, .015), M(DARK)); [cyl(.005, .14, (x, .055, .09), M(DARK)) for x in (-.08, .08)]; [box((.008, .003, .008), (-.05 + i * .025, -.066, .017), M('5ad08a', 'emit', 2), bev=0) for i in range(4)]
with part('stool', (-1.45, 2.05, 0)):
    cyl(.17, .03, (0, 0, .03), M(DARK)); cyl(.022, .56, (0, 0, .32), M('c9ced6', 'metal')); torus(.12, .01, (0, 0, .24), M('c9ced6', 'metal')); cyl(.19, .06, (0, 0, .64), M(BLUE), bev=.018)
with part('tv_wall', (X0, .9, 0), (0, 0, 90)):
    tv((0, -.05, 1.86), (0, 0, 0), 1.25, 0)
    box((1.3, .28, .03), (0, -.14, 1.22), M(WHITE)); box((1.304, .012, .04), (0, -.28, 1.217), M(BLUE)); speaker((-.5, -.14, 1.235), DARK, 1); speaker((.5, -.14, 1.235), DARK, 1); box((.6, .1, .06), (0, -.16, 1.265), M(DARK)); box((.5, .004, .03), (0, -.212, 1.265), M('30343d'), bev=0)
with part('sign_wall', (2.72, BY, 0)):
    box((1.95, .06, .8), (0, -.03, 2.02), M(BLUE)); box((1.96, .064, .04), (0, -.03, 1.64), M(ACC), bev=0)
    text('FIG', .4, (.12, -.065, 2.13), lit(1.0), rot=(90, 0, 0), ex=.012); sign('ELECTRONICS & REPAIR', .13, (0, -.065, 1.8))
    tri([(-.62 + x * .3, 2.13 + y * .3) for x, y in ((.12, .5), (-.3, -.06), (-.04, -.06), (-.14, -.5), (.3, .1), (.05, .1))], 0, M(ACC, 'emit', 1.1)); bolt = bpy.context.scene.collection.objects[-1]; bolt.rotation_euler = (radians(90), 0, 0); bolt.location = (0, -.068, 0)
with part('low_case', (2.72, 3.0, 0)): showcase(1.7, .52, 1.12, [.34, .73], 5, None, 2); box((1.72, .54, .03), (0, 0, 1.115), M(WHITE, 'gloss')); laptop((-.45, 0, 1.13), (0, 0, 8), 0); laptop((.1, .0, 1.13), (0, 0, -4), 1); headphones((.6, 0, 1.13), (0, 0, 20), ACC, 1.3)
with part('old_shelf', (-2.95, 3.14, 0)):
    for z in (1.28, 1.72):
        box((1.5, .3, .03), (0, 0, z), M(WHITE)); box((1.504, .012, .04), (0, -.15, z - .003), M(BLUE))
        for i in range(5): goods(-.58 + i * .29, .0, z + .015, i * 5 + int(z * 10), .9)
with part('bin', (1.0, .35, 0)): cyl(.13, .4, (0, 0, .2), M(DARK), r2=.16); cyl(.163, .035, (0, 0, .39), M(BLUE), bev=.006, r2=.166); cyl(.135, .004, (0, 0, .409), M('12151d'), bev=0)
with part('plant', (-3.6, -3.2, 0)):
    cyl(.15, .34, (0, 0, .17), M(WHITE), r2=.2); cyl(.18, .02, (0, 0, .33), M('4a3428'), bev=0)
    for i in range(11):
        a = i * 2.4; h = .5 + .35 * ((i * 7) % 5) / 5; tip = (cos(a) * .32, sin(a) * .32, .34 + h * .8); wire([(0, 0, .32), (cos(a) * .1, sin(a) * .1, .34 + h * .6), tip], .008, M('3f8a4c'))
        ball(.13, (cos(a) * .27, sin(a) * .27, .34 + h * .78), M(['4fae5b', '3f9a50', '6cc26a'][i % 3]), scale=(1.15, .5, .16), rot=(0, 25, math.degrees(a)), sub=1)
with part('notices', (X0, -2.65, 1.55), (0, 0, 90)):
    box((1.1, .03, .7), (0, -.015, 0), M(BLUE)); box((1.03, .034, .63), (0, -.016, 0), M('f7f9fc'), bev=.002)
    for i in range(9): box((.15, .004, [.19, .14, .17][i % 3]), (-.36 + (i % 4) * .235, -.036, .15 - (i // 4) * .24 + (i % 3) * .02), M([ACC, WHITE, '9fd0ff', 'ffb3a8'][(i * 3) % 4]), bev=0, rot=(0, (i % 5 - 2) * 3, 0)); box((.09, .002, .01), (-.36 + (i % 4) * .235, -.0395, .17 - (i // 4) * .24), M('5b6676'), bev=0)
with part('gumball', (-1.7, -3.35, 0)):
    cyl(.13, .06, (0, 0, .03), M(DARK)); cyl(.05, .5, (0, 0, .3), M('ff5a4d')); box((.24, .24, .2), (0, 0, .64), M('ff5a4d')); box((.09, .02, .07), (0, .125, .62), M('c9ced6', 'metal'))
    for i in range(46): r = .11 * math.sqrt(random.random()); a = random.random() * 6.3; ball(.026, (r * cos(a), r * sin(a), .78 + random.random() * .13), M(['ff5a4d', ACC, '35a7ff', '5ad08a', 'a07aff'][i % 5], 'gloss'), sub=1)
    ball(.165, (0, 0, .87), M(WHITE, 'glass')); cyl(.1, .05, (0, 0, 1.03), M('ff5a4d'), r2=.06)
with part('clock', (-2.75, 3.29, 2.32)):
    cyl(.25, .05, (0, -.02, 0), M(BLUE), rot=(90, 0, 0), n=20); cyl(.22, .052, (0, -.022, 0), M(WHITE), rot=(90, 0, 0), n=20, bev=0)
    for i in range(12): a = i * pi / 6; box((.014 if i % 3 else .02, .004, .035 if i % 3 else .05), (sin(a) * .18, -.05, cos(a) * .18), M(DARK), bev=0, rot=(0, math.degrees(a), 0))
with part('racks'):
    for x, y, w, rows, t in ((3.72, -1.2, 2.0, [.68, 1.12, 1.56], 'ACCESSORIES'), (3.72, .95, 1.7, [.65, 1.04, 1.4, 1.76], 'GAMING')):
        with grp((x, y, 0), (0, 0, -90)): showcase(w, .5, 2.28, rows, 0, t, 0, False)
with part('street', (0, 0, -.14)):
    box((40, 3.5, .1), (0, -5.55, -.05), M('d5dae1'), bev=0); box((40, 7, .1), (0, -10.7, -.17), M('5b6472'), bev=0); box((40, 3, .1), (0, -15.4, -.05), M('d5dae1'), bev=0); box((40, .2, .12), (0, -7.25, -.05), M('eef1f5'), bev=0)
    for i in range(20): box((.012, 3.4, .004), (-14 + i * 1.5, -5.55, .001), M('b4bcc8'), bev=0)
    for i in range(9): box((1.5, .12, .01), (-14 + i * 3.6, -10.6, -.115), M(WHITE), bev=0)
    cols = ['e39a78', '8fb4d9', 'f2dca6', 'a9cfa4', 'd99ab0']
    for i in range(9):
        x = -20 + i * 5; h = 6 + 2.4 * abs(sin(i * 2.1)); box((4.9, 4, h), (x, -19, h / 2), M(cols[i % 5]), bev=.05); box((5, 4.1, .25), (x, -19, h), M(WHITE), bev=.03)
        box((4.3, .1, 2.1), (x, -16.96, 1.15), M('5f86ad', 'gloss')); box((4.7, .7, .1), (x, -16.7, 2.5), M([BLUE, 'ff5a4d', ACC, '2f9e8f'][i % 4]), rot=(14, 0, 0))
        for a in range(3):
            for b in range(int((h - 3) / 1.9)): box((.95, .1, 1.25), (x + (a - 1) * 1.45, -16.98, 4 + b * 1.9), M(WHITE)); box((.8, .14, 1.1), (x + (a - 1) * 1.45, -16.93, 4 + b * 1.9), M('6f9cc8', 'gloss'), bev=0)
    for x, y in ((-1.0, -6.6), (6.4, -6.5), (2.6, -14.8), (-7.5, -14.8), (-6.2, -6.6)):
        cyl(.1, 2.3, (x, y, 1.1), M('7a5a44'), r2=.07, n=7)
        for dx, dy, dz, r in ((0, 0, 2.7, .85), (.55, .2, 2.35, .6), (-.5, -.1, 2.45, .62)): ball(r, (x + dx, y + dy, dz), M('5fae5c' if dz > 2.5 else '4f9c50'), sub=2, rot=(0, 0, dx * 90))
    for x, y, c, van, r in ((4.0, -8.6, BLUE, 0, 0), (-4.4, -8.6, ACC, 0, 0), (-.6, -12.6, WHITE, 1, 180)):
        with grp((x, y, -.12), (0, 0, r)):
            H = .95 if van else .5; box((4.0, 1.75, .62), (0, 0, .62), M(c), bev=.12); 
            box((3.0 if van else 2.2, 1.6, H + .15), (-.35 if van else -.1, 0, .9 + H / 2), M(c), bev=.2); box((2.7 if van else 1.9, 1.63, H - .15), (-.3 if van else -.1, 0, .95 + H / 2), M('27364f', 'gloss'), bev=.05)
            for s in (-1, 1):
                box((.06, .3, .13), (2.0, s * .6, .7), lit(.8), bev=.01); box((.06, .3, .13), (-2.0, s * .6, .7), M('ff5a4d'), bev=.01)
                for q in (-1.2, 1.2): cyl(.35, .24, (q, s * .8, .35), M('1b1f29'), rot=(90, 0, 0)); cyl(.19, .26, (q, s * .8, .35), M('c9ced6', 'metal'), rot=(90, 0, 0))
            box((4.1, 1.8, .12), (0, 0, .38), M('2a3142'))
    cyl(.05, 4, (1.75, -6.85, 2), M(DARK)); box((.9, .12, .08), (1.4, -6.85, 4), M(DARK)); cyl(.14, .55, (-3.7, -6.75, .28), M('ff5a4d')); ball(.14, (-3.7, -6.75, .56), M('ff5a4d'))
store_tops = tops[:]; tops.clear()

# ------------------------------------------------------------------ props, each at its own origin
with part('headphones_box'): box((.2, .11, .24), (0, 0, .12), M(WHITE), bev=.004); box((.202, .112, .05), (0, 0, .03), M(BLUE), bev=0); text('HEADPHONES', .022, (0, -.0575, .03), M(WHITE), rot=(90, 0, 0)); [headphones((0, -.066, .055), (0, 0, 0), ACC, .8)]
with part('headphones'): box((.1, .1, .02), (0, 0, .01), M(DARK)); cyl(.01, .2, (0, 0, .11), M('c9ced6', 'metal')); headphones((0, 0, .02), (0, 0, 0), 'ff5a4d', 1.15)
for i, c in enumerate((BLUE, 'ff5a4d', '5ad08a')):
    with part('mouse_box_%d' % i):
        box((.15, .1, .19), (0, 0, .095), M(WHITE), bev=.004); box((.152, .102, .04), (0, 0, .165), M(c), bev=0); text('MOUSE', .024, (0, -.0525, .165), M(WHITE), rot=(90, 0, 0))
        with grp((0, -.052, .075), (90, 0, 0), 1.0): rbox(.058, .095, .026, .024, (0, 0, 0), M(DARK)); box((.004, .032, .003), (0, .024, .027), M(c), bev=0); [box((.0012, .04, .002), (0, .026, .0262), M('8d949e'), bev=0)]
    with part('pad_box_%d' % i): box((.24, .1, .2), (0, 0, .1), M(DARK), bev=.004); box((.242, .102, .038), (0, 0, .178), M(c), bev=0); text('CONTROLLER', .025, (0, -.0525, .178), M(WHITE), rot=(90, 0, 0)); [controller((0, -.05, .09), (90, 0, 0), WHITE)]
    with part('keyboard_box_%d' % i):
        box((.42, .07, .19), (0, 0, .095), M(WHITE), bev=.004); box((.422, .072, .035), (0, 0, .17), M(c), bev=0); text('KEYBOARD', .025, (0, -.0375, .17), M(WHITE), rot=(90, 0, 0)); box((.36, .012, .1), (0, -.035, .08), M(DARK), bev=.004)
        for r in range(4):
            for k in range(12 if r else 6): box((.0235 if r else .05, .006, .018), (((k - 5.5) * .0285) if r else (k - 2.5) * .057, -.043, .046 + r * .0225), M('dfe5ec' if (k + r) % 5 else c), bev=.001)
with part('speaker_a'): speaker((0, 0, 0), DARK, 1.12)
with part('speaker_b'):
    box((.24, .13, .15), (0, 0, .085), M(BLUE), bev=.03); [cyl(.045, .012, (x, -.066, .085), M(DARK), rot=(90, 0, 0)) for x in (-.06, .06)]; [cyl(.02, .016, (x, -.068, .085), M(ACC), rot=(90, 0, 0)) for x in (-.06, .06)]; wire([(-.09, 0, .15), (-.05, 0, .2), (.05, 0, .2), (.09, 0, .15)], .008, M(DARK)); box((.2, .1, .02), (0, 0, .01), M(DARK))
for i in range(3):
    with part('monitor_%d' % i):
        box((.17, .14, .014), (0, 0, .007), M(DARK if i else WHITE)); box((.04, .025, .13), (0, .03, .07), M(DARK if i else WHITE))
        with grp((0, 0, .235), (90, 0, 0)):
            rbox(.29, .24, .02, .008, (0, 0, -.015), M(DARK if i else WHITE))
            with grp((0, 0, .006)): picture(.27, .215, i, .9)
with part('battery_pack'):
    box((.16, .012, .23), (0, 0, .115), M(ACC), bev=.004); box((.161, .0135, .055), (0, 0, .195), M(DARK), bev=.002); text('AA', .046, (0, -.0075, .195), M(ACC), rot=(90, 0, 0))
    for i in range(4): x = -.05 + i * .0333; cyl(.0145, .09, (x, -.02, .085), M('20242e')); cyl(.0149, .034, (x, -.02, .115), M('e8862e', 'metal'), bev=0); cyl(.0055, .01, (x, -.02, .134), M('dfe5ec', 'metal'), bev=0)
    box((.145, .036, .125), (0, -.022, .085), M(WHITE, 'glass'), bev=.008)
with part('cable_pack'):
    box((.16, .012, .24), (0, 0, .12), M(BLUE), bev=.004); box((.161, .0135, .05), (0, 0, .21), M(WHITE), bev=.002); text('USB', .042, (0, -.0075, .21), M(BLUE), rot=(90, 0, 0))
    for r in (.03, .038, .046): torus(r, .0045, (0, -.018, .11), M(WHITE), rot=(90, 0, 0))
    for x in (-.018, .018): box((.015, .01, .036), (x, -.018, .046), M(DARK), bev=.002); box((.01, .006, .013), (x, -.018, .023), M('c9ced6', 'metal'), bev=0)
with part('monitor_stand'): showcase(1.12, .5, .9, [.34], 4, None, 1); box((1.14, .52, .03), (0, 0, .9), M(WHITE, 'gloss'))
with part('white_bench'):   # simple seat, faces +y
    box((2.2, .42, .06), (0, 0, .43), M(WHITE)); box((2.204, .424, .014), (0, 0, .405), M(BLUE), bev=0); [box((.06, .36, .4), (x, 0, .2), M(TRIM, 'metal')) for x in (-.95, .95)]
with part('sofa'):   # three joined chairs, face +y
    for i in range(3):
        x = (i - 1) * .55; box((.5, .46, .1), (x, 0, .43), M(BLUE), bev=.03); box((.5, .09, .42), (x, -.24, .68), M(BLUE), bev=.03, rot=(8, 0, 0)); box((.3, .02, .05), (x, -.188, .84), M(ACC), bev=.004, rot=(8, 0, 0))
    box((1.6, .08, .05), (0, 0, .35), M(DARK)); [box((.05, .44, .05), (x, 0, .03), M(DARK)) and box((.05, .05, .34), (x, 0, .2), M(DARK)) for x in (-.6, .6)]; [box((.05, .4, .04), (x, 0, .56), M(DARK), bev=.01) for x in (-.275, .275)]
with part('desk'):   # faces +x in the room after a turn
    box((1.24, .6, .04), (0, 0, .9), M(WHITE, 'gloss')); box((1.244, .604, .012), (0, 0, .885), M(ACC), bev=0); box((.38, .54, .84), (-.4, .01, .46), M(BLUE)); [box((.32, .014, .2), (-.4, -.265, .72 - k * .24), M('2f74ea')) and box((.14, .014, .016), (-.4, -.278, .78 - k * .24), M('e8ecf1', 'metal')) for k in range(3)]; [box((.05, .05, .88), (.57, y, .44), M(TRIM, 'metal')) for y in (-.25, .25)]
    with grp((0, 0, 0)): cutting_mat(.72, .44, .921)
with part('desk_chair'):
    [box((.26, .05, .03), (cos(a) * .13, sin(a) * .13, .06), M(DARK), rot=(0, 0, math.degrees(a))) for a in (0, 1.257, 2.513, 3.77, 5.027)]; cyl(.025, .34, (0, 0, .25), M('c9ced6', 'metal')); box((.44, .44, .08), (0, 0, .46), M(BLUE), bev=.025); box((.4, .06, .46), (0, .2, .77), M(BLUE), bev=.025); box((.05, .04, .3), (0, .24, .56), M(DARK))
with part('pc'): pc((0, 0, 0), (0, 0, 0))
with part('pc_sign'): box((1.5, .05, .28), (0, 0, 0), M(BLUE)); box((1.504, .054, .028), (0, 0, -.135), M(ACC), bev=0); sign('CUSTOM PCs', .16, (0, -.03, .01))
with part('press'):
    box((.72, .6, .08), (0, 0, .04), M(DARK)); box((.7, .58, .78), (0, 0, .47), M(BLUE), bev=.02); box((.56, .02, .44), (0, -.29, .38), M('2f74ea')); box((.16, .02, .024), (0, -.31, .54), M('e8ecf1', 'metal')); [box((.36, .006, .012), (0, -.303, .24 + i * .03), M(DARK), bev=0) for i in range(5)]
    for i in range(8): box((.086, .006, .05), (-.301 + i * .086, -.29, .8), M(ACC if i % 2 else DARK), bev=0)
    box((.76, .64, .045), (0, 0, .875), M(WHITE)); [cyl(.028, .62, (x, .12, 1.2), M('c9ced6', 'metal')) and cyl(.05, .05, (x, .12, .92), M(DARK)) for x in (-.29, .29)]
    box((.76, .4, .18), (0, .05, 1.55), M(ACC), bev=.025); text('SCREEN PRESS', .075, (0, -.153, 1.55), M(DARK), rot=(90, 0, 0)); cyl(.045, .16, (0, 0, 1.4), M('c9ced6', 'metal')); box((.3, .24, .05), (0, 0, 1.31), M(DARK)); box((.27, .21, .02), (0, 0, 1.28), M('ff5a4d')); cyl(.03, .02, (.29, -.295, .7), M('ff5a4d', 'emit', .6), rot=(90, 0, 0)); cyl(.02, .06, (.3, .05, 1.67), M('5ad08a', 'emit', 1.6))
    phone_open((0, -.02, .9), (0, 0, 90))
for i, (c, c2, name) in enumerate(((BLUE, ACC, 'BLASTER'), ('ff5a4d', '35a7ff', 'MAZE'))):
    with part('arcade_%d' % i):
        prof = [(.36, 0), (-.3, 0), (-.3, .78), (-.42, .84), (-.42, .93), (-.14, 1.02), (-.02, 1.55), (-.32, 1.64), (-.32, 1.87), (.36, 1.87)]
        def slab(w, x, shrink, m):
            cy = sum(a for a, _ in prof) / 10; cz = sum(b for _, b in prof) / 10; pr = [(cy + (a - cy) * shrink, cz + (b - cz) * shrink) for a, b in prof]; n = len(pr)
            me = bpy.data.meshes.new('a'); bm = bmesh.new(); L = [bm.verts.new((x - w / 2, a, b)) for a, b in pr]; R = [bm.verts.new((x + w / 2, a, b)) for a, b in pr]
            bm.faces.new(L); bm.faces.new(R[::-1]); [bm.faces.new((L[k], L[(k + 1) % n], R[(k + 1) % n], R[k])) for k in range(n)]
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), m)
        slab(.7, 0, .97, M(DARK)); [slab(.04, x, 1.0, M(c)) for x in (-.37, .37)]
        box((.66, .02, .19), (0, -.325, 1.755), M(c2, 'emit', .9)); text(name, .13, (0, -.338, 1.755), M(WHITE, 'emit', 1.6), rot=(90, 0, 0), ex=.004)
        with grp((0, -.28, .975), (17.8, 0, 0)):
            box((.68, .27, .02), (0, 0, .012), M(c)); [ (cyl(.008, .07, (x, 0, .05), M('c9ced6', 'metal')), ball(.024, (x, 0, .09), M('ff5a4d', 'gloss'))) for x in (-.23, .12)]
            [cyl(.016, .016, (x0 + (k % 3) * .042, .03 - (k // 3) * .05, .026), M([ACC, WHITE, '5ad08a', '35a7ff', 'ff5a4d', 'a07aff'][k], 'gloss')) for x0 in (-.16, .19) for k in range(6) if x0 < 0 or k % 3 < 3]
        box((.3, .02, .34), (0, -.3, .4), M('3a4256')); [box((.07, .012, .1), (x, -.312, .46), M('15171b')) and box((.03, .008, .012), (x, -.32, .47), M('ff5a4d', 'emit', 1.5), bev=0) for x in (-.07, .07)]
        box((.74, .012, .05), (0, -.306, .06), M(c2)); [box((.03, .012, 1.0), (x * .388, 0, 1.2), M(c2), bev=0, rot=(14, 0, 0)) for x in (-1, 1)]
with part('pic_handheld'): picture(.19, .15, 0, .9)   # lies flat, for the repair bench
with part('pc_window'):
    for i, c in enumerate(('ff4fa3', '35c7ff', '5ad08a')):
        x, y = -.066 + i * .066, .045; cyl(.029, .002, (x, y, 0), M('171c28'), bev=0, n=16); torus(.026, .002, (x, y, .001), M(c, 'emit', 1.6))
        for a in range(6): box((.018, .007, .0015), (x + cos(a * 1.047) * .012, y + sin(a * 1.047) * .012, .0015), M(c, 'emit', .6), bev=0, rot=(0, 0, a * 60 + 25))
        cyl(.005, .003, (x, y, .002), M('2a3142'), bev=0)
    box((.19, .04, .002), (0, -.03, 0), M('dfe5ec')); box((.19, .005, .0026), (0, -.054, 0), M(ACC, 'emit', 1.2), bev=0); text('FIG GPU', .02, (0, -.03, .0012), M(BLUE), ex=.0004)
prop_tops = tops[:]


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


os.makedirs(OUT, exist_ok=True)
pack(store_tops, 'store.glb'); pack(prop_tops, 'props.glb')
