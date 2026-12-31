"""The third batch for the workbench: drone, robot vacuum, camera, headphones, record player, hard drive and game cartridge. Run by devices.py."""
def ring_arrow(r, z, m, way, w=.004):   # way 1 is clockwise as you look down on it
    p = Print(); n = 14; a0, a1 = (radians(150), radians(-120)) if way > 0 else (radians(30), radians(300)); q = [a0 + (a1 - a0) * k / n for k in range(n + 1)]
    for a, b in zip(q, q[1:]): p.poly([(cos(a) * (r - w / 2), sin(a) * (r - w / 2)), (cos(b) * (r - w / 2), sin(b) * (r - w / 2)), (cos(b) * (r + w / 2), sin(b) * (r + w / 2)), (cos(a) * (r + w / 2), sin(a) * (r + w / 2))][::way], z, m)
    a = a1; t = -way * .55; p.poly([(cos(a) * (r - w * 1.6), sin(a) * (r - w * 1.6)), (cos(a) * (r + w * 1.6), sin(a) * (r + w * 1.6)), (cos(a + t) * r, sin(a + t) * r)][::-way], z, m); p.done()


# ------------------------------------------------------------------ drone. The motors are at (+-.155, +-.115), their tops at .05
with part('drone_body'):
    t, td, tl, k, st = M(TINT), M(TINT_DARK), M(TINT_LITE), M('2b3447'), M(SILVER, 'metal')
    for i, (sx, sy) in enumerate(((-1, 1), (1, 1), (-1, -1), (1, -1))):
        beam((sx * .04, sy * .032, .03), (sx * .155, sy * .115, .03), .019, .013, td, 8); beam((sx * .05, sy * .039, .038), (sx * .14, sy * .104, .038), .008, .003, M(YEL), 6)
        cyl(.027, .026, (sx * .155, sy * .115, .031), k, n=24, bev=.002); cyl(.0275, .004, (sx * .155, sy * .115, .04), st, n=24, bev=.0006); cyl(.0225, .0012, (sx * .155, sy * .115, .0445), M('39445e'), n=24, bev=0); cyl(.0045, .02, (sx * .155, sy * .115, .05), st, n=10, bev=.0006)
        cyl(.0105, .016, (sx * .155, sy * .115, .009), k, n=12, bev=.002)
        cyl(.043, .0016, (sx * .155, sy * .115, .0175), M('1b2334'), n=30, bev=0)
        with grp((sx * .155, sy * .115, 0)): ring_arrow(.0365, .0186, M(WHITE), 1 if i in (0, 3) else -1, .005)
    loft(.12, .15, .034, [(.012, .012, td), (.003, .018, td), (0, .026, t), (0, .04, t), (.004, .046, tl), (.012, .049, t)], n=5)
    loft(.074, .096, .01, [(0, .0485, k), (0, .0505, k), (.002, .0515, M('3b4661')), (.004, .0495, M('171d2b'))], (0, .008, 0), n=3); [box((.066, .0016, .0006), (0, -.03 + j * .0125, .0498), M('2f3a57'), bev=0) for j in range(7)]
    gem(.062, .017, .003, (0, -.0745, .03), k, cut=.005); cyl(.0125, .008, (0, -.079, .031), st, rot=(90, 0, 0), n=18, bev=.001); cyl(.0098, .0085, (0, -.0795, .031), M('10182c', 'gloss'), rot=(90, 0, 0), n=18, bev=0); cyl(.0045, .0088, (0, -.0797, .031), M('3f78d8', 'gloss'), rot=(90, 0, 0), n=12, bev=0)
    for s in (-1, 1): box((.014, .0024, .0045), (s * .045, -.07, .036), M('ff5a4d' if s < 0 else '5bf08a', 'emit', 1.0), bev=0)
