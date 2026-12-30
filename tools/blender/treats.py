"""Things for people who wait (coffee and doughnuts, a vending machine) and the day book. Run by store.py."""
PINK, CHOC, DOUGH = 'ff8fb4', '6b3f2a', 'e0a35c'
GREEN, RED, SKY = '5ad08a', 'ff5a4d', '35a7ff'


def doughnut(loc, icing, k=0, s=1.0, rot=(0, 0, 0)):
    with grp(loc, rot, s):
        torus(.03, .0165, (0, 0, .0165), M(DOUGH)); torus(.03, .0145, (0, 0, .0215), M(icing, 'gloss'))
        for i in range(9):
            a = i * .7 + k; r = .03 + .007 * ((i % 3) - 1)
            box((.009, .0028, .0028), (cos(a) * r, sin(a) * r, .0362), M([WHITE, ACC, SKY, GREEN][(i + k) % 4]), bev=0, rot=(0, 0, i * 57))


def cup(loc, lid=True, s=1.0):
    with grp(loc, (0, 0, 0), s):
        stack([(0, .052, .052, .015, M(WHITE)), (.1, .076, .076, .022, M(WHITE))]); stack([(.032, .064, .064, .0185, M(BLUE)), (.072, .073, .073, .021, M(BLUE))])
        if lid: stack([(.1, .082, .082, .024, M(NAVY)), (.107, .082, .082, .024, M(NAVY)), (.109, .07, .07, .02, M(NAVY)), (.119, .066, .066, .019, M(NAVY))])
        else: cyl(.031, .003, (0, 0, .097), M(CHOC), n=10, bev=0)


def can(loc, c, c2=WHITE):
    with grp(loc):
        stack([(0, .044, .044, .013, steel()), (.008, .056, .056, .0165, M(c)), (.045, .056, .056, .0165, M(c2)), (.062, .056, .056, .0165, M(c)), (.1, .056, .056, .0165, M(c)), (.108, .046, .046, .0135, steel()), (.112, .046, .046, .0135, steel())])


def bag(loc, c, c2):
    """Pillow bag of crisps with crimped ends."""
    with grp(loc):
        stack([(0, .098, .008, .002, M(c)), (.012, .1, .01, .002, M(c)), (.045, .104, .046, .012, M(c)), (.095, .104, .046, .012, M(c)), (.132, .1, .01, .002, M(c)), (.146, .098, .008, .002, M(c))])
        gem(.062, .046, .005, (0, -.0215, .07), M(c2), cut=.012); box((.05, .002, .008), (0, -.021, .108), M(WHITE), bev=0)


def bar(loc, c, c2):
    with grp(loc, (-8, 0, 0)):
        stack([(0, .05, .006, .002, M(c2)), (.012, .052, .02, .005, M(c)), (.108, .052, .02, .005, M(c)), (.12, .05, .006, .002, M(c2))]); box((.03, .002, .055), (0, -.0105, .06), M(c2), bev=0)


