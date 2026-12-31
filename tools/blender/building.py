"""The shop building itself, for any size. Set X1 (the right-hand wall), WING and WY first; run by store.py and places.py."""
def floor(x0, x1, y0, y1, T=.8):
    box((x1 - x0 + .2, y1 - y0 + .3, .1), ((x0 + x1) / 2, (y0 + y1) / 2, -.06), M('b9c2cd'), bev=0)
    n = math.ceil((y1 - y0) / T - .01)
    for i in range(round((x1 - x0) / T)):
        for j in range(n): lo = y0 + T * j - .02; hi = min(lo + T, y1 + .06); box((T - .007, hi - lo - .007, .012), (x0 + T * (i + .5), (lo + hi) / 2, -.006), M('floor', 'floor'), bev=.0025)


def wall(x, y, w, r, doorway=False):
    """One inside wall, with a base board and the blue band under the ceiling."""
    W = M('wall', 'wall')
    with grp((x, y, 0), (0, 0, r)):
        n = round(w / 1.3)
        if doorway: back_wall_front()
        else:
            box((w + (0 if WING and r != -90 else .2), .1, 3.02), (0, .05, 1.51), W, bev=0)
            for i in range(n): pw = w / n; gem(pw - .012, 2.38, .008, (-w / 2 + pw * (i + .5), 0, 1.325), W, cut=.004)   # wall panels with a real gap and planed edges
            stack([(0, w, .024, .001, M('8f9bab')), (.1, w, .024, .001, M('8f9bab')), (.12, w, .012, .001, M('8f9bab'))], back=.0)
        box((w, .034, .34), (0, -.012, 2.73), M(BLUE), bev=0); box((w, .046, .018), (0, -.014, 2.555), steel(), bev=.004); box((w, .044, .02), (0, -.014, 2.575), M(ACC), bev=0); box((w, .046, .018), (0, -.014, 2.9), steel(), bev=.004)
        for i in range(1, n): box((.01, .036, .34), (-w / 2 + i * w / n, -.0125, 2.73), M(DEEP), bev=0)


def ceiling(x0, x1, y0, y1, lights):
    cx, cy, w, d = (x0 + x1) / 2, (y0 + y1) / 2, x1 - x0, y1 - y0
    box((w + .2, d + .3, .1), (cx, cy, 3.05), M(WHITE, 'wall'), bev=0)
    for i in range(1, round(w)): box((.022, d + .2, .012), (x0 + i, cy, 2.996), M('cfd6df'), bev=.003)
    for i in range(1, round(d) + 1): box((w, .022, .012), (cx, y0 + i - .1, 2.996), M('cfd6df'), bev=.003)
    for x, y in lights:   # light panels: steel tray, two tubes, cross blades
        for s in (-1, 1): box((1.29, .035, .05), (x, y + s * .19, 2.975), steel(), bev=.008); box((.035, .4, .05), (x + s * .63, y, 2.975), steel(), bev=.008)
        box((1.23, .35, .01), (x, y, 2.985), lit(1.45), bev=0); [box((.012, .35, .022), (x - .5 + k * .2, y, 2.972), M(WHITE), bev=0) for k in range(6)]; box((1.23, .02, .024), (x, y, 2.971), M(WHITE), bev=0)


with part('shell'):
    floor(X0, X1, FY, BY); wall(0, BY, 8.0, 0, True); wall(X0, -.2, 7.0, 90)
    ceiling(X0, X1, FY, BY, [(x, y) for x in [-2.5 + 2.5 * k for k in range(int((X1 + 2.5) / 2.5) + (0 if X1 % 2.5 > 1.2 else -1) + 1)] if x < X1 - 1.2 for y in (2.0, -.45, -2.5)])
    if WING:   # the part beside the workroom, as deep as the building
        floor(4.0, X1, BY + .08, WY); wall(X1, (FY + WY) / 2, WY - FY, -90); wall(4.0, (BY + WY) / 2, WY - BY, 90); wall((4 + X1) / 2, WY, X1 - 4, 0)
        ceiling(4.0, X1, BY + .3, WY, [(x, y) for x in [5.2 + 2.5 * k for k in range(4)] if x < X1 - .9 for y in (4.6, 6.2)])
    else: wall(X1, -.2, 7.0, -90)
    for x, y, r in ((-1.1, BY, 0), (3.4, BY, 0), (X0, -1.95, 90), (X0, 1.75, 90), (X1, -2.4, -90)):   # sockets
        with grp((x, y, .34), (0, 0, r)): gem(.15, .085, .012, (0, -.006, 0), M(WHITE), cut=.008, rim=M('d3dae3')); [box((.008, .003, .018), (q + s * .012, -.019, 0), M(INK), bev=0) for q in (-.035, .035) for s in (-1, 1)]
    for x, y in ((-1.25, .75), (1.25, .75)):   # air vents
        gem(.5, .5, .018, (x, y, 2.998), M('e6ebf1'), rot=(90, 0, 0), cut=.02, rim=steel())
        for k in range(6): box((.38, .03, .006), (x, y - .16 + k * .064, 2.977), M('aab4c2'), rot=(35, 0, 0), bev=0)
    for x, y in ((-1.25, -1.5), (1.25, -1.5), (1.25, 2.6)): cyl(.035, .012, (x, y, 2.99), steel(), n=10); cyl(.01, .04, (x, y, 2.97), steel(), n=6); cyl(.022, .004, (x, y, 2.948), steel(), n=8)
    with grp((X1 - .28, (WY if WING else BY) - .28, 2.45), (0, 0, -45)):   # security camera in the corner
        beam((0, .3, .05), (0, .08, .02), .014, .012, steel()); stack([(-.11, .075, .07, .016, M(WHITE)), (.09, .08, .075, .016, M(WHITE)), (.1, .06, .055, .012, M(INK))], (0, 0, 0), rot=(105, 0, 0)); cyl(.022, .01, (0, -.104, -.027), M('35507a', 'gloss'), rot=(105, 0, 0), n=10)