def blade(c, tip, way, snapped=False):
    for s in (0, 180):
        n = 7; vs = []; L = .062 if not (snapped and s) else .026
        for q in range(n):
            f = q / (n - 1); r = .006 + L * f; wd = (.0085 + .0105 * sin(pi * min(1, f * .95 + .08))) * (1 if f < .97 else .55); hi = .0055 * (1 - f * .55)
            jag = (.004 if q == n - 1 else 0) if snapped and s else 0
            vs += [(r + jag, wd * .55 * way, -hi * .5), (r - jag, -wd * .75 * way, hi * .5)]
        me = bpy.data.meshes.new('b'); fs = [(2 * q, 2 * q + 2, 2 * q + 3, 2 * q + 1)[::way] for q in range(n - 1)]; me.from_pydata(vs + [(x, y, z - .0014) for x, y, z in vs], [], [tuple(f[::-1]) for f in fs] + [tuple(v + 2 * n for v in f) for f in fs]); me.materials.append(c); me.materials.append(tip)
        if not (snapped and s): [setattr(me.polygons[f], 'material_index', 1) for f in (n - 2, 2 * n - 3)]
        fin(me, (0, 0, .002), (0, 0, s), None, smooth=False)
    cyl(.0095, .009, (0, 0, .001), M('2b3447'), n=18, bev=.0014); cyl(.0042, .0015, (0, 0, .006), M(SILVER, 'metal'), n=10, bev=0)
for nm, w in (('cw', 1), ('ccw', -1)):   # the tips point the way it should turn
    with part('drone_prop_' + nm): blade(M('e9edf3'), M(YEL) if w > 0 else M('4a97f5'), w); ring_arrow(.0165, .0072, M(YEL) if w > 0 else M('4a97f5'), w, .0032)
    with part('drone_prop_%s_bad' % nm): blade(M('b9c0cc'), M(YEL) if w > 0 else M('4a97f5'), w, True)
with part('drone_battery'):
    loft(.056, .062, .006, [(.0008, -.009, M(INK)), (0, -.007, M(INK)), (0, .006, M('343d52')), (.002, .0085, M('424c64'))], n=3); box((.057, .012, .0185), (0, .012, 0), M(YEL), bev=0); label('SLIDE ME', .0072, (0, -.006, .0088), M('e8eef8')); label('FIG AIR', .0062, (0, .012, .0096), M(INK)); [box((.03, .0016, .0012), (0, -.017 - q * .0034, .0088), M('6b7690'), bev=0) for q in range(3)]
with part('drone_level'):   # a big round spirit level
    cyl(.078, .018, (0, 0, .009), M(BLUE), n=36, bev=.003); torus(.0675, .0045, (0, 0, .0185), M(SILVER, 'metal')); cyl(.065, .002, (0, 0, .0175), M('9be36b', 'gloss'), n=36, bev=0); p = Print()
    for r, c in ((.0215, 'ffffff'), (.044, '6fb845')):
        for q in range(28): a, b = 2 * pi * q / 28, 2 * pi * (q + 1) / 28; p.poly([(cos(a) * r, sin(a) * r), (cos(a) * (r + .002), sin(a) * (r + .002)), (cos(b) * (r + .002), sin(b) * (r + .002)), (cos(b) * r, sin(b) * r)], .0187, M(c))
    p.line((-.062, 0), (.062, 0), .001, .0186, M('6fb845')); p.line((0, -.062), (0, .062), .001, .0186, M('6fb845')); p.done()
with part('drone_bubble'): cyl(.0165, .0022, (0, 0, 0), M('f3ffe6', 'gloss'), n=24, bev=.0008); cyl(.005, .0008, (-.005, .005, .0014), M(WHITE), n=10, bev=0)

# ------------------------------------------------------------------ robot vacuum on its back. The brush lies across it at y .045
with part('vac_body'):
    a, b, c, k = M('eef1f6'), M('b9c2d0'), M(WHITE), M('2b3447'); cyl(.19, .034, (0, 0, .021), a, n=44, bev=.004); cyl(.193, .012, (0, 0, .015), M(TINT), n=44, bev=.002); cyl(.179, .002, (0, 0, .0385), b, n=44, bev=0); cyl(.176, .002, (0, 0, .0392), a, n=44, bev=0)
    loft(.258, .088, .012, [(0, .0398, M(BLUE)), (0, .043, M(BLUE)), (.002, .0445, M('4a7ee0')), (.007, .0445, M(BLUE)), (.0085, .0405, M('141a28')), (.0095, .0405, M('0f1420'))], (0, .045, 0), n=3)
    for s in (-1, 1): loft(.032, .076, .007, [(0, .0398, k), (0, .0415, k), (.004, .034, M(INK))], (s * .125, -.05, 0), n=3); cyl(.03, .02, (s * .125, -.05, .035), M('3b4358'), rot=(0, 90, 0), n=20, bev=.002); [box((.0205, .0035, .0035), (s * .125, -.05 + cos(q) * .03, .035 + sin(q) * .03), M(INK), rot=(-math.degrees(q), 0, 0), bev=0) for q in [2 * pi * j / 14 for j in range(14)] if sin(q) > 0]
    loft(.12, .076, .01, [(0, .0398, b), (0, .0425, b), (.003, .0438, a)], (0, -.092, 0), n=3); label('FIG VAC', .016, (0, -.08, .044), M('4a5468')); label('CRUMBS: MANY', .0072, (0, -.1, .044), M('7f8aa3')); [phillips(x, y, .0395, .004) for x, y in ((-.072, -.13), (.072, -.13), (-.15, .06), (.15, .06), (0, .16))]
    for x, y in ((-.075, .135), (.075, .135), (0, .145)): slab(.026, .012, .003, .004, (x, y, .0398), k, .0008); cyl(.0035, .001, (x - .005, y, .043), M('7a2030', 'gloss'), n=10, bev=0); cyl(.0035, .001, (x + .005, y, .043), M('dfe9ff', 'gloss'), n=10, bev=0)
    cyl(.018, .008, (.135, .1, .043), k, n=18, bev=.001)
