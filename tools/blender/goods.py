"""Electronics on display and boxed stock in style B. Run after kit.py and forms.py. Everything faces -y."""
POP = [BLUE, YEL, 'ff5a4d', '5ad08a', 'a07aff']
CHROME, INK = 'c9ced6', '15171b'


def block(w, d, h, c, loc=(0, 0, 0), m=None, cut=None, lip=None, cap=None):
    """Body with cut corners and chamfered top and bottom edges."""
    e = min(w, d, h) * .09 if lip is None else lip; k = min(w, d) * .12 if cut is None else cut; m = m or M(c)
    return stack([(0, w - 2 * e, d - 2 * e, k, m), (e, w, d, k, m), (h - e, w, d, k, M(cap) if cap else m), (h, w - 2 * e, d - 2 * e, k, m)], loc)


def face(w, h, k, loc, rot=(90, 0, 0), e=1.0):
    """A lit screen facing -y."""
    with grp(loc, rot): picture(w, h, k, e)


def headphones(loc, rot=(0, 0, 0), c='main', s=1):
    with grp(loc, rot, s):
        n = 10; arc = [Vector((.083 * cos(pi * k / n), 0, .1 + .088 * sin(pi * k / n))) for k in range(n + 1)]
        for a, b in zip(arc, arc[1:]):   # flat padded band
            d = (b - a); an = -math.degrees(math.atan2(d.z, d.x)); box((d.length * 1.12, .026, .008), (a + b) / 2, M(INK), rot=(0, an, 0), bev=.002)
        for a, b in list(zip(arc, arc[1:]))[2:-2]: d = (b - a); q = (a + b) / 2; v = Vector((q.x, 0, q.z - .1)).normalized(); box((d.length * 1.1, .03, .01), q - v * .008, M(c), rot=(0, -math.degrees(math.atan2(d.z, d.x)), 0), bev=.003)
        for x in (-1, 1):
            beam((x * .083, 0, .108), (x * .086, 0, .085), .006, .006, M(CHROME, 'metal'))
            with grp((x * .083, 0, .072), (0, x * 90, 0)):
                stack([(-.022, .05, .062, .014, M(INK)), (-.012, .062, .076, .018, M(INK)), (-.003, .062, .076, .018, M(c)), (.012, .06, .074, .018, M(c)), (.02, .04, .052, .013, M(CHROME, 'metal')), (.022, .036, .048, .012, M(CHROME, 'metal'))])
                box((.007, .024, .002), (0, 0, .023), M(YEL if c != YEL else BLUE), bev=0)


def speaker(loc, c='dark', s=1, rot=(0, 0, 0)):
    with grp(loc, rot, s):
        for x in (-.045, .045):
            for y in (-.04, .04): cyl(.009, .008, (x, y, .004), M(INK), n=6)
        block(.13, .115, .212, c, (0, 0, .008), cut=.014, lip=.007)
        gem(.116, .196, .006, (0, -.057, .114), M('30384b'), cut=.016, rim=M(INK))
        for z, r in ((.08, .046), (.172, .026)):
            cyl(r + .006, .008, (0, -.065, z), M(CHROME, 'metal'), rot=(90, 0, 0), n=14, bev=.002); cyl(r, .006, (0, -.068, z), M(INK), rot=(90, 0, 0), n=14, r2=r * .8, bev=0)
            cyl(r * .72, .008, (0, -.071, z), M('3d4559'), rot=(90, 0, 0), n=14, r2=r * .42, bev=0); ball(r * .36, (0, -.072, z), M(CHROME, 'metal'), scale=(1, .5, 1), sub=1)
        cyl(.004, .004, (.044, -.065, .03), M('5ad08a', 'emit', 1.4), rot=(90, 0, 0), n=6)


def carton(loc, w, d, h, c, c2, label=''):
    """Shipping box: taped flaps, printed panel."""
    with grp(loc):
        block(w, d, h, c, cut=.004, lip=.004); box((w * .99, .045, .002), (0, 0, h + .0005), M('e9d3a6'), bev=0); box((.045, .002, h * .3), (0, -d / 2 - .0005, h * .85), M('e9d3a6'), bev=0)
        box((w - .004, .002, .002), (0, 0, h + .002), M(c2), bev=0); box((w * .34, .002, h * .28), (w * .22, -d / 2 - .001, h * .3), M(WHITE), bev=0); box((w * .22, .002, .006), (w * .22, -d / 2 - .002, h * .36), M(INK), bev=0); box((w * .26, .002, .004), (w * .22, -d / 2 - .002, h * .26), M('8d949e'), bev=0)