with part('coffee_cart'):   # faces -y
    fr = steel(); W, D = 1.1, .5
    stack([(.05, W - .06, D - .06, .015, M(NAVY)), (.09, W, D, .02, M(NAVY)), (.095, W, D, .02, M(BLUE)), (.852, W, D, .02, M(BLUE)), (.853, W + .02, D + .02, .02, fr), (.864, W + .02, D + .02, .02, fr), (.866, W + .05, D + .05, .025, M(WHITE)), (.892, W + .05, D + .05, .025, M(WHITE)), (.9, W + .03, D + .03, .02, M(WHITE))])
    [foot(x, y) for x in (-.46, .46) for y in (-.18, .18)]
    for x in (-.275, .275):   # two cupboard doors with bar handles
        gem(.5, .5, .014, (x, -D / 2, .355), M(LITE), cut=.012, rim=M(DEEP)); drawer(x, -D / 2, .73, .5, .2, True, False)
        q = x + (.19 if x < 0 else -.19); [box((.014, .03, .014), (q, -D / 2 - .025, z), fr, bev=.003) for z in (.4, .55)]; box((.018, .014, .2), (q, -D / 2 - .042, .475), fr, bev=.004)
    # The coffee machine: bean hopper, screen, buttons, spout and drip tray.
    with grp((-.3, .04, .9)):
        stack([(0, .32, .36, .03, M(INK)), (.014, .34, .38, .035, M(NAVY)), (.05, .34, .38, .035, M(NAVY))])
        with grp((0, .09, 0)): stack([(.05, .33, .2, .025, M(NAVY)), (.25, .33, .2, .025, M(NAVY))])
        for s in (-1, 1): box((.016, .19, .22), (s * .16, -.06, .16), fr, bev=.005)
        stack([(.25, .34, .38, .035, M(NAVY)), (.262, .35, .39, .04, fr), (.274, .34, .38, .035, M(BLUE)), (.42, .34, .38, .035, M(BLUE)), (.44, .31, .35, .03, M(NAVY))])
        gem(.15, .085, .008, (-.05, -.19, .345), M('0f1a30'), cut=.008, rim=fr)
        with grp((-.05, -.1995, .345)): box((.12, .002, .058), (0, 0, 0), M('dff3ff', 'emit', .9), bev=0); text('COFFEE', .023, (0, -.0015, .013), M(NAVY), rot=(90, 0, 0)); [box((.022, .001, .014), (x, -.0016, -.013), M(c, 'emit', .9), bev=0) for x, c in ((-.034, BLUE), (0, ACC), (.034, GREEN))]
        for k, c in enumerate((GREEN, ACC, WHITE)): cyl(.012, .012, (.09, -.193, .378 - k * .033), fr, rot=(90, 0, 0), n=10); cyl(.009, .008, (.09, -.201, .378 - k * .033), M(c, 'emit', .7), rot=(90, 0, 0), n=10)
        stack([(.2, .09, .05, .012, M(INK)), (.25, .12, .08, .015, M(INK))], (0, -.09, 0)); [cyl(.008, .03, (x, -.09, .19), fr, n=8) for x in (-.022, .022)]
        box((.27, .15, .008), (0, -.1, .053), fr, bev=.002); [box((.25, .006, .004), (0, -.16 + k * .02, .059), M(INK), bev=0) for k in range(7)]
        cup((0, -.09, .06), False, .95)
        stack([(.44, .15, .15, .035, M(INK)), (.45, .2, .2, .05, M('6a7590', 'glass')), (.56, .24, .24, .06, M('6a7590', 'glass'))], (0, .03, 0)); stack([(.448, .14, .14, .035, M(CHOC)), (.51, .19, .19, .05, M(CHOC))], (0, .03, 0)); stack([(.56, .25, .25, .062, M(NAVY)), (.572, .25, .25, .062, M(NAVY)), (.582, .1, .1, .03, M(NAVY))], (0, .03, 0))
        for i in range(14): ball(.012, ((i * .37 % 1 - .5) * .14, .03 + (i * .61 % 1 - .5) * .14, .513), M('4a2a1c'), scale=(1, .7, .6), sub=1)
    # Cups, napkins and stirrers in between.
    for x, y, n in ((-.055, .13, 5), (.03, .13, 4)):
        for k in range(n): stack([(k * .021, .05, .05, .0145, M(WHITE)), (.1 + k * .021, .075, .075, .022, M(WHITE))], (x, y, .9))
    stack([(0, .11, .11, .01, M(NAVY)), (.03, .115, .115, .01, M(NAVY))], (-.015, -.05, .9)); [box((.09, .09, .003), (-.015, -.05, .932 + k * .0035), M(WHITE), bev=0, rot=(0, 0, k * 1.5 - 3)) for k in range(5)]
    # Doughnuts on two trays under a clear cover.
    with grp((.31, .0, .9)):
        stack([(0, .44, .36, .03, M(NAVY)), (.02, .44, .36, .03, M(NAVY)), (.022, .42, .34, .028, M(WHITE)), (.026, .42, .34, .028, M(WHITE))])
        for r in range(3):
            for c in range(4): (r, c) != (0, 3) and doughnut((-.145 + c * .097, -.1 + r * .1, .026), [PINK, CHOC, ACC, WHITE, SKY][(r * 2 + c) % 5], r * 4 + c, 1.15, (0, 0, c * 40))
        for x in (-.19, .19):
            for y in (-.15, .15): box((.012, .012, .13), (x, y, .09), fr, bev=.002)
        stack([(.15, .42, .34, .02, fr), (.158, .42, .34, .02, fr), (.16, .4, .32, .02, M(WHITE)), (.166, .4, .32, .02, M(WHITE))])
        for r in range(2):
            for c in range(3): doughnut((-.11 + c * .11, -.06 + r * .12, .166), [CHOC, PINK, WHITE, ACC][(r + c) % 4], r * 5 + c, 1.15, (0, 0, c * 70))
        gl = M(WHITE, 'glass'); box((.45, .004, .27), (0, .175, .16), gl, bev=0); [box((.004, .35, .27), (x, 0, .16), gl, bev=0) for x in (-.223, .223)]; box((.45, .35, .004), (0, 0, .295), gl, bev=0)
        for x in (-.223, .223):
            for y in (-.175, .175): box((.01, .01, .28), (x, y, .158), fr, bev=.002)
        for y in (-.175, .175): box((.456, .01, .01), (0, y, .297), fr, bev=.002)
        for x in (-.223, .223): box((.01, .35, .01), (x, 0, .297), fr, bev=.002)
    # The sign on two posts.
    [cyl(.009, .62, (x, .215, 1.2), fr, n=8) for x in (-.5, .5)]
    with grp((0, .24, 1.58)):
        panel(1.12, .24, (0, 0, 0), t=.05, rim=.018); text('FREE', .105, (-.36, -.043, .0), lit(1.0), rot=(90, 0, 0), ex=.008); text('COFFEE', .068, (.11, -.043, .043), M(ACC, 'emit', 1.0), rot=(90, 0, 0), ex=.006); text('& DOUGHNUTS', .068, (.16, -.043, -.045), lit(1.0), rot=(90, 0, 0), ex=.006)

