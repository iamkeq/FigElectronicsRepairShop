"""Builds the shop (store.glb) and everything placed or sold in it (props.glb), all in style B.
blender --background --factory-startup --python tools/blender/store.py -- <output folder>"""
import sys, os
OUT = sys.argv[sys.argv.index('--') + 1]
HERE = os.path.dirname(os.path.abspath(__file__))
for f in ('kit.py', 'forms.py', 'goods.py'): exec(open(os.path.join(HERE, f)).read())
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



# ------------------------------------------------------------------ the building
X0, X1, FY, BY = -4.0, 4.0, -3.7, 3.3
with part('shell'):
    box((8.2, 7.3, .1), (0, -.2, -.06), M('b9c2cd'), bev=0)
    T = .8
    for i in range(10):
        for j in range(9): box((T - .007, T - .007, .012), (X0 + T * (i + .5), FY + T * (j + .5) - .02, -.006), M('floor', 'floor'), bev=.0025)
    W = M('wall', 'wall')
    for (x, y), w, r in [((0, BY), 8.0, 0), ((X0, -.2), 7.0, 90), ((X1, -.2), 7.0, -90)]:
        with grp((x, y, 0), (0, 0, r)):
            box((w + .2, .1, 3.02), (0, .05, 1.51), W, bev=0); n = round(w / 1.3)
            for i in range(n):   # wall panels with a real gap and planed edges
                pw = w / n; gem(pw - .012, 2.38, .008, (-w / 2 + pw * (i + .5), 0, 1.325), W, cut=.004)
            stack([(0, w, .024, .001, M('8f9bab')), (.1, w, .024, .001, M('8f9bab')), (.12, w, .012, .001, M('8f9bab'))], back=.0)
            box((w, .034, .34), (0, -.012, 2.73), M(BLUE), bev=0); box((w, .046, .018), (0, -.014, 2.555), steel(), bev=.004); box((w, .044, .02), (0, -.014, 2.575), M(ACC), bev=0); box((w, .046, .018), (0, -.014, 2.9), steel(), bev=.004)
            for i in range(1, n): box((.01, .036, .34), (-w / 2 + i * w / n, -.0125, 2.73), M(DEEP), bev=0)
    for x, y, r in ((-1.1, BY, 0), (3.4, BY, 0), (X0, -1.95, 90), (X0, 1.75, 90), (X1, -2.4, -90)):   # sockets
        with grp((x, y, .34), (0, 0, r)): gem(.15, .085, .012, (0, -.006, 0), M(WHITE), cut=.008, rim=M('d3dae3')); [box((.008, .003, .018), (q + s * .012, -.019, 0), M(INK), bev=0) for q in (-.035, .035) for s in (-1, 1)]
    box((8.2, 7.3, .1), (0, -.2, 3.05), M(WHITE, 'wall'), bev=0)
    for i in range(1, 8): box((.022, 7.2, .012), (X0 + i, -.2, 2.996), M('cfd6df'), bev=.003)
    for i in range(1, 8): box((8, .022, .012), (0, FY + i - .1, 2.996), M('cfd6df'), bev=.003)
    for x in (-2.5, 0, 2.5):
        for y in (2.0, -.45, -2.5):   # light panels: steel tray, two tubes, cross blades
            for s in (-1, 1): box((1.29, .035, .05), (x, y + s * .19, 2.975), steel(), bev=.008); box((.035, .4, .05), (x + s * .63, y, 2.975), steel(), bev=.008)
            box((1.23, .35, .01), (x, y, 2.985), lit(1.45), bev=0); [box((.012, .35, .022), (x - .5 + k * .2, y, 2.972), M(WHITE), bev=0) for k in range(6)]; box((1.23, .02, .024), (x, y, 2.971), M(WHITE), bev=0)
    for x, y in ((-1.25, .75), (1.25, .75)):   # air vents
        gem(.5, .5, .018, (x, y, 2.998), M('e6ebf1'), rot=(90, 0, 0), cut=.02, rim=steel())
        for k in range(6): box((.38, .03, .006), (x, y - .16 + k * .064, 2.977), M('aab4c2'), rot=(35, 0, 0), bev=0)
    for x, y in ((-1.25, -1.5), (1.25, -1.5), (1.25, 2.6)): cyl(.035, .012, (x, y, 2.99), steel(), n=10); cyl(.01, .04, (x, y, 2.97), steel(), n=6); cyl(.022, .004, (x, y, 2.948), steel(), n=8)
    with grp((3.72, 3.02, 2.45), (0, 0, -45)):   # security camera in the corner
        beam((0, .3, .05), (0, .08, .02), .014, .012, steel()); stack([(-.11, .075, .07, .016, M(WHITE)), (.09, .08, .075, .016, M(WHITE)), (.1, .06, .055, .012, M(INK))], (0, 0, 0), rot=(105, 0, 0)); cyl(.022, .01, (0, -.104, -.027), M('35507a', 'gloss'), rot=(105, 0, 0), n=10)
with part('front', (0, FY, 0)):
    fr = M('3a4252', 'metal'); g = M(WHITE, 'glass')
    box((8.2, .12, .42), (0, 0, 2.81), M(BLUE), bev=0); box((8.2, .15, .02), (0, 0, 2.61), steel(), bev=.004); box((8.2, .14, .025), (0, 0, 2.588), M(ACC), bev=0)
    with grp((.9, .066, 2.81), (0, 0, 180)):
        gem(2.9, .34, .014, (0, .004, 0), M(DEEP), cut=.02, rim=steel()); text('FIG ELECTRONICS', .22, (.14, -.012, 0), lit(1.0), rot=(90, 0, 0), ex=.01); bolt(.24, (-1.24, -.01, 0), M(ACC), .02)
    sign('FIG ELECTRONICS', .3, (0, -.066, 2.81))
    posts = (-3.98, -3.07, -1.97, -.63, .71, 2.05, 3.39, 3.98)
    for x in posts: box((.066, .13, 2.6), (x, 0, 1.3), fr, bev=.012); box((.026, .15, 2.6), (x, 0, 1.3), fr, bev=.005); box((.1, .16, .06), (x, 0, .03), M(NAVY), bev=.01)
    for a, b in ((-3.98, -3.07), (-1.97, 3.98)):
        box((b - a, .13, .1), ((a + b) / 2, 0, .05), fr, bev=.014); box((b - a, .15, .022), ((a + b) / 2, 0, .11), fr, bev=.005); box((b - a, .008, 2.5), ((a + b) / 2, 0, 1.3), g, bev=0)
        inner = [p for p in posts if a <= p <= b]
        for p, q in zip(inner, inner[1:]):
            for x, s in ((p, 1), (q, -1)): box((.012, .03, 2.4), (x + s * .038, 0, 1.33), M(INK), bev=0)   # rubber seals
            for k in range(int((q - p - .1) / .13)): x = p + .11 + k * .13; me = bpy.data.meshes.new('d'); me.from_pydata([(x, .006, 1.07), (x + .05, .006, 1.07), (x + .08, .006, 1.15), (x + .03, .006, 1.15)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), M(BLUE if k % 4 == 0 else 'dfe9f5'))
    box((8.0, .13, .08), (0, 0, 2.54), fr, bev=.012); box((1.1, .13, .07), (-2.52, 0, 2.12), fr, bev=.012); box((1.04, .008, .4), (-2.52, 0, 2.34), g, bev=0)
    with grp((-2.2, .09, 2.17)): block(.24, .06, .055, STEEL, m=steel()); beam((-.08, .0, .0), (-.02, .16, -.005), .009, .009, steel()); beam((-.02, .16, -.005), (-.2, .04, -.03), .009, .009, steel())   # door closer
    stack([(0, 1.34, .84, .04, M(NAVY)), (.012, 1.3, .8, .035, M(NAVY))], (-2.52, .62, 0)); [box((1.2, .012, .004), (-2.52, .27 + k * .035, .013), M('3a4663'), bev=0) for k in range(21) if not 7 < k < 13]; text('WELCOME', .17, (-2.52, .62, .0135), M('c3ccd9'), rot=(0, 0, 180), ex=.0006)
with part('door'):   # hinge at x 0
    fr = M(BLUE, 'metal')
    for x in (.03, .95): box((.075, .052, 2.06), (x, 0, 1.045), fr, bev=.012)
    for z, h in ((.1, .17), (2.035, .09)): box((.9, .05, h), (.49, 0, z), fr, bev=.01)
    gem(.84, .1, .006, (.49, -.026, .1), steel(), cut=.01); gem(.84, .1, .006, (.49, .026, .1), steel(), rot=(0, 0, 180), cut=.01)
    box((.86, .008, 1.9), (.49, 0, 1.07), M(WHITE, 'glass'), bev=0)
    for x in (.07, .91): box((.012, .024, 1.84), (x, 0, 1.08), M(INK), bev=0)
    for z in (.3, 1.05, 1.8): cyl(.018, .1, (0, .03, z), steel(), n=8)
    for y in (-.065, .065): pipe([Vector(p) for p in ((.89, y * .3, .82), (.86, y, .86), (.86, y, 1.38), (.89, y * .3, 1.42))], .014, M('e8ecf1', 'metal'), 8); cyl(.024, .012, (.94, y * .45, 1.1), steel(), rot=(90, 0, 0), n=10)
    gem(.16, .06, .004, (.79, .006, .7), M(WHITE), rot=(0, 0, 180), cut=.006); text('PULL', .036, (.79, .0115, .7), M(BLUE), rot=(90, 0, 180)); gem(.16, .06, .004, (.79, -.004, .7), M(WHITE), cut=.006); text('PUSH', .036, (.79, -.0095, .7), M(BLUE), rot=(90, 0, 0))