with part('vac_brush'):   # the roller, along x
    cyl(.021, .222, (0, 0, 0), M('343d52'), rot=(0, 90, 0), n=16, bev=0); [cyl(.024, .008, (s * .112, 0, 0), M(YEL), rot=(0, 90, 0), n=16, bev=.001) for s in (-1, 1)]
    for q in range(5):
        a = 2 * pi * q / 5
        for j in range(22): x = -.104 + j * .0099; e = a + j * .075; box((.0088, .005, .012), (x, cos(e) * .025, sin(e) * .025), M(('5bd08a', '49b877')[j % 2]), rot=(math.degrees(e) - 90, 0, 0), bev=0)
with part('vac_side_brush'):   # three arms
    cyl(.012, .007, (0, 0, 0), M(YEL), n=16, bev=.001); cyl(.004, .0085, (0, 0, .0005), M(SILVER, 'metal'), n=10, bev=0)
    for q in range(3):
        a = 2 * pi * q / 3; beam((cos(a) * .01, sin(a) * .01, 0), (cos(a) * .028, sin(a) * .028, 0), .005, .004, M(YEL), 6)
        for j in range(5): e = a + (j - 2) * .1; beam((cos(a) * .027, sin(a) * .027, 0), (cos(e) * .056, sin(e) * .056, -.002), .0014, .0014, M('2b3447'), 4)
with part('vac_side_brush_bad'):
    cyl(.012, .007, (0, 0, 0), M('b38a2a'), n=16, bev=.001); [beam((cos(a) * .01, sin(a) * .01, 0), (cos(a) * r, sin(a) * r, .002), .005, .004, M('b38a2a'), 6) for a, r in ((.2, .025), (2.1, .017), (4.4, .02))]; [beam((.024, .004, 0), (.04 + j * .003, .018 - j * .012, .003), .0013, .0013, M('55607a'), 4) for j in range(4)]
with part('vac_sock'): carve(pad(.05, .03, .016, 2.6), .35, [M('ff7fa3', 'fabric')], loc=(0, 0, 0), res=7, seed=2, rough=.001); carve(pad(.026, .042, .015, 2.6), .35, [M('ff7fa3', 'fabric')], loc=(.018, .02, 0), res=6, seed=5, rough=.001); box((.027, .008, .0162), (.018, .038, 0), M(WHITE, 'fabric'), bev=.001)