with part('vending'):   # faces -y
    fr = steel(); W, D, H = .88, .72, 1.9; F = -D / 2; gx, gw = -.115, .56
    [foot(x, y, .034) for x in (-.36, .36) for y in (-.28, .28)]
    stack([(.05, W - .03, D - .04, .015, M(NAVY)), (.12, W - .03, D - .04, .015, M(NAVY))])
    box((W, .04, H - .12), (0, D / 2 - .02, .06 + H / 2), M(NAVY), bev=.006)
    for x in (-1, 1): box((.05, D, H - .12), (x * (W / 2 - .025), 0, .06 + H / 2), M(BLUE), bev=.01); gem(.05, H - .2, .006, (x * (W / 2 - .025), F, .06 + H / 2), M(LITE), cut=.006, rim=M(DEEP))
    box((W - .1, D - .04, .3), (0, .0, H - .15), M(NAVY), bev=.004); box((W, D, .03), (0, 0, H + .012), M(BLUE), bev=.008); box((W - .1, D - .04, .42), (0, 0, .33), M(NAVY), bev=.004)
    gem(.76, .2, .014, (0, F + .02, H - .115), M(BLUE, 'emit', .75), cut=.014, rim=fr); text('SNACKS', .13, (.05, F + .001, H - .115), lit(1.4), rot=(90, 0, 0), ex=.008); bolt(.13, (-.29, F + .003, H - .115), M(ACC, 'emit', 1.0), .012)
    # Lit window with five full shelves.
    box((gw, .02, 1.06), (gx, .1, 1.1), M('eaf2ff', 'emit', .55), bev=0); light(gw - .06, (gx, F + .07, 1.6), 2.2)
    cols = [(RED, ACC), (BLUE, WHITE), (GREEN, 'fff2b0'), (ACC, RED), ('a07aff', WHITE), (SKY, NAVY), (PINK, WHITE)]
    for r in range(5):
        z = .6 + r * .2; box((gw, .34, .012), (gx, -.08, z), fr, bev=.002); gem(gw - .01, .034, .006, (gx, -.25, z - .006), M(WHITE), cut=.003, rim=fr)
        n = 6 if r in (0, 3) else 5
        for c in range(n):
            x = gx - gw / 2 + (c + .5) * gw / n; a, b = cols[(r * 3 + c) % 7]
            for y in (-.19, -.09): can((x, y, z + .006), a, b) if r < 2 else bag((x, y, z + .006), a, b) if r in (2, 4) else bar((x, y, z + .006), a, b)
            box((.032, .003, .018), (x, -.2575, z - .006), M(ACC), bev=0); torus(.026, .003, (x, -.235, z + .034), fr, rot=(90, 0, 0))
    box((gw, .006, 1.06), (gx, F + .03, 1.1), M(WHITE, 'glass'), bev=0)
    for x in (gx - gw / 2, gx + gw / 2): box((.022, .03, 1.1), (x, F + .024, 1.1), fr, bev=.004)
    for z in (.56, 1.64): box((gw + .02, .03, .022), (gx, F + .024, z), fr, bev=.004)
    # Keypad side.
    px = .28; box((.19, D - .06, 1.1), (px, .0, 1.1), M(NAVY), bev=.004)
    with grp((px, F + .03, 0)):
        gem(.17, 1.06, .008, (0, 0, 1.1), M('33405c'), cut=.008, rim=M(INK)); gem(.13, .07, .008, (0, -.008, 1.5), M('0f1a30'), cut=.005, rim=fr); text('$2.00', .04, (0, -.018, 1.5), M(GREEN, 'emit', 1.5), rot=(90, 0, 0))
        for k in range(12): stack([(0, .032, .026, .005, M(WHITE)), (.007, .028, .022, .004, M(WHITE))], (-.041 + (k % 3) * .041, -.007, 1.42 - (k // 3) * .034), rot=(90, 0, 0))
        gem(.12, .05, .012, (0, -.008, 1.225), M(INK), cut=.005, rim=fr); box((.085, .004, .007), (0, -.021, 1.225), M(GREEN, 'emit', 1.6), bev=0)
        gem(.06, .09, .01, (-.03, -.008, 1.1), fr, cut=.006); box((.005, .003, .04), (-.03, -.019, 1.11), M(INK), bev=0); cyl(.015, .014, (.04, -.012, 1.12), fr, rot=(90, 0, 0), n=10); gem(.05, .05, .012, (.04, -.008, 1.05), M(INK), cut=.006, rim=fr)
        gem(.12, .12, .006, (0, -.008, .85), M(ACC), cut=.01); text('ANY', .03, (0, -.0155, .875), M(NAVY), rot=(90, 0, 0)); text('$2', .05, (0, -.0155, .83), M(NAVY), rot=(90, 0, 0))
    gem(.6, .24, .016, (gx, F + .02, .37), M('33405c'), cut=.014, rim=fr); gem(.46, .13, .012, (gx, F + .004, .385), M(INK), cut=.01, rim=fr); text('PUSH', .045, (gx, F - .0095, .385), M(WHITE), rot=(90, 0, 0)); gem(.76, .07, .008, (0, F + .02, .17), fr, cut=.01)
    for s in (-1, 1):   # side stripes
        for k, m in enumerate((M(ACC), M(WHITE))): z = .72 + k * .15; hh = [.09, .03][k]; me = bpy.data.meshes.new('s'); me.from_pydata([(s * (W / 2 + .0015), -.33, z), (s * (W / 2 + .0015), .33, z + .4), (s * (W / 2 + .0015), .33, z + .4 + hh), (s * (W / 2 + .0015), -.33, z + hh)], [], [(0, 1, 2, 3) if s > 0 else (3, 2, 1, 0)]); fin(me, (0, 0, 0), (0, 0, 0), m)

with part('day_book'):   # an open ledger on a sloping stand, with a pen and a small sign; faces -y
    fr = steel(); stack([(0, .5, .3, .02, M(NAVY)), (.016, .5, .3, .02, M(NAVY))]); [beam((x, .1, .01), (x, .1, .15), .009, .009, fr) for x in (-.18, .18)]
    with grp((0, -.01, .095), (28, 0, 0)):
        stack([(0, .5, .31, .015, M(BLUE)), (.012, .5, .31, .015, M(BLUE))]); box((.48, .018, .024), (0, -.15, .02), fr, bev=.003)
        for s in (-1, 1):
            stack([(.012, .215, .26, .006, M('dfe5ec')), (.024, .215, .26, .006, M(WHITE)), (.027, .2, .25, .006, M(WHITE))], (s * .11, .01, 0))
            box((.14, .012, .001), (s * .11, .108, .0275), M(BLUE), bev=0); [box((.17 if k % 3 else .12, .003, .0008), (s * .11 - (0 if k % 3 else .025), .08 - k * .021, .0275), M('8f9bab'), bev=0) for k in range(9)]
        [box((.018, .006, .0012), (.19, .08 - k * .021, .0278), M(GREEN if k % 2 else RED), bev=0) for k in range(7)]
        box((.012, .3, .002), (.0, -.015, .029), M(RED), bev=0); beam((.06, -.1, .034), (.16, .02, .036), .005, .005, M(NAVY), 6); beam((.055, -.106, .034), (.06, -.1, .034), .001, .005, M(ACC), 6)
    with grp((0, .135, .3)): panel(.4, .1, (0, 0, 0), t=.03, rim=.01); text('DAY BOOK', .058, (0, -.026, 0), lit(1.0), rot=(90, 0, 0), ex=.004); [box((.012, .012, .3), (x, -.008, -.16), fr, bev=.002) for x in (-.15, .15)]

with part('cup'): cup((0, 0, 0))
with part('doughnut'): doughnut((0, 0, 0), PINK, 2, 1.2, (75, 0, 0))
with part('snack_0'): can((0, 0, 0), BLUE, ACC)
with part('snack_1'): bag((0, 0, 0), RED, ACC)

with part('card_reader'):   # on a sloping stand, faces -y (the customer)
    stack([(0, .12, .13, .02, M(NAVY)), (.012, .12, .13, .02, M(NAVY)), (.02, .06, .07, .012, M(NAVY)), (.07, .05, .05, .01, M(NAVY))], (0, .02, 0))
    with grp((0, 0, .105), (-35, 0, 0)):
        gem(.1, .17, .034, (0, .017, 0), M(INK), cut=.014); gem(.084, .062, .003, (0, -.0165, .045), M('dff3ff', 'emit', .8), cut=.004)
        for a in range(3):
            for b in range(4): box((.02, .005, .012), (-.026 + a * .026, -.018, -.005 - b * .018), M('dfe5ec' if b < 3 else ['ff5a4d', ACC, GREEN][a]), bev=.002)
        for k in range(3): torus(.009 + k * .006, .0014, (-.012, -.0185, .071), M(WHITE), rot=(90, 0, 0), arc=70)
with part('card'):
    with grp((0, 0, 0), (-50, 0, 0)): box((.088, .003, .056), (0, 0, 0), M(ACC), bev=.001); box((.088, .0034, .012), (0, 0, .014), M(NAVY), bev=0); box((.014, .0038, .011), (-.024, 0, -.008), M('e9edf3', 'metal'), bev=0)
with part('carrier_bag'):   # hangs from a hand at the origin
    stack([(-.36, .2, .1, .008, M(WHITE)), (-.13, .22, .115, .008, M(WHITE)), (-.125, .22, .115, .008, M(BLUE)), (-.1, .22, .115, .008, M(BLUE))])
    for s in (-1, 1): gem(.15, .13, .003, (0, s * -.053, -.235), M(BLUE), cut=.012, rot=(0, 0, 0 if s > 0 else 180)); [pipe([Vector(p) for p in ((-.055, s * .045, -.1), (-.045, s * .02, -.02), (0, s * .008, 0), (.045, s * .02, -.02), (.055, s * .045, -.1))], .004, M(NAVY), 5)]
    bolt(.1, (0, -.057, -.235), M(ACC), .004)