with part('counter', (-1.65, .35, 0)):
    L = 4.7; fr = steel(); gl = M(WHITE, 'glass'); N = 5; bay = (L - .03) / N
    for i in range(6): [foot(-L / 2 + .12 + i * (L - .24) / 5, y) for y in (-.25, .25)]
    stack([(.05, L - .02, .6, .02, M(NAVY)), (.085, L, .64, .025, M(NAVY)), (.09, L, .64, .025, M(BLUE)), (.292, L, .64, .025, M(BLUE)), (.292, L + .02, .66, .03, fr), (.322, L + .02, .66, .03, fr)])
    box((L - .05, .59, .004), (0, 0, .3225), M('eef2f7'), bev=0)
    for i in range(N):
        x = -L / 2 + .015 + bay * (i + .5); gem(bay - .05, .15, .014, (x, -.32, .19), M(LITE), cut=.012, rim=M(DEEP)); box((bay - .12, .008, .012), (x, -.336, .19), M(ACC), bev=0)
        with grp((x, 0, 0), (0, 0, 180)): [drawer(s * bay / 4, -.32, .19, bay / 2 - .03, .17) for s in (-1, 1)]
    for i in range(N + 1):
        x = -L / 2 + .015 + i * bay
        for y in (-.3, .3): box((.032, .032, .6), (x, y, .62), fr, bev=.007); box((.05, .05, .012), (x, y, .329), fr, bev=.004)
        bracket(x if 0 < i < N else x * .99, .612, .285, -.14, fr, .05, .005)
    for y in (-.32, .32): box((L + .05, .038, .042), (0, y, .917), fr, bev=.009); gem(L - .02, .024, .005, (0, y - .019 if y < 0 else y + .019, .917), M(BLUE), rot=(0, 0, 0 if y < 0 else 180), cut=.004)
    for x in (-1, 1): box((.038, .68, .042), (x * (L / 2 + .006), 0, .917), fr, bev=.009); box((.006, .56, .58), (x * (L / 2 - .01), 0, .61), gl, bev=0); [stack([(.893, .06, .06, .014, M(NAVY)), (.936, .06, .06, .014, M(NAVY)), (.941, .05, .05, .012, M(NAVY))], (x * (L / 2 + .005), y, 0)) for y in (-.32, .32)]
    box((L - .02, .006, .58), (0, -.305, .61), gl, bev=0); box((L, .62, .012), (0, 0, .932), gl, bev=0)
    box((L - .06, .4, .01), (0, .05, .621), M('dff1fa', 'glass'), bev=0); gem(L - .08, .022, .006, (0, -.15, .618), M(BLUE), cut=.003, rim=fr); box((L - .08, .012, .012), (0, .25, .62), M('bfe3f2', 'gloss'), bev=.003)
    box((L - .1, .016, .014), (0, -.28, .889), lit(2.4), bev=0); box((L - .1, .016, .014), (0, .28, .889), lit(2.4), bev=0)
    for z in (.334, .885): box((L - .06, .03, .016), (0, .305, z), fr, bev=.004)
    for i in range(N):   # sliding doors on your side
        x = -L / 2 + .015 + bay * (i + .5)
        for s in (-1, 1): box((bay / 2 - .02, .005, .53), (x + s * bay / 4, .3 + s * .006, .61), gl, bev=0); torus(.022, .005, (x + s * (bay / 2 - .09), .308 + s * .006, .6), fr, rot=(90, 0, 0)); box((.012, .01, .53), (x + s * .008, .3 + s * .006, .61), fr, bev=.003)
        block(.05, .026, .032, ACC, (x, .32, .342), m=fr); cyl(.008, .008, (x, .336, .358), M(ACC), rot=(90, 0, 0), n=8)
    for i in range(13):
        x = -2.2 + i * .366; goods(x, -.02, .325, i * 5 + 1, .95, True)
        with grp((x, .05, .627), (0, 0, 180 * (i % 2))):
            j = i % 4; c = POP[i % 5]
            if j == 0: wedge((0, 0, 0), .17, .11); controller((0, -.02, .034), (32, 0, 0), c)
            elif j == 1: stand_phone((0, 0, 0), i, NAVY, (0, 0, 0), .95)
            elif j == 2: wedge((0, 0, 0), .17, .11); handheld((0, 0, .086), (66, 0, 0))
            else: camera((0, 0, 0), c, (0, 0, 14), 1.05)
        gem(.075, .034, .005, (x, -.27, .345), M(WHITE), rot=(-18, 0, 0), cut=.005, rim=fr); text('$%d' % (39 + (i * 37) % 160), .022, (x, -.2765, .3455), M('174a9f'), rot=(72, 0, 0))
    with grp((1.05, 0, 0)): cutting_mat(.78, .5, .938)
    with grp((.55, -.18, .94), (0, 0, 200)):   # card reader on its cradle
        stack([(0, .1, .15, .02, M(NAVY)), (.012, .1, .15, .02, M(NAVY)), (.022, .07, .1, .015, M(NAVY))])
        with grp((0, 0, .03), (14, 0, 0)):
            stack([(0, .07, .135, .014, M(INK)), (.006, .078, .143, .016, M(INK)), (.022, .078, .143, .016, M(INK)), (.028, .068, .133, .013, M(INK))]); rbox(.056, .042, .002, .004, (0, .038, .027), M('35a7ff', 'emit', .7), bev=0)
            for a in range(3):
                for b in range(4): block(.015, .011, .005, WHITE, (-.019 + a * .019, .004 - b * .0155, .027), m=M('dfe5ec' if b < 3 else ['ff5a4d', ACC, '5ad08a'][a]))
    cyl(.052, .012, (1.53, -.2, .945), M(NAVY), n=14); cyl(.046, .006, (1.53, -.2, .954), steel(), n=14); cyl(.043, .018, (1.53, -.2, .965), M(ACC, 'metal'), n=14, r2=.038, bev=0); cyl(.038, .012, (1.53, -.2, .98), M(ACC, 'metal'), n=14, r2=.02, bev=0); cyl(.007, .014, (1.53, -.2, .99), steel(), n=8); cyl(.012, .005, (1.53, -.2, .998), steel(), n=8)
    stack([(0, .064, .064, .018, M(WHITE)), (.03, .07, .07, .02, M(BLUE)), (.07, .078, .078, .022, M(WHITE)), (.098, .084, .084, .024, M(WHITE)), (.1, .092, .092, .027, M(INK)), (.112, .092, .092, .027, M(INK)), (.12, .07, .07, .02, M(INK))], (1.58, .22, .94))
    with grp((-.7, -.1, .94), (0, 0, 14)):   # promise sign in a clear holder
        stack([(0, .28, .1, .015, M(BLUE)), (.018, .28, .1, .015, M(BLUE)), (.028, .24, .05, .01, M(BLUE))]); box((.28, .006, .17), (0, 0, .11), M(WHITE), bev=.001); [box((.012, .016, .17), (x, 0, .11), steel(), bev=.003) for x in (-.142, .142)]
        for r in (0, 180):
            with grp((0, 0, 0), (0, 0, r)): text('NO FIX, NO FEE', .03, (.018, -.004, .118), M('main2'), rot=(90, 0, 0)); bolt(.05, (-.115, -.004, .118), M(ACC), .003); box((.2, .001, .004), (.02, -.0035, .092), M(ACC), bev=0)
    with grp((-.32, 0, .94)):   # receipt printer
        stack([(0, .14, .18, .02, M(NAVY)), (.07, .14, .18, .02, M(NAVY)), (.11, .12, .15, .02, M(NAVY))]); box((.094, .004, .016), (0, .05, .111), M(INK), bev=0, rot=(-10, 0, 0)); me = bpy.data.meshes.new('r'); me.from_pydata([(s * .04, y, z) for y, z in ((.05, .11), (.054, .14), (.066, .165), (.086, .178)) for s in (-1, 1)], [], [(k * 2, k * 2 + 1, k * 2 + 3, k * 2 + 2) for k in range(3)]); fin(me, (0, 0, 0), (0, 0, 0), M(WHITE)); cyl(.005, .004, (.05, .091, .05), M('5ad08a', 'emit', 1.5), rot=(90, 0, 0), n=6)
with part('till'):   # tablet on a stand, faces +y (the player)
    stack([(0, .22, .18, .035, M(WHITE)), (.014, .22, .18, .035, M(WHITE)), (.024, .16, .12, .025, M(WHITE))]); stack([(.018, .06, .045, .012, steel()), (.1, .042, .03, .008, steel()), (.23, .05, .034, .01, steel())], (0, -.035, 0)); box((.13, .03, .09), (0, -.034, .26), M(NAVY), bev=.01, rot=(-15, 0, 0))
    with grp((0, 0, .27), (0, 0, 180)):
        with grp((0, 0, 0), (75, 0, 0)):
            rbox(.41, .28, .012, .024, (0, 0, -.022), steel()); rbox(.4, .27, .012, .02, (0, 0, -.012), M(INK)); rbox(.37, .24, .001, .008, (0, 0, .0), M('12284f', 'emit', .7), bev=0)
            rbox(.34, .05, .001, .008, (0, .085, .001), M(BLUE, 'emit', .8), bev=0); cyl(.003, .001, (0, .127, .0005), M('35507a', 'gloss'), n=8, bev=0)
            for i in range(4): rbox(.075, .035, .001, .006, (-.127 + i * .085, -.085, .001), M([BLUE, '5ad08a', ACC, 'ff5a4d'][i], 'emit', .8), bev=0)
