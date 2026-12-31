"""The workroom behind the shop, through the doorway left of the workbench. Run by store.py.
The bench, its tools and the pegboard are the front ones again, placed by the game."""
BX0, BY0, BY1 = -4.0, 3.4, 7.0   # inside faces of the room; BX1, the right-hand one, is set before this runs
DX0, DX1, DH = -3.25, -2.25, 2.03   # the doorway in the shop's back wall


def back_wall_front():   # the shop's back wall with the doorway cut out of it
    W = M('wall', 'wall')
    for a, b, lo, hi in ((-4.1, DX0, 0, 3.02), (DX1, 4.0 if WING else 4.1, 0, 3.02), (DX0, DX1, DH, 3.02)): box((b - a, .1, hi - lo), ((a + b) / 2, .05, (lo + hi) / 2), W, bev=0)
    for a, b, lo, hi in ((-4, DX0, .135, 2.515), (DX1, -1.0, .135, 2.515), (-1.0, .25, .135, 2.515), (.25, 1.5, .135, 2.515), (1.5, 2.75, .135, 2.515), (2.75, 4, .135, 2.515), (DX0, DX1, DH + .07, 2.515)): gem(b - a - .012, hi - lo, .008, ((a + b) / 2, 0, (lo + hi) / 2), W, cut=.004)
    for a, b in ((-4, DX0 - .06), (DX1 + .06, 4)): stack([(0, b - a, .024, .001, M('8f9bab')), (.1, b - a, .024, .001, M('8f9bab')), (.12, b - a, .012, .001, M('8f9bab'))], ((a + b) / 2, 0, 0), back=.0)


with part('back_shell'):
    w, d, cx, cy = BX1 - BX0, BY1 - BY0, (BX0 + BX1) / 2, (BY0 + BY1) / 2; W, LOW = M('eef1f6', 'wall'), M('c4cfde', 'wall')
    box((w + .2, d + .1, .1), (cx, cy, -.06), M('77839a'), bev=0); T = .9
    for i in range(int(w / T) + 1):
        for j in range(4): x0, x1 = BX0 + T * i, min(BX0 + T * (i + 1), BX1); x1 > x0 + .02 and box((x1 - x0 - .008, T - .008, .012), ((x0 + x1) / 2, BY0 + T * (j + .5), -.006), M('9aa6b8', 'floor'), bev=.0025)
    box((DX1 - DX0, .16, .014), ((DX0 + DX1) / 2, 3.35, 0), steel(), bev=.003)   # threshold
    for (x, y), L, r, segs in (((cx, BY1), w, 0, ((-w / 2, w / 2, 0),)), ((BX0, cy), d, 90, ((-d / 2, d / 2, 0),)), ((BX1, cy), d, -90, ((-d / 2, d / 2, 0),)), ((cx, BY0), w, 180, ((-w / 2, cx - DX1, 0), (cx - DX0, w / 2, 0), (cx - DX1, cx - DX0, DH)))):
        with grp((x, y, 0), (0, 0, r)):
            for a, b, z0 in segs:
                m = (a + b) / 2; k = b - a; box((k + (.1 if r != 180 else 0), .02, 3.0 - z0), (m, .012, (3.0 + z0) / 2), W, bev=0); n = max(1, round(k / 1.2))
                if z0 == 0:
                    for i in range(n): gem(k / n - .012, .94, .01, (a + k / n * (i + .5), 0, .6), LOW, cut=.004)
                    box((k, .02, .12), (m, -.006, .06), M(NAVY), bev=.003); box((k, .022, .02), (m, -.008, 1.09), steel(), bev=.004); box((k, .02, .02), (m, -.008, 1.112), M(ACC), bev=0)
                for i in range(n): gem(k / n - .012, 2.94 - max(1.14, z0 + .07), .008, (a + k / n * (i + .5), 0, (2.94 + max(1.14, z0 + .07)) / 2), W, cut=.004)
    box((w, d, .1), (cx, cy, 3.05), M('f4f6fa', 'wall'), bev=0)
    for i in range(1, int(w / .95) + 1): box((.022, d, .012), (BX0 + i * .95, cy, 2.996), M('c3ccd8'), bev=.003)
    for i in range(1, 4): box((w, .022, .012), (cx, BY0 + i * .9, 2.996), M('c3ccd8'), bev=.003)
    for x, y in [(x, 5.05) for x in (-2.6, .2, 2.8) if x < BX1 - .8]:
        for s in (-1, 1): box((1.29, .035, .05), (x, y + s * .19, 2.975), steel(), bev=.008); box((.035, .4, .05), (x + s * .63, y, 2.975), steel(), bev=.008)
        box((1.23, .35, .01), (x, y, 2.985), lit(1.45), bev=0); [box((.012, .35, .022), (x - .5 + k * .2, y, 2.972), M(WHITE), bev=0) for k in range(6)]
    pipe([Vector(p) for p in ((BX0 + .12, BY1 - .1, 2.9), (BX0 + .12, BY0 + .1, 2.9))], .035, steel(), 10); [torus(.04, .008, (BX0 + .12, y, 2.9), M(NAVY), rot=(90, 0, 0)) for y in (3.9, 4.9, 5.9)]