# ------------------------------------------------------------------ digital camera, lying on its back: the lens barrel looks up at you
with part('cam_body'):
    a, b, c, st = M('2f3646'), M('1d2230'), M('454e63'), M(SILVER, 'metal'); loft(.31, .2, .024, [(.004, 0, b), (0, .005, a), (0, .052, a), (.003, .058, c), (.008, .06, a)], (-.04, 0, 0), n=4)
    loft(.29, .034, .008, [(0, .0598, st), (0, .063, st), (.002, .0645, M('e8ecf2', 'metal'))], (-.04, .076, 0), n=2); label('FIG', .021, (-.04, .0755, .0649), M(NAVY))
    loft(.064, .15, .02, [(0, .0598, M('8a4b2c')), (0, .066, M('8a4b2c')), (.004, .0705, M('a35c38')), (.01, .072, M('8a4b2c'))], (-.158, -.01, 0), n=4); [box((.044, .0012, .001), (-.158, -.065 + j * .0125, .0722), M('74401f'), bev=0) for j in range(10)]
    cyl(.071, .012, (.01, -.012, .064), st, n=44, bev=.001); torus(.0655, .0035, (.01, -.012, .07), M(YEL)); cyl(.0615, .0012, (.01, -.012, .0702), b, n=40, bev=0)
    for r, z, m in ((.0585, .0709, a), (.0475, .0712, b), (.0375, .0715, a), (.0275, .0718, b)): cyl(r, .0008, (.01, -.012, z), m, n=40, bev=0)
    slab(.04, .024, .012, .004, (-.04, .106, .02), c, .002); cyl(.0125, .008, (-.145, .102, .036), M('e8483f'), rot=(90, 0, 0), n=18, bev=.001); slab(.024, .018, .003, .003, (.09, .042, .06), M('fff6d8', 'emit', .5), .0008)
for i, (r, c) in enumerate(((.0545, 'a9d8f7'), (.0445, 'b9ecd8'), (.0345, 'f7dca9'), (.0245, 'e4c1f5'))):
    with part('cam_lens_%d' % i):
        h = .008; cyl(r, h, (0, 0, 0), M('2b3447'), n=36, bev=.001); torus(r - .0022, .0018, (0, 0, h / 2), M(SILVER, 'metal')); ball(r * .88, (0, 0, h / 2 - r * .012), M(c, 'gloss'), scale=(1, 1, .1)); p = Print(); p.poly([(-r * .55, r * .2), (-r * .3, r * .5), (-r * .2, r * .42), (-r * .45, r * .12)][::-1], h / 2 + r * .08, M(WHITE)); p.done()
with part('cam_crack'): p = Print(); [p.line(a, b, .0011, .0085, M('4c5a78')) for a, b in (((0, 0), (.018, .008)), ((0, 0), (-.012, .017)), ((0, 0), (-.015, -.009)), ((0, 0), (.007, -.019)), ((.009, .004), (.012, .017)), ((-.0075, -.0045), (-.004, -.017)))]; p.done()
with part('cam_monitor'):   # test screen beside the camera, tipped back a little. The picture is drawn in the game
    loft(.2, .15, .01, [(.003, 0, M('aab4c4')), (0, .004, M('e9edf3')), (0, .013, M('e9edf3')), (.0025, .0155, M(WHITE)), (.009, .0155, M('2b3447')), (.0105, .013, M(INK))], n=3)
with part('cam_slider'): slab(.2, .032, .006, .006, (0, 0, 0), M('2b3447'), .0012); box((.17, .005, .0012), (0, 0, .0062), M(INK), bev=0); [box((.0014, .012, .0006), (-.08 + j * .02, 0, .0065), M('7f8aa3'), bev=0) for j in range(9)]
with part('cam_grip'): slab(.022, .034, .013, .005, (0, 0, -.006), M(YEL), .003, M('ffd766')); [box((.0014, .022, .001), (q * .004, 0, .0072), M('b8841a'), bev=0) for q in (-1, 0, 1)]

# ------------------------------------------------------------------ headphones with a long cable, which is drawn in the game
with part('phones_body'):
    t, td, k = M(TINT), M(TINT_DARK), M('2b3447'); pts = [Vector((cos(a) * .118, sin(a) * .1 + .0, .03 + sin(a) * .012)) for a in [radians(8 + 164 * q / 20) for q in range(21)]]; pipe(pts, .0085, t, 8); pipe([q + Vector((0, -.004, .006)) for q in pts[5:16]], .0095, k, 8)
    for s in (-1, 1):
        with grp((s * .118, -.012, .032), (0, s * 32, 0)): cyl(.043, .024, (0, 0, 0), t, n=32, bev=.004); cyl(.0445, .006, (0, 0, -.004), td, n=32, bev=.001); torus(.031, .0125, (0, 0, .016), k); cyl(.022, .004, (0, 0, .013), M('171d2b'), n=24, bev=0); [cyl(.002, .0008, (cos(q) * .011, sin(q) * .011, .0154), M('55607a'), n=6, bev=0) for q in [2 * pi * j / 6 for j in range(6)]]