with part('computer'):   # faces -y in Blender (+z in the game)
    stack([(0, .27, .2, .04, M(NAVY)), (.01, .27, .2, .04, M(NAVY)), (.018, .2, .13, .03, M(NAVY))], (0, .03, 0)); stack([(.014, .07, .05, .012, steel()), (.1, .05, .032, .009, steel()), (.26, .06, .036, .01, steel())], (0, .065, 0))
    with grp((0, .02, .3), (90, 0, 0)):
        rbox(.5, .34, .02, .018, (0, 0, -.018), M(NAVY)); rbox(.47, .31, .001, .006, (0, 0, .0125), M('0c1526', 'gloss'), bev=0); rbox(.3, .18, .02, .02, (0, 0, -.034), M(INK)); rbox(.484, .324, .0095, .012, (0, 0, .002), M(INK), bev=.002); cyl(.003, .001, (0, .1575, .0125), M('35507a', 'gloss'), n=8, bev=0); cyl(.003, .001, (.22, -.158, .0125), M('5ad08a', 'emit', 1.5), n=6, bev=0)
    with grp((-.03, -.2, 0), (0, 0, 0)):
        stack([(0, .36, .13, .014, M('dfe5ec')), (.006, .37, .138, .016, M('dfe5ec')), (.014, .35, .122, .012, M('c3ccd9'))])
        for r in range(4):
            for i in range(12 if r < 3 else 7): kw = .0225 if r < 3 else (.036 if i != 3 else .06); block(kw, .021, .009, WHITE, ((i - (5.5 if r < 3 else 3)) * (.0275 if r < 3 else .0455) + (0 if r < 3 else (.012 if i > 3 else -.012 if i < 3 else 0)), .04 - r * .0265, .0135), m=M(WHITE if (i + r) % 7 else BLUE), cut=.003, lip=.0025)
    carve(pad(.058, .096, .036, 3, lambda x, y, z, p: (p[0], p[1], max(p[2], -.008) + .006 * y)), .25, [M('dfe5ec')], loc=(.21, -.2, .008), res=7, rough=.0005); cyl(.006, .006, (.21, -.172, .027), M(BLUE), rot=(0, 90, 0), n=8)
with part('workbench', (-.2, 2.86, 0)):   # faces the player, who stands at smaller y
    L = 3.4; fr = steel()
    stack([(.846, L + .02, .77, .02, fr), (.858, L + .02, .77, .02, fr), (.86, L + .06, .8, .025, M(ACC)), (.868, L + .06, .8, .025, M(WHITE)), (.893, L + .06, .8, .025, M(WHITE)), (.9, L + .045, .785, .022, M(WHITE))])
    for i in range(6): [foot(-L / 2 + .06 + i * (L - .12) / 5, y, .03) for y in (-.27, .32)]
    for x in (-1, 1):
        for y in (-.33, .33): box((.045, .045, .8), (x * (L / 2 - .02), y, .45), fr, bev=.009)
    for i in range(5):
        w = L / 5; x = -L / 2 + w * (i + .5)
        if i in (0, 4, 2):
            stack([(.05, w - .05, .68, .02, M(NAVY)), (.1, w - .04, .7, .02, M(NAVY)), (.105, w - .04, .7, .02, M(BLUE)), (.846, w - .04, .7, .02, M(BLUE))], (x, .02, 0))
            for z, h in ((.75, .16), (.56, .19), (.29, .32)): drawer(x, -.33, z, w - .07, h, True, z > .7)
        else:
            box((w - .02, .012, .72), (x, .36, .48), M('b8c4d4')); [gem(w - .04, .08, .008, (x, .352, .16 + k * .092), M('dfe6ef'), cut=.002) for k in range(8)]
            for z in (.13, .47):
                stack([(z - .02, w - .03, .64, .015, fr), (z, w - .03, .64, .015, fr)], (x, .03, 0)); gem(w - .06, .026, .006, (x, -.29, z - .01), M(BLUE), cut=.003)
            carton((x - .13, .06, .13), .28, .26, .24, 'c99b66', 'a87a48'); carton((x + .17, .04, .13), .2, .24, .17, 'c99b66', 'a87a48'); carton((x + .17, .05, .302), .17, .2, .1, 'd8ad78', 'a87a48')
            for k in range(3):   # parts bins with sloped fronts
                q = x - .19 + k * .19; c = [BLUE, 'ff5a4d', ACC, '5ad08a'][(k + i) % 4]; stack([(0, .15, .3, .01, M(c)), (.05, .16, .32, .012, M(c)), (.056, .17, .33, .014, M(c)), (.13, .17, .24, .014, M(c))], (q, .08, .47)); box((.145, .2, .004), (q, .08, .6005), M(INK), bev=0); gem(.09, .03, .004, (q, -.088, .507), M(WHITE), cut=.003); [box((.03, .02, .03), (q - .04 + n * .027, .05 + (n % 2) * .05, .607), M(CHROME if n % 2 else '8d949e', 'metal'), rot=(n * 20, n * 15, n * 30)) for n in range(4)]
    with grp((.03, -.01, 0)): cutting_mat(1.04, .64, .896)
    # Power strip along the back of the bench
    block(.9, .05, .045, WHITE, (.55, .35, .9), cut=.008); [gem(.05, .032, .004, (.18 + k * .12, .326, .922), M('dfe6ef'), cut=.006, rim=M('b8c4d4')) for k in range(6)]; box((.02, .004, .014), (.93, .324, .922), M('ff5a4d', 'emit', .9), bev=.001)
    # Shelf over the bench for waiting jobs, lit from below
    stack([(1.49, 3.05, .41, .015, M(WHITE)), (1.496, 3.06, .42, .018, M(WHITE)), (1.519, 3.06, .42, .018, M(WHITE)), (1.5245, 3.05, .41, .015, M(WHITE))], (0, .22, 0)); gem(3.04, .036, .01, (0, .012, 1.507), M(BLUE), cut=.004, rim=fr); box((2.8, .03, .014), (0, .1, 1.483), lit(2.2), bev=0)
    for x in (-1.42, -.71, 0, .71, 1.42): bracket(x, 1.49, .43, .06, fr, .13, .009); box((.034, .01, .26), (x, .432, 1.37), fr, bev=.003)
