"""Late additions to the shop: a magnifier lamp, pickup lockers and the parts wall. Run by store.py."""


with part('mag_lamp'):   # stands on the workbench, facing -y
    fr = steel()
    stack([(0, .15, .15, .04, M(NAVY)), (.018, .15, .15, .04, M(NAVY)), (.026, .11, .11, .03, M(BLUE))]); cyl(.016, .03, (0, 0, .038), fr, n=10)
    for a, b in (((0, 0, .045), (-.07, .02, .3)), ((-.07, .02, .3), (.03, -.12, .44))): [beam((a[0] + s, a[1], a[2]), (b[0] + s, b[1], b[2]), .006, .006, fr) for s in (-.012, .012)]
    for p in ((-.07, .02, .3), (.03, -.12, .44)): cyl(.017, .036, p, M(NAVY), rot=(0, 90, 0), n=10)
    with grp((.03, -.2, .425), (22, 0, 0)):
        torus(.085, .014, (0, 0, 0), M(WHITE)); torus(.076, .006, (0, 0, -.01), lit(1.7)); cyl(.075, .006, (0, 0, .002), M(WHITE, 'glass'), n=20, bev=0); beam((0, .08, 0), (0, .1, .004), .012, .012, M(NAVY))

LW, LD = .92, .46
with part('lockers'):   # four doors facing -y, two by two, with a card reader between them
    fr = steel()
    box((LW - .06, LD - .06, .1), (0, 0, .05), M(NAVY), bev=.01); box((LW, .02, 1.2), (0, LD / 2 - .01, .7), M(BLUE), bev=.004)
    gem(LW - .12, .9, .012, (0, LD / 2, .64), M(LITE), rot=(0, 0, 180), cut=.02, rim=M(DEEP))
    for x in (-LW / 2 + .015, LW / 2 - .015): box((.03, LD, 1.2), (x, 0, .7), M(BLUE), bev=.006)
    for x in (-.075, .075): box((.02, LD - .02, 1.1), (x, .0, .65), M(WHITE), bev=.004)
    for z in (.11, .64, 1.17): box((LW - .04, LD - .02, .024), (0, 0, z), M(WHITE), bev=.004)
    stack([(1.18, LW + .02, LD + .02, .02, M(BLUE)), (1.36, LW + .02, LD + .02, .02, M(BLUE)), (1.38, LW - .02, LD - .02, .02, fr)])
    box((LW + .024, LD + .024, .018), (0, 0, 1.195), M(ACC), bev=0)
    for r in (0, 180):
        with grp((0, 0, 0), (0, 0, r)): text('PICKUP LOCKERS', .085, (0, -LD / 2 - .012, 1.285), lit(1.0), rot=(90, 0, 0), ex=.005)
    gem(.13, 1.02, .016, (0, -LD / 2 + .012, .64), M(NAVY), cut=.008, rim=fr); gem(.1, .07, .008, (0, -LD / 2 - .004, 1.04), M('9fe3ff', 'emit', .9), cut=.006, rim=fr)
    with grp((0, -LD / 2 - .004, .9), (0, 0, 0)): gem(.09, .11, .022, (0, 0, 0), M(INK), cut=.01, rim=fr); box((.06, .004, .012), (0, -.023, .02), M(SKY, 'emit', 1.2), bev=0); box((.066, .012, .006), (0, -.022, -.03), fr, bev=0)
    for i, (x, z) in enumerate(((-.26, .9), (.26, .9), (-.26, .37), (.26, .37))): box((.3, .012, .01), (x, .1, z + .245), lit(1.6), bev=0); gem(.05, .05, .004, (-.03 if x < 0 else .03, -LD / 2 - .004, .34 if z < .6 else .74), M(WHITE), cut=.006); text(str(i + 1), .036, (-.03 if x < 0 else .03, -LD / 2 - .0085, .34 if z < .6 else .74), M(BLUE), rot=(90, 0, 0), ex=.0005)