with part('phones_plug'):   # points towards +x, the cable comes in on the left
    cyl(.009, .034, (0, 0, .009), M(TINT), rot=(0, 90, 0), n=16, bev=.002); cyl(.0055, .02, (.026, 0, .009), M(GOLD, 'metal'), rot=(0, 90, 0), n=12, bev=.0004); cyl(.004, .012, (.041, 0, .009), M(GOLD, 'metal'), rot=(0, 90, 0), n=12, bev=.0012); [cyl(.0057, .0018, (x, 0, .009), M(INK), rot=(0, 90, 0), n=12, bev=0) for x in (.022, .031)]
with part('phones_tester'):   # signal box with a lamp
    loft(.13, .1, .012, [(.003, 0, M('cf9417')), (0, .004, M(YEL)), (0, .024, M(YEL)), (.0025, .027, M('ffd766'))], n=3); slab(.098, .036, .002, .004, (0, .02, .0268), M(NAVY), .0006); label('SIGNAL', .0135, (0, .0205, .0291), M(WHITE)); label('POKE THE CABLE', .0078, (0, -.036, .0274), M('5a3f0c')); cyl(.0165, .004, (0, -.013, .028), M('2b3447'), n=24, bev=.0006)
for nm, c in (('good', '5bf08a'), ('dead', 'ff5a4d')):
    with part('phones_pin_' + nm): cyl(.0014, .02, (0, 0, .01), M(SILVER, 'metal'), n=8, bev=0); ball(.0072, (0, 0, .023), M(c, 'emit', .8))
    with part('phones_lamp_' + nm): ball(.0125, (0, 0, 0), M(c, 'emit', 1.2), scale=(1, 1, .5))
with part('phones_break'):   # bare copper ends
    for s in (-1, 1): [beam((s * .016, 0, 0), (s * (.004 + .002 * (j % 2)), (j - 1.5) * .0052, .002 * (j % 3)), .0022, .0022, M(c), 5) for j, c in enumerate(('c9702f', 'e8483f', '5bd08a', 'c9702f'))]; torus(.0074, .0016, (s * .016, 0, 0), M('2b3447'), rot=(0, 90, 0))
with part('phones_sleeve'): cyl(.0112, .046, (0, 0, 0), M('343d52', 'gloss'), rot=(0, 90, 0), n=14, bev=.0014); [cyl(.0118, .004, (x, 0, 0), M(YEL), rot=(0, 90, 0), n=14, bev=0) for x in (-.015, .015)]

# ------------------------------------------------------------------ record player. The platter is at (-.055, -.005), the arm turns at (.115, .075)
with part('deck_body'):
    a, b, c = M('9c5f34'), M('6f3f1e'), M('c08350'); loft(.41, .32, .02, [(.006, 0, b), (0, .006, a), (0, .044, a), (.003, .049, c), (.009, .0505, M('e9e2d2')), (.0105, .0505, M('f4eedf'))], n=4); [cyl(.02, .01, (x, y, .003), M(INK), n=16, bev=.002) for x in (-.16, .16) for y in (-.12, .12)]
    p = Print(); rng = random.Random(4); [box((.4, .0006, .0012), (0, -.1601, .01 + j * .006), b, bev=0) for j in range(6)]; p.done()
    cyl(.142, .003, (-.055, .005, .0515), M('b9b09b'), n=48, bev=0); cyl(.026, .012, (.115, .075, .056), M(SILVER, 'metal'), n=26, bev=.0016); cyl(.017, .016, (.115, .075, .066), M('2b3447'), n=20, bev=.001)
    slab(.03, .11, .002, .006, (.165, -.075, .0503), M('2b3447'), .0006); box((.004, .092, .001), (.165, -.075, .0526), M(INK), bev=0); [box((.014, .0014, .0006), (.165, -.075 + j * .0115, .0529), M('7f8aa3'), bev=0) for j in range(-4, 5)]; label('SPEED', .0105, (.165, -.009, .0508), M('5a3a1c')); label('FIG 33', .015, (.105, -.137, .0508), M('5a3a1c'))