with part('pegboard', (-.2, 3.29, 2.12)):
    fr = steel(); box((3.1, .02, .74), (0, 0, 0), M('dfe6ef'), bev=.003)
    for z in (-1, 1): box((3.16, .045, .035), (0, -.006, z * .385), fr, bev=.008)
    for x in (-1, 1): box((.035, .045, .74), (x * 1.5625, -.006, 0), fr, bev=.008); [stack([(0, .07, .07, .016, M(NAVY)), (.052, .07, .07, .016, M(NAVY)), (.058, .056, .056, .012, M(NAVY))], (x * 1.555, .025, z * .378), rot=(90, 0, 0)) for z in (-1, 1)]
    for i in range(45):
        for j in range(10): cyl(.0065, .002, (-1.5 + i * .0667, -.0105, -.32 + j * .071), M('8593a6'), rot=(90, 0, 0), n=5, bev=0)
    y = -.05; ste = M('c3cad4', 'metal')
    def hook(x, z): beam((x, -.01, z), (x, -.07, z), .005, .005, fr, 5); beam((x, -.07, z - .002), (x, -.075, z + .018), .005, .004, fr, 5)
    for i, c in enumerate(('ff5a4d', ACC, BLUE, '5ad08a', NAVY)):   # screwdrivers: planed grip, collar, blade and tip
        x = -1.38 + i * .115; hl = .11 + .008 * (i % 3); stack([(0, .018, .018, .005, M(c)), (.012, .03, .03, .009, M(c)), (hl * .55, .034, .034, .01, M(c)), (hl * .8, .022, .022, .007, M(c)), (hl, .026, .026, .008, M(c))], (x, y, .24), rot=(180, 0, 0)); cyl(.0115, .012, (x, y, .24 - hl - .006), M(INK), n=8); bl = .13 + i * .014; cyl(.0045, bl, (x, y, .234 - hl - bl / 2), ste, n=6, bev=0); stack([(0, .009, .009, .002, ste), (.018, .015, .003, .001, ste)], (x, y, .24 - hl - bl), rot=(180, 0, 0)); box((.052, .05, .008), (x, -.035, .215 - hl * .8), fr, bev=.002)
    for i in range(4):   # spanners: open jaw above, ring below
        x = -.7 + i * .115; h = .27 - i * .035; z0 = .24 - h; box((.02, .009, h), (x, y, z0 + h / 2 - .01), ste, bev=.004); hook(x, .245 - .006)
        with grp((x, y, z0 - .025)): cyl(.026 - i * .002, .013, (0, 0, 0), ste, rot=(90, 0, 0), n=12, bev=.002); cyl(.014 - i * .001, .0145, (0, 0, 0), M('707a8a'), rot=(90, 0, 0), n=6, bev=0)
        with grp((x, y, .245), (0, 15, 0)): [stack([(0, .017, .012, .003, ste), (.03, .015, .012, .003, ste), (.045, .009, .012, .003, ste)], (s * (.018 - i * .001), 0, -.004), rot=(0, s * 6, 0)) for s in (-1, 1)]; box((.045 - i * .003, .012, .016), (0, 0, -.004), ste, bev=.003)
    for i, c in enumerate(('ff5a4d', BLUE)):   # pliers with curved planed grips
        with grp((-.16 + i * .19, y, .08)):
            for s in (-1, 1): pipe([Vector(p) for p in ((s * .006, 0, -.012), (s * .026, 0, -.05), (s * .034, 0, -.11), (s * .026, 0, -.17))], .0105, M(c), 7); stack([(0, .022, .014, .004, ste), (.05, .018, .012, .003, ste), (.095, .006, .007, .002, ste)], (s * (.0095 if i else .011), 0, .0), rot=(0, s * (3 if i else -4), 0))
            cyl(.02, .017, (0, 0, .0), ste, rot=(90, 0, 0), n=10); cyl(.007, .021, (0, 0, 0), M('707a8a'), rot=(90, 0, 0), n=6); hook(0, .06)
    with grp((.3, y, 0)):   # hammer
        carve(pad(.034, .026, .3, 5, lambda a, b, c, p: (p[0] * (1 + .18 * bell(c + .6, .4) - .12 * c), p[1], p[2])), .2, [M('e0a860'), M(INK)], lambda c, n: 1 if c.z < -.05 else 0, loc=(0, 0, -.06), res=8, rough=.0008); block(.05, .034, .04, NAVY, (0, 0, .1), m=ste); cyl(.022, .05, (-.045, 0, .12), ste, rot=(0, 90, 0), n=8, bev=.004); stack([(0, .034, .032, .006, ste), (.06, .008, .03, .002, ste)], (.024, 0, .12), rot=(0, 96, 0)); [hook(s * .032, .085) for s in (-1, 1)]
    for i, c in enumerate(('ff5a4d', BLUE, NAVY, ACC)):   # wire spools and tape rolls
        with grp((.5 + (i % 2) * .16, y, .14 - (i // 2) * .2), (90, 0, 0)):
            if i % 3 == 0: cyl(.062, .006, (0, 0, .022), M(WHITE), n=14, bev=.001); cyl(.062, .006, (0, 0, -.022), M(WHITE), n=14, bev=.001); cyl(.052, .038, (0, 0, 0), M(c), n=14, bev=0); [torus(.0525, .003, (0, 0, -.014 + k * .0095), M(c)) for k in range(4)]; cyl(.016, .052, (0, 0, 0), M(INK), n=8, bev=0)
            else: cyl(.058, .036, (0, 0, 0), M(c), n=14, bev=.003); cyl(.036, .038, (0, 0, 0), M('e9d3a6'), n=14, bev=0); cyl(.031, .04, (0, 0, 0), M('dfe6ef'), n=14, bev=0); cyl(.007, .06, (0, 0, .0), fr, n=6)
    box((.64, .03, .68), (1.15, -.025, 0), M(NAVY), bev=.006); [box((.02, .11, .68), (1.15 + s * .32, -.06, 0), fr, bev=.004) for s in (-1, 1)]
    for j in range(5):
        box((.63, .1, .008), (1.15, -.055, .19 - j * .126), fr, bev=.002)
        for i in range(4):   # small-parts bins with sloped fronts
            c = M([BLUE, 'ff5a4d', ACC, '5ad08a'][(i + j) % 4]); q = (.92 + i * .153, -.03, .196 - j * .126); stack([(0, .132, .07, .006, M('cfe0f5')), (.03, .138, .1, .008, M('cfe0f5')), (.07, .138, .1, .008, M('cfe0f5')), (.09, .138, .078, .008, M('cfe0f5'))], q, back=0); box((.118, .06, .003), (q[0], q[1] - .036, q[2] + .0905), M('5b6b85'), bev=0); gem(.07, .026, .004, (q[0], q[1] - .1, q[2] + .05), c, cut=.004, rim=M(WHITE))
with part('bench_tools', (0, 0, .9)):
    fr = steel()
    with grp((-1.5, 3.0, 0)):   # sprung desk lamp
        stack([(0, .16, .16, .045, M(NAVY)), (.02, .16, .16, .045, M(NAVY)), (.03, .1, .1, .03, M(NAVY))]); a, b, c = Vector((0, 0, .03)), Vector((-.08, .02, .24)), Vector((.1, -.04, .4))
        for o in (-.012, .012): beam(a + Vector((0, o, 0)), b + Vector((0, o, 0)), .006, .006, fr); beam(b + Vector((0, o, 0)), c + Vector((0, o, 0)), .006, .006, fr)
        for q in (a, b, c): cyl(.016, .042, q, M(BLUE), rot=(90, 0, 0), n=10)
        [torus(.009, .0022, a.lerp(b, .55 + k * .05) + Vector((.012, 0, 0)), M('8d949e', 'metal'), rot=(0, 20, 0)) for k in range(6)]
        with grp((.125, -.045, .375), (0, 24, 0)): stack([(-.055, .15, .15, .044, M(BLUE)), (-.045, .155, .155, .045, M(BLUE)), (.02, .09, .09, .026, M(BLUE)), (.055, .05, .05, .015, M(BLUE)), (.062, .04, .04, .012, M(BLUE))]); cyl(.058, .006, (0, 0, -.056), lit(2.5), bev=0)
    with grp((1.16, 3.0, 0), (0, 0, -8)):   # soldering station
        for x in (-.06, .06): [cyl(.012, .01, (x, y, .005), M(INK), n=6) for y in (-.05, .05)]
        stack([(.008, .17, .14, .012, M(NAVY)), (.016, .18, .15, .014, M(NAVY)), (.1, .18, .15, .014, M(NAVY)), (.125, .16, .12, .012, M(NAVY))]); gem(.165, .1, .006, (0, -.075, .064), M('33405c'), cut=.01, rim=M(BLUE)); gem(.085, .04, .004, (-.03, -.08, .078), M('0c1526'), cut=.004, rim=fr); text('350', .032, (-.03, -.0845, .078), M('ff7a3c', 'emit', 1.6), rot=(90, 0, 0)); cyl(.017, .02, (.05, -.09, .076), M(ACC), rot=(90, 0, 0), n=10); box((.003, .003, .012), (.05, -.1015, .083), M(NAVY), bev=0); box((.02, .006, .012), (-.055, -.083, .035), M('ff5a4d', 'emit', .8), bev=.001); [cyl(.005, .006, (.02 + k * .02, -.083, .035), fr, rot=(90, 0, 0), n=6) for k in range(3)]
        stack([(0, .1, .13, .02, fr), (.012, .1, .13, .02, fr)], (.17, -.01, 0)); [torus(.021, .0035, (.17, -.02 + k * .012, .055 + k * .011), M('8d949e', 'metal'), rot=(48, 0, 0)) for k in range(6)]; block(.07, .05, .02, ACC, (.17, -.05, .012)); beam((.17, -.02, .055), (.17, .09, .155), .013, .011, M(BLUE), 8); beam((.17, .03, .1), (.17, .045, .114), .016, .016, M(INK), 8)
        pipe([Vector(p) for p in ((.08, .02, .03), (.115, .08, .012), (.15, .13, .05), (.17, .12, .13), (.17, .088, .154))], .0045, M(INK), 6)
    with grp((-1.62, 2.66, 0), (0, 0, 20)):   # router
        stack([(0, .19, .12, .02, M(NAVY)), (.008, .21, .14, .024, M(NAVY)), (.024, .21, .14, .024, M(NAVY)), (.036, .17, .1, .02, M(NAVY))]); [box((.1, .004, .003), (0, -.02 + k * .014, .0365), M(INK), bev=0) for k in range(4)]; [box((.008, .004, .006), (-.05 + i * .025, -.07, .016), M('5ad08a', 'emit', 2), bev=0) for i in range(4)]
        for x in (-.08, .08): cyl(.009, .02, (x, .066, .026), M(INK), rot=(0, 90, 0), n=8); stack([(0, .012, .008, .002, M(NAVY)), (.12, .018, .007, .002, M(NAVY)), (.15, .014, .006, .002, M(NAVY))], (x, .068, .026), rot=(0, x * 90, 0))
def star(n=5, r=.24, m=None):   # castor base
    for k in range(n):
        a = k * 2 * pi / n + .3; e = Vector((cos(a) * r, sin(a) * r, .065)); beam((cos(a) * .03, sin(a) * .03, .095), e, .02, .013, m or steel(), 5); [cyl(.024, .014, (e.x - sin(a) * s * .013, e.y + cos(a) * s * .013, .026), M(INK), rot=(90, 0, math.degrees(a)), n=10) for s in (-1, 1)]; cyl(.008, .03, (e.x, e.y, .05), steel(), n=6)
    cyl(.035, .05, (0, 0, .1), m or steel(), n=10)
with part('stool', (-1.45, 2.05, 0)):
    star(5, .2); cyl(.028, .24, (0, 0, .22), M(NAVY), n=10); cyl(.017, .28, (0, 0, .44), steel(), n=10); torus(.15, .011, (0, 0, .26), steel()); [beam((cos(a) * .02, sin(a) * .02, .26), (cos(a) * .15, sin(a) * .15, .26), .007, .007, steel(), 5) for a in (0, 2.09, 4.19)]
    stack([(.565, .2, .2, .05, steel()), (.575, .2, .2, .05, steel()), (.59, .34, .34, .1, M(NAVY)), (.605, .34, .34, .1, M(NAVY))]); carve(pad(.38, .38, .09, 3, lambda x, y, z, p: (p[0], p[1], p[2] - .014 * bell(x, .5) * bell(y, .5) * (z > 0))), .16, [M(BLUE)], loc=(0, 0, .64), res=10, rough=.0025); beam((.1, 0, .575), (.2, .05, .57), .006, .009, steel(), 6)
def tv(loc, rot, w, k):
    with grp(loc, rot):
        h = w * .58; stack([(0, w, h, .02, M(INK)), (.03, w, h, .02, M(INK)), (.036, w - .016, h - .016, .016, M(INK))], (0, .018, 0), rot=(90, 0, 0)); stack([(0, w * .6, h * .55, .04, M(NAVY)), (.035, w * .5, h * .45, .04, M(NAVY))], (0, .018, 0), rot=(-90, 0, 0)); face(w - .035, h - .035, k, (0, -.0195, 0), e=1.35); gem(.07, .014, .003, (0, -.018, -h / 2 + .008), steel(), cut=.003); cyl(.004, .003, (w / 2 - .05, -.0195, -h / 2 + .009), M('ff5a4d', 'emit', 1.5), rot=(90, 0, 0), n=6)
with part('tv_wall', (X0, .9, 0), (0, 0, 90)):
    tv((0, -.06, 1.86), (0, 0, 0), 1.25, 0); board(1.3, .28, 1.235, 0, 0, True, 3); speaker((-.5, -.14, 1.235), NAVY, 1); speaker((.5, -.14, 1.235), NAVY, 1)
    with grp((0, -.17, 1.235)): stack([(0, .6, .09, .02, M(NAVY)), (.006, .62, .1, .024, M(NAVY)), (.055, .62, .1, .024, M(NAVY)), (.063, .59, .08, .02, M(NAVY))]); [box((.004, .003, .036), (-.26 + i * .02, -.0515, .03), M('46536f'), bev=0) for i in range(27)]; box((.05, .003, .008), (0, -.052, .053), M('35c7ff', 'emit', 1.1), bev=0)
    box((.03, .012, .2), (.2, -.006, 1.42), M(WHITE), bev=.003)
with part('sign_wall', (2.72, BY, 0)):
    panel(1.95, .8, (0, 0, 2.02), t=.075); gem(1.84, .69, .012, (0, -.034, 2.02), M(BLUE), cut=.02, rim=M(LITE)); box((1.84, .02, .022), (0, -.05, 1.675), M(ACC), bev=.004)
    text('FIG', .4, (.12, -.052, 2.13), lit(1.0), rot=(90, 0, 0), ex=.022); text('ELECTRONICS & REPAIR', .13, (0, -.05, 1.8), lit(1.0), rot=(90, 0, 0), ex=.01); bolt(.36, (-.56, -.045, 2.13), M(ACC, 'emit', .95), .035)
    for x in (-.6, .6): beam((x, -.01, 2.44), (x, -.17, 2.5), .009, .009, steel()); stack([(0, .13, .05, .012, M(NAVY)), (.05, .11, .034, .01, M(NAVY))], (x, -.18, 2.47), rot=(28, 0, 0)); box((.1, .03, .006), (x, -.18, 2.468), lit(2.0), bev=0, rot=(28, 0, 0))
with part('low_case', (2.72, 3.0, 0)):
    cabinet_B(1.7, 1.13, [.34, .73], None)
    for k, z in enumerate((.34, .73)): [goods(-.68 + i * .34, .02, z, i * 3 + 1 + k * 5, .95) for i in range(5)]
    laptop((-.45, 0, 1.13), (0, 0, 8), 0); laptop((.1, .0, 1.13), (0, 0, -4), 1); stand_headphones((.6, 0, 1.13), ACC)
with part('old_shelf', (-2.95, 3.29, 0)):
    for z in (1.295, 1.735):
        board(1.5, .3, z, 0, 0, True, 3)
        for i in range(5): goods(-.58 + i * .29, -.15, z, i * 3 + int(z * 10), .9)
with part('bin', (1.0, .35, 0)):
    stack([(0, .25, .25, .07, M(INK)), (.02, .26, .26, .075, M(INK)), (.022, .25, .25, .07, steel()), (.32, .29, .29, .085, steel()), (.322, .305, .305, .09, M(BLUE)), (.36, .305, .305, .09, M(BLUE)), (.405, .24, .24, .07, M(BLUE)), (.415, .2, .2, .06, M(NAVY))]); [box((.004, .004, .28), (cos(a) * .137, sin(a) * .137, .17), M('8f9bab', 'metal'), bev=0) for a in (0, 1.57, 3.14, 4.71)]; stack([(.018, .07, .05, .01, M(NAVY)), (.03, .07, .05, .01, M(NAVY))], (0, -.15, 0)); box((.05, .005, .05), (0, -.139, .2), M(WHITE), bev=0, rot=(-4, 0, 0))
with part('plant', (-3.6, -3.2, 0)):
    stack([(0, .26, .26, .07, steel()), (.03, .26, .26, .07, steel()), (.032, .28, .28, .08, M(WHITE)), (.18, .37, .37, .105, M(WHITE)), (.3, .39, .39, .11, M(WHITE)), (.302, .4, .4, .115, M(BLUE)), (.335, .4, .4, .115, M(BLUE)), (.34, .36, .36, .1, M('4a3428'))])
    [ball(.02 + .008 * (k % 3), (cos(k * 2.4) * .12, sin(k * 2.4) * .12, .343), M(['5a4032', '6b4e3d', '8a7560'][k % 3]), sub=1) for k in range(12)]
    for i in range(15):   # folded leaves on arching stems
        a = i * 2.4; up = 1 - i / 15; h = .22 + .6 * up; o = .16 + .16 * (1 - up); d = Vector((cos(a), sin(a), 0)); base = Vector((0, 0, .33)); tip = d * o + Vector((0, 0, .34 + h * .78)); pipe([base, base.lerp(tip, .5) + Vector((0, 0, h * .14)), tip], .0075, M('3f8a4c'), 5)
        L = .3 - .06 * up; wd = .075; side = Vector((-sin(a), cos(a), 0)); vs = []
        for t_, w_, z_ in ((0, .15, 0), (.25, .85, .03), (.55, 1, .015), (.8, .6, -.04), (1, .0, -.1)):
            c = tip + d * L * t_ + Vector((0, 0, z_)); vs += [c + side * wd * w_ + Vector((0, 0, .022 * w_)), c, c - side * wd * w_ + Vector((0, 0, .022 * w_))]
        fs = [f for k in range(4) for f in ((k * 3, k * 3 + 3, k * 3 + 4, k * 3 + 1), (k * 3 + 1, k * 3 + 4, k * 3 + 5, k * 3 + 2))]; me = bpy.data.meshes.new('leaf'); me.from_pydata([tuple(v) for v in vs] + [tuple(v - Vector((0, 0, .004))) for v in vs], [], fs + [tuple(q + 15 for q in f[::-1]) for f in fs]); fin(me, (0, 0, 0), (0, 0, 0), M(['4fae5b', '3f9a50', '6cc26a'][i % 3]))
with part('notices', (X0, -2.65, 1.55), (0, 0, 90)):
    panel(1.1, .7, (0, 0, 0), t=.035, c='f7f9fc', rim=.026); [stack([(0, .05, .05, .012, M(NAVY)), (.04, .05, .05, .012, M(NAVY))], (x * .535, 0, z * .335), rot=(90, 0, 0)) for x in (-1, 1) for z in (-1, 1)]
    for i in range(9):   # curled notes with pins
        w, h = .15, [.19, .14, .17][i % 3]
        with grp((-.36 + (i % 4) * .235, -.027, .15 - (i // 4) * .24 + (i % 3) * .02), (0, (i % 5 - 2) * 3, 0)):
            me = bpy.data.meshes.new('n'); me.from_pydata([(s * w / 2, y, z) for y, z in ((0, h / 2), (-.002, 0), (-.007, -h * .32), (-.022, -h / 2)) for s in (-1, 1)], [], [(k * 2, k * 2 + 2, k * 2 + 3, k * 2 + 1) for k in range(3)]); fin(me, (0, 0, 0), (0, 0, 0), M([ACC, 'e4ebf4', '9fd0ff', 'ffb3a8'][(i * 3) % 4]))
            [box((w * (.62 if k else .4), .001, .007), (-.01, -.0035 - k * .0012, h * .22 - k * .028), M('5b6676'), bev=0) for k in range(3)]; cyl(.01, .008, (0, -.007, h / 2 - .016), M(['ff5a4d', BLUE, '5ad08a'][i % 3], 'gloss'), rot=(90, 0, 0), n=8); cyl(.006, .012, (0, -.014, h / 2 - .016), M(['ff5a4d', BLUE, '5ad08a'][i % 3], 'gloss'), rot=(90, 0, 0), n=8)
with part('gumball', (-1.7, -3.35, 0)):
    red = M('ff5a4d'); stack([(0, .27, .27, .07, M(NAVY)), (.02, .28, .28, .075, M(NAVY)), (.05, .16, .16, .045, M(NAVY)), (.07, .1, .1, .03, steel()), (.46, .085, .085, .025, steel()), (.5, .16, .16, .045, red), (.53, .26, .26, .06, red), (.7, .26, .26, .06, red), (.735, .19, .19, .05, steel()), (.75, .19, .19, .05, steel())])
    with grp((0, .13, 0), (0, 0, 180)): gem(.17, .14, .01, (0, 0, .61), M('d9443a'), cut=.02, rim=steel()); cyl(.03, .016, (0, -.016, .645), steel(), rot=(90, 0, 0), n=10); box((.06, .014, .014), (0, -.03, .645), steel(), bev=.004); stack([(0, .07, .04, .01, steel()), (.05, .07, .02, .008, steel())], (0, -.022, .55)); gem(.07, .02, .003, (0, -.01, .685), M(WHITE), cut=.004); text('25c', .016, (0, -.0145, .685), M('main2'), rot=(90, 0, 0))
    for i in range(46): r = .11 * math.sqrt(random.random()); a = random.random() * 6.3; ball(.026, (r * cos(a), r * sin(a), .78 + random.random() * .13), M(['ff5a4d', ACC, '35a7ff', '5ad08a', 'a07aff'][i % 5], 'gloss'), sub=1)
    ball(.165, (0, 0, .87), M(WHITE, 'glass')); stack([(1.0, .19, .19, .05, steel()), (1.012, .2, .2, .055, red), (1.035, .2, .2, .055, red), (1.07, .09, .09, .026, red), (1.075, .04, .04, .012, steel()), (1.095, .04, .04, .012, steel())])
with part('clock', (-2.75, 3.29, 2.32)):
    with grp((0, 0, 0), (90, 0, 0)):
        cyl(.235, .03, (0, 0, .015), M(NAVY), n=24, bev=.004); torus(.236, .018, (0, 0, .03), steel()); cyl(.222, .02, (0, 0, .036), M(WHITE), n=24, bev=0); cyl(.215, .0215, (0, 0, .036), M('f7f9fc'), n=24, bev=0)
    for i in range(12): a = i * pi / 6; box((.012 if i % 3 else .022, .004, .032 if i % 3 else .052), (sin(a) * .184, -.049, cos(a) * .184), M(NAVY if i % 3 else BLUE), bev=.001, rot=(0, math.degrees(a), 0))
    for i in range(60): a = i * pi / 30; i % 5 and box((.004, .003, .012), (sin(a) * .196, -.0485, cos(a) * .196), M('8f9bab'), bev=0, rot=(0, math.degrees(a), 0))
    text('FIG', .04, (0, -.0475, .085), M(BLUE), rot=(90, 0, 0))
with part('racks'):
    for x, y, w, rows, t in ((3.72, -1.2, 2.0, [.68, 1.12, 1.56], 'ACCESSORIES'), (3.72, .95, 1.7, [.65, 1.04, 1.4, 1.76], 'GAMING')):
        with grp((x, y, 0), (0, 0, -90)): cabinet_B(w, 2.28, rows, t)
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
with part('headphones_box'): retail(.2, .11, .24, BLUE, 'HEADPHONES', size=.021); gem(.15, .14, .004, (0, -.054, .115), M('dfe9f7'), cut=.018, rim=M(BLUE)); headphones((0, -.07, .04), (0, 0, 0), ACC, .72)
with part('headphones'): stand_headphones((0, 0, 0), 'ff5a4d')
for i, c in enumerate((BLUE, 'ff5a4d', '5ad08a')):
    with part('mouse_box_%d' % i):
        retail(.15, .1, .19, c, 'MOUSE')
        with grp((0, -.05, .078), (90, 0, 0)): carve(pad(.058, .095, .04, 3, lambda x, y, z, p: (p[0] * (1 - .08 * y), p[1], max(p[2], 0) + .004 * y * (z > 0))), .25, [M(NAVY)], loc=(0, 0, .004), res=7, rough=.0005); cyl(.0055, .006, (0, .026, .0235), M(c), rot=(0, 90, 0), n=8); box((.0012, .03, .003), (0, .0, .0235), M('8d949e'), bev=0); [box((.003, .018, .008), (x * .0285, .004, .012), M(c), bev=0) for x in (-1,)]
    with part('pad_box_%d' % i): retail(.24, .1, .2, c, 'CONTROLLER', body=NAVY); controller((0, -.05, .092), (90, 0, 0), WHITE)
    with part('keyboard_box_%d' % i):
        retail(.42, .07, .19, c, 'KEYBOARD'); stack([(0, .37, .115, .012, M(NAVY)), (.01, .37, .115, .012, M(NAVY)), (.014, .36, .105, .01, M(INK))], (0, -.034, .082), rot=(90, 0, 0))
        for r in range(4):
            for k in range(12 if r else 6): kw = .0235 if r else .05; stack([(0, kw, .019, .002, M('dfe5ec' if (k + r) % 5 else c)), (.008, kw - .006, .013, .002, M('dfe5ec' if (k + r) % 5 else c))], (((k - 5.5) * .0285) if r else (k - 2.5) * .057, -.047, .048 + r * .0225), rot=(90, 0, 0))
with part('speaker_a'): speaker((0, 0, 0), NAVY, 1.1)
with part('speaker_b'):   # portable speaker
    carve(pad(.25, .12, .15, 3.4), .16, [M(BLUE)], loc=(0, 0, .088), res=10, rough=.0015); block(.19, .09, .022, INK, (0, 0, 0)); gem(.2, .1, .008, (0, -.054, .086), M(NAVY), cut=.03, rim=steel())
    for x in (-.052, .052): cyl(.042, .008, (x, -.064, .086), steel(), rot=(90, 0, 0), n=14, bev=.002); cyl(.036, .01, (x, -.065, .086), M(INK), rot=(90, 0, 0), n=14, r2=.024, bev=0); ball(.016, (x, -.069, .086), M(ACC), scale=(1, .5, 1), sub=1)
    pipe([Vector(p) for p in ((-.1, 0, .14), (-.078, 0, .195), (.078, 0, .195), (.1, 0, .14))], .009, M(INK), 6); beam((-.05, 0, .195), (.05, 0, .195), .013, .013, M(ACC), 8)
for i in range(3):
    with part('monitor_%d' % i):
        c = NAVY if i else WHITE; stack([(0, .18, .15, .035, M(c)), (.008, .18, .15, .035, M(c)), (.014, .13, .1, .025, M(c))]); stack([(.01, .045, .03, .008, steel()), (.2, .036, .024, .006, steel())], (0, .032, 0)); cyl(.022, .02, (0, .03, .225), steel(), rot=(90, 0, 0), n=10)
        stack([(0, .28, .23, .012, M(c)), (.012, .29, .24, .014, M(c)), (.022, .29, .24, .014, M(c)), (.026, .282, .232, .012, M(INK))], (0, .018, .235), rot=(90, 0, 0)); face(.27, .212, i, (0, -.0092, .238), e=.9); cyl(.0025, .002, (.125, -.0085, .124), M('5ad08a', 'emit', 1.5), rot=(90, 0, 0), n=6, bev=0)
with part('battery_pack'):
    stack([(0, .16, .235, .014, M(ACC)), (.008, .16, .235, .014, M(ACC))], (0, .004, .1175), rot=(90, 0, 0)); gem(.158, .058, .004, (0, -.003, .19), M(NAVY), cut=.01); text('AA', .044, (-.018, -.0075, .19), M(ACC), rot=(90, 0, 0)); bolt(.038, (.045, -.007, .19), M(WHITE), .003); box((.03, .004, .008), (0, -.004, .226), M(INK), bev=0)
    for i in range(4): x = -.05 + i * .0333; cyl(.0145, .088, (x, -.02, .083), M(NAVY), n=10); cyl(.0149, .034, (x, -.02, .113), M('e8862e', 'metal'), bev=0, n=10); cyl(.0055, .01, (x, -.02, .131), M('dfe5ec', 'metal'), bev=0, n=8); box((.012, .001, .004), (x, -.0352, .07), M(WHITE), bev=0)
    stack([(0, .152, .13, .016, M(WHITE, 'glass')), (.034, .142, .12, .014, M(WHITE, 'glass')), (.04, .13, .108, .012, M(WHITE, 'glass'))], (0, -.004, .083), rot=(90, 0, 0))
with part('cable_pack'):
    stack([(0, .16, .245, .014, M(BLUE)), (.008, .16, .245, .014, M(BLUE))], (0, .004, .1225), rot=(90, 0, 0)); gem(.158, .052, .004, (0, -.003, .204), M(WHITE), cut=.01); text('USB', .04, (0, -.0075, .204), M(BLUE), rot=(90, 0, 0)); box((.03, .004, .008), (0, -.004, .236), M(INK), bev=0)
    for r in (.03, .038, .046): torus(r, .0048, (0, -.014, .11), M(WHITE), rot=(90, 0, 0))
    box((.012, .018, .03), (0, -.016, .149), M(ACC), bev=.003)
    for x in (-.018, .018): stack([(0, .011, .009, .002, M(INK)), (.012, .017, .012, .003, M(INK)), (.034, .017, .012, .003, M(INK)), (.04, .01, .008, .002, M(INK))], (x, -.016, .026)); box((.011, .006, .014), (x, -.016, .02), steel(), bev=.001); pipe([Vector((x, -.016, .066)), Vector((x * 1.2, -.016, .08))], .0045, M(WHITE), 6)
with part('monitor_stand'): cabinet_B(1.12, .915, [.34], None); [goods(-.42 + i * .28, .02, .34, [2, 0, 7, 3][i]) for i in range(4)]
with part('white_bench'):   # simple steel bench, faces +y
    fr = steel()
    for k in range(5): stack([(.425, 2.18, .074, .01, M(WHITE)), (.431, 2.2, .08, .012, M(WHITE)), (.452, 2.2, .08, .012, M(WHITE)), (.459, 2.18, .07, .01, M(WHITE))], (0, -.176 + k * .088, 0))
    for x in (-1, 1): box((.03, .46, .05), (x * 1.09, 0, .435), M(BLUE), bev=.008)
    for x in (-.85, .85):
        box((.05, .4, .03), (x, 0, .41), fr, bev=.006); [(beam((x, s * .15, .4), (x, s * .2, .03), .02, .018, fr, 8), cyl(.026, .02, (x, s * .2, .01), M(NAVY), n=8)) for s in (-1, 1)]; beam((x, -.19, .12), (x, .19, .12), .011, .011, fr)
    beam((-.85, 0, .4), (.85, 0, .4), .016, .016, fr)
with part('sofa', (0, 0, 0)):   # three padded seats on a steel beam, face +y
    with grp((0, .03, 0), (0, 0, 180)): chair_B(3, .575)
with part('meter'):   # test meter leaning on its stand, leads coiled beside it
    with grp((0, 0, .012), (-14, 0, 0)):
        stack([(0, .125, .045, .014, M(ACC)), (.015, .14, .055, .018, M(ACC)), (.19, .14, .055, .018, M(ACC)), (.21, .125, .045, .014, M(ACC))]); gem(.112, .18, .006, (0, -.026, .105), M(NAVY), cut=.012, rim=M(INK)); gem(.092, .05, .004, (0, -.031, .16), M('c9ef9a', 'emit', .7), cut=.004, rim=steel()); text('5.02', .034, (0, -.0358, .159), M(NAVY), rot=(90, 0, 0))
        cyl(.03, .008, (0, -.034, .092), M(INK), rot=(90, 0, 0), n=14); cyl(.022, .014, (0, -.038, .092), M('46536f'), rot=(90, 0, 0), n=10); box((.005, .003, .03), (0, -.046, .096), M(WHITE), rot=(0, 25, 0), bev=0); [box((.004, .003, .007), (sin(k * .7) * .038, -.0325, .092 + cos(k * .7) * .038), M([WHITE, ACC, 'ff5a4d'][k % 3]), rot=(0, math.degrees(k * .7), 0), bev=0) for k in range(9)]
        for x, c in ((-.032, INK), (0, 'ff5a4d'), (.032, INK)): cyl(.0095, .006, (x, -.034, .034), M(c), rot=(90, 0, 0), n=10)
        for x, c in ((-.032, INK), (0, 'ff5a4d')): cyl(.0075, .022, (x, -.045, .034), M(c), rot=(90, 0, 0), n=8)
    for x, c, e in ((-.032, INK, -.13), (0, 'ff5a4d', -.1)): pipe([Vector(q) for q in ((x, -.066, .04), (x, -.09, .02), (x - .03, -.105, .005), (e, -.07, .005), (e, .0, .005))], .0035, M(c), 5); stack([(0, .012, .012, .003, M(c)), (.07, .015, .015, .004, M(c)), (.075, .02, .02, .006, M(c)), (.08, .004, .004, .001, steel()), (.105, .002, .002, .0005, steel())], (e, 0, .009), rot=(-90, 0, 0))
with part('power_driver'):   # magnetic electric screwdriver in its charging dock
    stack([(0, .12, .12, .03, M(NAVY)), (.012, .12, .12, .03, M(NAVY)), (.03, .075, .075, .02, M(NAVY)), (.045, .06, .06, .018, M(NAVY))]); box((.03, .004, .006), (0, -.059, .009), M('5ad08a', 'emit', 1.5), bev=0)
    stack([(.04, .034, .034, .01, M(INK)), (.06, .044, .044, .013, M(BLUE)), (.13, .038, .038, .011, M(BLUE)), (.19, .046, .046, .013, M(BLUE)), (.2, .046, .046, .013, M(ACC)), (.208, .038, .038, .011, steel()), (.235, .024, .024, .007, steel()), (.24, .011, .011, .003, M('8d949e', 'metal')), (.28, .009, .009, .002, M('8d949e', 'metal')), (.292, .003, .003, .001, M('8d949e', 'metal'))])
    block(.02, .008, .034, INK, (0, -.022, .135)); gem(.012, .018, .003, (0, -.0265, .153), M(ACC), cut=.003); [box((.046, .003, .003), (0, -.02, .075 + k * .01), M(DEEP), bev=0) for k in range(4)]
    for k in range(5): a = k * 1.2 + 1; cyl(.0035, .022, (cos(a) * .046, sin(a) * .046, .032), M(CHROME, 'metal'), n=6)   # spare bits
with part('desk'):   # faces +x in the room after a turn
    fr = steel(); stack([(.872, 1.2, .57, .015, fr), (.884, 1.2, .57, .015, fr), (.886, 1.24, .6, .02, M(ACC)), (.892, 1.24, .6, .02, M(WHITE)), (.915, 1.24, .6, .02, M(WHITE)), (.92, 1.23, .59, .018, M(WHITE))])
    stack([(.05, .36, .5, .015, M(NAVY)), (.09, .38, .54, .018, M(NAVY)), (.095, .38, .54, .018, M(BLUE)), (.872, .38, .54, .018, M(BLUE))], (-.4, .01, 0)); [foot(-.4 + s * .15, y) for s in (-1, 1) for y in (-.2, .22)]; [drawer(-.4, -.26, .745 - k * .25, .35, .23, True, k == 0) for k in range(3)]
    for y in (-.25, .25): box((.042, .042, .84), (.57, y, .45), fr, bev=.008); foot(.57, y)
    beam((.57, -.25, .2), (.57, .25, .2), .012, .012, fr); box((.74, .012, .3), (.18, .27, .68), M('dfe6ef'), bev=.003); cutting_mat(.72, .44, .921)
with part('desk_chair'):
    star(5, .25, M(NAVY)); cyl(.03, .16, (0, 0, .2), M(NAVY), n=10); cyl(.018, .18, (0, 0, .34), steel(), n=10); stack([(.395, .22, .2, .03, steel()), (.41, .22, .2, .03, steel()), (.413, .4, .38, .07, M(NAVY)), (.43, .42, .4, .08, M(NAVY))])
    carve(pad(.46, .45, .1, 4, lambda x, y, z, p: (p[0], p[1], p[2] - .016 * bell(x, .5) * bell(y - .1, .5) * (z > 0) - .02 * max(0, -y - .5))), .12, [M(BLUE)], loc=(0, 0, .47), res=14, rough=.003); carve(pad(.42, .09, .46, 4, lambda x, y, z, p: (p[0] * (1 - .1 * max(0, z)), p[1] - .022 * bell(z + .45, .35) * (y < 0) + .01 * bell(z + .1, .06) * (y < 0), p[2])), .12, [M(BLUE)], loc=(0, .215, .78), rot=(-9, 0, 0), res=14, rough=.003, seed=2)
    pipe([Vector(p) for p in ((0, .08, .405), (0, .24, .42), (0, .275, .52), (0, .28, .72))], .018, steel(), 8); gem(.12, .04, .006, (0, .195 - .042, .935), M(ACC), rot=(-9, 0, 0), cut=.01)
    for s in (-1, 1): pipe([Vector(p) for p in ((s * .17, .0, .415), (s * .255, .0, .43), (s * .262, .0, .62))], .012, steel(), 6); carve(pad(.055, .25, .032, 4), .18, [M(NAVY)], loc=(s * .262, -.01, .635), res=8, seed=s + 2)
with part('pc'): pc((0, 0, 0), (0, 0, 0))
with part('pc_sign'): panel(1.5, .28, (0, .025, 0), t=.05, rim=.02); box((1.45, .012, .014), (0, -.02, -.108), M(ACC), bev=0); text('CUSTOM PCs', .15, (.09, -.012, .012), lit(1.0), rot=(90, 0, 0), ex=.01); bolt(.17, (-.57, -.008, .008), M(ACC), .016)
with part('press'):
    fr = steel()
    for x in (-.29, .29): [foot(x, y, .034) for y in (-.23, .23)]
    stack([(.05, .68, .56, .02, M(NAVY)), (.09, .7, .58, .03, M(NAVY)), (.095, .7, .58, .03, M(BLUE)), (.853, .7, .58, .03, M(BLUE)), (.853, .74, .62, .035, fr), (.866, .74, .62, .035, fr), (.868, .76, .64, .04, M(WHITE)), (.89, .76, .64, .04, M(WHITE)), (.8975, .74, .62, .035, M(WHITE))])
    drawer(-.0, -.29, .64, .6, .16); gem(.6, .4, .016, (0, -.29, .33), M(LITE), cut=.014, rim=M(DEEP)); [box((.34, .02, .014), (-.06, -.304, .2 + i * .034), M(NAVY), rot=(30, 0, 0), bev=0) for i in range(7)]; gem(.07, .12, .012, (.22, -.302, .36), M(NAVY), cut=.008, rim=fr); cyl(.012, .012, (.22, -.317, .385), M('5ad08a', 'emit', 1.2), rot=(90, 0, 0), n=8); box((.014, .012, .028), (.22, -.318, .335), M(WHITE), bev=.002)
    for i in range(9): me = bpy.data.meshes.new('h'); x = -.335 + i * .075; me.from_pydata([(x, -.293, .77), (x + .0375, -.293, .77), (x + .0675, -.293, .82), (x + .03, -.293, .82)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), M(ACC))
    gem(.68, .058, .003, (0, -.2895, .795), M(NAVY), cut=.004)
    for x in (-.29, .29):   # guide columns with collars and springs
        cyl(.026, .62, (x, .12, 1.2), M(CHROME, 'metal'), n=12); stack([(0, .11, .11, .025, M(NAVY)), (.02, .11, .11, .025, M(NAVY)), (.06, .075, .075, .02, M(NAVY))], (x, .12, .897)); [torus(.034, .005, (x, .12, .97 + k * .02), M('8d949e', 'metal')) for k in range(6)]; box((.09, .1, .07), (x, .12, 1.32), M(NAVY), bev=.012)
    box((.62, .07, .04), (0, .12, 1.32), fr, bev=.008)
    stack([(1.45, .72, .36, .05, M(ACC)), (1.47, .76, .4, .06, M(ACC)), (1.62, .76, .4, .06, M(ACC)), (1.655, .68, .32, .05, M(ACC))], (0, .05, 0)); gem(.6, .11, .008, (0, -.148, 1.548), M(NAVY), cut=.014, rim=fr); text('SCREEN PRESS', .064, (0, -.1575, 1.548), M(WHITE), rot=(90, 0, 0)); [cyl(.012, .01, (x, -.152, z), fr, rot=(90, 0, 0), n=6) for x in (-.34, .34) for z in (1.5, 1.6)]
    cyl(.045, .14, (0, 0, 1.41), M(CHROME, 'metal'), n=12); cyl(.06, .04, (0, 0, 1.46), M(NAVY), n=12); stack([(1.285, .27, .21, .02, M('ff5a4d')), (1.293, .28, .22, .02, M('ff5a4d')), (1.295, .3, .24, .03, M(NAVY)), (1.325, .3, .24, .03, M(NAVY)), (1.36, .14, .12, .03, M(NAVY))])
    pipe([Vector(p) for p in ((.12, .02, 1.33), (.2, -.05, 1.38), (.22, .0, 1.46))], .008, M(INK), 6); cyl(.034, .014, (.29, -.31, .64 + .0), M(ACC), rot=(90, 0, 0), n=12); cyl(.026, .024, (.29, -.322, .64), M('ff5a4d', 'emit', .6), rot=(90, 0, 0), n=12, r2=.022)
    cyl(.024, .012, (.3, .05, 1.658), M(NAVY), n=10); cyl(.02, .055, (.3, .05, 1.69), M('5ad08a', 'emit', 1.6), n=10); cyl(.022, .008, (.3, .05, 1.72), M(NAVY), n=10)
    stack([(0, .27, .17, .02, M(NAVY)), (.006, .27, .17, .02, M(NAVY))], (0, -.02, .897)); phone_open((0, -.02, .903), (0, 0, 90))
for i, (c, c2, name) in enumerate(((BLUE, ACC, 'BLASTER'), ('ff5a4d', '35a7ff', 'MAZE'))):
    with part('arcade_%d' % i):
        prof = [(.36, 0), (-.3, 0), (-.3, .78), (-.42, .84), (-.42, .93), (-.14, 1.02), (-.02, 1.55), (-.32, 1.64), (-.32, 1.87), (.36, 1.87)]
        def slab(w, x, shrink, m):
            cy = sum(a for a, _ in prof) / 10; cz = sum(b for _, b in prof) / 10; pr = [(cy + (a - cy) * shrink, cz + (b - cz) * shrink) for a, b in prof]; n = len(pr)
            me = bpy.data.meshes.new('a'); bm = bmesh.new(); L = [bm.verts.new((x - w / 2, a, b)) for a, b in pr]; R = [bm.verts.new((x + w / 2, a, b)) for a, b in pr]
            bm.faces.new(L); bm.faces.new(R[::-1]); [bm.faces.new((L[k], L[(k + 1) % n], R[(k + 1) % n], R[k])) for k in range(n)]
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4]); bm.to_mesh(me); bm.free(); fin(me, (0, 0, 0), (0, 0, 0), m)
        fr = steel(); slab(.7, 0, .97, M(NAVY)); [slab(.034, x, 1.0, M(c)) for x in (-.367, .367)]; [slab(.012, x, 1.018, M(INK)) for x in (-.367, .367)]   # black T-moulding round each side
        with grp((0, -.322, 1.755)):   # lit marquee in a steel holder
            gem(.66, .2, .012, (0, .002, 0), M(c2, 'emit', .9), cut=.008, rim=fr); [box((.67, .024, .016), (0, -.008, z), fr, bev=.004) for z in (-.105, .105)]; text(name, .125, (0, -.012, 0), M(WHITE, 'emit', 1.6), rot=(90, 0, 0), ex=.006)
            for s in (-1, 1): me = bpy.data.meshes.new('m'); me.from_pydata([(s * .3, -.0135, -.07), (s * .27, -.0135, -.07), (s * .285, -.0135, .07), (s * .315, -.0135, .07)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), M(c))
        for x in (-.2, .2):   # speaker grilles under the marquee
            with grp((x, -.165, 1.587), (-73, 0, 0)): [box((.13 - abs(k) * .02, .008, .006), (0, k * .022, .004), M('5b6478'), bev=0) for k in range(-2, 3)]
        with grp((0, -.022, 1.285), (0, 0, 0)):   # screen surround
            with grp((0, -.09, 0), (-12.8, 0, 0)): [box((.03, .03, .53), (x, .016, 0), M(INK), bev=.006) for x in (-.33, .33)]
        with grp((0, -.28, .975), (17.8, 0, 0)):
            stack([(0, .685, .28, .012, M(c)), (.014, .685, .28, .012, M(c)), (.022, .66, .255, .01, M(c))]); box((.63, .012, .001), (0, -.105, .0225), M(c2), bev=0); box((.63, .012, .001), (0, .105, .0225), M(c2), bev=0)
            for x in (-.23, .12): stack([(0, .085, .085, .02, M(INK)), (.006, .085, .085, .02, M(INK)), (.01, .06, .06, .016, M(INK))], (x, 0, .022)); cyl(.006, .06, (x, 0, .056), M(CHROME, 'metal'), n=8); ball(.024, (x, 0, .095), M('ff5a4d' if i == 0 else ACC, 'gloss'))
            for x0 in (-.16, .19):
                for k in range(6): q = (x0 + (k % 3) * .042, .03 - (k // 3) * .05 + (k % 3 == 1) * .008); cyl(.0185, .006, (*q, .025), M(INK), n=10, bev=0); cyl(.0145, .014, (*q, .031), M([ACC, WHITE, '5ad08a', '35a7ff', 'ff5a4d', 'a07aff'][k], 'gloss'), n=10, bev=.003)
            for x in (-.035, .035): cyl(.013, .01, (x, .085, .027), M(WHITE), n=8)
        gem(.34, .4, .014, (0, -.291, .42), M('33405c'), cut=.012, rim=fr)   # coin door
        for x in (-.075, .075): gem(.09, .13, .01, (x, -.303, .51), M(INK), cut=.008, rim=fr); box((.034, .008, .044), (x, -.315, .525), M('ff5a4d', 'emit', 1.3), bev=.002); box((.004, .003, .024), (x, -.3195, .525), M(WHITE), bev=0); gem(.05, .03, .005, (x, -.313, .47), M(NAVY), cut=.004, rim=fr)
        gem(.15, .07, .008, (0, -.303, .33), M(INK), cut=.008, rim=fr); cyl(.012, .012, (.12, -.31, .41), fr, rot=(90, 0, 0), n=8)
        gem(.66, .07, .008, (0, -.291, .07), fr, cut=.01); [cyl(.007, .006, (x, -.301, .07), M('8d949e', 'metal'), rot=(90, 0, 0), n=6) for x in (-.3, 0, .3)]
        for s in (-1, 1):   # side art in slanted bands
            for k, m in enumerate((M(c2), M(WHITE), M(c2))): zz = .5 + k * .17; hh = [.11, .035, .06][k]; me = bpy.data.meshes.new('s'); me.from_pydata([(s * .3855, -.27, zz), (s * .3855, .33, zz + .38), (s * .3855, .33, zz + .38 + hh), (s * .3855, -.27, zz + hh)], [], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)]); fin(me, (0, 0, 0), (0, 0, 0), m)
        for x in (-.28, .28): [cyl(.028, .016, (x, y, .008), M(INK), n=8) for y in (-.24, .3)]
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