with part('locker_door'):   # hinge at x 0, .36 wide, middle of the door at z 0
    fr = steel(); box((.35, .006, .5), (.18, 0, 0), M(WHITE, 'glass'), bev=0)
    for z in (-.245, .245): box((.36, .022, .032), (.18, 0, z), M(BLUE), bev=.004)
    for x in (.014, .346): box((.028, .022, .46), (x, 0, 0), M(BLUE), bev=.004)
    beam((.33, -.03, -.05), (.33, -.03, .05), .007, .007, fr); [beam((.33, -.03, z), (.33, 0, z), .005, .005, fr) for z in (-.045, .045)]; [cyl(.011, .05, (0, 0, z), fr, n=8) for z in (-.17, .17)]

with part('parts_wall'):   # drawers that say when they run low, facing -y with the back at y 0
    fr = steel(); W, H, D = 1.1, 1.18, .28
    stack([(0, W - .04, D - .04, .01, M(NAVY)), (.07, W - .04, D - .04, .01, M(NAVY)), (.071, W, D, .015, M(BLUE)), (H - .15, W, D, .015, M(BLUE)), (H - .149, W + .02, D + .015, .015, M(NAVY)), (H, W + .02, D + .015, .015, M(NAVY))], back=0)
    y = -D
    for r in range(5):
        for c in range(6):
            x = -W / 2 + .1 + c * .18; z = .16 + r * .178; k = r * 6 + c
            gem(.166, .162, .016, (x, y, z), M(WHITE if (r + c) % 2 else LITE), cut=.01, rim=fr); gem(.09, .034, .004, (x, y - .016, z + .042), M(WHITE), cut=.004, rim=fr); box((.055, .001, .007), (x - .008, y - .0205, z + .042), M(NAVY), bev=0)
            box((.07, .022, .014), (x, y - .024, z - .025), M(NAVY), bev=.004); cyl(.007, .006, (x + .062, y - .018, z - .055), M(RED if k in (8, 21) else GREEN, 'emit', 1.5), rot=(90, 0, 0), n=8)
    text('PARTS WALL', .075, (-.16, y - .018, H - .075), lit(1.0), rot=(90, 0, 0), ex=.004); gem(.24, .09, .008, (.37, y - .014, H - .075), M('9fe3ff', 'emit', .9), cut=.008, rim=fr); [box((.03, .002, .012 + .012 * i), (.3 + i * .045, y - .024, H - .1 + .006 * i), M(BLUE), bev=0) for i in range(4)]

with part('swivel_mat'):   # a turning ring set into the mat on the workbench
    for r_, w_, c_ in ((.33, .006, steel()), (.316, .004, M(ACC))): pipe([Vector((sin(k * pi / 36) * r_, cos(k * pi / 36) * r_, .001)) for k in range(73)], w_, c_, 6)
    for k in range(24): a = k * pi / 12; box((.003, .018 if k % 6 else .03, .0012), (sin(a) * .3, cos(a) * .3, .003), M(WHITE), rot=(0, 0, -math.degrees(a)), bev=0)
    for s in (-1, 1): cyl(.013, .02, (s * .33, 0, .008), M(BLUE), n=14, bev=.003)
with part('express_cart'):   # a hand truck stacked with express parcels, facing -y
    fr = steel()
    for s in (-1, 1): beam((s * .17, .14, .06), (s * .17, .2, 1.16), .013, .013, M(BLUE)); cyl(.075, .04, (s * .22, .17, .076), M(INK), rot=(0, 90, 0), n=18); cyl(.03, .046, (s * .22, .17, .076), M(ACC), rot=(0, 90, 0), n=12)
    beam((-.17, .2, 1.16), (.17, .2, 1.16), .015, .015, M(INK)); [beam((-.17, .14 + z * .055, z), (.17, .14 + z * .055, z), .009, .009, M(BLUE)) for z in (.3, .62, .94)]
    box((.42, .3, .012), (0, .0, .03), fr, bev=.003)
    for z, w, d, h in ((.037, .42, .28, .3), (.338, .38, .26, .24), (.579, .3, .22, .18)):
        box((w, d, h), (0, 0, z + h / 2), M(ACC), bev=.008); box((w + .003, .05, h + .003), (0, 0, z + h / 2), M(BLUE), bev=0); text('EXPRESS', w * .17, (0, -d / 2 - .001, z + h * .5), M(NAVY), rot=(90, 0, 0), ex=.001)