with part('front', (0, FY, 0)):
    fr = M('3a4252', 'metal'); g = M(WHITE, 'glass'); FW = X1 - X0; FC = (X0 + X1) / 2
    box((FW + .2, .12, .42), (FC, 0, 2.81), M(BLUE), bev=0); box((FW + .2, .15, .02), (FC, 0, 2.61), steel(), bev=.004); box((FW + .2, .14, .025), (FC, 0, 2.588), M(ACC), bev=0)
    with grp((.9, .066, 2.81), (0, 0, 180)):
        neon_board()
    sign('FIG TREE ELECTRONICS REPAIR', .2, (FC, -.066, 2.81))
    # Wall over the shopfront with the big sign, seen from the street.
    box((FW + .2, .14, 1.88), (FC, 0, 3.96), M('wall', 'wall'), bev=0); FN = round(FW / 1.368); [gem(FW / FN + .016, 1.78, .012, (X0 - .1 + (FW + .2) * (i + .5) / FN, -.07, 3.97), M(WHITE, 'wall'), cut=.006) for i in range(FN)]; box((FW + .4, .3, .1), (FC, -.04, 4.94), M(NAVY), bev=.02); box((FW + .4, .24, .03), (FC, -.04, 4.875), M(ACC), bev=0)
    with grp((FC, -.1, 3.92), (0, 0, 0), 1.62): neon_sign()
    posts = [-3.98, -3.07, -1.97] + [x for x in [-.63 + 1.34 * k for k in range(12)] if x < X1 - .4] + [X1 - .02]
    for x in posts: box((.066, .13, 2.6), (x, 0, 1.3), fr, bev=.012); box((.026, .15, 2.6), (x, 0, 1.3), fr, bev=.005); box((.1, .16, .06), (x, 0, .03), M(NAVY), bev=.01)
    for a, b in ((-3.98, -3.07), (-1.97, X1 - .02)):
        box((b - a, .13, .1), ((a + b) / 2, 0, .05), fr, bev=.014); box((b - a, .15, .022), ((a + b) / 2, 0, .11), fr, bev=.005); box((b - a, .008, 2.5), ((a + b) / 2, 0, 1.3), g, bev=0)
        inner = [p for p in posts if a <= p <= b]
        for p, q in zip(inner, inner[1:]):
            for x, s in ((p, 1), (q, -1)): box((.012, .03, 2.4), (x + s * .038, 0, 1.33), M(INK), bev=0)   # rubber seals
            for k in range(int((q - p - .1) / .13)): x = p + .11 + k * .13; me = bpy.data.meshes.new('d'); me.from_pydata([(x, .006, 1.07), (x + .05, .006, 1.07), (x + .08, .006, 1.15), (x + .03, .006, 1.15)], [], [(0, 1, 2, 3)]); fin(me, (0, 0, 0), (0, 0, 0), M(BLUE if k % 4 == 0 else 'dfe9f5'))
    box((FW, .13, .08), (FC, 0, 2.54), fr, bev=.012); box((1.1, .13, .07), (-2.52, 0, 2.12), fr, bev=.012); box((1.04, .008, .4), (-2.52, 0, 2.34), g, bev=0)
    with grp((-2.2, .09, 2.17)): block(.24, .06, .055, STEEL, m=steel()); beam((-.08, .0, .0), (-.02, .16, -.005), .009, .009, steel()); beam((-.02, .16, -.005), (-.2, .04, -.03), .009, .009, steel())   # door closer
    stack([(0, 1.34, .84, .04, M(NAVY)), (.012, 1.3, .8, .035, M(NAVY))], (-2.52, .62, 0)); [box((1.2, .012, .004), (-2.52, .27 + k * .035, .013), M('3a4663'), bev=0) for k in range(21) if not 7 < k < 13]; text('WELCOME', .17, (-2.52, .62, .0135), M('c3ccd9'), rot=(0, 0, 180), ex=.0006)