def camera(loc, c=BLUE, rot=(0, 0, 0), s=1):
    with grp(loc, rot, s):
        block(.135, .058, .082, NAVY, cut=.014); block(.137, .06, .018, c, (0, 0, .03), cut=.014, lip=.002); stack([(.08, .06, .05, .012, M(NAVY)), (.1, .042, .04, .01, M(NAVY)), (.104, .036, .034, .01, M(CHROME, 'metal'))])
        carve(pad(.03, .03, .078, 4), .2, [M(INK)], loc=(-.055, -.026, .042), res=6)
        for q, r, m in ((-.036, .034, M(CHROME, 'metal')), (-.048, .031, M(INK)), (-.064, .029, M(INK)), (-.072, .031, M(c))): cyl(r, .016, (.008, q, .042), m, rot=(90, 0, 0), n=12, bev=.002)
        cyl(.022, .004, (.008, -.081, .042), M('3f6fd0', 'gloss'), rot=(90, 0, 0), n=12, bev=0); cyl(.008, .005, (.001, -.0825, .049), M('bfe0ff', 'emit', .6), rot=(90, 0, 0), n=6, bev=0)
        cyl(.011, .012, (-.048, 0, .086), M(CHROME, 'metal'), n=10); cyl(.012, .01, (.046, .004, .086), M(INK), n=10); box((.02, .003, .009), (0, -.0205, .092), M(WHITE), bev=0)


def console(loc, c=WHITE, c2=BLUE, rot=(0, 0, 0), s=1):
    """Home console of our own design: two leaning shells around a vented core."""
    with grp(loc, rot, s):
        block(.2, .15, .012, NAVY, cut=.03); block(.05, .15, .2, INK, (0, 0, .012), cut=.01)
        for x in (-1, 1): stack([(.012, .034, .16, .01, M(c)), (.05, .042, .172, .014, M(c)), (.17, .036, .165, .014, M(c)), (.222, .02, .13, .008, M(c))], (x * .042, 0, 0), rot=(0, x * -4, 0))
        for k in range(5): box((.036, .004, .004), (0, -.076, .13 + k * .014), M('5b6478'), bev=0)
        box((.03, .004, .005), (0, -.077, .1), M(INK), bev=0); box((.006, .004, .15), (.022, -.077, .11), M(c2, 'emit', 1.1), bev=0); cyl(.006, .004, (0, -.077, .06), M(c2, 'emit', 1.2), rot=(90, 0, 0), n=8)


def radio(loc, c='ff5a4d', rot=(0, 0, 0), s=1):
    with grp(loc, rot, s):
        carve(pad(.2, .07, .115, 5), .16, [M(c)], loc=(0, 0, .066), res=9, rough=.0012); [cyl(.01, .012, (x, 0, .006), M(INK), n=6) for x in (-.07, .07)]
        gem(.176, .09, .005, (0, -.033, .066), M('2c3447'), cut=.014, rim=M(CHROME, 'metal'))
        cyl(.034, .005, (-.046, -.04, .064), M(CHROME, 'metal'), rot=(90, 0, 0), n=12, bev=.001); [box((.056 - abs(k) * .008, .003, .005), (-.046, -.0435, .064 + k * .011), M(INK), bev=0) for k in range(-2, 3)]
        gem(.074, .026, .003, (.04, -.0385, .084), M('bfe6ff', 'emit', .7), cut=.004, rim=M(INK)); box((.0025, .003, .02), (.052, -.043, .084), M('ff5a4d'), bev=0); [cyl(.011, .012, (x, -.043, .046), M(CHROME, 'metal'), rot=(90, 0, 0), n=8) for x in (.02, .058)]
        pipe([Vector(q) for q in ((-.082, 0, .115), (-.076, 0, .15), (.076, 0, .15), (.082, 0, .115))], .006, M(INK)); beam((.06, .022, .12), (.11, .022, .24), .0028, .002, M(CHROME, 'metal'), n=5); ball(.0045, (.11, .022, .24), M(CHROME, 'metal'), sub=1)