with part('deck_platter'):   # turns; the dots round its edge are separate, because a lamp makes them seem to stand still at the right speed
    cyl(.135, .009, (0, 0, 0), M('8d97a8', 'metal'), n=52, bev=.001)
    cyl(.12, .003, (0, 0, .0062), M('14171f', 'gloss'), n=52, bev=.0006); [torus(r, .0005, (0, 0, .0078), M('2c313e', 'gloss')) for r in (.058, .072, .086, .1, .112)]; cyl(.042, .0008, (0, 0, .008), M('ff5a4d'), n=36, bev=0); cyl(.0035, .009, (0, 0, .011), M(SILVER, 'metal'), n=10, bev=.0008); label('FIG TREE', .0115, (0, .0195, .0086), M(WHITE)); label('GREATEST HITS', .0066, (0, -.0195, .0086), M('ffe0a8'))
with part('deck_dots'): [cyl(.0034, .0008, (cos(q) * .1285, sin(q) * .1285, .0048), M(WHITE, 'emit', .5), n=8, bev=0) for q in [2 * pi * j / 30 for j in range(30)]]
with part('deck_arm'):   # points towards -y from its pivot; the counterweight slides on the short end
    st = M('e3e8ee', 'metal'); pipe([Vector(q) for q in ((0, .07, 0), (0, 0, 0), (0, -.06, 0), (-.006, -.1, -.001), (-.028, -.142, -.004))], .0042, st, 8); cyl(.012, .012, (0, 0, 0), M('8d97a8', 'metal'), rot=(0, 90, 0), n=16, bev=.001)
    with grp((-.033, -.153, -.006), (0, 0, -26)): slab(.017, .032, .008, .003, (0, 0, -.004), M('2b3447'), .0012); beam((.006, .004, .004), (.018, .008, .006), .003, .003, st, 6)
with part('deck_weight'): cyl(.0195, .024, (0, 0, 0), M('5b667e', 'metal'), rot=(90, 0, 0), n=24, bev=.002); cyl(.02, .006, (0, 0, 0), M(YEL), rot=(90, 0, 0), n=24, bev=.0004)
with part('deck_needle'): slab(.013, .02, .006, .002, (0, 0, -.003), M('ff5a4d'), .001); beam((0, -.006, -.003), (0, -.011, -.009), .002, .002, M('dfe5ec', 'metal'), 6)
with part('deck_needle_bad'): slab(.013, .02, .006, .002, (0, 0, -.003), M('9a5a50'), .001); beam((0, -.006, -.003), (.006, -.012, .001), .002, .002, M('7f8896', 'metal'), 6)
with part('deck_gauge'):   # balance gauge: the needle on it should point straight up at the green
    loft(.17, .12, .014, [(.003, 0, M('aab4c4')), (0, .004, M('e9edf3')), (0, .0235, M('e9edf3')), (.0025, .026, M(WHITE))], n=3); slab(.146, .086, .001, .008, (0, .008, .0258), M(NAVY), .0003); p = Print()
    for lo, hi, h in ((50, 80, '4a97f5'), (80, 100, '5bf08a'), (100, 130, 'ff5a4d')):
        for q in range(6): a0, a1 = [radians(lo + (hi - lo) * j / 6) for j in (q, q + 1)]; p.poly([(cos(a0) * .07, -.03 + sin(a0) * .07), (cos(a0) * .079, -.03 + sin(a0) * .079), (cos(a1) * .079, -.03 + sin(a1) * .079), (cos(a1) * .07, -.03 + sin(a1) * .07)], .0272, M(h, 'emit', .6))
    p.done(); label('TOO LIGHT', .0074, (.048, .002, .0272), M(WHITE)); label('TOO HEAVY', .0074, (-.048, .002, .0272), M(WHITE)); label('ARM BALANCE', .0085, (0, -.046, .0264), M('4a5468'))
with part('deck_pointer'): p = Print(); p.poly([(-.0024, 0), (.0024, 0), (0, .066)], .0012, M(WHITE)); p.done(); cyl(.0068, .003, (0, 0, .0006), M('ff5a4d'), n=16, bev=.0006)
with part('deck_grip'): slab(.026, .018, .012, .004, (0, 0, -.005), M(YEL), .003, M('ffd766')); [box((.018, .0014, .001), (0, q * .004, .0072), M('b8841a'), bev=0) for q in (-1, 0, 1)]