if ALL:   # everything that is the same in every location
    with part('back_frame'):   # steel door frame, seen from both sides
        fr = steel(); y0, y1 = 3.27, 3.43
        for x in (DX0 + .005, DX1 - .005): box((.05, y1 - y0, DH + .03), (x, 3.35, (DH + .03) / 2), fr, bev=.008); box((.09, y1 - y0 + .012, .16), (x, 3.35, .08), M(NAVY), bev=.01)
        box((DX1 - DX0 + .08, y1 - y0, .055), ((DX0 + DX1) / 2, 3.35, DH + .01), fr, bev=.008); box((DX1 - DX0 - .06, .02, .012), ((DX0 + DX1) / 2, 3.268, DH - .008), M(ACC), bev=0)
        with grp((-3.62, 3.29, 1.66)): gem(.56, .2, .016, (0, 0, 0), M(BLUE), cut=.012, rim=fr); text('WORKSHOP', .078, (0, -.0185, .028), M(WHITE), rot=(90, 0, 0), ex=.002); box((.44, .002, .005), (0, -.017, -.022), M(ACC), bev=0); text('STAFF ONLY', .036, (0, -.0185, -.056), M(ACC), rot=(90, 0, 0), ex=.001)
    with part('call_bell', (-1.05, .15, .938)):   # customers tap this
        cyl(.058, .012, (0, 0, .007), M(NAVY), n=20); cyl(.051, .006, (0, 0, .016), steel(), n=20); stack([(.02, .094, .094, .046, M(ACC, 'metal')), (.036, .09, .09, .044, M(ACC, 'metal')), (.05, .068, .068, .033, M('ffe08a', 'metal')), (.058, .034, .034, .016, M(ACC, 'metal'))]); cyl(.007, .014, (0, 0, .064), steel(), n=8); cyl(.013, .006, (0, 0, .073), steel(), n=12)
    SX, SY, SW = 1.38, 5.2, 2.56
    with part('back_racks', (SX, SY, 0), (0, 0, -90)):   # steel shelving for the parts bins, facing the room
        fr = steel()
        for x in (-SW / 2, 0, SW / 2):
            for y in ((-.19, .19) if x else (.19,)): box((.04, .04, 1.92), (x, y, .96), M(BLUE, 'metal'), bev=.006); foot(x, y, .032); [box((.012, .002, .02), (x, y - .021, .2 + k * .12), M(DEEP), bev=0) for k in range(14)]
        for z in (.3, .66, 1.02, 1.38): stack([(z - .034, SW + .03, .42, .01, fr), (z, SW + .03, .42, .01, fr)]); gem(SW, .032, .008, (0, -.21, z - .017), M(NAVY), cut=.003)
        for s in (-1, 1): beam((s * SW / 2, .195, .3), (0, .195, 1.38), .008, .008, fr); carton((s * .62, .02, 1.92), .5, .3, .26, 'c99b66', 'a87a48')
        stack([(1.9, SW + .06, .44, .02, M(BLUE)), (1.92, SW + .06, .44, .02, M(BLUE))]); carton((-.1, .0, 1.92), .3, .28, .18, 'd8ad78', 'a87a48')
        carton((-.85, .02, .02), .46, .34, .22, 'c99b66', 'a87a48'); carton((-.3, .02, .02), .4, .34, .2, 'd8ad78', 'a87a48'); carton((.5, .02, .02), .56, .34, .23, 'c99b66', 'a87a48')
        gem(1.3, .2, .02, (0, -.225, 1.78), M(BLUE), cut=.012, rim=fr); text('REPAIR PARTS', .1, (.07, -.249, 1.78), lit(1.0), rot=(90, 0, 0), ex=.003); bolt(.12, (-.5, -.246, 1.78), M(ACC), .004)
    with part('back_extras'):
        # Deliveries on a pallet in the far corner
        with grp((-3.45, 6.45, 0), (0, 0, 4)):
            for x in (-.36, 0, .36): box((.09, .8, .09), (x, 0, .05), M('a87a48'), bev=.004)
            for k in range(6): box((.86, .1, .022), (0, -.35 + k * .14, .106), M('c99b66'), bev=.004)
            carton((-.2, .16, .118), .42, .4, .36, 'c99b66', 'a87a48'); carton((.22, .18, .118), .38, .36, .3, 'd8ad78', 'a87a48'); carton((.0, -.2, .118), .52, .3, .26, 'd8ad78', 'a87a48'); carton((-.14, .14, .48), .34, .3, .24, 'd8ad78', 'a87a48')
        stack([(0, 1.7, .72, .05, M(NAVY)), (.014, 1.66, .68, .045, M('24324f', 'rubber'))], (-1.1, 5.85, 0)); [box((1.5, .012, .004), (-1.1, 5.58 + k * .06, .015), M('3a4663'), bev=0) for k in range(10)]   # standing mat
        with grp((.5, BY0 + .012, 1.62), (0, 0, 180)):   # calendar on the wall by the shop
            box((.38, .006, .5), (0, 0, 0), M(WHITE), bev=.001); box((.38, .008, .19), (0, -.001, .155), M('ff7a4d'), bev=0); cyl(.045, .004, (.06, -.006, .17), M(ACC), rot=(90, 0, 0), n=20, bev=0); gem(.38, .06, .004, (0, -.004, .09), M('2f7d4d'), cut=.001); text('DECEMBER', .032, (0, -.0045, .028), M(BLUE), rot=(90, 0, 0)); [box((.034, .001, .03), (-.147 + c * .049, -.0038, -.02 - r * .042), M('ff5a4d' if c == 6 else 'dfe6ef'), bev=0) for r in range(5) for c in range(7)]
        with grp((-2.02, BY0 + .11, 0), (0, 0, 180)):   # fire extinguisher by the door
            cyl(.075, .42, (0, 0, .62), M('e8302b', 'gloss'), n=18, bev=.012); cyl(.03, .05, (0, 0, .85), steel(), n=10); box((.03, .11, .014), (0, -.03, .89), M(INK), bev=.003); box((.03, .1, .012), (0, -.03, .915), M('e8302b'), rot=(-10, 0, 0), bev=.003); pipe([Vector(p) for p in ((.02, -.03, .86), (.1, -.05, .8), (.1, -.05, .55))], .01, M(INK), 8); box((.09, .002, .12), (0, -.076, .62), M(WHITE), bev=0); box((.18, .02, .06), (0, .085, .7), steel(), bev=.003)
        with grp((BX0 + .24, 4.0, 0), (0, 0, 90)):   # tool cabinet on castors
            [ball(.04, (x, y, .04), M(INK), sub=1) for x in (-.26, .26) for y in (-.14, .14)]; stack([(.08, .66, .42, .015, M(NAVY)), (.11, .68, .44, .02, M(ACC)), (.9, .68, .44, .02, M(ACC)), (.91, .7, .46, .02, M(NAVY)), (.94, .7, .46, .02, M(NAVY))])
            for z, h in ((.82, .1), (.7, .1), (.55, .16), (.32, .26)): gem(.62, h, .012, (0, -.22, z), M('ffd35e'), cut=.006, rim=M('cf9417')); box((.5, .02, .014), (0, -.24, z + h * .28), steel(), bev=.003)
            stack([(.94, .3, .16, .015, M(BLUE)), (1.06, .3, .16, .015, M(BLUE)), (1.09, .26, .12, .015, M(DEEP))], (.12, 0, 0)); beam((.04, 0, 1.12), (.2, 0, 1.12), .009, .009, steel()); screwdriver((-.2, 0, .955), (90, 0, 60), 'ff5a4d')
        with grp((BX0 + .012, 5.1, 1.75), (0, 0, 90)):   # poster
            box((.92, .008, .62), (0, 0, 0), M(NAVY), bev=.002); box((.86, .009, .56), (0, -.001, 0), M('fff3d0'), bev=0); text('MEASURE TWICE.', .072, (0, -.0065, .16), M(BLUE), rot=(90, 0, 0)); text('SOLDER ONCE.', .072, (0, -.0065, .07), M('e8502b'), rot=(90, 0, 0)); bolt(.2, (0, -.006, -.12), M(ACC), .004)
        with grp((BX0 + .012, 6.35, 1.72), (0, 0, 90)):   # apron on a hook
            box((.4, .02, .07), (0, 0, 0), M('c99b66'), bev=.004); [beam((x, -.01, -.005), (x, -.06, .012), .008, .008, steel()) for x in (-.13, .0, .13)]; stack([(0, .3, .035, .012, M(BLUE)), (.42, .36, .045, .015, M(BLUE)), (.62, .2, .035, .012, M(BLUE))], (.0, -.045, -.68)); box((.17, .01, .13), (0, -.07, -.42), M(DEEP), bev=.002); pipe([Vector(p) for p in ((-.08, -.045, -.07), (0, -.05, .01), (.08, -.045, -.07))], .006, M(ACC), 6)