def stand_phone(loc, k=0, c=NAVY, rot=(0, 0, 0), s=1):
    with grp(loc, rot, s):
        stack([(0, .1, .09, .02, M(WHITE)), (.012, .1, .09, .02, M(WHITE)), (.018, .08, .07, .016, M(WHITE))]); stack([(.015, .05, .02, .006, M(WHITE)), (.09, .04, .014, .004, M(WHITE))], (0, .014, 0), rot=(-14, 0, 0))
        with grp((0, -.018, .024), (76, 0, 0)):
            rbox(.074, .154, .009, .012, (0, .077, -.004), M(c, 'metal')); rbox(.068, .148, .001, .01, (0, .077, .005), M(INK, 'gloss'), bev=0)
            with grp((0, .077, .0066), (0, 0, 90)): picture(.138, .061, k, 1.0)
            rbox(.024, .007, .0008, .003, (0, .144, .0085), M(INK), bev=0); box((.003, .02, .003), (.038, .1, .0), M(CHROME, 'metal'), bev=0)


def stand_headphones(loc, c, s=1):
    with grp(loc, (0, 0, 12), s):
        stack([(0, .11, .1, .025, M(WHITE)), (.012, .11, .1, .025, M(WHITE)), (.018, .06, .05, .015, M(WHITE)), (.03, .028, .024, .008, M(WHITE)), (.205, .024, .02, .006, M(WHITE)), (.222, .06, .034, .012, M(WHITE)), (.232, .05, .03, .01, M(WHITE))]); headphones((0, 0, .03), (0, 0, 0), c, 1.12)


def wedge(loc, w=.19, d=.13): return stack([(0, w, d, .022, M(WHITE)), (.014, w, d, .022, M(WHITE)), (.034, w * .86, d * .7, .018, M(WHITE))], loc)


def goods(x, y, z, i, s=1.0, low=False):
    """One thing on display. low: only things that fit under a counter shelf."""
    c = POP[(i * 2) % 5]; j = i % (6 if low else 8)
    if j == 0: camera((x, y, z), c, (0, 0, 12), 1.15 * s)
    elif j == 1: stand_phone((x, y, z), i, [NAVY, BLUE, 'ff5a4d'][i % 3], (0, 0, -8), 1.1 * s)
    elif j == 2: wedge((x, y, z)); controller((x, y - .02, z + .034), (36, 0, 0), c)
    elif j == 3: wedge((x, y, z)); handheld((x, y, z + .088 * s), (66, 0, 0))
    elif j == 4: radio((x, y, z), c, (0, 0, -10), 1.0 * s)
    elif j == 5: speaker((x - .062, y, z), NAVY, .8 * s, (0, 0, 8)); speaker((x + .062, y, z), NAVY, .8 * s, (0, 0, -8))
    elif j == 6: stand_headphones((x, y, z), c, s)
    else: console((x, y, z), WHITE, c, (0, 0, -16), .95 * s)


def retail(w, d, h, c, title, body=WHITE, size=.024, tab=True):
    """Boxed product: chamfered box, slanted colour sash, title strip, hang tab, barcode."""
    block(w, d, h, body, cut=.005, lip=.005); f = -d / 2 - .001
    me = bpy.data.meshes.new('sash'); a, b = w / 2 - .005, h - .005; me.from_pydata([(-a, f, .005), (a, f, .005), (a, f, h * .2), (-a, f, h * .36)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), M(c))
    gem(w - .012, size * 1.75, .003, (0, f + .001, h - size * 1.2), M(c), cut=.004); text(title, size, (0, f - .003, h - size * 1.2), M(WHITE), rot=(90, 0, 0))
    for k in range(6): box((.0022 if k % 2 else .0035, .001, .014), (w / 2 - .034 + k * .005, f - .0008, .016), M(WHITE), bev=0)
    if tab: stack([(0, .06, .024, .008, M(body)), (.004, .06, .024, .008, M(body))], (0, .004, h + .01), rot=(90, 0, 0)); box((.026, .006, .006), (0, 0, h + .012), M(INK), bev=0)