# ------------------------------------------------------------------ hard drive with a rescue screen. The photo is drawn in the game
with part('drive_body'):
    a, b, st = M('8d97a8', 'metal'), M('5b667e', 'metal'), M(SILVER, 'metal'); loft(.17, .25, .01, [(.002, 0, b), (0, .003, a), (0, .034, a), (.002, .0375, st), (.006, .0375, st), (.0075, .012, b), (.008, .011, M('3b4661'))], n=3)
    cyl(.067, .003, (0, .042, .022), M('e6ebf2', 'gloss'), n=52, bev=.0004); [torus(r, .0004, (0, .042, .0236), M('b9c4d4', 'gloss')) for r in (.034, .046, .057)]; cyl(.0195, .008, (0, .042, .025), a, n=28, bev=.001); [cyl(.0024, .001, (cos(q) * .013, .042 + sin(q) * .013, .0294), M(INK), n=8, bev=0) for q in [2 * pi * j / 6 for j in range(6)]]; cyl(.0045, .001, (0, .042, .0294), M(INK), n=10, bev=0)
    cyl(.0125, .014, (.045, -.062, .019), st, n=20, bev=.001); slab(.062, .05, .012, .006, (.036, -.092, .0115), M('343d52'), .001); board(-.076, .0, -.112, -.045, .0145, '1d5a4f', 11, dens=.9, chips=False, hole=.007)
    [cyl(.0062, .001, (x, y, .0374), b, n=12, bev=0) for x in (-.078, .078) for y in (-.118, .118)]
with part('drive_arm'):   # turns about its origin; at rest it points away from the platter
    st = M('e3e8ee', 'metal'); cyl(.0145, .005, (0, 0, 0), st, n=20, bev=.0008); beam((0, 0, 0), (-.012, .074, 0), .0125, .0032, st, 6); beam((-.012, .072, 0), (-.0155, .092, -.0012), .006, .002, M(YEL), 5); slab(.036, .022, .005, .006, (.003, -.02, -.0025), M('c9702f', 'gloss'), .001); cyl(.006, .0062, (0, 0, .001), M(INK), n=12, bev=0)
with part('drive_lid'):
    a, b = M('c3cbd8', 'metal'), M('8d97a8', 'metal'); loft(.172, .252, .011, [(.002, -.004, b), (0, -.002, a), (0, .0035, a), (.002, .0055, M('eef2f7', 'metal'))], n=3); slab(.128, .12, .0008, .006, (0, .036, .0055), M(WHITE), .0002); box((.128, .022, .0004), (0, .085, .0065), M(BLUE), bev=0); label('FIG DISK', .0155, (0, .085, .0069), M(WHITE)); label('2 TB', .024, (-.028, .05, .0066), M(NAVY)); label('FULL OF MEMORIES', .0078, (0, .021, .0066), M('6b7690')); p = Print(); [p.rect(-.048 + j * .0032, -.004, .0011 + .0009 * ((j * 7) % 3), .018, .0066, M(INK)) for j in range(31)]; p.done(); cyl(.02, .0008, (0, -.07, .0055), b, n=26, bev=0)
with part('drive_screen'):
    loft(.33, .27, .012, [(.004, 0, M('aab4c4')), (0, .004, M('e9edf3')), (0, .0125, M('e9edf3')), (.0025, .015, M(WHITE)), (.008, .015, M('2b3447')), (.0095, .0135, M(INK))], n=3); label('PHOTO RESCUE', .0125, (0, .1185, .0139), M('5bf08a', 'emit', .6))

# ------------------------------------------------------------------ game cartridge. The contacts are along the player's edge
with part('cart_body'):
    t, td, tl = M(TINT), M(TINT_DARK), M(TINT_LITE); loft(.27, .29, .016, [(.004, 0, td), (0, .004, t), (0, .021, t), (.0015, .024, tl), (.005, .024, tl), (.0065, .0085, td), (.007, .008, M('3b4661'))], n=3)
    board(-.12, .12, -.105, .125, .016, '1c6e58', 14, keep=[(-.12, .12, -.105, -.04), (-.02, .105, .015, .11)], dens=1.0, clear=True, hole=.012); slab(.2, .05, .0045, .003, (0, -.119, .0115), M('15543f'), .0006)
    slab(.06, .034, .007, .002, (-.065, -.012, .016), M(CHIP), .001, M('2a303f'), 1); label('FIG QUEST', .0088, (-.065, -.012, .0232), M('dbe3f0')); label('THE GAME', .0056, (-.065, -.021, .0232), M('8b93a6'))
    p = Print(); p.rect(.0425, .0625, .075, .066, .0163, M('f2f5fa')); p.rect(.0425, .0625, .073, .064, .0164, M('1a6351')); p.done(); label('SAVE BATTERY', .0072, (.0425, .1015, .0165), M('f2f5fa'))
with part('cart_pin'): slab(.0098, .042, .0014, .0014, (0, 0, 0), M('f0c04c', 'metal'), .0004, M('ffd76a', 'metal'), 2)
with part('cart_grime'):
    p = Print(); rng = random.Random(8); [p.dot(rng.uniform(-.0035, .0035), rng.uniform(-.018, .018), rng.uniform(.002, .0042), .0002 + j * .00004, M(('4c4a3a', '5d6a45', '3a372e')[j % 3]), 7) for j in range(15)]; p.done()
with part('cart_tab'): slab(.018, .016, .0016, .002, (0, 0, -.0008), M('e0b050', 'metal'), .0004)
for nm, c, c2 in (('', 'dfe5ec', 'f4f7fb'), ('_dead', '9a948a', 'b0a895')):
    with part('cart_battery' + nm):
        cyl(.024, .0066, (0, 0, 0), M(c, 'metal'), n=30, bev=.001); cyl(.0205, .0008, (0, 0, .0036), M(c2, 'metal'), n=30, bev=0); label('+', .014, (0, .0085, .0042), M(NAVY)); label('FIG 2032' if not nm else 'FIG 1994', .0066, (0, -.0055, .0042), M(NAVY)); [box((.014, .008, .0014), (s * .0285, 0, -.0026), M(SILVER, 'metal'), bev=0) for s in (-1, 1)]
        if nm: carve(pad(.012, .01, .003, 2.2), .4, [M('7fc9a0', 'fabric')], loc=(.013, -.012, .004), res=5, seed=3, sym=False)
for nm, m in (('cold', M('8b93a0')), ('good', M('f1f5fa', 'metal')), ('burnt', M('4a3a2c'))):
    with part('cart_solder_' + nm): carve(pad(.0125, .0115, .008, 2.2), .5, [m], res=6, seed=2, rough=.0008 if nm == 'cold' else 0)
with part('cart_iron'):   # tip at the origin, handle up and to the right
    with grp((0, 0, 0), (0, 38, -32)): cyl(.0012, .022, (0, 0, .011), M('dfe5ec', 'metal'), r2=.0038, n=12, bev=0); cyl(.0042, .034, (0, 0, .038), M(SILVER, 'metal'), n=14, bev=.0006); cyl(.0085, .006, (0, 0, .057), M(INK), n=16, bev=.001); cyl(.0078, .07, (0, 0, .094), M(YEL), n=16, bev=.003); [cyl(.0082, .003, (0, 0, .07 + j * .008), M('2b3447'), n=16, bev=0) for j in range(3)]
with part('cart_swab'):
    with grp((0, 0, 0), (0, 40, -30)): ball(.0075, (0, 0, .006), M(WHITE, 'fabric'), scale=(1, 1, 1.5)); cyl(.0018, .12, (0, 0, .07), M('4a97f5'), n=8, bev=0)
with part('cart_lid'):
    t, td, tl = M(TINT), M(TINT_DARK), M(TINT_LITE); loft(.274, .294, .017, [(.004, -.009, td), (0, -.0065, t), (0, .006, t), (.002, .009, tl), (.007, .011, t)], n=4)
    loft(.2, .17, .008, [(0, .0108, M(WHITE)), (0, .012, M(WHITE)), (.003, .0125, M('17306a')), (.004, .0125, M('2358c4'))], (0, .025, 0), n=2); p = Print(); z = .0129; p.poly([(-.095, -.055), (.095, -.055), (.095, -.02), (.03, .02), (-.02, -.01), (-.06, .015), (-.095, -.015)], z, M('2f9a58')); p.dot(.055, .06, .019, z, M(YEL), 18); p.poly([(-.012, -.05), (.012, -.05), (.009, -.018), (.0, -.01), (-.009, -.018)], z + .0002, M('ff5a4d')); p.dot(0, -.004, .0085, z + .0003, M('f6d3b8'), 12); p.line((.012, -.03), (.034, .002), .003, z + .0003, M('dfe5ec')); p.done(); label('FIG QUEST', .026, (0, .083, .0132), M(YEL))
    [box((.18, .0036, .0014), (0, -.098 - j * .009, .0112), td, bev=0) for j in range(4)]; [seat(x, y, .0113, td) for x in (-.115, .115) for y in (-.125, .125)]
